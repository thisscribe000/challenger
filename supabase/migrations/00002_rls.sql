-- Row Level Security Policies — Phase 1

-- Users: can read all profiles, update own
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "users_select_all" ON users FOR SELECT USING (true);
CREATE POLICY "users_insert_own" ON users FOR INSERT WITH CHECK (id = auth.uid());
CREATE POLICY "users_update_own" ON users FOR UPDATE USING (id = auth.uid());

-- Challenges: read if participant or creator, create if auth, update if creator
ALTER TABLE challenges ENABLE ROW LEVEL SECURITY;

CREATE POLICY "challenges_select" ON challenges FOR SELECT
  USING (
    creator_id = auth.uid()
    OR EXISTS (SELECT 1 FROM challenge_participants WHERE challenge_id = challenges.id AND user_id = auth.uid())
  );
CREATE POLICY "challenges_insert" ON challenges FOR INSERT WITH CHECK (creator_id = auth.uid());
CREATE POLICY "challenges_update" ON challenges FOR UPDATE
  USING (creator_id = auth.uid());

-- Challenge Participants: read own challenges, insert own join, update own
ALTER TABLE challenge_participants ENABLE ROW LEVEL SECURITY;

CREATE POLICY "participants_select" ON challenge_participants FOR SELECT
  USING (user_id = auth.uid() OR challenge_id IN (
    SELECT id FROM challenges WHERE creator_id = auth.uid()
  ));
CREATE POLICY "participants_insert" ON challenge_participants FOR INSERT
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "participants_update_own" ON challenge_participants FOR UPDATE
  USING (user_id = auth.uid());

-- Activity events: read participants, insert own
ALTER TABLE activity_events ENABLE ROW LEVEL SECURITY;

CREATE POLICY "events_select" ON activity_events FOR SELECT
  USING (participant_id IN (
    SELECT id FROM challenge_participants WHERE user_id = auth.uid()
    OR challenge_id IN (SELECT id FROM challenges WHERE creator_id = auth.uid())
  ));
CREATE POLICY "events_insert_own" ON activity_events FOR INSERT
  WITH CHECK (participant_id IN (
    SELECT id FROM challenge_participants WHERE user_id = auth.uid()
  ));

-- Proof photos: read if can see event, insert own
ALTER TABLE proof_photos ENABLE ROW LEVEL SECURITY;

CREATE POLICY "photos_select" ON proof_photos FOR SELECT
  USING (activity_event_id IN (
    SELECT id FROM activity_events WHERE participant_id IN (
      SELECT id FROM challenge_participants WHERE user_id = auth.uid()
    )
  ));
CREATE POLICY "photos_insert_own" ON proof_photos FOR INSERT
  WITH CHECK (activity_event_id IN (
    SELECT id FROM activity_events WHERE participant_id IN (
      SELECT id FROM challenge_participants WHERE user_id = auth.uid()
    )
  ));

-- Approvals: read own, insert as reviewer
ALTER TABLE approvals ENABLE ROW LEVEL SECURITY;

CREATE POLICY "approvals_select" ON approvals FOR SELECT USING (reviewer_id = auth.uid());
CREATE POLICY "approvals_insert" ON approvals FOR INSERT WITH CHECK (reviewer_id = auth.uid());
CREATE POLICY "approvals_update" ON approvals FOR UPDATE USING (reviewer_id = auth.uid());

-- Badges: global badges public, user badges own
ALTER TABLE global_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE custom_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_badges ENABLE ROW LEVEL SECURITY;

CREATE POLICY "global_badges_select" ON global_badges FOR SELECT USING (true);
CREATE POLICY "custom_badges_select" ON custom_badges FOR SELECT USING (true);
CREATE POLICY "user_badges_select" ON user_badges FOR SELECT
  USING (user_id = auth.uid());
CREATE POLICY "user_badges_insert" ON user_badges FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Notifications: own only
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "notifications_select" ON notifications FOR SELECT
  USING (user_id = auth.uid());
CREATE POLICY "notifications_update" ON notifications FOR UPDATE
  USING (user_id = auth.uid());

-- Comments: read if participant, insert own, update own
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "comments_select" ON comments FOR SELECT USING (true);
CREATE POLICY "comments_insert" ON comments FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY "comments_update" ON comments FOR UPDATE USING (user_id = auth.uid());

-- Device tokens: own only
ALTER TABLE device_tokens ENABLE ROW LEVEL SECURITY;

CREATE POLICY "device_tokens_select" ON device_tokens FOR SELECT
  USING (user_id = auth.uid());
CREATE POLICY "device_tokens_insert" ON device_tokens FOR INSERT
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "device_tokens_update" ON device_tokens FOR UPDATE
  USING (user_id = auth.uid());

-- Feedback: own only
ALTER TABLE feedback_responses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "feedback_select" ON feedback_responses FOR SELECT
  USING (user_id = auth.uid());
CREATE POLICY "feedback_insert" ON feedback_responses FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Stakes ledger: read if involved, insert own
ALTER TABLE stakes_ledger ENABLE ROW LEVEL SECURITY;

CREATE POLICY "stakes_select" ON stakes_ledger FOR SELECT
  USING (from_user_id = auth.uid() OR to_user_id = auth.uid());
CREATE POLICY "stakes_insert" ON stakes_ledger FOR INSERT
  WITH CHECK (from_user_id = auth.uid());