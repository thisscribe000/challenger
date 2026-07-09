import 'dart:io';
import 'supabase_service.dart';

class StorageService {
  Future<String> uploadPhoto({
    required File file,
    required String userId,
    required String eventId,
  }) async {
    if (SupabaseService().isLocalMode) {
      return 'mock://proof-photos/$userId/$eventId.jpg';
    }

    final bucket = SupabaseService().client.storage.from('proof-photos');
    final ext = file.path.split('.').last;
    final path = '$userId/$eventId.$ext';
    await bucket.upload(path, file);
    return bucket.getPublicUrl(path);
  }

  Future<void> deletePhoto(String path) async {
    if (SupabaseService().isLocalMode) return;
    final bucket = SupabaseService().client.storage.from('proof-photos');
    await bucket.remove([path]);
  }
}
