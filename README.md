# SILLAGE (سيّاج) — Luxury Perfume Wardrobe & AI Layering Lab

A production-grade, 100% offline-first **Flutter** application for managing a luxury fragrance wardrobe, running deterministic olfactory scent-layering calculations, receiving weather- and occasion-aware daily recommendations, and tracking bottle consumption.

## Highlights

- **Bilingual Arabic (RTL, Default) & English (LTR):** Instant in-app switching with full localized olfactory families, concentrations, note names, application protocols, and climate guidance.
- **Liquid Glass Luxury Design System (`SillageTheme`):**
  - **Obsidian Noir** (Dark Glass — default) & **Alabaster Silk** (Light Glass)
  - Reusable `LiquidGlassCard` with `BackdropFilter` blur, ambient liquid-tint glow, and specular gradient borders
  - Custom `PerfumeBottlePainter` filling each flacon proportionally to remaining volume
- **100% Offline SQLite (`sqflite`):** Pre-populated on first launch with **16 iconic global & Middle Eastern fragrances** across all 8 olfactory families and all 5 concentrations (`EDT`, `EDP`, `PARFUM`, `EXTRAIT`, `OIL`).
- **Deterministic Olfactory Engine (`lib/domain/services/layering_engine.dart`):**
  1. Automatic **Anchor vs. Lift** ordering (concentration & family density)
  2. **Bridge Notes** detection across Heart/Base layers (up to +30 pts)
  3. **Weather Factor** scoring for temperature & humidity
  4. **Clash Detection** (e.g., marine/aquatic + smoky leather, double gourmand)
  5. **Smart Auto-Match** and **Daily Scent Advisor** (Top 3 Singles + Top 2 Layering Combos)
- **Strict WCAG Accessibility Compliance:** Meaningful `Semantics`, live regions (`liveRegion: true`), ≥ 48×48 dp touch targets, WCAG AA contrast in both themes, ordered focus traversal, and automated Flutter accessibility widget tests.

## Local Development

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Automated Android Release APK (GitHub Actions)

Push to `main` or manually trigger the **Build SILLAGE Release APK** workflow (`.github/workflows/build_apk.yml`) to run static analysis, unit/SQLite/accessibility tests, and upload `sillage-release-apk` (`app-release.apk`) as a downloadable artifact.
