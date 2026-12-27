---
name: roblox-plan-relay
description: >-
  Read-only architecture and feature planning skill for the 3-agent Roblox
  relay (Neon plans -> Claude implements & verifies -> Codex audits & upgrades).
  Use before starting any milestone to define strict file boundaries and contracts.
---

# Roblox Plan Relay (Design-Only · Zero Source Edits)

## Non-Negotiable Rules
- During planning, **never edit `.luau` or build/config source files** (only architecture/planning docs when asked).
- Scope every relay cycle to **1 cohesive milestone**.
- Define **strict non-overlapping file boundaries** whenever two agents run in parallel (same file is edited by only one agent at a time).
- Enforce server-authoritative gameplay, data-driven configs, deterministic connection/instance cleanup, and launch-grade UI/avatar standards (`roblox-ui-craft`, `roblox-hero-rig`, `roblox-combat-feel`).

## Output Format
1. **Goal & Non-Goals (1–2 lines)**
2. **Target File List** (explicit Server / Client / Shared boundary + untouched preserved files)
3. **Interfaces, Data Contracts & Lifecycle** (`--!strict` types, `RemoteEvent` invariance, cleanup on death/reroll/leave/scene-switch, zero per-frame allocations)
4. **Verifiable Checklist (3–7 items)** + target `MCW_BUILD` folder name for the implementing agent.
