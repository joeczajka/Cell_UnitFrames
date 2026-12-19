# !Cell — Midnight patches for stock Cell

Thin patch addon for **[Cell](https://github.com/enderneko/Cell)**. It does **not** replace Cell — it loads **after** Cell and applies Midnight fixes in place.

## Install (all three enabled)

1. **`Cell`** — upstream raid frames (keep enabled)
2. **`!Cell`** — this patch layer (enable)
3. **`Cell_UnitFrames`** — unit frames (enable)

`Cell_UnitFrames` depends on **`Cell`** and **`!Cell`**.

## Load order

`!Cell` has `## Dependencies: Cell`, so WoW always loads **Cell first**, then **!Cell**, then **Cell_UnitFrames**.

The `!` folder prefix only affects alphabetical order among addons with no dependency link; it does **not** replace stock Cell.

## Patches (`r277-beta-cuf1`)

| File | What it does |
|------|----------------|
| `Patches/DispelType.lua` | Wraps `I.CheckDebuffType` — resolves dispel type via `C_Spell.GetSpellInfo` when `dispelName` was secret |
| `Patches/IsInRange.lua` | Wraps `F.IsInRange` — returns `nil` for secret booleans instead of passing them to Lua |
| `Patches/InRangeFade.lua` | `Cell.__cufUnitButtonUpdateInRange` — skip out-of-range fade when range is unreadable |
| `Patches/AuraCooldown.lua` | Sanitizes secret aura cooldown numbers on border icons |
| `Patches/Init.lua` | Sets `Cell.vars.cufForkVersion`; delayed BG/Arena layout refresh |

`Cell_UnitFrames` `Util/Compat.lua` detects `cufForkVersion` and skips overlapping `IsInRange` shims; it uses `__cufUnitButtonUpdateInRange` for raid fade.

## Diagnose

`/cuf diag` should show `fork: r277-beta-cuf1` when all three are enabled.
