import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationModel {
  final String id;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String? avatar;
  final String? icon;
  bool isDismissed;

  NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.avatar,
    this.icon,
    this.isDismissed = false,
  });

  String getTimeAgo() {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else {
      return '${(difference.inDays / 7).floor()} week${(difference.inDays / 7).floor() > 1 ? 's' : ''} ago';
    }
  }
}

class NotificationProvider extends ChangeNotifier {
  final List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<NotificationModel> get notifications =>
      _notifications.where((n) => !n.isDismissed).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  NotificationProvider() {
    _initializeMockData();
    _loadFromPreferences();
  }

  void _initializeMockData() {
    _notifications.addAll([
      NotificationModel(
        id: 'notif-1',
        title: 'Order Confirmed',
        subtitle: 'Your order ORD-2024-001 has been confirmed',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        icon: '✅',
      ),
      NotificationModel(
        id: 'notif-2',
        title: 'Flash Sale Alert',
        subtitle: '50% off on shoes - Limited time offer!',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        icon: '🔥',
      ),
      NotificationModel(
        id: 'notif-3',
        title: 'Order Shipped',
        subtitle: 'Your order ORD-2024-002 has been shipped',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        icon: '📦',
      ),
      NotificationModel(
        id: 'notif-4',
        title: 'New Arrival',
        subtitle: 'Check out our latest collection of winter jackets',
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        icon: '👕',
      ),
      NotificationModel(
        id: 'notif-5',
        title: 'Payment Received',
        subtitle: 'Credit of KES 5,000 received in your wallet',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        icon: '💰',
      ),
      NotificationModel(
        id: 'notif-6',
        title: 'Delivery Tomorrow',
        subtitle: 'Your order will be delivered by 5 PM tomorrow',
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        icon: '🚚',
      ),
      NotificationModel(
        id: 'notif-7',
        title: 'Exclusive Offer',
        subtitle: 'Get 20% off on your next purchase with code WEEK20',
        timestamp: DateTime.now().subtract(const Duration(days: 5)),
        icon: '🎁',
      ),
      NotificationModel(
        id: 'notif-8',
        title: 'Order Delivered',
        subtitle: 'Your order ORD-2024-005 has been delivered',
        timestamp: DateTime.now().subtract(const Duration(days: 7)),
        icon: '✅',
      ),
    ]);
  }

  Future<void> _loadFromPreferences() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissedIds = prefs.getStringList('dismissed_notifications') ?? [];
      for (final id in dismissedIds) {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          _notifications[index].isDismissed = true;
        }
      }
    } catch (e) {
      debugPrint('Error loading notifications from preferences: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveToPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissedIds =
          _notifications.where((n) => n.isDismissed).map((n) => n.id).toList();
      await prefs.setStringList('dismissed_notifications', dismissedIds);
    } catch (e) {
      debugPrint('Error saving notifications to preferences: $e');
      _error = e.toString();
    }
  }

  /// Dismiss a notification
  Future<void> dismissNotification(String id) async {
    _error = null;
    try {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index].isDismissed = true;
        await _saveToPreferences();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error dismissing notification: $e');
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Get notifications grouped by date
  Map<String, List<NotificationModel>> getGroupedNotifications() {
    final grouped = <String, List<NotificationModel>>{};
    final now = DateTime.now();

    for (final notification in notifications) {
      final date = notification.timestamp;
      String groupKey;

      if (_isSameDay(date, now)) {
        groupKey = 'Today';
      } else if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
        groupKey = 'Yesterday';
      } else if (date.isAfter(now.subtract(const Duration(days: 7)))) {
        groupKey = 'Last Week';
      } else {
        groupKey = 'Earlier';
      }

      if (!grouped.containsKey(groupKey)) {
        grouped[groupKey] = [];
      }
      grouped[groupKey]!.add(notification);
    }

    return grouped;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Add a new notification (used when new events occur)
  void addNotification({
    required String title,
    required String subtitle,
    String? icon,
  }) {
    final notification = NotificationModel(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subtitle: subtitle,
      timestamp: DateTime.now(),
      icon: icon,
    );
    _notifications.insert(0, notification);
    notifyListeners();
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications.clear();
      await _saveToPreferences();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get notification count
  int getNotificationCount() => notifications.length;

  /// Get unread count (all notifications are considered unread until interacted)
  int getUnreadCount() => notifications.length;
}
