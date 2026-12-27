---
name: roblox-ui-craft
description: >-
  Launch-grade Roblox UI/UX craft and multi-device linter playbook. Use when
  designing, rewriting, or reviewing Roblox ScreenGui HUDs, modals, cards,
  gacha reveals, or skill pads across phone, tablet, and desktop.
---

# Roblox UI Craft (Launch-Grade HUD & Multi-Device Standard)

Read `design/data/zones.json`, `design/data/tokens.json`, and `design/data/motion.json` alongside this skill (and reference the mirrored `roblox-ui-layout` / `roblox-ui-mobile` upstream skills for full device tables).

## 1. Visual Rules (Eliminate "Prototype / AI-Looking" UI)
- **Single theme discipline:** Use one dark-glass base (`#0F172A` / `#1A2540`) + one highlight color (`#FFD24A`). Reserve vivid colors strictly for **rarity tiers** and **team identity**.
- **Depth & tactile craft:** Buttons use a 3D bottom lip (bevel), subtle top gloss/gradient, uniform corner radius (`12px` buttons, `14px` cards), `AutoButtonColor = false`, Hover(`1.04`) / Press(`0.95`) spring tweens, and a single reusable click `Sound` (zero per-click allocation).
- **No AI copy bloat:** Replace long descriptive adjectives with crisp icons + short labels + big numbers (`150G`, `2.4s`, `★3`).
- **Modals:** Always open with a dark backdrop scrim + `Lighting` `BlurEffect` + `Back.Out` scale pop. Clean up `BlurEffect` and scrim deterministically on `panel.Destroying` (reference-counted or single managed instance; zero stuck blur).

## 2. Multi-Device Safety & Layout Budget
- Design mobile-first (`568×320`, `800×360` Android safe frame `705×280`, `874×402` notched iPhone, `1024×768` 4:3 tablet, `1920×1080` desktop).
- Minimum touch target: **`44×44 px`** after `UIScale`.
- Respect `GuiService.TopbarInset` dynamically; leave `>= 14px` bottom margin for home indicators.
- Keep the central `55%+` of the combat screen completely clear; move player vital cards out of the thumbstick zone on touch devices.
- **Gacha / Reroll rule:** Keep decision button hitboxes (`Equip` / `Keep`) stationary and clickable from frame 1; never shift buttons during animations. Hide rarity/name until the reveal lock-in moment.

## 3. Performance & Verification
- **Zero per-frame `Instance.new`** inside `RenderStepped` / `Heartbeat` UI loops. Cache gradients, tweens, and viewport models; destroy replaced `ViewportFrame` models immediately.
- Run `scripts/ui_lint.luau` (or the project's Studio layout assertions) across all 5 presets before handoff.
