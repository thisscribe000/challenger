import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'local_data.dart';
import 'supabase_service.dart';

class AuthService {
  final LocalDatabase _local = LocalDatabase();
  String? _localUserId;

  User? get user {
    if (SupabaseService().isLocalMode) {
      if (_localUserId == null) return null;
      return User.fromJson({
        'id': _localUserId,
        'email': _local.getUser(_localUserId!)?['email'] ?? '',
        'role': 'authenticated',
        'aud': 'authenticated',
      });
    }
    return SupabaseService().client.auth.currentUser;
  }

  Session? get session {
    if (SupabaseService().isLocalMode) {
      if (_localUserId == null) return null;
      return Session.fromJson({
        'access_token': 'local-token',
        'token_type': 'bearer',
        'expires_in': 86400,
        'expires_at': 9999999999,
        'refresh_token': 'local-refresh',
        'user': user?.toJson(),
        'provider_token': null,
      });
    }
    return SupabaseService().client.auth.currentSession;
  }

  bool get isAuthenticated => user != null;

  Stream<AuthState> get authStateChanges {
    if (SupabaseService().isLocalMode) {
      return _localAuthStateController.stream;
    }
    return SupabaseService().client.auth.onAuthStateChange;
  }

  final StreamController<AuthState> _localAuthStateController = StreamController<AuthState>.broadcast();

  Future<AuthResponse> signUp({required String email, required String password}) async {
    if (SupabaseService().isLocalMode) {
      if (_local.getUserByEmail(email) != null) {
        throw AuthException('User already exists');
      }
      final id = newId();
      _local.createUser(id, email);
      _localUserId = id;
      final fakeUser = User.fromJson({
        'id': id,
        'email': email,
        'role': 'authenticated',
        'aud': 'authenticated',
      })!;
      final fakeSession = Session.fromJson({
        'access_token': 'local-token',
        'token_type': 'bearer',
        'expires_in': 86400,
        'expires_at': 9999999999,
        'refresh_token': 'local-refresh',
        'user': fakeUser.toJson(),
        'provider_token': null,
      });
      _localAuthStateController.add(AuthState(AuthChangeEvent.signedIn, fakeSession));
      return AuthResponse(user: fakeUser, session: fakeSession);
    }

    final response = await SupabaseService().client.auth.signUp(
      email: email,
      password: password,
    );
    return response;
  }

  Future<AuthResponse> signIn({required String email, required String password}) async {
    if (SupabaseService().isLocalMode) {
      final existing = _local.getUserByEmail(email);
      if (existing == null) {
        throw AuthException('Invalid login credentials');
      }
      _localUserId = existing['id'] as String;
      final fakeUser = User.fromJson({
        'id': existing['id'],
        'email': email,
        'role': 'authenticated',
        'aud': 'authenticated',
      })!;
      final fakeSession = Session.fromJson({
        'access_token': 'local-token',
        'token_type': 'bearer',
        'expires_in': 86400,
        'expires_at': 9999999999,
        'refresh_token': 'local-refresh',
        'user': fakeUser.toJson(),
        'provider_token': null,
      });
      _localAuthStateController.add(AuthState(AuthChangeEvent.signedIn, fakeSession));
      return AuthResponse(user: fakeUser, session: fakeSession);
    }

    final response = await SupabaseService().client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  Future<void> signOut() async {
    if (SupabaseService().isLocalMode) {
      _localUserId = null;
      _localAuthStateController.add(AuthState(AuthChangeEvent.signedOut, null));
      return;
    }
    await SupabaseService().client.auth.signOut();
  }

  Future<bool> hasProfile(String userId) async {
    if (SupabaseService().isLocalMode) {
      final user = _local.getUser(userId);
      if (user == null) return false;
      return user['username'] != null;
    }
    final result = await SupabaseService().client
        .from('users')
        .select('id')
        .eq('id', userId)
        .maybeSingle();
    return result != null;
  }

  Future<void> createProfile({
    required String userId,
    required String username,
    required String displayName,
    String? avatarUrl,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.updateUser(userId, {
        'username': username,
        'display_name': displayName,
        'avatar_url': avatarUrl,
      });
      return;
    }
    await SupabaseService().client.from('users').insert({
      'id': userId,
      'username': username,
      'display_name': displayName,
      'avatar_url': avatarUrl,
    });
  }

  String? get currentUserId {
    if (SupabaseService().isLocalMode) return _localUserId;
    return SupabaseService().client.auth.currentUser?.id;
  }

  void dispose() {
    _localAuthStateController.close();
  }
}
