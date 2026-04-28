import * as crypto from "crypto";
import * as admin from "firebase-admin";
import { onRequest } from "firebase-functions/v2/https";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { defineSecret } from "firebase-functions/params";
import { logger } from "firebase-functions";

admin.initializeApp();
const db = admin.firestore();
const rtdb = admin.database();

// ─────────────────────────────────────────────
//  Secrets (set via: firebase functions:secrets:set CHARGILY_...)
// ─────────────────────────────────────────────
const CHARGILY_WEBHOOK_SECRET = defineSecret("CHARGILY_WEBHOOK_SECRET");

// ─────────────────────────────────────────────
//  Chargily Pay V2 Webhook Handler
//
//  Flow:
//   1. Chargily POSTs a signed event to this endpoint
//   2. We verify the HMAC-SHA256 signature
//   3. On checkout.paid → update order status in Cloud SQL (via Data Connect REST)
//      and write a real-time signal to RTDB for instant UI updates
//   4. On checkout.failed → update order to PAYMENT_FAILED
// ─────────────────────────────────────────────

export const chargilyWebhook = onRequest(
  {
    secrets: [CHARGILY_WEBHOOK_SECRET],
    region: "europe-west1",
    cors: false, // webhook — no CORS needed
    maxInstances: 10,
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).send("Method Not Allowed");
      return;
    }

    // 1. Read raw body for signature verification
    const rawBody = JSON.stringify(req.body);
    const signature = req.headers["signature"] as string;

    if (!signature) {
      logger.warn("Chargily webhook: missing signature header");
      res.status(400).send("Missing signature");
      return;
    }

    // 2. Verify HMAC-SHA256
    const secret = CHARGILY_WEBHOOK_SECRET.value();
    const computed = crypto
      .createHmac("sha256", secret)
      .update(rawBody)
      .digest("hex");

    if (computed !== signature) {
      logger.warn("Chargily webhook: invalid signature", { computed, received: signature });
      res.status(401).send("Invalid signature");
      return;
    }

    // 3. Parse event
    const event = req.body as ChargilyEvent;
    logger.info("Chargily webhook received", { type: event.type, id: event.id });

    try {
      switch (event.type) {
        case "checkout.paid":
          await handleCheckoutPaid(event.data as ChargilyCheckoutData);
          break;
        case "checkout.failed":
          await handleCheckoutFailed(event.data as ChargilyCheckoutData);
          break;
        default:
          logger.info("Unhandled Chargily event type", { type: event.type });
      }

      res.status(200).json({ received: true });
    } catch (error) {
      logger.error("Chargily webhook processing error", error);
      res.status(500).send("Internal Server Error");
    }
  }
);

async function handleCheckoutPaid(data: ChargilyCheckoutData): Promise<void> {
  const checkoutId = data.id;
  const invoiceId = data.invoice_id;
  const paidAmount = data.paid_amount;

  logger.info("Processing paid checkout", { checkoutId, paidAmount });

  // a. Find the order by chargilyCheckoutId
  //    NOTE: In production, this calls Firebase Data Connect REST API
  //    or uses a Firestore mirror document created when the checkout was initiated.
  const orderQuery = await db
    .collection("order_checkout_map")
    .where("checkoutId", "==", checkoutId)
    .limit(1)
    .get();

  if (orderQuery.empty) {
    logger.error("No order found for checkoutId", { checkoutId });
    return;
  }

  const orderDoc = orderQuery.docs[0];
  const orderId = orderDoc.data().orderId as string;
  const buyerUid = orderDoc.data().buyerUid as string;
  const shopId = orderDoc.data().shopId as string;

  // b. Update the order status via Data Connect REST API
  await updateOrderPaymentInDataConnect({
    orderId,
    paymentStatus: "PAID",
    chargilyCheckoutId: checkoutId,
    chargilyInvoiceId: invoiceId,
    paidAt: new Date().toISOString(),
  });

  // c. Write real-time update to RTDB for instant UI notification
  await rtdb.ref(`${RTDB_ORDER_UPDATES}/${orderId}`).set({
    status: "PROCESSING",
    paymentStatus: "PAID",
    paidAt: admin.database.ServerValue.TIMESTAMP,
    updatedAt: admin.database.ServerValue.TIMESTAMP,
  });

  // d. Send push notification to buyer
  await sendOrderNotification({
    buyerUid,
    orderId,
    titleAr: "تم الدفع بنجاح ✅",
    bodyAr: `تم تأكيد دفع طلبك رقم ${orderDoc.data().orderNumber}`,
  });

  // e. Notify shop owner via RTDB
  await rtdb.ref(`${RTDB_SHOP_NOTIFICATIONS}/${shopId}/new_order`).push({
    orderId,
    orderNumber: orderDoc.data().orderNumber,
    amount: paidAmount,
    createdAt: admin.database.ServerValue.TIMESTAMP,
  });

  logger.info("Order payment confirmed", { orderId, checkoutId });
}

async function handleCheckoutFailed(data: ChargilyCheckoutData): Promise<void> {
  const checkoutId = data.id;
  logger.info("Processing failed checkout", { checkoutId });

  const orderQuery = await db
    .collection("order_checkout_map")
    .where("checkoutId", "==", checkoutId)
    .limit(1)
    .get();

  if (orderQuery.empty) return;

  const orderDoc = orderQuery.docs[0];
  const orderId = orderDoc.data().orderId as string;
  const buyerUid = orderDoc.data().buyerUid as string;

  await updateOrderPaymentInDataConnect({
    orderId,
    paymentStatus: "FAILED",
    chargilyCheckoutId: checkoutId,
  });

  await rtdb.ref(`${RTDB_ORDER_UPDATES}/${orderId}`).set({
    status: "PENDING_PAYMENT",
    paymentStatus: "FAILED",
    updatedAt: admin.database.ServerValue.TIMESTAMP,
  });

  await sendOrderNotification({
    buyerUid,
    orderId,
    titleAr: "فشل الدفع ❌",
    bodyAr: "لم تتم عملية الدفع. يرجى المحاولة مجدداً",
  });
}

// ─────────────────────────────────────────────
//  Data Connect REST Integration
// ─────────────────────────────────────────────

interface UpdateOrderPaymentParams {
  orderId: string;
  paymentStatus: string;
  chargilyCheckoutId?: string;
  chargilyInvoiceId?: string;
  paidAt?: string;
}

async function updateOrderPaymentInDataConnect(params: UpdateOrderPaymentParams): Promise<void> {
  // Firebase Data Connect exposes a REST/GraphQL endpoint.
  // The generated SDK is used in the Flutter client; here we use the REST API
  // with the service account credentials (admin.credential.applicationDefault()).
  //
  // Endpoint format:
  //   POST https://firebasedataconnect.googleapis.com/v1beta/projects/{project}/locations/{location}/services/{service}/connectors/{connector}:executeMutation
  //
  // For simplicity in this webhook, we write a mirror to Firestore which the
  // Data Connect connector then syncs, or call the generated Cloud Function SDK.

  // TODO: Replace with actual Data Connect Admin SDK call once GA SDK is available.
  // For now, we use a Firestore mirror for order payment status.
  await db.collection("order_payment_updates").add({
    ...params,
    processedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  logger.info("Order payment update queued for Data Connect sync", { orderId: params.orderId });
}

// ─────────────────────────────────────────────
//  Push Notifications via FCM
// ─────────────────────────────────────────────

async function sendOrderNotification(params: {
  buyerUid: string;
  orderId: string;
  titleAr: string;
  bodyAr: string;
}): Promise<void> {
  try {
    const tokenDoc = await db.collection("user_fcm_tokens").doc(params.buyerUid).get();
    if (!tokenDoc.exists) return;
    const token = tokenDoc.data()?.token as string;
    if (!token) return;

    await admin.messaging().send({
      token,
      notification: { title: params.titleAr, body: params.bodyAr },
      data: { orderId: params.orderId, type: "order_update" },
      android: { priority: "high" },
      apns: { payload: { aps: { sound: "default" } } },
    });
  } catch (err) {
    logger.warn("Failed to send push notification", err);
  }
}

// ─────────────────────────────────────────────
//  Real-time Messaging Trigger
//  When a new message is written to Firestore, broadcast to RTDB
// ─────────────────────────────────────────────

export const onNewMessage = onDocumentCreated(
  {
    document: "conversations/{conversationId}/messages/{messageId}",
    region: "europe-west1",
  },
  async (event) => {
    const { conversationId, messageId } = event.params;
    const messageData = event.data?.data();
    if (!messageData) return;

    // Mirror to RTDB for real-time delivery
    await rtdb
      .ref(`${RTDB_CONVERSATIONS}/${conversationId}/latest_message`)
      .set({
        ...messageData,
        messageId,
        createdAt: admin.database.ServerValue.TIMESTAMP,
      });

    // Update unread count
    const conversationDoc = await db.collection("conversations").doc(conversationId).get();
    const convoData = conversationDoc.data();
    if (!convoData) return;

    const recipientUid = messageData.senderUid === convoData.buyerUid
      ? convoData.shopOwnerUid as string
      : convoData.buyerUid as string;

    await rtdb
      .ref(`${RTDB_CONVERSATIONS}/${conversationId}/unread/${recipientUid}`)
      .transaction((current: number | null) => (current || 0) + 1);

    logger.info("Message mirrored to RTDB", { conversationId, messageId });
  }
);

// ─────────────────────────────────────────────
//  Order Real-time Status Subscription
//  Flutter client listens to RTDB for instant order status changes
// ─────────────────────────────────────────────
// Client-side usage (Dart):
//
//  FirebaseDatabase.instance
//    .ref('order_updates/$orderId')
//    .onValue
//    .listen((event) { ... });

// ─────────────────────────────────────────────
//  Constants
// ─────────────────────────────────────────────

const RTDB_ORDER_UPDATES = "order_updates";
const RTDB_CONVERSATIONS = "conversations";
const RTDB_SHOP_NOTIFICATIONS = "shop_notifications";

// ─────────────────────────────────────────────
//  Types
// ─────────────────────────────────────────────

interface ChargilyEvent {
  id: string;
  type: string;
  data: unknown;
}

interface ChargilyCheckoutData {
  id: string;
  invoice_id: string;
  paid_amount: number;
  status: string;
  metadata?: Record<string, string>;
}
