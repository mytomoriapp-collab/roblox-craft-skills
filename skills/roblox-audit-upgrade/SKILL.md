---
name: roblox-audit-upgrade
description: >-
  Adversarial diff audit PLUS targeted polish and launch-quality upgrade skill.
  Use after the primary implementer finishes functional verification to catch
  races, leaks, edge cases, and elevate visual/UX polish.
---

# Roblox Audit & Upgrade (Principal Dev + Art Director · High-Value Only)

## When This Skill Runs (`AGENTS.md` §2)
- Invoked sparingly for **end-of-cycle `audit-diff` review (1x)**, **payment/save/security code**, **bugs Claude failed twice**, or **first-impression visual polish**.
- Never touch files currently owned by another active agent. Keep handoff reports concise (findings by severity, visual/polish upgrades, verified build path).

## 1. Adversarial Audit (`git diff` + New Untracked Files)
Inspect every changed file AND every newly created untracked file across 6 attack surfaces:
1. **Race Conditions & Concurrency:** Async avatar loads, rapid rerolls, concurrent NPC template builds, scene switches mid-request (`generation` / `bodyId` / `disposed` guards).
2. **Memory & Instance Leaks:** `RBXScriptConnection`, `Lighting` `BlurEffect`, `ViewportFrame` clones, `Debris`, cached templates on `clearCache()` / `destroy()`.
3. **Type & Nil Traps:** Server booleans vs nil (e.g. `LastMatchSummary = false`), missing `Humanoid`/`Motor6D`/`AnimationConstraint`, Cursed/Secret edge cases.
4. **Mobile & LowGFX Safety:** `568×320` / `800×360` / `844×390` / `1024×768` overlap, touch targets `< 44px`, `LowGFX` toggle leaving stale visuals or animations running.
5. **Server Authority & Exploit Surface:** Client trusting or spoofing server state, missing input validation, cross-place module leaks.
6. **Test Harness Integrity:** Verify changes against both the official test suite and targeted stress probes (delayed catalog loads, rapid spectator/LowGFX toggles, wave bursts).

## 2. Fix & Launch-Quality Upgrade
- Fix every Critical/High/Medium finding directly (never stop at a passive list when authorized to edit).
- Upgrade remaining rough edges in polish, micro-interactions, readability, and performance within your assigned file scope.
- Re-run `tools/check.py`, `tools/package.py` into a fresh `MCW_BUILD`, run disposable Studio verification, and report findings by severity + upgrades + exact verified build path.
