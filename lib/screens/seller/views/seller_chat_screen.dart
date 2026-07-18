import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/seller_chat_provider.dart';

class SellerChatScreen extends StatefulWidget {
  const SellerChatScreen({Key? key}) : super(key: key);

  @override
  State<SellerChatScreen> createState() => _SellerChatScreenState();
}

class _SellerChatScreenState extends State<SellerChatScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SellerChatProvider>().getConversations('seller_001');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        elevation: 0,
      ),
      body: Consumer<SellerChatProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.conversations.isEmpty) {
            return const Center(
              child: Text('No conversations yet'),
            );
          }

          return ListView.separated(
            itemCount: provider.conversations.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 0, indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              final conversation = provider.conversations[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text(conversation.buyerName[0]),
                ),
                title: Text(
                  conversation.buyerName,
                  style: TextStyle(
                    fontWeight: conversation.unreadCount > 0
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  conversation.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      conversation.lastMessageTime.toString().split(' ')[0],
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    if (conversation.unreadCount > 0)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${conversation.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                onTap: () {
                  context
                      .read<SellerChatProvider>()
                      .openConversation(conversation.id);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SellerChatDetailScreen(
                        conversationId: conversation.id,
                        buyerName: conversation.buyerName,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class SellerChatDetailScreen extends StatefulWidget {
  final String conversationId;
  final String buyerName;

  const SellerChatDetailScreen({
    Key? key,
    required this.conversationId,
    required this.buyerName,
  }) : super(key: key);

  @override
  State<SellerChatDetailScreen> createState() => _SellerChatDetailScreenState();
}

class _SellerChatDetailScreenState extends State<SellerChatDetailScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.buyerName),
        elevation: 0,
      ),
      body: Consumer<SellerChatProvider>(
        builder: (context, provider, _) {
          if (provider.currentConversation == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.currentConversation!.messages.length,
                  itemBuilder: (context, index) {
                    final message =
                        provider.currentConversation!.messages[index];
                    final isCurrentUser = message.senderId == 'seller_001';

                    return Align(
                      alignment: isCurrentUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isCurrentUser
                              ? Colors.blue[100]
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: isCurrentUser
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(message.message),
                            Text(
                              message.timestamp
                                  .toString()
                                  .split(' ')[1]
                                  .substring(0, 5),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FloatingActionButton(
                      mini: true,
                      onPressed: () {
                        if (_messageController.text.isNotEmpty) {
                          provider.sendMessage(
                            widget.conversationId,
                            _messageController.text,
                          );
                          _messageController.clear();
                        }
                      },
                      child: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
