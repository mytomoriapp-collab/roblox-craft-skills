---
name: roblox-verify-gate
description: >-
  Pre-handoff verification gate for Roblox Luau implementations: compile,
  unit tests, package isolation, disposable Studio harness run, and safe
  Open-CurrentStudio handoff.
---

# Roblox Verify Gate (Implementation Handoff)

## 1. Static & Boundary Checks
- Confirm all edited `.luau` files compile cleanly (`luau-compile --null`) and respect Lobby/Match isolation (no cross-require between `src/lobby_client` and `src/match_client`).
- Confirm zero gameplay authority leaked to the client (damage, knockback, roll odds, gold, core HP stay server-only).
- Confirm all dynamic `RBXScriptConnection`, `task.spawn`/`task.delay`, `BlurEffect`, `ViewportFrame` models, and temporary `Instance`s clean up on death, reroll, leave, and scene switch.

## 2. Isolated Build & Disposable Studio Test
- Always assign a **new `MCW_BUILD` folder name** (never overwrite an open Studio build). Use the exact same `MCW_BUILD` for both `tools/check.py` and `tools/package.py`.
- Run:
  1. `python tools/check.py <Luau-CLI-dir>` (compile, analyze, all Luau unit tests, readiness, build)
  2. `python tools/package.py` (archive + integrity verification)
  3. Disposable copy Studio playtest (`RobloxStudioBeta.exe --task RunScript` on a temp copy of `Studio.rbxlx`) checking for `CORE_WARS_OK` and zero runtime errors.
- After passing, open the verified place via `tools/Open-CurrentStudio.ps1 -Build <BuildName>` and verify the actual file path and `Responding = True`. Never force-close windows prompting to save.
- List any newly created untracked files explicitly in the handoff so the next agent (`roblox-audit-upgrade`) inspects them directly.
