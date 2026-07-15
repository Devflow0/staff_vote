---
name: apple-standby-design
description: Guidance for building Apple iOS StandBy-inspired widgets and Apple-style UI in Flutter.
---

# Apple iOS StandBy Design Guidance for Flutter

When designing widgets and screens for the Staff of the Month app (especially `/display` dashboard and `/settings` Admin UI):

1. **iOS StandBy Aesthetics**:
   - Deep rich blacks (`Color(0xFF000000)` or `Color(0xFF0D0F14)`) or frosted glass (`Colors.white.withOpacity(0.08)` with backdrop blur).
   - Glanceable, punchy typography: Use large, bold font weights with high contrast (e.g., pure white or neon accent colors like Apple Orange, Gold, or Periwinkle).
   - Modular Card Widgets: Group items inside sleek rounded cards (`BorderRadius.circular(24)` or `32`) with soft inner borders (`Border.all(color: Colors.white.withOpacity(0.12))`).

2. **Cupertino Inset Grouped Settings UI**:
   - The Settings page (`SettingsScreen`) must look premium and organized into distinct Cupertino-style sections (e.g. "Announcements", "Voting Period Control", "TV Slideshow Management", "Staff & Nominees", "Account").
   - Use clean card containers, clear icons inside colored rounded squares (like iOS Settings icons), and polished status indicators.

3. **Interactive Toggles & Widgets**:
   - Provide visual feedback for every state change with smooth transitions.
