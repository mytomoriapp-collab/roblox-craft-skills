---
name: roblox-combat-feel
description: >-
  Combat motion timing, 5-layer anime/arcade VFX, hitstop, audio, and 2GB
  mobile performance discipline for Roblox PvP games. Use when tuning attack
  feel, knockback, skill effects, or combat networking.
---

# Roblox Combat Feel, Motion & 5-Layer VFX

Read `design/data/motion.json` and `design/data/vfx.json` before tuning combat timings or particle budgets.

## 1. Motion Timing Formula (No Stiff Sine-Wave Limbs)
- Break every strike into 3 phases: **Anticipation** (`~15%` wind-up) → **Active Snap + Pose Hitstop** (`0.055s` light, `0.085s` finisher/ult) → **Follow-Through & Recoil** (`~45%` settle).
- **Pose-only hitstop:** Freeze only the character pose clock on contact—never stall camera tracking, controls, or network snapshots.
- **Distinct archetypes:** Differentiate `Slash` (wide cleave + 3rd-hit spin), `Bolt` (pull-back & recoil), `Pulse` (two-handed burst), `Heavy` (overhead slam + lift/drop), and `Gag` (exaggerated flail).

## 2. 5-Layer Combat VFX Stack
1. **Telegraph:** Clear ground ring / cast wind-up cue readable in `< 0.25s`.
2. **Impact Flash & X-Flare:** Brief bright core + crossed slash lines on heavy/3rd-hit contact.
3. **Shockwave Ring:** Expanding camera-facing or ground ring (`ForceField` / `Neon` disk).
4. **GPU `ParticleEmitter` Burst:** Burst `<= 36` particles on finisher (`<= 16` normal); zero heavy emitters on `LowGFX`.
5. **Aftermath / Trail:** Knockback launch ribbons, scorch/fade marks, floating damage & combo tags.

## 3. 2GB Mobile & Network Guardrails
- Keep client RAM comfortably below **`2000 MB`** for low-end Android devices.
- Keep active simultaneous `Beam` instances below `24` (Roblox enforces an undocumented Beam ceiling).
- Pool frequent hit VFX and preload reusable `Sound` banks; never create/destroy audio instances per swing.
- For high-frequency `20Hz` position/state snapshots where occasional packet drops are safe, prefer `UnreliableRemoteEvent` while keeping authoritative phase/purchase/damage events on reliable `RemoteEvent`.
