import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';
import '../services/auth_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  final AuthService _auth = AuthService();

  List<Map<String, dynamic>> _notifications = [];
  List<Map<String, dynamic>> get notifications => _notifications;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final userId = _auth.currentUserId;
      if (userId == null) return;
      _notifications = await _service.getNotifications(userId);
      _unreadCount = await _service.getUnreadCount(userId);
    } catch (_) {
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    await _service.markAsRead(notificationId);
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    final userId = _auth.currentUserId;
    if (userId == null) return;
    await _service.markAllAsRead(userId);
    await loadNotifications();
  }

  Future<void> requestPermission() async {
    await _service.requestPermission();
    await _service.registerDeviceToken();
  }
}
