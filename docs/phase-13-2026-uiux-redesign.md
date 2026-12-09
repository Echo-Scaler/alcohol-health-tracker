# Phase 13: Full 2026 UI/UX Redesign (Warm Editorial Alabaster & Botanical Slate)

## 1. ရည်ရွယ်ချက် (Objective)
App တစ်ခုလုံး (Launch Splash, Login, Register, Navigation Dock, Home Dashboard, History & Trends, Profile & Settings, Quick-Add Bottom Sheets) ကို **2026 Warm Editorial Alabaster & Botanical Slate (Oura / Behance / Dribbble 2026 Craft)** visual direction ဖြင့် အပြည့်အဝ အဆင့်မြှင့်တင်ခြင်းဖြစ်သည်။

## 2. 2026 Design System Tokens (`app_theme.dart`)
- **Warm Editorial Palette (60-30-10)**:
  - Light Canvas: Warm Alabaster `#F7F5F0`, Crisp Paper `#FFFFFF`, Stone Tint `#EFECE4`, Botanical Forest Slate `#1B4332`။
  - Dark Canvas: Deep Obsidian `#0D1014`, Elevated Charcoal `#151A20`, Luminous Sage `#52B788`။
  - Non-Judgmental Data Accents: Warm Terracotta Amber (`#C26D1F`), Twilight Indigo (`#4C4AA6`), Muted Rose (`#C83E5B`)။
- **Concentric Geometry (`AppRadii`)**: Hero `24px`, Bento Card `20px`, Controls `14px`, Chips `12px`, Bottom Sheets & Floating Dock `28px`။
- **Reusable Primitives**: `BentoSurface` (hairline luminance border + subtle ambient depth + optional tonal gradient), `EditorialKicker` (uppercase tracked eyebrow), `BrandMark` (minimalist geometric monogram)။

## 3. 2026 Floating Pill Dock & Screen Upgrades
- **`AppNavigationShell`**: Flat bottom bar အစား rounded `28px` **Floating Pill Dock** (`Home | History | Profile`, `>= 48dp` touch targets, `MediaQuery.disableAnimations` safe transitions, haptic selection feedback)။
- **Branded Launch Splash & Auth**: `BrandMark` + `EditorialKicker` + reduced-motion-aware progress indicator။
- **Home, History & Profile**: Live local-date editorial eyebrow (`TODAY · DEC 9`), warm tonal hero `BentoSurface` cards, နှင့် Floating Pill Dock အတွက် `AppSpacing.dockClearance` bottom scroll padding။

## 4. Verification Commands
```powershell
docker compose --profile tools run --rm flutter sh -c "flutter analyze --fatal-infos && flutter test"
```
