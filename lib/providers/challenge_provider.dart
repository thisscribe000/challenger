import 'package:flutter/foundation.dart';
import '../services/challenge_service.dart';
import '../services/auth_service.dart';

class ChallengeProvider extends ChangeNotifier {
  final ChallengeService _service = ChallengeService();
  final AuthService _auth = AuthService();

  List<Map<String, dynamic>> _challenges = [];
  List<Map<String, dynamic>> get challenges => _challenges;

  Map<String, dynamic>? _currentChallenge;
  Map<String, dynamic>? get currentChallenge => _currentChallenge;

  Map<String, dynamic>? _myParticipation;
  Map<String, dynamic>? get myParticipation => _myParticipation;

  List<Map<String, dynamic>> _activityFeed = [];
  List<Map<String, dynamic>> get activityFeed => _activityFeed;

  List<Map<String, dynamic>> _leaderboard = [];
  List<Map<String, dynamic>> get leaderboard => _leaderboard;

  List<Map<String, dynamic>> _pendingApprovals = [];
  List<Map<String, dynamic>> get pendingApprovals => _pendingApprovals;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadChallenges() async {
    _isLoading = true;
    notifyListeners();

    try {
      _challenges = await _service.getMyChallenges();
    } catch (e) {
      _error = 'Failed to load challenges';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> createChallenge({
    required String title,
    String? description,
    required Duration duration,
    required String scoring,
    bool proofRequired = false,
    bool peerApprovalRequired = false,
    String? stakeDescription,
    double? stakeAmount,
    bool handicapEnabled = false,
    String? teamAName,
    String? teamBName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final challenge = await _service.createChallenge(
        title: title,
        description: description,
        duration: duration,
        scoring: scoring,
        proofRequired: proofRequired,
        peerApprovalRequired: peerApprovalRequired,
        stakeDescription: stakeDescription,
        stakeAmount: stakeAmount,
        handicapEnabled: handicapEnabled,
        teamAName: teamAName,
        teamBName: teamBName,
      );

      await _service.joinChallenge(challengeId: challenge['id']);

      await loadChallenges();
      return challenge['id'];
    } catch (e) {
      _error = 'Failed to create challenge';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadChallengeDetail(String challengeId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentChallenge = await _service.getChallenge(challengeId);
      _myParticipation = await _service.getParticipant(challengeId);
      _activityFeed = await _service.getActivityFeed(challengeId);
      _leaderboard = await _service.getLeaderboard(challengeId);
      _startRealtime(challengeId);
    } catch (e) {
      _error = 'Failed to load challenge';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startRealtime(String challengeId) {
    _service.subscribeToActivity(challengeId, (payload) {
      loadChallengeDetail(challengeId);
    });
  }

  Future<bool> joinChallenge({
    required String challengeId,
    String? team,
    double? handicapStart,
    double? handicapTarget,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.joinChallenge(
        challengeId: challengeId,
        team: team,
        handicapStart: handicapStart,
        handicapTarget: handicapTarget,
      );
      return true;
    } catch (e) {
      _error = 'Failed to join challenge';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logEntry({
    required String challengeId,
    required String participantId,
    double value = 1,
    String? note,
  }) async {
    try {
      final event = await _service.logEntry(
        challengeId: challengeId,
        participantId: participantId,
        value: value,
        note: note,
      );
      if (_currentChallenge?['peer_approval_required'] == true) {
        final currentUserId = _auth.currentUserId;
        if (currentUserId != null) {
          final others = await _service.getOtherParticipants(challengeId, currentUserId);
          final reviewerIds = others.map((p) => p['user_id'] as String).toList();
          await _service.createApprovals(eventId: event['id'], reviewerIds: reviewerIds);
        }
      }
    } catch (e) {
      _error = 'Failed to log entry';
      notifyListeners();
    }
  }

  Future<void> logEntryWithProof({
    required String challengeId,
    required String participantId,
    required String photoUrl,
    double value = 1,
    String? note,
  }) async {
    try {
      final event = await _service.logEntryWithProof(
        challengeId: challengeId,
        participantId: participantId,
        photoUrl: photoUrl,
        value: value,
        note: note,
      );
      if (_currentChallenge?['peer_approval_required'] == true) {
        final currentUserId = _auth.currentUserId;
        if (currentUserId != null) {
          final others = await _service.getOtherParticipants(challengeId, currentUserId);
          final reviewerIds = others.map((p) => p['user_id'] as String).toList();
          await _service.createApprovals(eventId: event['id'], reviewerIds: reviewerIds);
        }
      }
    } catch (e) {
      _error = 'Failed to log entry with proof';
      notifyListeners();
    }
  }

  Future<void> loadPendingApprovals(String challengeId) async {
    try {
      _pendingApprovals = await _service.getPendingApprovals(challengeId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> submitApproval({
    required String approvalId,
    required String status,
    String? reason,
  }) async {
    try {
      await _service.submitApproval(approvalId: approvalId, status: status, reason: reason);
      if (_currentChallenge != null) {
        await loadPendingApprovals(_currentChallenge!['id']);
      }
    } catch (e) {
      _error = 'Failed to submit approval';
      notifyListeners();
    }
  }

  Future<void> resolveChallenge() async {
    if (_currentChallenge == null) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.resolveChallenge(_currentChallenge!['id']);
      await loadChallengeDetail(_currentChallenge!['id']);
    } catch (e) {
      _error = 'Failed to resolve challenge';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> _userBadges = [];
  List<Map<String, dynamic>> get userBadges => _userBadges;

  Future<void> loadUserBadges(String userId) async {
    try {
      _userBadges = await _service.getUserBadges(userId);
      notifyListeners();
    } catch (_) {}
  }

  List<Map<String, dynamic>> _globalBadges = [];
  List<Map<String, dynamic>> get globalBadges => _globalBadges;

  Future<void> loadGlobalBadges() async {
    try {
      _globalBadges = await _service.getGlobalBadges();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> awardBadge(String userId, String globalBadgeId) async {
    try {
      await _service.awardGlobalBadge(userId, globalBadgeId);
      await loadUserBadges(userId);
    } catch (_) {}
  }

  Future<void> createCustomBadge({
    required String name,
    String? description,
  }) async {
    if (_currentChallenge == null) return;
    try {
      await _service.createCustomBadge(
        challengeId: _currentChallenge!['id'],
        name: name,
        description: description,
      );
    } catch (e) {
      _error = 'Failed to create badge';
      notifyListeners();
    }
  }

  Future<void> awardCustomBadge(String userId, String customBadgeId) async {
    try {
      await _service.awardCustomBadge(userId, customBadgeId);
    } catch (_) {}
  }

  Future<void> refreshActivity() async {
    if (_currentChallenge == null) return;
    try {
      _activityFeed = await _service.getActivityFeed(_currentChallenge!['id']);
      _leaderboard = await _service.getLeaderboard(_currentChallenge!['id']);
      notifyListeners();
    } catch (_) {}
  }

  List<Map<String, dynamic>> _rivalries = [];
  List<Map<String, dynamic>> get rivalries => _rivalries;

  Future<void> loadRivalries(String userId) async {
    try {
      _rivalries = await _service.getRivalries(userId);
      notifyListeners();
    } catch (_) {}
  }

  List<Map<String, dynamic>> _stakes = [];
  List<Map<String, dynamic>> get stakes => _stakes;

  Future<void> loadStakes(String userId) async {
    try {
      _stakes = await _service.getStakesLedger(userId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> settleStake(String stakeId) async {
    try {
      await _service.settleStake(stakeId);
      final userId = _auth.currentUserId;
      if (userId != null) await loadStakes(userId);
    } catch (_) {}
  }

  Future<void> submitFeedback({
    required String challengeId,
    required String reaction,
    String? comment,
  }) async {
    final userId = _auth.currentUserId;
    if (userId == null) return;

    try {
      await _service.submitFeedback(
        userId: userId,
        challengeId: challengeId,
        reaction: reaction,
        comment: comment,
      );
    } catch (_) {}
  }

  Future<bool> isFirstResolvedChallenge(String userId) async {
    final count = await _service.getResolvedChallengeCount(userId);
    return count <= 1;
  }

  Future<bool> hasFeedback(String challengeId) async {
    final userId = _auth.currentUserId;
    if (userId == null) return true;
    return await _service.hasGivenFeedback(userId, challengeId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
