import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'local_data.dart';
import 'supabase_service.dart';

class NotificationService {
  final LocalDatabase _local = LocalDatabase();

  Future<void> requestPermission() async {
    if (SupabaseService().isLocalMode) return;
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<String?> getDeviceToken() async {
    if (SupabaseService().isLocalMode) return null;
    final messaging = FirebaseMessaging.instance;
    return await messaging.getToken();
  }

  Future<void> registerDeviceToken() async {
    if (SupabaseService().isLocalMode) return;

    final user = SupabaseService().client.auth.currentUser;
    if (user == null) return;

    final token = await getDeviceToken();
    if (token == null) return;

    final platform = await _getPlatform();

    await SupabaseService().client.from('device_tokens').upsert({
      'user_id': user.id,
      'token': token,
      'platform': platform,
    }, onConflict: 'token');
  }

  Future<String> _getPlatform() async {
    if (kIsWeb) return 'web';
    return 'android';
  }

  Future<List<Map<String, dynamic>>> getNotifications(String userId) async {
    if (SupabaseService().isLocalMode) return _local.getUserNotifications(userId);

    return await SupabaseService().client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
  }

  Future<int> getUnreadCount(String userId) async {
    if (SupabaseService().isLocalMode) return _local.getUnreadCount(userId);

    final result = await SupabaseService().client
        .from('notifications')
        .select('id')
        .eq('user_id', userId)
        .eq('read', false);
    return result.length;
  }

  Future<void> markAsRead(String notificationId) async {
    if (SupabaseService().isLocalMode) {
      _local.markNotificationRead(notificationId);
      return;
    }

    await SupabaseService().client.from('notifications').update({'read': true}).eq('id', notificationId);
  }

  Future<void> markAllAsRead(String userId) async {
    if (SupabaseService().isLocalMode) {
      _local.markAllNotificationsRead(userId);
      return;
    }

    await SupabaseService().client.from('notifications').update({'read': true}).eq('user_id', userId).eq('read', false);
  }

  Future<void> createNotification({
    required String userId,
    required String type,
    required String title,
    String? body,
    Map<String, dynamic>? data,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.addNotification({
        'user_id': userId,
        'type': type,
        'title': title,
        'body': body,
        'data': data,
      });
      return;
    }

    await SupabaseService().client.from('notifications').insert({
      'user_id': userId,
      'type': type,
      'title': title,
      'body': body,
      'data': data,
    });
  }
}
