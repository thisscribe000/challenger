int _nextId = 1;
String newId() => (_nextId++).toString();

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._();
  factory LocalDatabase() => _instance;
  LocalDatabase._();

  final _users = <String, Map<String, dynamic>>{};
  final _challenges = <String, Map<String, dynamic>>{};
  final _participants = <String, Map<String, dynamic>>{};
  final _activityEvents = <String, Map<String, dynamic>>{};
  final _notifications = <String, Map<String, dynamic>>{};
  final _globalBadges = <String, Map<String, dynamic>>{};
  final _userBadges = <String, Map<String, dynamic>>{};
  final _rivalries = <String, Map<String, dynamic>>{};
  final _stakes = <String, Map<String, dynamic>>{};
  final _feedbacks = <String, Map<String, dynamic>>{};
  final _approvals = <String, Map<String, dynamic>>{};
  final _comments = <String, Map<String, dynamic>>{};
  final _deviceTokens = <String, Map<String, dynamic>>{};
  final _customBadges = <String, Map<String, dynamic>>{};

  // Seed global badges
  void seed() {
    _globalBadges['gb1'] = {'id': 'gb1', 'name': 'First Win', 'description': 'Win your first challenge', 'icon_url': null};
    _globalBadges['gb2'] = {'id': 'gb2', 'name': 'Streak Master', 'description': 'Achieve a 7-day streak', 'icon_url': null};
    _globalBadges['gb3'] = {'id': 'gb3', 'name': 'Challenge Creator', 'description': 'Create your first challenge', 'icon_url': null};
    _globalBadges['gb4'] = {'id': 'gb4', 'name': 'Team Player', 'description': 'Win a team vs team challenge', 'icon_url': null};
    _globalBadges['gb5'] = {'id': 'gb5', 'name': 'Comeback King', 'description': 'Win from behind', 'icon_url': null};
    _globalBadges['gb6'] = {'id': 'gb6', 'name': 'Iron Will', 'description': 'Complete a 30-day challenge', 'icon_url': null};
    _globalBadges['gb7'] = {'id': 'gb7', 'name': 'Proof Pro', 'description': 'Log 10 entries with proof', 'icon_url': null};
    _globalBadges['gb8'] = {'id': 'gb8', 'name': 'Social Butterfly', 'description': 'Join 5 challenges', 'icon_url': null};
  }

  // ── Users ──
  Map<String, dynamic>? getUser(String id) => _users[id] != null ? Map.from(_users[id]!) : null;
  Map<String, dynamic>? getUserByEmail(String email) {
    try {
      return _users.values.firstWhere((u) => u['email'] == email);
    } catch (_) {
      return null;
    }
  }
  Map<String, dynamic>? getUserByUsername(String username) {
    try {
      return _users.values.firstWhere((u) => u['username'] == username);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> createUser(String id, String email) {
    final now = DateTime.now().toIso8601String();
    final user = {'id': id, 'email': email, 'username': null, 'display_name': null, 'avatar_url': null, 'push_enabled': true, 'created_at': now};
    _users[id] = user;
    return Map.from(user);
  }

  Map<String, dynamic> updateUser(String id, Map<String, dynamic> updates) {
    _users.update(id, (u) => {...u, ...updates});
    return Map.from(_users[id]!);
  }

  List<Map<String, dynamic>> allUsers() => _users.values.map((u) => Map<String, dynamic>.from(u)).toList();

  // ── Challenges ──
  Map<String, dynamic>? getChallenge(String id) => _challenges[id] != null ? Map.from(_challenges[id]!) : null;

  Map<String, dynamic> createChallenge(Map<String, dynamic> data) {
    final id = newId();
    final now = DateTime.now().toIso8601String();
    final challenge = {
      'id': id,
      'creator_id': data['creator_id'],
      'title': data['title'],
      'description': data['description'],
      'duration': data['duration'],
      'scoring': data['scoring'],
      'proof_required': data['proof_required'] ?? false,
      'peer_approval_required': data['peer_approval_required'] ?? false,
      'stake_description': data['stake_description'],
      'stake_amount': data['stake_amount']?.toDouble(),
      'handicap_enabled': data['handicap_enabled'] ?? false,
      'team_a_name': data['team_a_name'],
      'team_b_name': data['team_b_name'],
      'resolved': false,
      'winner_id': null,
      'created_at': now,
      'ends_at': data['ends_at'] ?? now,
    };
    _challenges[id] = challenge;
    return Map.from(challenge);
  }

  void updateChallenge(String id, Map<String, dynamic> updates) {
    _challenges.update(id, (c) => {...c, ...updates});
  }

  List<Map<String, dynamic>> getUserChallenges(String userId) {
    final participantIds = _participants.values
        .where((p) => p['user_id'] == userId)
        .map((p) => p['challenge_id'] as String)
        .toSet();
    return _challenges.values
        .where((c) => participantIds.contains(c['id']) || c['creator_id'] == userId)
        .map((c) => Map<String, dynamic>.from(c))
        .toList()
      ..sort((a, b) => b['created_at'].toString().compareTo(a['created_at'].toString()));
  }

  List<Map<String, dynamic>> allChallenges() => _challenges.values.map((c) => Map<String, dynamic>.from(c)).toList();

  // ── Participants ──
  Map<String, dynamic> addParticipant(Map<String, dynamic> data) {
    final id = newId();
    final participant = {
      'id': id,
      'challenge_id': data['challenge_id'],
      'user_id': data['user_id'],
      'team': data['team'],
      'handicap_start_value': data['handicap_start_value']?.toDouble(),
      'handicap_target_value': data['handicap_target_value']?.toDouble(),
      'score': 0.0,
      'joined_at': DateTime.now().toIso8601String(),
    };
    _participants[id] = participant;
    return Map.from(participant);
  }

  Map<String, dynamic>? getParticipant(String id) =>
      _participants[id] != null ? Map.from(_participants[id]!) : null;

  Map<String, dynamic>? getParticipantByUserAndChallenge(String userId, String challengeId) {
    final match = _participants.values.firstWhere(
      (p) => p['user_id'] == userId && p['challenge_id'] == challengeId,
      orElse: () => <String, dynamic>{},
    );
    return match.isEmpty ? null : Map.from(match);
  }

  List<Map<String, dynamic>> getChallengeParticipants(String challengeId) =>
      _participants.values.where((p) => p['challenge_id'] == challengeId).map((p) => Map<String, dynamic>.from(p)).toList();

  List<Map<String, dynamic>> getOtherParticipants(String challengeId, String userId) =>
      _participants.values
          .where((p) => p['challenge_id'] == challengeId && p['user_id'] != userId)
          .map((p) => Map<String, dynamic>.from(p))
          .toList();

  void updateScore(String participantId, double delta) {
    _participants.update(participantId, (p) => {...p, 'score': ((p['score'] as num?)?.toDouble() ?? 0) + delta});
  }

  // ── Activity Events ──
  Map<String, dynamic> addActivityEvent(Map<String, dynamic> data) {
    final id = newId();
    final event = {
      'id': id,
      'challenge_id': data['challenge_id'],
      'participant_id': data['participant_id'],
      'value': (data['value'] as num?)?.toDouble() ?? 1.0,
      'note': data['note'],
      'type': data['type'] ?? 'entry',
      'photo_url': data['photo_url'],
      'created_at': DateTime.now().toIso8601String(),
    };
    _activityEvents[id] = event;
    return Map.from(event);
  }

  List<Map<String, dynamic>> getChallengeEvents(String challengeId) =>
      _activityEvents.values
          .where((e) => e['challenge_id'] == challengeId)
          .map((e) => Map<String, dynamic>.from(e))
          .toList()
        ..sort((a, b) => b['created_at'].toString().compareTo(a['created_at'].toString()));

  // ── Approvals ──
  Map<String, dynamic> addApproval(Map<String, dynamic> data) {
    final id = newId();
    final approval = {
      'id': id,
      'activity_event_id': data['activity_event_id'],
      'reviewer_id': data['reviewer_id'],
      'status': data['status'] ?? 'pending',
      'reason': data['reason'],
      'created_at': DateTime.now().toIso8601String(),
    };
    _approvals[id] = approval;
    return Map.from(approval);
  }

  List<Map<String, dynamic>> getPendingApprovalsForReviewer(String reviewerId) =>
      _approvals.values.where((a) => a['reviewer_id'] == reviewerId && a['status'] == 'pending').map((a) => Map<String, dynamic>.from(a)).toList();

  void updateApproval(String id, Map<String, dynamic> updates) {
    _approvals.update(id, (a) => {...a, ...updates});
  }

  // ── Notifications ──
  Map<String, dynamic> addNotification(Map<String, dynamic> data) {
    final id = newId();
    final notification = {
      'id': id,
      'user_id': data['user_id'],
      'type': data['type'],
      'title': data['title'],
      'body': data['body'],
      'data': data['data'],
      'read': false,
      'created_at': DateTime.now().toIso8601String(),
    };
    _notifications[id] = notification;
    return Map.from(notification);
  }

  List<Map<String, dynamic>> getUserNotifications(String userId) =>
      _notifications.values.where((n) => n['user_id'] == userId).map((n) => Map<String, dynamic>.from(n)).toList()
        ..sort((a, b) => b['created_at'].toString().compareTo(a['created_at'].toString()));

  int getUnreadCount(String userId) =>
      _notifications.values.where((n) => n['user_id'] == userId && n['read'] == false).length;

  void markNotificationRead(String id) {
    _notifications.update(id, (n) => {...n, 'read': true});
  }

  void markAllNotificationsRead(String userId) {
    _notifications.updateAll((_, n) => n['user_id'] == userId ? {...n, 'read': true} : n);
  }

  // ── Badges ──
  List<Map<String, dynamic>> allGlobalBadges() => _globalBadges.values.map((b) => Map<String, dynamic>.from(b)).toList();

  Map<String, dynamic> awardBadge(String userId, String badgeType, {String? globalBadgeId, String? customBadgeId}) {
    final id = newId();
    final badge = {'id': id, 'user_id': userId, 'badge_type': badgeType, 'global_badge_id': globalBadgeId, 'custom_badge_id': customBadgeId, 'awarded_at': DateTime.now().toIso8601String()};
    _userBadges[id] = badge;
    return Map.from(badge);
  }

  List<Map<String, dynamic>> getUserBadges(String userId) {
    final badges = _userBadges.values.where((b) => b['user_id'] == userId).toList();
    return badges.map((b) {
      final result = Map<String, dynamic>.from(b);
      if (b['global_badge_id'] != null && _globalBadges.containsKey(b['global_badge_id'])) {
        result['global_badges'] = Map<String, dynamic>.from(_globalBadges[b['global_badge_id']]!);
      }
      return result;
    }).toList();
  }

  // ── Custom Badges ──
  Map<String, dynamic> createCustomBadge(Map<String, dynamic> data) {
    final id = newId();
    final badge = {'id': id, 'challenge_id': data['challenge_id'], 'name': data['name'], 'description': data['description'], 'icon_url': data['icon_url']};
    _customBadges[id] = badge;
    return Map.from(badge);
  }

  List<Map<String, dynamic>> getCustomBadges(String challengeId) =>
      _customBadges.values.where((b) => b['challenge_id'] == challengeId).map((b) => Map<String, dynamic>.from(b)).toList();

  // ── Rivalries ──
  Map<String, dynamic>? findRivalry(String userAId, String userBId) {
    try {
      return _rivalries.values.firstWhere(
        (r) => (r['user_a_id'] == userAId && r['user_b_id'] == userBId) || (r['user_a_id'] == userBId && r['user_b_id'] == userAId),
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> upsertRivalry(Map<String, dynamic> data) {
    final existing = findRivalry(data['user_a_id'], data['user_b_id']);
    if (existing != null) {
      final id = existing['id'] as String;
      _rivalries.update(id, (r) => {...r, ...data});
      return Map.from(_rivalries[id]!);
    }
    final id = newId();
    final rivalry = {'id': id, 'user_a_id': data['user_a_id'], 'user_b_id': data['user_b_id'], 'user_a_wins': data['user_a_wins'] ?? 0, 'user_b_wins': data['user_b_wins'] ?? 0, 'draws': data['draws'] ?? 0, 'created_at': DateTime.now().toIso8601String()};
    _rivalries[id] = rivalry;
    return Map.from(rivalry);
  }

  List<Map<String, dynamic>> getUserRivalries(String userId) {
    return _rivalries.values.where((r) => r['user_a_id'] == userId || r['user_b_id'] == userId).map((r) {
      final result = Map<String, dynamic>.from(r);
      final aId = r['user_a_id'] as String;
      final bId = r['user_b_id'] as String;
      if (_users.containsKey(aId)) result['user_a'] = Map<String, dynamic>.from(_users[aId]!);
      if (_users.containsKey(bId)) result['user_b'] = Map<String, dynamic>.from(_users[bId]!);
      return result;
    }).toList();
  }

  // ── Stakes ──
  Map<String, dynamic> addStake(Map<String, dynamic> data) {
    final id = newId();
    final stake = {
      'id': id,
      'challenge_id': data['challenge_id'],
      'from_user_id': data['from_user_id'],
      'to_user_id': data['to_user_id'],
      'amount': (data['amount'] as num?)?.toDouble() ?? 0,
      'description': data['description'],
      'settled': false,
      'created_at': DateTime.now().toIso8601String(),
      'settled_at': null,
    };
    _stakes[id] = stake;
    return Map.from(stake);
  }

  List<Map<String, dynamic>> getUserStakes(String userId) {
    return _stakes.values.where((s) => s['from_user_id'] == userId || s['to_user_id'] == userId).map((s) {
      final result = Map<String, dynamic>.from(s);
      final fromId = s['from_user_id'] as String;
      final toId = s['to_user_id'] as String;
      if (_users.containsKey(fromId)) result['from_user'] = Map<String, dynamic>.from(_users[fromId]!);
      if (_users.containsKey(toId)) result['to_user'] = Map<String, dynamic>.from(_users[toId]!);
      return result;
    }).toList();
  }

  void settleStake(String id) {
    _stakes.update(id, (s) => {...s, 'settled': true, 'settled_at': DateTime.now().toIso8601String()});
  }

  // ── Feedback ──
  Map<String, dynamic> addFeedback(Map<String, dynamic> data) {
    final id = newId();
    final feedback = {'id': id, 'user_id': data['user_id'], 'challenge_id': data['challenge_id'], 'reaction': data['reaction'], 'comment': data['comment'], 'created_at': DateTime.now().toIso8601String()};
    _feedbacks[id] = feedback;
    return Map.from(feedback);
  }

  bool hasFeedback(String userId, String challengeId) =>
      _feedbacks.values.any((f) => f['user_id'] == userId && f['challenge_id'] == challengeId);

  int getResolvedChallengeCount(String userId) {
    final challengeIds = _participants.values.where((p) => p['user_id'] == userId).map((p) => p['challenge_id'] as String).toSet();
    return _challenges.values.where((c) => challengeIds.contains(c['id']) && c['resolved'] == true).length;
  }

  // ── Comments ──
  Map<String, dynamic> addComment(Map<String, dynamic> data) {
    final id = newId();
    final comment = {'id': id, 'activity_event_id': data['activity_event_id'], 'user_id': data['user_id'], 'content': data['content'], 'reaction': data['reaction'], 'created_at': DateTime.now().toIso8601String()};
    _comments[id] = comment;
    return Map.from(comment);
  }

  List<Map<String, dynamic>> getEventComments(String eventId) {
    return _comments.values.where((c) => c['activity_event_id'] == eventId).map((c) {
      final result = Map<String, dynamic>.from(c);
      final uid = c['user_id'] as String;
      if (_users.containsKey(uid)) result['users'] = Map<String, dynamic>.from(_users[uid]!);
      return result;
    }).toList()
      ..sort((a, b) => b['created_at'].toString().compareTo(a['created_at'].toString()));
  }

  // ── Device Tokens ──
  void upsertDeviceToken(Map<String, dynamic> data) {
    Map<String, dynamic>? existing;
    try {
      existing = _deviceTokens.values.firstWhere((t) => t['token'] == data['token']);
    } catch (_) {}
    if (existing != null) {
      _deviceTokens.update(existing['id'] as String, (t) => {...t, ...data});
    } else {
      final id = newId();
      _deviceTokens[id] = {'id': id, 'user_id': data['user_id'], 'token': data['token'], 'platform': data['platform']};
    }
  }

  // ── Clear ──
  void clearAll() {
    _users.clear();
    _challenges.clear();
    _participants.clear();
    _activityEvents.clear();
    _notifications.clear();
    _globalBadges.clear();
    _userBadges.clear();
    _rivalries.clear();
    _stakes.clear();
    _feedbacks.clear();
    _approvals.clear();
    _comments.clear();
    _deviceTokens.clear();
    _customBadges.clear();
  }
}
