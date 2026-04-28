import 'package:flutter/material.dart';
class ShopDetailPage extends StatelessWidget {
  final String shopId;
  const ShopDetailPage({super.key, required this.shopId});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Shop $shopId')), body: const Center(child: Text('Shop Detail — TODO')));
}
