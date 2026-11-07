# MedRemind

An offline-first Flutter application designed for seniors and caregivers to track daily medication schedules with high-contrast UI, clinical overdose safety warnings, local SQLite storage, and hardware-level recurring alarms.

---

## Features

- **Senior-Friendly High-Contrast UI**:
  - WCAG AAA compliant deep slate and high-contrast styling.
  - Large, readable typography (24sp names, 18sp dosages).
  - Generous 58dp touch targets and clear checkmark action buttons.
  - Daily progress tracker and categorization (`All`, `To Take`, `Completed`, `High-Risk`).

- **Clinical Overdose Safety Warnings**:
  - Automatically identifies high-risk medications (e.g., *Painkillers*, *Cetirizine*, opioids).
  - Renders a prominent crimson red banner directly on the medication card.
  - Intercepts dosage completion with an accessible safety verification modal to prevent double-dosing.

- **Offline-First SQLite Storage**:
  - Powered by `sqflite` with robust offline conflict resolution.
  - Automatically stamps mutation timestamps (`updatedAt`) and sync status (`isSynced: false`) on every insert and update.
  - Pull-to-refresh and swipe-to-delete support.

- **Offline Daily Repeating Alarms**:
  - Uses `flutter_local_notifications` and `timezone` to trigger exact hardware alarms.
  - Supports Android 13+ runtime notification and exact alarm permissions (`SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `POST_NOTIFICATIONS`).
  - Boot receiver support ensures alarms persist across device restarts.

---

## Getting Started

### Prerequisites
- Flutter SDK `^3.13.2` or later
- Android Studio / VS Code with Flutter extension

### Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/MJCHLOE/MedRemind.git
   cd MedRemind
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run automated tests:
   ```bash
   flutter test
   ```

4. Run the application:
   ```bash
   flutter run
   ```
