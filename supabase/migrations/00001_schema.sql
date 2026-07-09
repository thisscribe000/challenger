-- CHALLO Schema — Phase 1
-- Run this in Supabase SQL Editor

-- 1. Users (profiles, mirrors auth.users)
CREATE TABLE users (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username text UNIQUE NOT NULL,
  display_name text NOT NULL,
  avatar_url text,
  push_enabled boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- 2. Challenges
CREATE TYPE scoring_type AS ENUM ('streak', 'least_wins', 'score', 'team_vs_team');

CREATE TABLE challenges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  creator_id uuid REFERENCES users(id) NOT NULL,
  title text NOT NULL,
  description text,
  duration interval NOT NULL,
  scoring scoring_type NOT NULL DEFAULT 'score',
  proof_required boolean DEFAULT false,
  peer_approval_required boolean DEFAULT false,
  stake_description text,
  stake_amount numeric(10,2),
  handicap_enabled boolean DEFAULT false,
  team_a_name text,
  team_b_name text,
  resolved boolean DEFAULT false,
  winner_id uuid REFERENCES users(id),
  created_at timestamptz DEFAULT now(),
  ends_at timestamptz DEFAULT (now() + interval '7 days')
);

-- 3. Challenge Participants
CREATE TABLE challenge_participants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_id uuid REFERENCES challenges(id) ON DELETE CASCADE NOT NULL,
  user_id uuid REFERENCES users(id) NOT NULL,
  team text CHECK (team IN ('A', 'B')),
  handicap_start_value numeric,
  handicap_target_value numeric,
  score numeric DEFAULT 0,
  joined_at timestamptz DEFAULT now(),
  UNIQUE(challenge_id, user_id)
);

-- 4. Activity Events (entries/logs)
CREATE TABLE activity_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_id uuid REFERENCES challenges(id) ON DELETE CASCADE NOT NULL,
  participant_id uuid REFERENCES challenge_participants(id) ON DELETE CASCADE NOT NULL,
  value numeric NOT NULL DEFAULT 1,
  note text,
  type text DEFAULT 'entry' CHECK (type IN ('entry', 'system', 'badge', 'resolution')),
  created_at timestamptz DEFAULT now()
);

-- 5. Proof Photos
CREATE TABLE proof_photos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  activity_event_id uuid REFERENCES activity_events(id) ON DELETE CASCADE NOT NULL,
  storage_path text NOT NULL,
  uploaded_at timestamptz DEFAULT now()
);

-- 6. Approvals (peer review)
CREATE TABLE approvals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  activity_event_id uuid REFERENCES activity_events(id) ON DELETE CASCADE NOT NULL,
  reviewer_id uuid REFERENCES users(id) NOT NULL,
  status text CHECK (status IN ('pending', 'approved', 'rejected')) DEFAULT 'pending',
  reason text,
  created_at timestamptz DEFAULT now(),
  UNIQUE(activity_event_id, reviewer_id)
);

-- 7. Badges
CREATE TABLE global_badges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  icon_url text,
  criteria jsonb,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE custom_badges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_id uuid REFERENCES challenges(id) ON DELETE CASCADE NOT NULL,
  name text NOT NULL,
  description text,
  icon_url text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE user_badges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) NOT NULL,
  badge_type text CHECK (badge_type IN ('global', 'custom')) NOT NULL,
  global_badge_id uuid REFERENCES global_badges(id),
  custom_badge_id uuid REFERENCES custom_badges(id),
  awarded_at timestamptz DEFAULT now()
);

-- 8. Rivalries
CREATE TABLE rivalries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_a_id uuid REFERENCES users(id) NOT NULL,
  user_b_id uuid REFERENCES users(id) NOT NULL,
  user_a_wins integer DEFAULT 0,
  user_b_wins integer DEFAULT 0,
  draws integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  UNIQUE(user_a_id, user_b_id)
);

-- 9. Stakes Ledger
CREATE TABLE stakes_ledger (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_id uuid REFERENCES challenges(id) ON DELETE CASCADE NOT NULL,
  from_user_id uuid REFERENCES users(id) NOT NULL,
  to_user_id uuid REFERENCES users(id) NOT NULL,
  amount numeric(10,2) NOT NULL,
  description text,
  settled boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  settled_at timestamptz
);

-- 10. Notifications
CREATE TABLE notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) NOT NULL,
  type text NOT NULL,
  title text NOT NULL,
  body text,
  data jsonb,
  read boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- 11. Comments
CREATE TABLE comments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  activity_event_id uuid REFERENCES activity_events(id) ON DELETE CASCADE NOT NULL,
  user_id uuid REFERENCES users(id) NOT NULL,
  content text NOT NULL,
  reaction text CHECK (reaction IN ('fire', 'laugh', 'skull', 'clap')),
  created_at timestamptz DEFAULT now()
);

-- 12. Device Tokens (FCM)
CREATE TABLE device_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) NOT NULL,
  token text NOT NULL,
  platform text CHECK (platform IN ('android', 'ios', 'web')),
  created_at timestamptz DEFAULT now(),
  UNIQUE(token)
);

-- 13. Feedback Responses
CREATE TABLE feedback_responses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) NOT NULL,
  challenge_id uuid REFERENCES challenges(id),
  reaction text CHECK (reaction IN ('fun', 'meh', 'confusing')),
  comment text,
  created_at timestamptz DEFAULT now()
);

-- Enable Realtime on key tables
ALTER PUBLICATION supabase_realtime ADD TABLE challenge_participants;
ALTER PUBLICATION supabase_realtime ADD TABLE activity_events;
ALTER PUBLICATION supabase_realtime ADD TABLE user_badges;
ALTER PUBLICATION supabase_realtime ADD TABLE challenges;

-- Indexes
CREATE INDEX idx_challenge_participants_challenge ON challenge_participants(challenge_id);
CREATE INDEX idx_challenge_participants_user ON challenge_participants(user_id);
CREATE INDEX idx_activity_events_challenge ON activity_events(challenge_id);
CREATE INDEX idx_activity_events_created ON activity_events(created_at DESC);
CREATE INDEX idx_notifications_user ON notifications(user_id, read, created_at DESC);
CREATE INDEX idx_comments_event ON comments(activity_event_id, created_at DESC);