# Staff of the Month & Apple iOS StandBy TV Dashboard — v2

A unified, ultra-modern Flutter application built with clean Cupertino and Apple iOS StandBy design principles. Serves as both a **mobile voting & staff engagement app** (iOS/Android) and a **glanceable high-impact TV Kiosk Dashboard** (`#/display`).

Backed entirely by Firebase (Cloud Firestore + Authentication + Cloud Storage + Cloud Functions) with strict server-side validation and anti-rigging security.

---

## 🎨 Apple iOS StandBy TV Dashboard & Modular Widget System

When no active voting period is open, the TV Kiosk (`#/display`) enters an **Apple iOS StandBy** inspired idle screen featuring dynamic modular widgets, rich glassmorphic cards, squircle corners (`BorderRadius.circular(24)` to `48`), and high-contrast glanceable typography designed to be readable across a large office or lobby.

### 🌟 Supported Full-Screen Widgets (`IdleSlideshow`)
1. **📢 Announcements (`announcement`)**
   - Full-screen high-priority alerts with customizable Apple/Neon accent themes: `neon_orange`, `cyber_blue`, `apple_purple`, `emerald_green`, `midnight_gold`.
2. **🎂 Birthday & Staff of the Month Celebrations (`birthday`, `staff_of_month`)**
   - Features **4 distinct Apple StandBy preset layouts**:
     - **Dual Pane**: Split avatar card and celebratory banner.
     - **Top Down**: Center stacked hero presentation.
     - **Split Card**: 50/50 edge-to-edge media and wish card.
     - **Hero Center**: Grand boxed celebration card with gradient background.
   - **Award Month & Year Categorization**: Admins can assign specific month/year tags (e.g. `July 2026`) to Staff of the Month winners, which display prominently with gold accent badges across mobile celebration cards and all 4 TV StandBy layouts.
   - **Dynamic Celebration Effects**: `Confetti`, `Balloons`, `Sparkles`, or `None`.
   - **Photo & Video Support**: Supports profile photos or up to 10-second video clips looping inside circular/squircle avatars.
3. **📅 Upcoming Events & Schedule (`upcoming`)**
   - Categorized glanceable event cards (`Presentation`, `Training`, `Meeting`, `Social`) with bold date and time tags.
4. **🌤️ Time, Date & Weather (`clock_weather`)**
   - StandBy dual-pane analog/digital clock, live date display, and customizable weather badges (`Sunny`, `Cloudy`, `Rainy`, `Snowy`).
5. **🖼️ Photo & Video Gallery (`gallery`)**
   - High-definition team memories, training highlights, and video showcases with clean overlay captions.
   - **Dual-Purpose Data Source**: The `slideshow` collection with `type: 'gallery'` powers both the TV full-screen gallery slide and the live **Recent Office Captures reel** on the mobile app dashboard (`MobileDashboardScreen`).

---

## ✂️ WhatsApp-Style Frame-Exact Video Trimmer (10s Limit)

To ensure smooth TV playback without buffering while strictly conserving Firebase Cloud Storage, all video uploads across all widgets (`Birthday`, `Gallery`, etc.) enforce a **10-second maximum duration limit**.

- When an admin selects a video longer than 10 seconds, the app automatically launches the **WhatsApp-Style Video Trimmer Modal (`VideoTrimmerModal`)**.
- Powered by `video_trimmer`, admins can scrub frame-exact start and end points and preview the clip before uploading.
- Both photo images and trimmed video clips loop seamlessly across all TV dashboard layouts.

---

## 🏢 Department & Employee Directory Management

The **Admin Control Center** inside `SettingsScreen` provides centralized management for organizational departments and staff profiles:
- **Departments Collection (`departments`)**: Create, view, and delete departments (`Marketing`, `Engineering`, `HR`, `Operations`, `Logistics`) with intuitive tag chips.
- **Unified Employee Allowlist (`employeeAllowlist` & `employees`)**: Add staff by Name, Email, and Department. Pre-authorizes sign-in and populates employee profiles instantly.
- **🗑️ Profile Deletion**: Admins can safely delete employee profiles directly from the directory in `SettingsScreen` with confirmation dialogs.
- **⚡ Quick Fill Forms**: When creating a Birthday slide or starting a new voting period, admins can select staff from the live directory dropdown, auto-filling names and departments instantly while allowing manual overrides.
- **📊 Department-Grouped Mobile Ballot (`VotingScreen`)**: On the mobile app voting screen, eligible staff members are automatically grouped and sorted alphabetically by Department (`Engineering`, `Marketing`, etc.) under clean Cupertino section headers (`_DepartmentHeader`). If an admin nominee shortlist isn't specified for the month, the ballot automatically falls back to streaming all active directory employees.

---

## 📱 Responsive Mobile Settings & Admin Controls

- **Cupertino Inset Grouping (`_CupertinoSection`)**: Clean vertical flow with colored Apple icon badges, eliminating heavy outer border squishing on narrow mobile screens.
- **Vertical Toggle Stacking**: Long titles (`TV Display Background Theme`, `Slideshow Rotation Interval`) stack vertically above `SegmentedButton` controls (`5s`, `10s`, `20s`, `1m`) to prevent text truncation and right-edge overflow on mobile devices.
- **Granular Slideshow Controls**: Admins can pin static slides (`pinStatic`), remove individual slides from rotation, toggle global Light/Dark TV themes, and adjust rotation speeds in real time.

---

## 🛡️ Anti-Rigging Voting Architecture (`functions/`)

1. **Only Authorized Staff Can Vote**: When an account is created via Firebase Auth, a background Cloud Function (`provisionEmployee`) verifies the email exists in `employeeAllowlist`. Unauthorized attempts trigger instant account deletion.
2. **Server-Side Atomic Transactions**: Client apps never write to `votes` or `tallies` collections. All voting occurs through the secure `castVote` HTTPS Callable Cloud Function.
3. **One Vote Per Person**: Vote document IDs are deterministically structured as `${periodId}_${uid}` within a Firestore transaction. A user physically cannot cast a duplicate vote.
4. **Blind Tally Dashboard**: The TV screen and voter apps read live aggregates from `tallies/{periodId}`, keeping individual ballot choices completely confidential.

---

## 🚀 Quick Start & Running Locally

### 1. Platform Boilerplate Setup
If starting from scratch without generated runner folders (`android/`, `ios/`, `web/`):
```bash
flutter create --org com.yourcompany --project-name staff_vote .
dart pub global activate flutterfire_cli
flutterfire configure
```

### 2. Deploy Cloud Functions & Firestore Rules
```bash
cd functions && npm install && npm run build && cd ..
firebase deploy --only firestore:rules,functions
```

### 3. Run Application Targets
```bash
flutter pub get

# Run Mobile Phone App (Voting & Admin Settings)
flutter run -d <device-id>

# Run TV Kiosk Dashboard (Web Build)
flutter run -d chrome --web-port 5000
# Open browser at http://localhost:5000/#/display
```

### 4. Production Build & Deployment
```bash
flutter build apk          # Android release build
flutter build web          # Web release build for TV Kiosk
firebase deploy --only hosting
```
Point your office TV kiosk browser at `https://your-project.web.app/#/display` in fullscreen mode!
