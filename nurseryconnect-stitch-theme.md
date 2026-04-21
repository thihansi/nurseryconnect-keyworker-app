# NurseryConnect — Color theme for Stitch

Use this document as your **design system brief** when generating UI in Stitch (paste into prompts or attach as project context).  
Companion machine-readable tokens: `nurseryconnect-theme.tokens.json`. Live CSS reference: `nurseryconnect-theme-preview.html`.

---

## Brand & mood

- **Product:** Nursery keyworker / caregiver journaling (meals, sleep, activities, mood, incidents, diary, child profile).
- **Look:** **Liquid glass** — frosted panels on a soft pastel gradient; **iOS-native** rounded corners; calm, warm, professional (not clinical).
- **Never:** harsh pure black shadows, aggressive emergency red on incidents (use **soft coral** instead).

---

## Typography (pair with colors)

| Role | Font | Notes |
|------|------|--------|
| UI body | **Inter** | 300–700 weights |
| Headings / brand marks | **Outfit** | 600–800 for titles |

---

## Brand gradient (marketing, splash, hero CTAs)

| Stop | Hex | Role |
|------|-----|------|
| Start | `#FF8AC6` | Blossom pink — warmth |
| Mid | `#A898FF` | Lavender — calm |
| End | `#6DD0FF` | Sky — trust |
| Angle | `135deg` | Full CSS: `linear-gradient(135deg, #FF8AC6 0%, #A898FF 50%, #6DD0FF 100%)` |

**Text on gradient:** primary `#FFFFFF`, secondary `rgba(255,255,255,0.75)`.

---

## Core semantic colors — light mode

| Token | Hex | Usage |
|-------|-----|--------|
| Background base | `#F3F4FF` | App chrome behind glass |
| Background canvas | `#EEF0FF` | Page / scroll backdrop |
| Surface | `#FFFFFF` | Solid elevated surfaces |
| Primary (interactive) | `#A898FF` | Buttons, links, key controls |
| Primary pressed | `#8B6EFF` | Pressed / active |
| Primary disabled | `#C8CCE8` | Disabled |
| Text primary | `#252A5A` | Main body |
| Text secondary | `#6B74A8` | Subtitles, meta |
| Text tertiary | `#9BA3C8` | Placeholders, hints |
| Link | `#8B6EFF` | Inline links on light |

---

## Core semantic colors — dark mode

| Token | Hex | Usage |
|-------|-----|--------|
| Background base | `#0E1030` | App chrome |
| Background canvas | `#0A0C24` | Deepest layer |
| Surface | `#181A3E` | Elevated panels |
| Primary (interactive) | `#C9BFFF` | Tint / emphasis |
| Primary pressed | `#A898FF` | Pressed |
| Primary disabled | `#404880` | Disabled |
| Text primary | `#EEEEFF` | Main body |
| Text secondary | `#9BA3C8` | Secondary |
| Text tertiary | `#6B74A8` | Hints |
| Link | `#C9BFFF` | Links on dark |

---

## Glass & material (implementation hint for mockups)

| Concept | Light | Dark |
|---------|-------|------|
| Card fill | `rgba(255,255,255,0.62)` | `rgba(30,32,72,0.65)` (or `rgba(20,24,60,0.65)`) |
| Sheet / nav blur panel | `rgba(243,244,255,0.78)` | `rgba(14,18,48,0.80)` |
| Card border | `1px` light rim, ~`rgba(255,255,255,0.85)` | `rgba(255,255,255,0.12)` |
| Corner radius (cards) | **24px** main tiles; **32px** heroes; full pill for FABs |
| Blur feel | ~**24px** cards; ~**40px** sheets (match “frosted glass”) |

**Card shadow (light):** `0 8px 32px rgba(168,152,255,0.18), 0 2px 8px rgba(168,152,255,0.10)`  
**Card shadow (dark):** `0 8px 40px rgba(109,208,255,0.20), 0 2px 12px rgba(168,152,255,0.15)`

---

## Module accents (feature areas)

Use each module’s accent for icons, chips, progress, and subtle tinted backgrounds (~12% tint light / ~18% dark).

| Module | Accent hex | Emoji cue |
|--------|------------|-----------|
| Meals & feeding | `#FFA06E` | 🍎 |
| Sleep & rest | `#6DD0FF` | 🌙 |
| Activities & play | `#5EFFC0` | 🎨 |
| Mood & wellbeing | `#FFD740` | 😊 |
| Incidents & safety | `#FF8880` (soft coral — not fire-engine red) | ⚠️ |
| Daily diary | `#B0BAFF` | 📔 |
| Child profile | `#FF8AC6` | 👶 |

---

## Raw palette (reference — prefer semantic tokens above)

**Blossom:** `#FFF0F7`, `#FFD6EC`, `#FFB3DC`, `#FF8AC6`, `#FF66B2`, `#FF3D9A`  
**Lavender:** `#F3F0FF`, `#E4DEFF`, `#C9BFFF`, `#A898FF`, `#8B6EFF`, `#6B46FF`  
**Sky:** `#EEF9FF`, `#D0F0FF`, `#A2E2FF`, `#6DD0FF`, `#3DBFFF`, `#00AAFF`  
**Mint:** `#EDFFF8`, `#C6FFE8`, `#93FFCF`, `#5EFFC0`, `#00E5A0`, `#00C48C`  
**Butter:** `#FFFBEA`, `#FFF3C2`, `#FFE880`, `#FFD740`, `#FFC800`, `#E6B000`  
**Peach:** `#FFF4EE`, `#FFE1CC`, `#FFC499`, `#FFA06E`, `#FF7A3D`, `#FF5A00`  
**Coral (incidents):** `#FFF0EF`, `#FFD4D2`, `#FFB0AC`, `#FF8880`, `#FF6057`, `#FF3829`  
**Cloud:** `#F8F8FF`, `#EEF0FF`, `#E0E4FF`, `#C8CFFF`, `#B0BAFF`  
**Neutral:** `#FFFFFF`, `#F9FAFE`, `#F2F3FC`, `#E5E7F7`, `#C8CCE8`, `#9BA3C8`, `#6B74A8`, `#404880`, `#252A5A`, `#141838`, `#0A0C20`

---

## Stitch prompt snippets (optional)

**Light screen:** “Frosted glass cards on `#F3F4FF`, brand gradient accents, lavender primary `#A898FF`, navy text `#252A5A`, 24px rounded cards, soft lavender glow shadows.”

**Dark screen:** “Midnight base `#0E1030`, glass panels `rgba(30,32,72,0.65)`, neon-pastel glow edges, text `#EEEEFF`, primary `#C9BFFF`.”

**Module tile:** “Small card with tinted background from module accent at ~12% opacity, accent icon circle, Inter labels.”

---

*Version aligned with design tokens `1.0.0` (2026-04-17).*
