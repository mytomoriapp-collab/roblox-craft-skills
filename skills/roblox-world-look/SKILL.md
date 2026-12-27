---
name: roblox-world-look
description: >-
  Roblox world lighting stacks, skyboxes, era themes, LowGFX fallback, and
  first-10-second zero-friction lobby onboarding. Use when improving map visuals,
  lighting, lobby layout, or new-player retention.
---

# Roblox World Look & First-10-Second Onboarding

## 1. Lighting & Atmosphere Stack
- Manage lighting post-processing with named instances (`MCW_Bloom`, `MCW_Color`, `MCW_SunRays`, `MCW_Atmosphere`) so switching themes or exiting a scene cleans up deterministically with zero duplicates.
- Give each arena theme a distinct time-of-day, fog/atmosphere color, saturation, and landmark silhouette so players recognize the world within 1 second.
- Preserve `LowGFX` discipline: disable `GlobalShadows`, `Bloom`, `SunRays`, and heavy ambient particles cleanly when `LowGFX = true`, and restore them cleanly when toggled off.
- When upgrading `Lighting.Technology` (`Voxel` → `ShadowMap` / `Future`), always verify both `assets/Lighting.rbxmx` assertions in build/test scripts and frame stability on low-end presets.

## 2. First-10-Second Onboarding (Players Do Not Read)
- Eliminate mandatory popups, unskippable intros, and multi-step menus between join and first match.
- Guide new players spatially in the 3D lobby with clear floor `Beam` arrows or glowing pads leading directly to the **PLAY queue pad** and **Training dummy**.
- Track drop-off steps via `AnalyticsService` Onboarding Funnels (`JoinedLobby → QueuedMatch → EnteredMatch → FirstReroll → CompletedMatch`).
- For retention & rating protection on launch, consider a non-intrusive group-join reward rather than aggressive popup spam.
