import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthState? _authState;
  AuthState? get authState => _authState;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isProfileComplete = false;
  bool get isProfileComplete => _isProfileComplete;

  String? _error;
  String? get error => _error;

  User? get user => _authService.user;

  AuthProvider() {
    _authService.authStateChanges.listen((state) {
      _authState = state;
      if (state.session != null) {
        _checkProfile();
      } else {
        _isProfileComplete = false;
        notifyListeners();
      }
    });
  }

  Future<void> _checkProfile() async {
    final userId = _authService.currentUserId;
    if (userId == null) return;
    _isProfileComplete = await _authService.hasProfile(userId);
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signIn(email: email, password: password);
      await _checkProfile();
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.signUp(email: email, password: password);
      if (response.user != null) {
        if (response.session != null) {
          await _checkProfile();
        }
      }
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createProfile({
    required String username,
    required String displayName,
    String? avatarUrl,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userId = _authService.currentUserId;
      if (userId == null) throw Exception('Not authenticated');
      await _authService.createProfile(
        userId: userId,
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
      _isProfileComplete = true;
    } catch (e) {
      _error = 'Failed to create profile';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _isProfileComplete = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
