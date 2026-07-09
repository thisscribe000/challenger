import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'local_data.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  bool get isLocalMode {
    final url = dotenv.env['SUPABASE_URL'] ?? '';
    return url.contains('your-project-id') || url.isEmpty;
  }

  SupabaseClient get client {
    if (isLocalMode) throw Exception('Cannot access Supabase client in local mode');
    return Supabase.instance.client;
  }

  Future<void> initialize() async {
    if (isLocalMode) {
      final db = LocalDatabase();
      db.seed();
      _initialized = true;
      return;
    }

    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    _initialized = true;
  }
}
