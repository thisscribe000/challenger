import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';
import 'local_data.dart';
import 'supabase_service.dart';

class ChallengeService {
  final LocalDatabase _local = LocalDatabase();
  final AuthService _auth = AuthService();

  String get _userId {
    final id = _auth.currentUserId;
    if (id == null) throw Exception('Not authenticated');
    return id;
  }

  Future<Map<String, dynamic>> createChallenge({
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
    if (SupabaseService().isLocalMode) {
      final now = DateTime.now();
      return _local.createChallenge({
        'creator_id': _userId,
        'title': title,
        'description': description,
        'duration': duration.toString(),
        'scoring': scoring,
        'proof_required': proofRequired,
        'peer_approval_required': peerApprovalRequired,
        'stake_description': stakeDescription,
        'stake_amount': stakeAmount,
        'handicap_enabled': handicapEnabled,
        'team_a_name': teamAName,
        'team_b_name': teamBName,
        'ends_at': now.add(duration).toIso8601String(),
      });
    }

    final user = SupabaseService().client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final now = DateTime.now();
    final response = await SupabaseService().client.from('challenges').insert({
      'creator_id': user.id,
      'title': title,
      'description': description,
      'duration': duration.toString(),
      'scoring': scoring,
      'proof_required': proofRequired,
      'peer_approval_required': peerApprovalRequired,
      'stake_description': stakeDescription,
      'stake_amount': stakeAmount,
      'handicap_enabled': handicapEnabled,
      'team_a_name': teamAName,
      'team_b_name': teamBName,
      'ends_at': now.add(duration).toIso8601String(),
    }).select().single();

    return response;
  }

  Future<List<Map<String, dynamic>>> getMyChallenges() async {
    if (SupabaseService().isLocalMode) {
      return _local.getUserChallenges(_userId);
    }

    final user = SupabaseService().client.auth.currentUser;
    if (user == null) return [];

    return await SupabaseService().client
        .from('challenges')
        .select('*, challenge_participants!inner(*)')
        .eq('challenge_participants.user_id', user.id)
        .order('created_at', ascending: false);
  }

  Future<Map<String, dynamic>?> getChallenge(String id) async {
    if (SupabaseService().isLocalMode) {
      final challenge = _local.getChallenge(id);
      if (challenge == null) return null;
      final participants = _local.getChallengeParticipants(id);
      final participantsWithUsers = participants.map((p) {
        final user = _local.getUser(p['user_id'] as String);
        return {
          ...p,
          'users': user ?? {'id': p['user_id'], 'username': null, 'display_name': null, 'avatar_url': null},
        };
      }).toList();
      return {
        ...challenge,
        'challenge_participants': participantsWithUsers,
      };
    }

    return await SupabaseService().client
        .from('challenges')
        .select('*, challenge_participants(*, users(id, username, display_name, avatar_url))')
        .eq('id', id)
        .maybeSingle();
  }

  Future<void> joinChallenge({
    required String challengeId,
    String? team,
    double? handicapStart,
    double? handicapTarget,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.addParticipant({
        'challenge_id': challengeId,
        'user_id': _userId,
        'team': team,
        'handicap_start_value': handicapStart,
        'handicap_target_value': handicapTarget,
      });
      return;
    }

    final user = SupabaseService().client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    await SupabaseService().client.from('challenge_participants').insert({
      'challenge_id': challengeId,
      'user_id': user.id,
      'team': team,
      'handicap_start_value': handicapStart,
      'handicap_target_value': handicapTarget,
    });
  }

  Future<Map<String, dynamic>> logEntry({
    required String challengeId,
    required String participantId,
    double value = 1,
    String? note,
  }) async {
    if (SupabaseService().isLocalMode) {
      final event = _local.addActivityEvent({
        'challenge_id': challengeId,
        'participant_id': participantId,
        'value': value,
        'note': note,
      });
      _local.updateScore(participantId, value);
      return event;
    }

    final event = await SupabaseService().client.from('activity_events').insert({
      'challenge_id': challengeId,
      'participant_id': participantId,
      'value': value,
      'note': note,
    }).select().single();

    await _updateScore(participantId, value);
    return event;
  }

  Future<void> _updateScore(String participantId, double value) async {
    if (SupabaseService().isLocalMode) {
      _local.updateScore(participantId, value);
      return;
    }

    final participant = await SupabaseService().client
        .from('challenge_participants')
        .select('score')
        .eq('id', participantId)
        .single();

    final currentScore = (participant['score'] as num?)?.toDouble() ?? 0;
    await SupabaseService().client
        .from('challenge_participants')
        .update({'score': currentScore + value})
        .eq('id', participantId);
  }

  Future<List<Map<String, dynamic>>> getActivityFeed(String challengeId) async {
    if (SupabaseService().isLocalMode) {
      final events = _local.getChallengeEvents(challengeId);
      return events.map((e) {
        final p = _local.getParticipant(e['participant_id'] as String);
        if (p != null) {
          final user = _local.getUser(p['user_id'] as String);
          return {
            ...e,
            'challenge_participants': {
              'users': user ?? {'id': p['user_id'], 'username': null, 'display_name': null, 'avatar_url': null},
            },
          };
        }
        return e;
      }).toList();
    }

    return await SupabaseService().client
        .from('activity_events')
        .select('*, challenge_participants!inner(users(id, username, display_name, avatar_url))')
        .eq('challenge_id', challengeId)
        .order('created_at', ascending: false)
        .limit(50);
  }

  void subscribeToActivity(
    String challengeId,
    void Function(Map<String, dynamic> payload) onEvent,
  ) {
    if (SupabaseService().isLocalMode) return;

    SupabaseService().client
        .channel('activity-$challengeId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'activity_events',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'challenge_id', value: challengeId),
          callback: (payload) => onEvent(payload.newRecord),
        )
        .subscribe();
  }

  Future<void> addSystemEvent({
    required String challengeId,
    required String participantId,
    required String note,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.addActivityEvent({
        'challenge_id': challengeId,
        'participant_id': participantId,
        'value': 0,
        'note': note,
        'type': 'system',
      });
      return;
    }

    await SupabaseService().client.from('activity_events').insert({
      'challenge_id': challengeId,
      'participant_id': participantId,
      'value': 0,
      'note': note,
      'type': 'system',
    });
  }

  Future<Map<String, dynamic>?> getParticipant(String challengeId) async {
    if (SupabaseService().isLocalMode) {
      final p = _local.getParticipantByUserAndChallenge(_userId, challengeId);
      if (p == null) return null;
      return {
        'id': p['id'],
        'score': p['score'],
        'team': p['team'],
        'handicap_start_value': p['handicap_start_value'],
        'handicap_target_value': p['handicap_target_value'],
      };
    }

    final user = SupabaseService().client.auth.currentUser;
    if (user == null) return null;

    return await SupabaseService().client
        .from('challenge_participants')
        .select('id, score, team, handicap_start_value, handicap_target_value')
        .eq('challenge_id', challengeId)
        .eq('user_id', user.id)
        .maybeSingle();
  }

  Future<List<Map<String, dynamic>>> getLeaderboard(String challengeId) async {
    if (SupabaseService().isLocalMode) {
      final participants = _local.getChallengeParticipants(challengeId);
      participants.sort((a, b) => (b['score'] as num).compareTo(a['score'] as num));
      return participants.map((p) {
        final user = _local.getUser(p['user_id'] as String);
        return {
          ...p,
          'users': user ?? {'id': p['user_id'], 'username': null, 'display_name': null, 'avatar_url': null},
        };
      }).toList();
    }

    return await SupabaseService().client
        .from('challenge_participants')
        .select('*, users(id, username, display_name, avatar_url)')
        .eq('challenge_id', challengeId)
        .order('score', ascending: false);
  }

  Future<void> createApprovals({
    required String eventId,
    required List<String> reviewerIds,
  }) async {
    if (SupabaseService().isLocalMode) {
      for (final reviewerId in reviewerIds) {
        _local.addApproval({
          'activity_event_id': eventId,
          'reviewer_id': reviewerId,
        });
      }
      return;
    }

    for (final reviewerId in reviewerIds) {
      await SupabaseService().client.from('approvals').insert({
        'activity_event_id': eventId,
        'reviewer_id': reviewerId,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getPendingApprovals(String challengeId) async {
    if (SupabaseService().isLocalMode) {
      return _local.getPendingApprovalsForReviewer(_userId);
    }

    final user = SupabaseService().client.auth.currentUser;
    if (user == null) return [];

    return await SupabaseService().client
        .from('approvals')
        .select('*, activity_events!inner(*, challenge_participants!inner(users(id, username, display_name, avatar_url)))')
        .eq('activity_events.challenge_participants.challenge_id', challengeId)
        .eq('reviewer_id', user.id)
        .eq('status', 'pending');
  }

  Future<void> submitApproval({
    required String approvalId,
    required String status,
    String? reason,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.updateApproval(approvalId, {'status': status, 'reason': reason});
      return;
    }

    await SupabaseService().client.from('approvals').update({
      'status': status,
      'reason': reason,
    }).eq('id', approvalId);
  }

  Future<void> uploadProof({
    required String eventId,
    required String storagePath,
  }) async {
    if (SupabaseService().isLocalMode) return;

    await SupabaseService().client.from('proof_photos').insert({
      'activity_event_id': eventId,
      'storage_path': storagePath,
    });
  }

  Future<List<Map<String, dynamic>>> getOtherParticipants(String challengeId, String userId) async {
    if (SupabaseService().isLocalMode) {
      return _local.getOtherParticipants(challengeId, userId);
    }

    return await SupabaseService().client
        .from('challenge_participants')
        .select('id, user_id')
        .eq('challenge_id', challengeId)
        .neq('user_id', userId);
  }

  Future<void> resolveChallenge(String challengeId) async {
    if (SupabaseService().isLocalMode) {
      final challenge = _local.getChallenge(challengeId);
      if (challenge == null) throw Exception('Challenge not found');
      final scoring = challenge['scoring'] as String;

      final participants = _local.getChallengeParticipants(challengeId);
      if (participants.isEmpty) return;

      participants.sort((a, b) {
        final scoreA = (a['score'] as num?)?.toDouble() ?? 0;
        final scoreB = (b['score'] as num?)?.toDouble() ?? 0;
        return scoring == 'least_wins' ? scoreA.compareTo(scoreB) : scoreB.compareTo(scoreA);
      });

      final winner = participants.first;
      final winnerId = winner['user_id'] as String;

      _local.updateChallenge(challengeId, {'resolved': true, 'winner_id': winnerId});

      for (final p in participants) {
        _local.addActivityEvent({
          'challenge_id': challengeId,
          'participant_id': p['id'],
          'value': 0,
          'note': p['user_id'] == winnerId ? 'Won the challenge!' : 'Challenge resolved',
          'type': 'resolution',
        });
      }

      if (challenge['stake_description'] != null || challenge['stake_amount'] != null) {
        for (final p in participants) {
          if (p['user_id'] == winnerId) continue;
          _local.addStake({
            'challenge_id': challengeId,
            'from_user_id': p['user_id'],
            'to_user_id': winnerId,
            'amount': (challenge['stake_amount'] as num?)?.toDouble() ?? 0,
            'description': challenge['stake_description'] ?? 'Challenge stake',
          });
        }
      }
      return;
    }

    final challenge = await SupabaseService().client.from('challenges').select('scoring, title, stake_description, stake_amount').eq('id', challengeId).single();
    final scoring = challenge['scoring'] as String;

    String winnerColumn;
    if (scoring == 'least_wins') {
      winnerColumn = 'score ASC';
    } else {
      winnerColumn = 'score DESC';
    }

    final winner = await SupabaseService().client
        .from('challenge_participants')
        .select('id, user_id, score')
        .eq('challenge_id', challengeId)
        .order(winnerColumn.split(' ')[0], ascending: winnerColumn.contains('ASC'))
        .limit(1)
        .single();

    await SupabaseService().client.from('challenges').update({
      'resolved': true,
      'winner_id': winner['user_id'],
    }).eq('id', challengeId);

    final participants = await SupabaseService().client
        .from('challenge_participants')
        .select('id, user_id, score')
        .eq('challenge_id', challengeId);

    for (final p in participants) {
      await SupabaseService().client.from('activity_events').insert({
        'challenge_id': challengeId,
        'participant_id': p['id'],
        'value': 0,
        'note': p['user_id'] == winner['user_id']
            ? 'Won the challenge!'
            : 'Challenge resolved',
        'type': 'resolution',
      });
    }

    if (challenge['stake_description'] != null || challenge['stake_amount'] != null) {
      for (final p in participants) {
        if (p['user_id'] == winner['user_id']) continue;
        await SupabaseService().client.from('stakes_ledger').insert({
          'challenge_id': challengeId,
          'from_user_id': p['user_id'],
          'to_user_id': winner['user_id'],
          'amount': (challenge['stake_amount'] as num?)?.toDouble() ?? 0,
          'description': challenge['stake_description'] ?? 'Challenge stake',
        });
      }
    }
  }

  Future<List<Map<String, dynamic>>> getGlobalBadges() async {
    if (SupabaseService().isLocalMode) return _local.allGlobalBadges();
    return await SupabaseService().client.from('global_badges').select('*');
  }

  Future<List<Map<String, dynamic>>> getUserBadges(String userId) async {
    if (SupabaseService().isLocalMode) return _local.getUserBadges(userId);
    return await SupabaseService().client
        .from('user_badges')
        .select('*, global_badges(*)')
        .eq('user_id', userId);
  }

  Future<void> awardGlobalBadge(String userId, String globalBadgeId) async {
    if (SupabaseService().isLocalMode) {
      _local.awardBadge(userId, 'global', globalBadgeId: globalBadgeId);
      return;
    }
    await SupabaseService().client.from('user_badges').insert({
      'user_id': userId,
      'badge_type': 'global',
      'global_badge_id': globalBadgeId,
    });
  }

  Future<void> createCustomBadge({
    required String challengeId,
    required String name,
    String? description,
    String? iconUrl,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.createCustomBadge({
        'challenge_id': challengeId,
        'name': name,
        'description': description,
        'icon_url': iconUrl,
      });

      final p = _local.getParticipantByUserAndChallenge(_userId, challengeId);
      if (p != null) {
        _local.addActivityEvent({
          'challenge_id': challengeId,
          'participant_id': p['id'],
          'value': 0,
          'note': 'Custom badge created: $name',
          'type': 'system',
        });
      }
      return;
    }

    await SupabaseService().client.from('custom_badges').insert({
      'challenge_id': challengeId,
      'name': name,
      'description': description,
      'icon_url': iconUrl,
    });

    final user = SupabaseService().client.auth.currentUser!;
    final participant = await SupabaseService().client
        .from('challenge_participants')
        .select('id')
        .eq('challenge_id', challengeId)
        .eq('user_id', user.id)
        .single();

    await SupabaseService().client.from('activity_events').insert({
      'challenge_id': challengeId,
      'participant_id': participant['id'],
      'value': 0,
      'note': 'Custom badge created: $name',
      'type': 'system',
    });
  }

  Future<void> awardCustomBadge(String userId, String customBadgeId) async {
    if (SupabaseService().isLocalMode) {
      _local.awardBadge(userId, 'custom', customBadgeId: customBadgeId);
      return;
    }
    await SupabaseService().client.from('user_badges').insert({
      'user_id': userId,
      'badge_type': 'custom',
      'custom_badge_id': customBadgeId,
    });
  }

  Future<List<Map<String, dynamic>>> getCustomBadges(String challengeId) async {
    if (SupabaseService().isLocalMode) return _local.getCustomBadges(challengeId);
    return await SupabaseService().client.from('custom_badges').select('*').eq('challenge_id', challengeId);
  }

  Future<Map<String, dynamic>> logEntryWithProof({
    required String challengeId,
    required String participantId,
    required String photoUrl,
    double value = 1,
    String? note,
  }) async {
    if (SupabaseService().isLocalMode) {
      final event = _local.addActivityEvent({
        'challenge_id': challengeId,
        'participant_id': participantId,
        'value': value,
        'note': note,
        'photo_url': photoUrl,
      });
      _local.updateScore(participantId, value);
      return event;
    }

    final event = await SupabaseService().client.from('activity_events').insert({
      'challenge_id': challengeId,
      'participant_id': participantId,
      'value': value,
      'note': note,
    }).select().single();

    await _updateScore(participantId, value);

    await SupabaseService().client.from('proof_photos').insert({
      'activity_event_id': event['id'],
      'storage_path': photoUrl,
    });

    return event;
  }

  Future<void> updateRivalry({
    required String userAId,
    required String userBId,
    String? winnerId,
  }) async {
    if (SupabaseService().isLocalMode) {
      final existing = _local.findRivalry(userAId, userBId);
      if (existing != null && existing.isNotEmpty) {
        final aIsUserA = existing['user_a_id'] == userAId;
        final updates = <String, dynamic>{};
        if (winnerId == null) {
          updates['draws'] = (existing['draws'] as int) + 1;
        } else if ((aIsUserA && winnerId == userAId) || (!aIsUserA && winnerId == userBId)) {
          updates['user_a_wins'] = (existing['user_a_wins'] as int) + 1;
        } else {
          updates['user_b_wins'] = (existing['user_b_wins'] as int) + 1;
        }
        _local.upsertRivalry({...existing, ...updates});
      } else {
        _local.upsertRivalry({
          'user_a_id': userAId,
          'user_b_id': userBId,
          'user_a_wins': winnerId == userAId ? 1 : 0,
          'user_b_wins': winnerId == userBId ? 1 : 0,
          'draws': winnerId == null ? 1 : 0,
        });
      }
      return;
    }

    final existing = await SupabaseService().client
        .from('rivalries')
        .select()
        .or('(user_a_id.eq.$userAId,user_b_id.eq.$userBId),(user_a_id.eq.$userBId,user_b_id.eq.$userAId)')
        .maybeSingle();

    if (existing != null) {
      final updates = <String, dynamic>{};
      final aIsUserA = existing['user_a_id'] == userAId;
      if (winnerId == null) {
        updates['draws'] = (existing['draws'] as int) + 1;
      } else if (aIsUserA && winnerId == userAId || !aIsUserA && winnerId == userBId) {
        updates['user_a_wins'] = (existing['user_a_wins'] as int) + 1;
      } else {
        updates['user_b_wins'] = (existing['user_b_wins'] as int) + 1;
      }
      await SupabaseService().client.from('rivalries').update(updates).eq('id', existing['id']);
    } else {
      await SupabaseService().client.from('rivalries').insert({
        'user_a_id': userAId,
        'user_b_id': userBId,
        'user_a_wins': winnerId == userAId ? 1 : 0,
        'user_b_wins': winnerId == userBId ? 1 : 0,
        'draws': winnerId == null ? 1 : 0,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getRivalries(String userId) async {
    if (SupabaseService().isLocalMode) return _local.getUserRivalries(userId);

    return await SupabaseService().client
        .from('rivalries')
        .select('*, user_a:users!rivalries_user_a_id_fkey(id, username, display_name, avatar_url), user_b:users!rivalries_user_b_id_fkey(id, username, display_name, avatar_url)')
        .or('user_a_id.eq.$userId,user_b_id.eq.$userId')
        .order('created_at', ascending: false);
  }

  Future<List<Map<String, dynamic>>> getStakesLedger(String userId) async {
    if (SupabaseService().isLocalMode) return _local.getUserStakes(userId);

    return await SupabaseService().client
        .from('stakes_ledger')
        .select('*, from_user:users!stakes_ledger_from_user_id_fkey(id, username, display_name), to_user:users!stakes_ledger_to_user_id_fkey(id, username, display_name)')
        .or('from_user_id.eq.$userId,to_user_id.eq.$userId')
        .order('created_at', ascending: false);
  }

  Future<void> addComment({
    required String activityEventId,
    required String content,
    String? reaction,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.addComment({
        'activity_event_id': activityEventId,
        'user_id': _userId,
        'content': content,
        'reaction': reaction,
      });
      return;
    }

    final user = SupabaseService().client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    await SupabaseService().client.from('comments').insert({
      'activity_event_id': activityEventId,
      'user_id': user.id,
      'content': content,
      'reaction': reaction,
    });
  }

  Future<List<Map<String, dynamic>>> getComments(String activityEventId) async {
    if (SupabaseService().isLocalMode) return _local.getEventComments(activityEventId);

    return await SupabaseService().client
        .from('comments')
        .select('*, users(id, username, display_name, avatar_url)')
        .eq('activity_event_id', activityEventId)
        .order('created_at', ascending: false)
        .limit(20);
  }

  Future<void> settleStake(String stakeId) async {
    if (SupabaseService().isLocalMode) {
      _local.settleStake(stakeId);
      return;
    }

    await SupabaseService().client.from('stakes_ledger').update({
      'settled': true,
      'settled_at': DateTime.now().toIso8601String(),
    }).eq('id', stakeId);
  }

  Future<void> submitFeedback({
    required String userId,
    required String challengeId,
    required String reaction,
    String? comment,
  }) async {
    if (SupabaseService().isLocalMode) {
      _local.addFeedback({
        'user_id': userId,
        'challenge_id': challengeId,
        'reaction': reaction,
        'comment': comment,
      });
      return;
    }

    await SupabaseService().client.from('feedback_responses').insert({
      'user_id': userId,
      'challenge_id': challengeId,
      'reaction': reaction,
      'comment': comment,
    });
  }

  Future<int> getResolvedChallengeCount(String userId) async {
    if (SupabaseService().isLocalMode) return _local.getResolvedChallengeCount(userId);

    final participantChallenges = await SupabaseService().client
        .from('challenge_participants')
        .select('challenge_id')
        .eq('user_id', userId);
    final challengeIds = participantChallenges.map((p) => p['challenge_id'] as String).toList();
    if (challengeIds.isEmpty) return 0;

    final resolved = await SupabaseService().client
        .from('challenges')
        .select('id')
        .eq('resolved', true)
        .inFilter('id', challengeIds);
    return resolved.length;
  }

  Future<bool> hasGivenFeedback(String userId, String challengeId) async {
    if (SupabaseService().isLocalMode) return _local.hasFeedback(userId, challengeId);

    final result = await SupabaseService().client
        .from('feedback_responses')
        .select('id')
        .eq('user_id', userId)
        .eq('challenge_id', challengeId)
        .maybeSingle();
    return result != null;
  }
}
