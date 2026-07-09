-- Challenge Resolution & Badges — Phase 5

-- Function to resolve expired challenges (can be called via pg_cron)
CREATE OR REPLACE FUNCTION resolve_expired_challenges()
RETURNS void AS $$
DECLARE
  challenge_record RECORD;
  winner_id uuid;
BEGIN
  FOR challenge_record IN
    SELECT id, scoring FROM challenges
    WHERE resolved = false AND ends_at < now()
  LOOP
    IF challenge_record.scoring = 'score' OR challenge_record.scoring = 'team_vs_team' THEN
      SELECT user_id INTO winner_id FROM challenge_participants
        WHERE challenge_id = challenge_record.id
        ORDER BY score DESC LIMIT 1;
    ELSIF challenge_record.scoring = 'least_wins' THEN
      SELECT user_id INTO winner_id FROM challenge_participants
        WHERE challenge_id = challenge_record.id
        ORDER BY score ASC LIMIT 1;
    ELSIF challenge_record.scoring = 'streak' THEN
      SELECT user_id INTO winner_id FROM challenge_participants
        WHERE challenge_id = challenge_record.id
        ORDER BY score DESC LIMIT 1;
    END IF;

    UPDATE challenges SET resolved = true, winner_id = winner_id
      WHERE id = challenge_record.id;
  END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Seed global badges
INSERT INTO global_badges (name, description, icon_url) VALUES
  ('First Win', 'Win your first challenge', NULL),
  ('Streak Master', 'Achieve a 7-day streak', NULL),
  ('Challenge Creator', 'Create your first challenge', NULL),
  ('Team Player', 'Win a team vs team challenge', NULL),
  ('Comeback King', 'Win from behind (handicap)', NULL),
  ('Iron Will', 'Complete a 30-day challenge', NULL),
  ('Proof Pro', 'Log 10 entries with proof photos', NULL),
  ('Social Butterfly', 'Join 5 different challenges', NULL)
ON CONFLICT DO NOTHING;