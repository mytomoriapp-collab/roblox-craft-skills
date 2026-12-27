---
name: roblox-hero-rig
description: >-
  2026 Roblox R15 avatar, NPC cast, headwear/skin fitting, silhouette/value
  readability, and catalog/Blender Accessory pipeline. Use when building or
  improving players, AI bots, training dummies, statues, hats, or hero skins.
---

# Roblox Hero Rig & Skin Pipeline (2026 Standard)

## 1. Never Ship Blocky Placeholder Robots
- Use real **R15 Humanoid avatars** everywhere: players, AI bots, sparring dummies, leaderboard statues, and siege soldiers.
- Share one common avatar module (`src/client/Avatar.luau`) between Lobby and Match so hats, weapons, and poses fit identically across every character.
- Prewarm and cache NPC templates keyed by `(role, seed, teamHex)`. Guard concurrent callers with a pending-coroutine queue so a wave never builds duplicates, and throttle `Clone()` + parenting to `<= 2` units per frame during large spawns.

## 2. 2026 Joint & Fitting Rules (Field-Verified)
- **`AnimationConstraint` → `Motor6D`:** Modern Roblox avatars ship `AnimationConstraint` joints that require live physics. For anchored, script-posed rigs, replace each `AnimationConstraint` with an equivalent `Motor6D` (`C0 = Attachment0.CFrame`, `C1 = Attachment1.CFrame`) and remove `BallSocketConstraint` so procedural arm/leg/waist motions actually move.
- **Fit to real body measurements:** Never hardcode block-robot head/hand offsets. Measure `Head` bounds and right-hand grip sockets on the attached rig, and rebuild headwear/weapon fits whenever `Avatar.attach` swaps the body.
- **Avoid `Enum.Material.Fabric` dark washout:** Under `Voxel`/`Retro` lighting, `Fabric` darkens bright whites into charcoal; verify real Studio renders and use `SmoothPlastic` or calibrated reflectance/color where crisp whites are needed.
- **Tag base hair/headwear:** Mark NPC hair models with an attribute (`Headwear = true`) so hero helmets/hats cleanly hide conflicting hair and restore it when unequipped.

## 3. 3-Tier Skin Upgrade Path
1. **Tier 1 (Curved Sculpted Fallback):** Round domes, curved crests, brims, and locks around a `1.2`-stud head space—never stacked brick boxes.
2. **Tier 2 (`HumanoidDescription` Catalog/UGC IDs):** Apply `HatAccessory`, `HairAccessory`, `BackAccessory`, `Shirt`, `Pants` while preserving original `HeadScale`, `WidthScale`, `HeightScale`, `DepthScale` so hats never mis-scale.
3. **Tier 3 (Blender Custom `Accessory` Drop-in):** Import `.glb`/`.fbx` into `ReplicatedStorage.Assets` using standard `Accessory → Handle → Attachment` (`HatAttachment` / `HairAttachment` / `BodyBackAttachment` / `RightGripAttachment`) + PBR `SurfaceAppearance`.

## 4. Silhouette & Value Readability Gate
- **Silhouette test:** Render the hero in a `ViewportFrame` with black `Ambient` and `LightColor` over a light background at play-distance pixel height. If two heroes look identical in silhouette, exaggerate one signature feature (crest, cloak, weapon, aura).
- **Value test:** Briefly set `ColorCorrectionEffect.Saturation = -1` in Studio to confirm heroes separate clearly from ground and roads by brightness, not just hue.
