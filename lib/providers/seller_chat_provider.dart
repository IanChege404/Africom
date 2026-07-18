import 'package:flutter/foundation.dart';
import 'package:afri_commerce/models/chat_message_model.dart';

class SellerChatProvider extends ChangeNotifier {
  List<ChatConversationModel> _conversations = [];
  ChatConversationModel? _currentConversation;
  bool _isLoading = false;
  String? _error;

  List<ChatConversationModel> get conversations => _conversations;
  ChatConversationModel? get currentConversation => _currentConversation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getConversations(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _conversations = [
        ChatConversationModel(
          id: 'conv_001',
          sellerId: 'fashion_boutique',
          sellerName: 'Fashion Boutique',
          buyerId: 'buyer_001',
          buyerName: 'John Doe',
          lastMessage: 'Thanks! Order arrived today.',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
          unreadCount: 0,
        ),
        ChatConversationModel(
          id: 'conv_002',
          sellerId: 'tech_hub',
          sellerName: 'Tech Hub Kenya',
          buyerId: 'buyer_002',
          buyerName: 'Jane Smith',
          lastMessage: 'When will my order be shipped?',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 30)),
          unreadCount: 1,
        ),
        ChatConversationModel(
          id: 'conv_003',
          sellerId: 'beauty_glow',
          sellerName: 'Beauty & Glow',
          buyerId: 'buyer_003',
          buyerName: 'Mike Johnson',
          lastMessage: 'Is this product suitable for sensitive skin?',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 15)),
          unreadCount: 2,
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openConversation(String conversationId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final conversation =
          _conversations.firstWhere((c) => c.id == conversationId);
      final messages = [
        ChatMessageModel(
          id: 'msg_001',
          conversationId: conversationId,
          senderId: conversation.buyerId,
          senderName: conversation.buyerName,
          senderAvatar: 'https://i.imgur.com/dbbT6PA.png',
          message: 'Hi, do you have this in size M?',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'msg_002',
          conversationId: conversationId,
          senderId: conversation.sellerId,
          senderName: conversation.sellerName,
          senderAvatar: 'https://i.imgur.com/5M89G2P.png',
          message:
              'Yes! We have M, L, and XL in stock. Which color would you prefer?',
          timestamp: DateTime.now().subtract(const Duration(minutes: 50)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'msg_003',
          conversationId: conversationId,
          senderId: conversation.buyerId,
          senderName: conversation.buyerName,
          senderAvatar: 'https://i.imgur.com/dbbT6PA.png',
          message: 'I would like the black one',
          timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
          isRead: true,
        ),
      ];

      _currentConversation = conversation.copyWith(messages: messages);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String conversationId, String message,
      {String? attachmentUrl, String? attachmentType}) async {
    try {
      if (_currentConversation == null) return;

      final newMessage = ChatMessageModel(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: conversationId,
        senderId: 'seller_001',
        senderName: _currentConversation!.sellerName,
        senderAvatar: 'https://i.imgur.com/5M89G2P.png',
        message: message,
        timestamp: DateTime.now(),
        attachmentUrl: attachmentUrl,
        attachmentType: attachmentType,
      );

      final updatedMessages = [..._currentConversation!.messages, newMessage];
      _currentConversation =
          _currentConversation!.copyWith(messages: updatedMessages);

      final convIndex =
          _conversations.indexWhere((c) => c.id == conversationId);
      if (convIndex >= 0) {
        _conversations[convIndex] = _conversations[convIndex].copyWith(
          lastMessage: message,
          lastMessageTime: DateTime.now(),
        );
      }

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markConversationAsRead(String conversationId) async {
    try {
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index >= 0) {
        _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  int getTotalUnreadCount() {
    return _conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);
  }

  Future<void> deleteConversation(String conversationId) async {
    try {
      _conversations.removeWhere((c) => c.id == conversationId);
      if (_currentConversation?.id == conversationId) {
        _currentConversation = null;
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
