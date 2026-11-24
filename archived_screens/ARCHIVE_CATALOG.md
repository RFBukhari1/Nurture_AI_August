# Archived Screens Catalog

This folder preserves 8 screens removed from the active navigation of NurtureAI on November 16, 2026, stored safely so they can be restored or referenced at any time.

---

## 1. Let's Talk Screen (`lets_talk_screen.dart`)
- **Original Location:** `lib/screens/lets_talk_screen.dart`
- **Purpose:** Conversational baseline assessment ("let's talk") with warm conversational prompt and dynamic onboarding questions.
- **Header:** "let's talk" - *"I'll ask a few questions to understand how you're feeling."*
- **Main Action:** "start conversation ->"

---

## 2. Voice Emotion Analysis (`voice_emotion_screen.dart`)
- **Original Location:** `lib/screens/voice_emotion_screen.dart`
- **Purpose:** Audio emotion capture ("how are you feeling right now?") with microphone recording pill, audio waveform visualization, and 4 emotion buttons (calm, sad, anxious, tired).
- **Header:** "how are you feeling right now? Speak or tap to select."

---

## 3. Daily Mood Tracker (`mood_tracker_screen.dart`)
- **Original Location:** `lib/screens/mood_tracker_screen.dart`
- **Purpose:** Visual mood grid selection ("what does today feel like?").
- **Header:** "what does today feel like? Pick what matches you most."
- **Mood Options:** calm, anxious, sad, tired, etc.

---

## 4. Medicine Tracker ("medicine reminder") (`medicine_tracker_screen.dart`)
- **Original Location:** `lib/screens/medicine_tracker_screen.dart`
- **Purpose:** Full prescription management, schedule reminders, weekly adherence rate, and SQLite persistence for daily dosages.
- **Tabs:** "Reminders", "History"
- **Main Action:** "+ add medicine"

---

## 5. Talk Sessions (`talk_sessions_screen.dart`)
- **Original Location:** `lib/screens/talk_sessions_screen.dart`
- **Purpose:** Guided audio and expert therapy consultation options ("talk sessions").
- **Header:** "talk sessions - Connect with our experts."
- **Categories:** Anxiety Support, Postpartum Care, Sleep & Rest.

---

## 6. Weekly Wellness Report (`weekly_report_screen.dart`)
- **Original Location:** `lib/screens/weekly_report_screen.dart`
- **Purpose:** Summarized weekly progress report ("this week") displaying journal entries count, activities completed, meditation sessions, and mood average.
- **Main Action:** "View full report"

---

## 7. Your Badges (`badges_screen.dart`)
- **Original Location:** `lib/screens/badges_screen.dart`
- **Purpose:** Gamified consistency milestones ("your badges").
- **Header:** "your badges - Little milestones, big progress."
- **Badges:** First Talk, 7 Days of Self-Care, Mindful Heart.

---

## 8. Theme Store ("your décore") (`theme_store_screen.dart`)
- **Original Location:** `lib/screens/theme_store_screen.dart`
- **Purpose:** Theme personalization screen ("your décore") allowing user to select between Matcha Calm, Blush Bloom, etc.
- **Header:** "your décore - Choose your space, your energy."

---

## How to Restore Any Screen:
1. Copy the `.dart` file from `archived_screens/<screen_file>.dart` back to `lib/screens/<screen_file>.dart`.
2. Add the corresponding route or drawer tile back to `lib/screens/home_dashboard_screen.dart`.
3. Run `flutter build web` or `flutter run`.
