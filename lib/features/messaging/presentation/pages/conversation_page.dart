import 'package:flutter/material.dart';
class ConversationPage extends StatelessWidget {
  final String conversationId;
  const ConversationPage({super.key, required this.conversationId});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Chat $conversationId')), body: const Center(child: Text('Conversation — TODO')));
}
