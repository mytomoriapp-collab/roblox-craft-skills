---
name: roblox-plan-relay
description: >-
  Read-only architecture and feature planning skill for the 3-agent Roblox
  relay (Neon plans -> Claude implements & verifies -> Codex audits & upgrades).
  Use before starting any milestone to define strict file boundaries and contracts.
---

# Roblox Plan Relay (PM & Planning · Zero Source Edits)

## Roles & Cycle (`AGENTS.md` §2)
- **User (Director):** Plays the build and picks fun & top priorities (3 pain points per cycle).
- **Neon (Planner + PM):** Rules/balance design, research, backlog triage, and a **1-page brief** (Goal · Done criteria · Non-goals). **Never edits source code.**
- **Claude Code (Main Developer):** 1st-pass server/client implementation, tests, bug fixes. Builds working UI drafts without over-polishing.
- **Codex / Astra (Principal Dev + Art Director):** End-of-cycle `audit-diff` review (1x per cycle), visual/UI polish & finish, hard bug solving.

**Cycle:** `User Play (3 pain points) -> Neon 1-Page Brief -> Claude Build & Test -> Astra Review & Polish -> User Play`

## Astra (Codex) Call Budget Rules
- **Call Astra ONLY for:** end-of-cycle review, payment/save/security code, bugs Claude failed to solve twice, or first-impression visuals.
- **Do NOT call Astra for:** simple fixes, copy tweaks, research, repeated tests, or routine pings. Batch small fixes in Claude until the next cycle review.
- **Handoff format to Astra:** changed files (including new untracked files), verification results, and exact items to inspect—keep it brief.

## Non-Negotiable Rules
- During planning, **never edit `.luau` or build/config source files**.
- Scope every cycle to **1 cohesive milestone**.
- **Single-writer lock:** Only one agent edits a given file at a time; once handed off, do not touch handed-off files until the baton returns.
- Enforce server-authoritative gameplay, data-driven configs, deterministic cleanup, and launch-grade standards (`roblox-ui-craft`, `roblox-hero-rig`, `roblox-combat-feel`).

## 1-Page Brief Format
1. **Goal & Non-Goals (1–2 lines)**
2. **Target File List** (Server / Client / Shared boundary + untouched files)
3. **Interfaces, Data Contracts & Lifecycle** (`--!strict`, `RemoteEvent`, cleanup, zero per-frame allocations)
4. **Verifiable Checklist (3–7 items)** + new `MCW_BUILD` folder name.
