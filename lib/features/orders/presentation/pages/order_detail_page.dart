import 'package:flutter/material.dart';
class OrderDetailPage extends StatelessWidget {
  final String orderId;
  const OrderDetailPage({super.key, required this.orderId});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Order $orderId')), body: const Center(child: Text('Order Detail — TODO')));
}
