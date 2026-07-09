# CHALLO — Flight Plan

**App**: Social challenge app for individuals & groups — race friends on anything from pushups to sales leads, with stakes, badges, and live leaderboards.
**Stack**: Flutter (mobile + web/PWA) + Supabase (Postgres, Auth, Realtime, Storage)
**Platform target**: Android + Web (iOS via PWA for testing; native iOS later)

---

## PHASE 0 — Project Setup

### Supabase Project

- [ ] Create Supabase project (`challo-prod` + optional `challo-dev`)
  - Region: West EU (London) or EU Central (for Nigerian users)
- [ ] Save database password
- [ ] Get Project URL + anon key (for Flutter) + service_role key (server-side only)
- [ ] Enable `pg_cron` extension (Database → Extensions)
- [ ] Create `proof-photos` Storage bucket (public)
- [ ] Enable Realtime on: `challenge_participants`, `activity_events`, `user_badges`, `challenges`

### Flutter Project

- [ ] Create Flutter project (`flutter create challo`)
- [ ] Add `supabase_flutter` to pubspec.yaml
- [ ] Initialize Supabase in `main.dart`
- [ ] Set up folder structure: `/lib/models`, `/lib/services`, `/lib/screens`, `/lib/widgets`, `/lib/providers`

### Firebase (for Phase 8 FCM)

- [ ] Create Firebase project
- [ ] Register Android + Web apps
- [ ] Download `google-services.json` (Android)
- [ ] Get web config snippet
- [ ] Add Cloud Messaging credentials

---

## PHASE 1 — Schema & Auth

- [ ] Define all database tables (SQL migration):
  - `users` (profiles)
  - `challenges`
  - `challenge_participants`
  - `activity_events` (entries/logs)
  - `proof_photos` (storage-backed)
  - `approvals` (peer review)
  - `global_badges` / `custom_badges` / `user_badges`
  - `rivalries`
  - `stakes_ledger`
  - `notifications`
  - `comments`
  - `device_tokens`
  - `feedback_responses`
- [ ] Set up Row Level Security (RLS) policies on all tables
- [ ] Flutter: Email + password auth with Supabase
- [ ] Flutter: OAuth (Google/Apple) optional
- [ ] Flutter: Profile creation flow (username, display name, avatar)

---

## PHASE 2 — Navigation Shell

- [ ] Bottom nav bar (mobile): Home, Challenges, Profile, Settings
- [ ] Side nav rail (tablet/desktop web) at wider breakpoints
- [ ] Top bar with bell icon (notification center, Phase 8)
- [ ] Responsive layout: max content width 600-700px on desktop, centered
- [ ] SafeArea widgets for iOS notch/home indicator

---

## PHASE 3 — Challenge Lifecycle (Core Loop)

- [ ] Create challenge screen:
  - Challenge name, description, duration
  - Scoring type: `streak`, `least_wins`, `score`, `team_vs_team`
  - Proof required toggle
  - Peer approval required toggle
  - Stake (optional, description + amount)
- [ ] Join challenge flow:
  - Share invite link / code
  - Handicap mode: "You'll start at {value}, need to reach {target}" preview
  - Team assignment (team_vs_team): name teams, let joiner pick
- [ ] Entry logging screen (quick +1 or custom value, photo upload)
- [ ] Activity feed (challenge detail screen) featuring:
  - System events (joined, resolved, badge earned)
  - User entries (with proof photos)
  - Comments/reactions (Phase 8)
- [ ] Live leaderboard (realtime subscription to activity_events)
- [ ] Challenge resolution (Phase 5 trigger)

---

## PHASE 4 — Proof & Approval

- [ ] Proof photo upload to Supabase Storage (`proof-photos` bucket)
- [ ] Pending approval queue for challenge participants
- [ ] Approve / reject flow with reason
- [ ] Threshold-based auto-resolution: if all approve → entry logged; if rejected → flag for creator

---

## PHASE 5 — Resolution, Badges & Cron

- [ ] Scheduled check: resolve challenges when duration expires (pg_cron or Edge Function)
- [ ] Resolution screen: winner announced, stakes payout recorded, badges awarded
- [ ] Global badges: predefined achievements (first win, streak master, etc.)
- [ ] Custom badges: challenge creator can award custom badges to participants
- [ ] Badge celebration toast/animation on profile

---

## PHASE 6 — Rivalries & Stakes Ledger

- [ ] Rivalry tracking: head-to-head W/L/T record between two users
- [ ] Rivalry profile section: history, stats, ongoing challenges
- [ ] Stakes ledger: log of who owes what, settled/unsettled status
- [ ] Stakes summary on user profile

---

## PHASE 7 — (Skipped in numbering) Feedback & Beta Prep

- [ ] `feedback_responses` table
- [ ] Post-resolution feedback prompt (first challenge only):
  - Step 1: reaction buttons (👍 Fun / 😐 Meh / 👎 Confusing)
  - Step 2A (if 👍): "What was the best part?" open text
  - Step 2B (if 😐/👎): "What would've made this better?" open text
- [ ] 2-week checkpoint nudge on /home banner
- [ ] Feedback collected in-app, not via external form

---

## PHASE 8 — Push Notifications, Comments & Polish

### FCM Setup

- [ ] Add `firebase_core` + `firebase_messaging`
- [ ] `device_tokens` table (upsert on login + token refresh)
- [ ] Request permission post-first-challenge (not on splash)

### Notification Triggers (Edge Functions or pg_net)

- [ ] `entry_logged` → notify other participants (throttled: max 1/10min per challenge per user)
- [ ] `rank_overtake` → notify overtaken user
- [ ] `deadline_approaching` → 24h + 1h before deadline
- [ ] `challenge_invite` → notify invited user
- [ ] `challenge_resolved` → notify all participants
- [ ] `entry_pending_approval` → notify approvers
- [ ] `badge_earned` → notify recipient
- [ ] `custom_badge_awarded` → notify recipient
- [ ] `comment_added` → notify participants (throttled)

### Notification Preferences

- [ ] Master toggle on Settings screen: "Push Notifications" on/off
- [ ] Column `push_enabled boolean default true` on `users` table

### In-App Notification Center

- [ ] Bell icon with unread count badge (top nav)
- [ ] Notification list screen (newest first, tap → mark read → navigate)
- [ ] "Mark all as read" action

### Comments & Reactions

- [ ] Comment input on challenge detail (Activity tab)
- [ ] Emoji reactions: 🔥😂💀👏
- [ ] Speech-bubble style vs system event styling

### Handicap Polish

- [ ] Helper text on create screen: "Handicap gives weaker players a head start so everyone has a fair shot"
- [ ] Preview on join screen: "You'll start at {value}, need to reach {target}"

### Team vs Team Polish

- [ ] Team naming during create flow (Team A / Team B, editable)
- [ ] Team selection on join screen (let joiner choose)
- [ ] Leaderboard team grouping with custom names

---

## PHASE 9 — PWA/Web Polish & iOS Test Pass (FINAL)

### PWA Manifest

- [ ] `manifest.json`: name "Challo", short_name "Challo"
- [ ] theme/background: `#12131A`
- [ ] display: standalone, orientation: portrait
- [ ] Icons: 192x192, 512x512, maskable icon
- [ ] `apple-touch-icon` meta tags for iOS "Add to Home Screen"
- [ ] `apple-mobile-web-app-capable` + status-bar meta tags

### Service Worker / Offline

- [ ] Flutter default service worker active
- [ ] Offline banner: "You're offline — reconnect to keep the challenge going"
- [ ] Realtime reconnection after network blip

### Responsive Layout Audit

- [ ] Audit all screens at 375px, 768px, 1200px+
- [ ] Bottom nav → side nav rail at wider breakpoints
- [ ] Max content width on desktop (centered)
- [ ] Modal sizing on desktop (not full-screen)

### iOS PWA Test Pass

- [ ] Manual test on iPhone via "Add to Home Screen"
- [ ] Auth flow works
- [ ] Image picker (camera + gallery) works
- [ ] Push notifications: document as known limitation (iOS PWA)
- [ ] Realtime leaderboard updates over WebSocket
- [ ] "Add to Home Screen" icon matches branding
- [ ] SafeArea widgets for notch/home indicator

### Performance

- [ ] Branded splash screen (Challo logo on charcoal) — no white flash
- [ ] Lazy-load non-critical assets

### End-to-End QA

- [ ] Full journey: signup → create → invite → join → entries → leaderboard → resolve → badges → rivalry → stakes → notification
- [ ] Repeat with proof_required + peer_approval_required enabled
- [ ] Repeat with team_vs_team scoring
- [ ] Repeat with handicap_enabled

---

## BETA COHORT SKETCH

- **Friend group (4-6 people)**: tight-knit, already trash-talk — stress-test stakes, badges, comments naturally
- **Sales/marketing folks (2-3)**: test the "professional but competitive" use case (lead goals, etc.)
- **Fitness/habit pair (2)**: test streak scoring, least_wins (fewest skipped gym days)
- **iOS PWA tester (1-2)**: specifically for "Add to Home Screen" + Safari quirks

### Launch Pattern

- Lean beta: 10-20 trusted contacts
- Embedded in-app feedback (see Phase 7 — first resolution prompt + 2-week nudge)
- 2-week checkpoint