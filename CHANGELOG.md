# Changelog

## v1.6.28 — 2026-12-11

- Bumped `## Version` to **v1.6.28** and internal `CUF.version` to **72**.
- **Other Party Icon** — shows while the unit is in a party other than yours. Off by default. A secret party result stays hidden.
- **Highlight**: optional **Other Party** glow (steel blue by default). Off by default; new color in the Colors tab. Listens to unitless `GROUP_ROSTER_UPDATE` and `UNIT_NAME_UPDATE`.
- **Fader**: new **Other Party** condition. Off by default. Uses those same events.
- **Custom text tags**: `[otherparty]`, `[solo]`, `[grouped]`.
- **Util / API**: `SafeUnitInOtherParty`, `SafeUnitIsSolo`, `SafeUnitIsGrouped`.
- **Locales**: `enUS` + `ukUA` for the new widget, Other Party highlight, fader tooltip, and tags.

## v1.6.27 — 2026-12-11

- Bumped `## Version` to **v1.6.27** and internal `CUF.version` to **71**.
- **Guildmate Icon** — shows on another unit's frame while that unit is in your guild. Off by default. Your own frame stays hidden, and a secret guild result stays hidden.
- **Highlight**: optional **Guildmate** glow (guild gold by default). Off by default; new color in the Colors tab. Listens to `UNIT_GUILD_UPDATE` and unitless `PLAYER_GUILD_UPDATE`.
- **Fader**: new **Guildmate** condition. Off by default. Uses those same events.
- **Custom text tags**: `[guildmate]`, `[gleader]`, `[inguild]`.
- **Util / API**: `SafeUnitInMyGuild`, `SafeUnitIsGuildmate`, `SafeUnitIsInGuild`, `SafeUnitIsGuildLeader`.
- **Events**: a non-unit event that cannot be registered per unit now updates the first frame as well, so player-only tags refresh when that event fires.
- **Locales**: `enUS` + `ukUA` for the new widget, Guildmate highlight, fader tooltip, and tags.

## v1.6.26 — 2026-12-05

- Bumped `## Version` to **v1.6.26** and internal `CUF.version` to **70**.
- **Loss of Control Icon** — shows on your unit frame while a loss-of-control effect is active. Off by default. Other units, and a secret control type, stay hidden.
- **Highlight**: optional **Loss of Control** glow (dusty rose by default). Off by default; new color in the Colors tab. Listens to unitless `LOSS_OF_CONTROL_ADDED` and `LOSS_OF_CONTROL_UPDATE`.
- **Fader**: new **Loss of Control** condition. Off by default. Uses those same unitless events.
- **Custom text tags**: `[stunned]`, `[silenced]`, `[rooted]`.
- **Util / API**: `SafeUnitLossOfControl`, `SafeUnitHasLossOfControl`, `SafeUnitLossOfControlHas`.
- **Locales**: `enUS` + `ukUA` for the new widget, Loss of Control highlight, fader tooltip, and tags.

## v1.6.25 — 2026-11-29

- Bumped `## Version` to **v1.6.25** and internal `CUF.version` to **69**.
- **Mounted Icon** — shows on your unit frame while you are mounted. Off by default. Other units stay hidden.
- **Highlight**: optional **Mounted** glow (brown by default). Off by default; new color in the Colors tab. Listens to unitless `PLAYER_MOUNT_DISPLAY_CHANGED` and `UPDATE_SHAPESHIFT_FORM`.
- **Fader**: new **Mounted** condition. Off by default. Uses those same unitless events.
- **Custom text tags**: `[mounted]` (you are mounted), `[indoors]` (you are indoors), `[outdoors]` (you are outdoors).
- **Util / API**: `SafeUnitIsMounted`, `SafeUnitIsIndoors`, `SafeUnitIsOutdoors`.
- **Locales**: `enUS` + `ukUA` for the new widget, Mounted highlight, fader tooltip, and tags.

## v1.6.24 — 2026-11-24

- Bumped `## Version` to **v1.6.24** and internal `CUF.version` to **68**.
- **Stealth Icon** — shows on your unit frame while you are stealthed. Off by default. Other units stay hidden.
- **Highlight**: optional **Stealth** glow (lavender by default). Off by default; new color in the Colors tab. Listens to unitless `UPDATE_STEALTH`.
- **Fader**: new **Stealth** condition. Off by default. Uses the same unitless `UPDATE_STEALTH` event.
- **Custom text tags**: `[stealth]` (you are stealthed), `[flying]` (you are flying), `[swim]` (you are swimming).
- **Util / API**: `SafeUnitIsStealthed`, `SafeUnitIsFlying`, `SafeUnitIsSwimming`.
- **Locales**: `enUS` + `ukUA` for the new widget, Stealth highlight, fader tooltip, and tags.

## v1.6.23 — 2026-11-20

- Bumped `## Version` to **v1.6.23** and internal `CUF.version` to **67**.
- **Insecure Threat Icon** — shows while the unit is insecurely tanking (threat status 2). Off by default. Secure aggro (status 3) stays on the existing Aggro highlight.
- **Highlight**: optional **Insecure** glow (chartreuse by default). Off by default; new color in the Colors tab. Shares `UNIT_THREAT_SITUATION_UPDATE` / `UNIT_THREAT_LIST_UPDATE` with the Aggro glow.
- **Fader**: new **Insecure** condition. Off by default. Shares those threat events with the existing Aggro condition.
- **Custom text tags**: `[insecure]` (status 2), `[overtake]` (status 1), `[pulling]` (scaled threat at least 90% and not securely tanking).
- **Util / API**: `SafeUnitHasInsecureThreat`, `SafeUnitIsOvertaking`, `SafeUnitIsPullingThreat`.
- **Locales**: `enUS` + `ukUA` for the new widget, Insecure highlight, fader tooltip, and tags.

## v1.6.22 — 2026-11-13

- Bumped `## Version` to **v1.6.22** and internal `CUF.version` to **66**.
- **Interruptible Icon** — shows while a cast or channel is known to be interruptible. Off by default. Secret or unknown lock state stays hidden.
- **Highlight**: optional **Interruptible** glow (teal by default). Off by default; new color in the Colors tab.
- **Fader**: new **Interruptible** condition. Off by default. Shares the existing cast start/stop events with the Casting condition, and adds `UNIT_SPELLCAST_INTERRUPTIBLE` / `UNIT_SPELLCAST_NOT_INTERRUPTIBLE` only for this condition.
- **Custom text tags**: `[kick]` (interruptible), `[locked]` (cannot be interrupted), `[empower]` (empowering).
- **Util / API**: `SafeUnitIsInterruptibleCast`, `SafeUnitIsUninterruptibleCast`, `SafeUnitIsEmpowering`.
- **Locales**: `enUS` + `ukUA` for the new widget, Interruptible highlight, fader tooltip, and tags.

## v1.6.21 — 2026-11-07

- Bumped `## Version` to **v1.6.21** and internal `CUF.version` to **65**.
- **Friendly Player Icon** — shows for a friendly player other than yourself. Off by default. Your own unit and hostile or non-player units stay hidden.
- **Highlight**: optional **Friendly Player** glow (green by default). Off by default; new color in the Colors tab. Shares `UNIT_FACTION` with the enemy-player glow.
- **Fader**: new **Friendly Player** condition. Off by default. Shares `UNIT_FACTION` with the existing PvP and enemy-player conditions.
- **Custom text tags**: `[friend]` (other friendly player), `[party]` (another unit in your party), `[raid]` (another unit in your raid).
- **Util / API**: `SafeUnitIsFriend`, `SafeUnitIsFriendlyPlayer`, `SafeUnitInParty`, `SafeUnitInRaid`.
- **Locales**: `enUS` + `ukUA` for the new widget, Friendly Player highlight, fader tooltip, and tags.

## v1.6.20 — 2026-11-03

- Bumped `## Version` to **v1.6.20** and internal `CUF.version` to **64**.
- **Low Mana Icon** — shows while a living mana user is at or below 20% mana. Off by default. Units without a mana pool, and dead or ghost units, stay hidden.
- **Highlight**: optional **Low Mana** glow (blue by default) at the same threshold. Off by default; new color in the Colors tab.
- **Fader**: new **Low Mana** condition. Off by default. Listens to `UNIT_POWER_FREQUENT`, `UNIT_DISPLAYPOWER`, and `UNIT_MAXPOWER` on its own.
- **Custom text tags**: `[lowmana]` (20%), `[oom]` (empty mana), `[manacolor]` (blue at full mana, red when empty).
- **Util / API**: `SafeUnitMana`, `SafeUnitManaPercent`, `SafeUnitIsLowMana`, `SafeUnitIsOutOfMana`, `SafeUnitManaColor`.
- **Locales**: `enUS` + `ukUA` for the new widget, Low Mana highlight, fader tooltip, and tags.

## v1.6.19 — 2026-11-01

- Bumped `## Version` to **v1.6.19** and internal `CUF.version` to **63**.
- **Low Health Icon** — shows while a living unit is at or below 35% health. Off by default. Dead and ghost units stay hidden.
- **Highlight**: optional **Low Health** glow (dark red by default) at the same threshold. Off by default; new color in the Colors tab.
- **Fader**: new **Low Health** condition. Off by default. Shares `UNIT_HEALTH` / `UNIT_MAXHEALTH` with the existing injured, dead, and stagger conditions.
- **Custom text tags**: `[lowhp]` (35%), `[execute]` (20%), `[dying]` (10%).
- **Util / API**: `SafeUnitIsHealthAtMost`, `SafeUnitIsLowHealth`, `SafeUnitIsExecuteHealth`, `SafeUnitIsDying`.
- **Locales**: `enUS` + `ukUA` for the new widget, Low Health highlight, fader tooltip, and tags.

## v1.6.18 — 2026-10-29

- Bumped `## Version` to **v1.6.18** and internal `CUF.version` to **62**.
- **Enemy Player Icon** — shows while the unit is a hostile player (`UNIT_FACTION`). Off by default. Hostile creatures do not show it.
- **Highlight**: optional **Enemy Player** glow (scarlet by default) while the unit is a hostile player. Off by default; new color in the Colors tab. The existing target highlight is unchanged.
- **Fader**: new **Enemy Player** condition (fade in while the unit is a hostile player). Off by default. Shares `UNIT_FACTION` with the existing PvP condition.
- **Custom text tags**: `[enemy]` (hostile player), `[attack]`, `[assist]`.
- **Util / API**: `SafeUnitIsEnemy`, `SafeUnitIsEnemyPlayer`, `SafeUnitCanAttack`, `SafeUnitCanAssist`.
- **Locales**: `enUS` + `ukUA` for the new widget, Enemy Player highlight, fader tooltip, and tags.

## v1.6.17 — 2026-10-26

- Bumped `## Version` to **v1.6.17** and internal `CUF.version` to **61**.
- **Feign Death Icon** — shows while the unit is feigning death (`UNIT_FLAGS`). Off by default.
- **Highlight**: optional **Feign** glow (dusty gold by default) while the unit is feigning death. Off by default; new color in the Colors tab.
- **Fader**: new **Feign** condition (fade in while the unit is feigning death). Off by default. Shares `UNIT_FLAGS` with the existing combat, dead, offline, and charmed conditions.
- **Custom text tags**: `[feign]`, `[hidden]` (only when visibility is known to be false), `[taxi]`.
- **Util / API**: `SafeUnitIsFeignDeath`, `SafeUnitIsVisible`, `SafeUnitOnTaxi`.
- **Locales**: `enUS` + `ukUA` for the new widget, Feign highlight, fader tooltip, and tags.

## v1.6.16 — 2026-10-25

- Bumped `## Version` to **v1.6.16** and internal `CUF.version` to **60**.
- **Charmed Icon** — shows while the unit is charmed (`UNIT_FLAGS`). Off by default. Health-bar charm coloring is unchanged.
- **Highlight**: optional **Charmed** glow (purple by default) while the unit is charmed. Off by default; new color in the Colors tab.
- **Fader**: new **Charmed** condition (fade in while the unit is charmed). Off by default. Shares `UNIT_FLAGS` with the existing combat, dead, and offline conditions.
- **Custom text tags**: `[charmed]`, `[possessed]`, `[controlled]` (pets and other non-player units under a player's control).
- **Util / API**: `SafeUnitIsCharmed`, `SafeUnitIsPossessed`, `SafeUnitPlayerControlled`.
- **Locales**: `enUS` + `ukUA` for the new widget, Charmed highlight, fader tooltip, and tags.

## v1.6.15 — 2026-10-21

- Bumped `## Version` to **v1.6.15** and internal `CUF.version` to **59**.
- **Stagger Icon** — shows while the unit has a stagger pool (`UNIT_HEALTH`, `UNIT_MAXHEALTH`, `UNIT_AURA`). Off by default.
- **Highlight**: optional **Stagger** glow (amber by default) while the unit has stagger. Off by default; new color in the Colors tab.
- **Fader**: new **Stagger** condition (fade in while the unit has stagger). Off by default. Shares `UNIT_HEALTH` / `UNIT_MAXHEALTH` with the existing injured and dead conditions.
- **Custom text tags**: `[stagger]`, `[stagger:short]`, `[perstagger]`.
- **Util / API**: `SafeUnitStagger`, `SafeUnitHasStagger`, `SafeUnitStaggerPercent`.
- **Locales**: `enUS` + `ukUA` for the new widget, Stagger highlight, fader tooltip, and tags.

## v1.6.14 — 2026-10-17

- Bumped `## Version` to **v1.6.14** and internal `CUF.version` to **58**.
- **Absorb Icon** — shows while the unit has an absorb shield (`UNIT_ABSORB_AMOUNT_CHANGED`). Off by default. The shield bar and heal-absorb widgets are unchanged.
- **Highlight**: optional **Absorb** glow (pale blue by default) while the unit has an absorb shield. Off by default; new color in the Colors tab.
- **Fader**: new **Absorb** condition (fade in while the unit has an absorb shield). Off by default.
- **Custom text tags**: `[family]`, `[rested]` (percent of a level), `[rested:short]`.
- **Util / API**: `SafeUnitTotalAbsorbs`, `SafeUnitHasAbsorb`, `SafeUnitCreatureFamily`, `SafeUnitRestedXP`, `SafeUnitRestedPercent`.
- **Locales**: `enUS` + `ukUA` for the new widget, Absorb highlight, fader tooltip, and tags. Color labels for Aggro and Targeting You are filled in as well.

## v1.6.13 — 2026-10-08

- Bumped `## Version` to **v1.6.13** and internal `CUF.version` to **57**.
- **Targeting You Icon** — shows while the unit's target is you (`UNIT_TARGET`). Off by default.
- **Highlight**: optional **Targeting You** glow (magenta by default) while the unit is targeting you. Off by default; new color in the Colors tab. The existing target highlight is unchanged.
- **Fader**: new **Targeting You** condition (fade in while the unit is targeting you). Off by default. Shares `UNIT_TARGET` with the existing unit-target condition.
- **Custom text tags**: `[you]`, `[powername]`, `[altpower:name]`.
- **Util / API**: `SafeUnitIsTargetingPlayer`, `SafeUnitPowerName`, `SafeUnitAlternatePowerName`.
- **Locales**: `enUS` + `ukUA` for the new widget, Targeting You highlight, fader tooltip, and tags.

## v1.6.12 — 2026-10-03

- Bumped `## Version` to **v1.6.12** and internal `CUF.version` to **56**.
- **Vehicle Icon** — shows while the unit is in a vehicle. Off by default.
- **Highlight**: optional **Mouseover** glow (light blue by default) while the unit is your world mouseover. Off by default; new color in the Colors tab. Frame hover is unchanged.
- **Fader**: new **Aggro** condition (fade in while the unit is tanking). Off by default.
- **Custom text tags**: `[altpower]`, `[altpower:short]`, `[peraltpower]`.
- **Util / API**: `SafeUnitAlternatePower`, `SafeUnitAlternatePowerPercent`.
- **Locales**: `enUS` + `ukUA` for the new widget, Mouseover highlight, fader Aggro tooltip, and tags.

## v1.6.11 — 2026-09-26

- Bumped `## Version` to **v1.6.11** and internal `CUF.version` to **55**.
- **Mouseover Icon** — shows when the unit is your current mouseover (`UPDATE_MOUSEOVER_UNIT`). Off by default.
- **Highlight**: optional **Aggro** glow (orange by default) while the unit is tanking. Off by default; new color in the Colors tab. Existing highlights are unchanged.
- **Fader**: new **PvP** condition (fade in while the unit is PvP-flagged). Off by default.
- **Custom text tags**: `[aggro]`, `[healthcolor]` (green → red), `[powercolor]`.
- **Util / API**: `SafeUnitIsMouseover`, `SafeUnitHasAggro`, `SafeUnitHealthPercent`, `SafeUnitHealthColor`, `SafeUnitPowerColor`.
- **Locales**: `enUS` + `ukUA` for the new widget, Aggro highlight, fader PvP tooltip, and tags.

## v1.6.10 — 2026-09-21

- Bumped `## Version` to **v1.6.10** and internal `CUF.version` to **54**.
- **Tapped Icon** — shows when another player has tagged the unit (`UnitIsTapDenied`). Off by default.
- **Highlight**: optional **Soft Target** glow (cyan by default). Off by default; new color in the Colors tab. Existing target/hover/focus highlights are unchanged.
- **Fader**: new **Resting** condition (fade in while the player is resting). Off by default.
- **Custom text tags**: `[tapped]`, `[speed]` (percent of baseline run speed), `[difficulty]` (level-difficulty color code).
- **Util / API**: `SafeUnitIsTapDenied`, `SafeUnitSpeedPercent`, `SafeUnitDifficultyColor`.
- **Locales**: `enUS` + `ukUA` for the new widget, Soft Target highlight, fader Resting tooltip, and tags.

## v1.6.9 — 2026-09-16

- Bumped `## Version` to **v1.6.9** and internal `CUF.version` to **53**.
- **DND Icon** — shows while a player unit is flagged Do Not Disturb. Off by default.
- **Soft Target Icon** — shows when the unit is your soft target (enemy / friend / interact). Off by default.
- **Fader**: new **DND** condition (fade in while the unit is DND). Off by default; shares `PLAYER_FLAGS_CHANGED` with AFK.
- **Custom text tags**: `[sex]`, `[threatpct]`, `[smartclass]` (class for players, creature type for NPCs).
- **Util / API**: `SafeUnitIsSoftTarget`, `SafeUnitSex`, `SafeUnitThreatPercent`, `SafeUnitSmartClass`.
- **Locales**: `enUS` + `ukUA` for the new widgets, fader DND tooltip, sex labels, and tags.

## v1.6.8 — 2026-09-10

- Bumped `## Version` to **v1.6.8** and internal `CUF.version` to **52**.
- **AFK Icon** — shows while a player unit is away. Off by default.
- **Target Icon** — shows when the unit is your current target (`PLAYER_TARGET_CHANGED`). Off by default.
- **Fader**: new **AFK** condition (fade in while the unit is AFK). Off by default.
- **Custom text tags**: `[creature]`, `[reaction]` (Hostile / Neutral / Friendly), `[title]`, `[smartlevel]`.
- **Util / API**: `SafeUnitCreatureType`, `SafeUnitReaction`, `SafeUnitReactionText`, `SafeUnitTitle`, `SafeUnitSmartLevel`, plus the previously missing `SafeUnitPlus` export.
- **Locales**: `enUS` + `ukUA` for the new widgets, fader AFK tooltip, and tags.

## v1.6.7 — 2026-09-01

- Bumped `## Version` to **v1.6.7** and internal `CUF.version` to **51**.
- **Offline Icon** — shows when a player unit is disconnected. Off by default.
- **Focus Icon** — shows when the unit is your focus (`PLAYER_FOCUS_CHANGED`). Off by default.
- **Highlight**: optional **Focus** glow (gold by default). Off by default; new color in the Colors tab. Existing target/hover highlights are unchanged.
- **Fader**: new **Offline** condition (fade in while a player unit is offline). Off by default.
- **Custom text tags**: `[guild]`, `[realm]` (other-realm only), `[plus]` (elite / rare elite / world boss).
- **Util / API**: `SafeUnitGuild`, `SafeUnitRealm`, `SafeUnitPlus`.
- **Locales**: `enUS` + `ukUA` for the new widgets, fader Offline tooltip, and tags.

## v1.6.6 — 2026-08-26

- Bumped `## Version` to **v1.6.6** and internal `CUF.version` to **50**.
- **Private Auras** widget — two Midnight-safe `AddPrivateAuraAnchor` slots (`isContainer = false`, deferred in combat). Off by default.
- **Faction Icon** — Alliance / Horde logo from `UnitFactionGroup` (not only while PvP-flagged). Off by default.
- **Fader**: new **Dead** condition (fade in while dead or a ghost). Off by default.
- **Custom text tags**: `[heal]`, `[heal:short]`, `[race]`.
- **Util / API**: `SafeUnitIncomingHeals`, `SafeUnitRace`.
- **Locales**: `enUS` + `ukUA` for the new widgets, fader Dead tooltip, and tags.

## v1.6.5 — 2026-08-20

- Bumped `## Version` to **v1.6.5** and internal `CUF.version` to **49**.
- **Summon Icon** — pending / accepted / declined raid or group summon (`C_IncomingSummon`). Off by default.
- **Spec Icon** — current player specialization icon (player unit only). Off by default.
- **Fader**: new **Injured** condition (fade in while the unit is below full health). Off by default; Midnight-safe via health percent calculator when values are secret.
- **Leader Icon**: now listens to `GROUP_ROSTER_UPDATE` / `PARTY_LEADER_CHANGED` and uses Midnight-safe leader/assistant checks.
- **Custom text tags**: `[summon]`, `[leader]`, `[spec]`, `[faction]`.
- **Util / API**: `SafeIncomingSummonKind`, `SafeUnitSpec`, `SafeUnitFactionGroup`, `SafeUnitIsInjured`, `SafeUnitIsGroupLeader`, `SafeUnitIsGroupAssistant`.
- **Locales**: `enUS` + `ukUA` for the new widgets, fader Injured, and tags.

## v1.6.4 — 2026-08-15

- Bumped `## Version` to **v1.6.4** and internal `CUF.version` to **48**.
- **Portrait** widget — 2D unit portrait (`SetPortraitTexture`) or class icon, on player / target / focus / pet / ToT / boss. Off by default.
- **Resurrection Icon** — shows while the unit has an incoming resurrection (`UnitHasIncomingResurrection`). Off by default.
- **Dispels**: icon / highlight / glow now pick the highest-priority matching type (Magic > Curse > Poison > Disease > Bleed > Enrage) instead of the first aura in the cache.
- **Custom text tags**: `[level]`, `[class]`, `[resurrect]`.
- **Util / API**: `SafeUnitHasIncomingResurrection`, `SafeUnitClass`, `SafeUnitEffectiveLevel`.
- **Locales**: `enUS` + `ukUA` for the new widgets, portrait type dropdown, and tags.

## v1.6.3 — 2026-08-09

- Bumped `## Version` to **v1.6.3** and internal `CUF.version` to **47**.
- **Combat Text** widget — floating damage / healing / miss-dodge-parry feedback on unit frames (player, target, focus, pet, ToT, boss). Colors in the Colors tab. Midnight-safe amount / event handling.
- **Fader**: new **Vehicle** condition (fade in while in a vehicle).
- **Custom text tag**: `[vehicle]`.
- **Util**: `SafeUnitInVehicle`.

## v1.6.2 — 2026-07-26

- Bumped `## Version` to **v1.6.2** and internal `CUF.version` to **46**.
- **UI Language** (`Locales/Language.lua`, CUF → General): choose **Auto / English / Ukrainian** for Cell + Cell Unit Frames menus, independent of the WoW client language. Stored in `CUF_DB.uiLocale` (default **English**). Changing language prompts `/reload`.
- **Full Ukrainian overlay for Cell** (`Locales/Cell_ukUA.lua`): ~749 Cell menu/strings applied at runtime without editing the Cell addon.
- **CUF Ukrainian** registered via `LocaleData` (`Locales/ukUA.lua`); Cyrillic-capable Cell fonts (`ARIALN` / etc.) when Ukrainian is active on English clients.
- Cell is not modified — only runtime overlay of `Cell.L`.

## v1.6.1 — 2026-07-22

- Bumped `## Version` to **v1.6.1** and internal `CUF.version` to **45**.
- **New widgets**
  - **Quest Icon** — shows when `UnitIsQuestBoss` (target, focus, pet, ToT, boss).
  - **Phase Icon** — shows when a player unit is in a different phase (`UnitPhaseReason`).
- **Layout unlocks**
  - **TargetTarget**: castBar, combatIcon, threatIcon, customText, shieldBar, healPrediction, quest/phase icons.
  - **Pet**: combatIcon, threatIcon, pvpIcon, quest/phase icons.
  - **Boss**: statusText, healAbsorb, dispels, quest/phase icons.
- **Fader**: new **Casting** condition (fade in while casting/channeling/empowering).
- **Cast bar**: brief proc glow when an empower reaches the fully charged stage.
- **Custom text tags**: `[pvp]`, `[combat]`, `[resting]`, `[threat]`, `[role]`, `[quest]`, `[phase]`.
- **Util**: `SafeUnitIsQuestBoss`, `SafeUnitPhaseReason`, `SafeUnitIsResting`, `SafeUnitGroupRole`, `SafeUnitCastingOrChanneling`.
- **Locales**: `enUS` + `ukUA` for new widgets, fader Casting, and tags.

## v1.6.0 — 2026-07-16

- Bumped `## Version` to **v1.6.0** and internal `CUF.version` to **44**.
- **New widgets**
  - **Classification Icon** — elite / rare / rareelite / worldboss atlas icon (target, focus, pet, ToT, boss).
  - **PvP Icon** — Alliance / Horde / FFA flag (player, target, focus).
  - **Threat Icon** — colored threat indicator from `UnitThreatSituation` (player, target, focus, boss).
  - **Status Text** — Ghost → Dead → Offline → AFK → DND priority label (player, target, focus, pet, ToT).
- **Heal Prediction** unlocked on **target**, **focus**, **pet**, and **boss** layouts (was player-only).
- **Custom text tags**: `[dnd]`, `[offline]`, `[ghost]`, `[status]`; existing `[afk]` / `[dead]` use Midnight-safe unit boolean helpers.
- **Util**: `SafeUnitIsAFK` / `DND` / `Dead` / `Ghost` / `Connected` / `PVP` / `PVPFreeForAll`, `SafeUnitThreatSituation`, `GetUnitStatusText`, `GetUnitClassificationAtlas`.
- **API**: `GetUnitStatusText`, `SafeUnitThreatSituation` for snippets / companion addons.
- **Locales**: `enUS` + `ukUA` strings for new widgets, status labels, and tags.

## v1.5.5 — 2026-07-04

- Bumped `## Version` to **v1.5.5** and internal `CUF.version` to **43**.
- **Midnight — unit booleans** (`Widgets/Misc/Fader.lua`, `Widgets/Bars/HealthBar.lua`, `Widgets/Bars/PowerBar.lua`): `UnitCanAttack`, `UnitIsFriend`, `UnitIsConnected`, `UnitIsCharmed`, and `UnitIsEnemy` are now wrapped in `pcall` + `Util.ApiBoolToLuaBool` so secret booleans never error in fader range override, health bar hostile/disconnect/charm colors, or power bar disconnect gray-out.
- **Health bar** (`Widgets/Bars/HealthBar.lua`): refresh bar colors when dead/ghost state changes (was a broken comment leaving death-color stale).
- **Health bar fill** (`UnitFrames/UnitButton.lua`): use `Util.StatusBarSetFillStyle` for reverse fill (same Midnight-safe path as power bars).
- **Util** (`Util/Utils.lua`): fix latent `utf8sub` bug (`s:utf8len()` → `utf8len(s)`); skip secret `GetRaidRosterInfo` names in `GetUnitSubgroup` (`[subgroup]` tags).
- **DB** (`Data/DBUtil.lua`): restore backup aborts cleanly when backup has no `layouts` table.

## v1.5.4 — 2026-06-15

- Bumped `**## Version**` to **v1.5.4** and internal `**CUF.version`** to **42**.
- **Midnight — SmoothStatusBar** (`Widgets/Bars/HealthBar.lua`, `**PowerBar.lua`**): never use `**SetSmoothedValue**` / `**SetMinMaxSmoothedValue**` on Midnight — mixin caches min/max and per-frame `**Clamp()**` errors on secret values (BrianKindly report). Always call saved native `**SetValue**` / `**SetMinMaxValues**`; `**ResetSmoothedValue**` on bar create.
- `**!Cell**`: `**Patches/LibGroupInfo.lua**` — skip `**LibGroupInfo**` cache updates when `**arena***` unit or GUID is secret (Cell arena error; likely unrelated to CUF but same Midnight class).

## v1.5.3 — 2026-06-15

- Bumped `**## Version**` to **v1.5.3** and internal `**CUF.version`** to **41**.
- **Midnight percentages** (`Util/Utils.lua`, `**Widgets/Texts/HealthText.lua`**, `**PowerText.lua**`, `**CustomFormats.lua**`): health `**%**` dropdown, `**[perhp]**` / `**[perpp]**` tags, and power text now use Blizzard secret-safe APIs — `**UnitGetDetailedHealPrediction**` + `**EvaluateCurrentHealthPercent**` (curves) and `**UnitPowerPercent**` — instead of showing abbreviated `**cur / max**` (e.g. `529k / 529k`) when values are secret.
- **Names** (`Widgets/Texts/NameText.lua`, `**UnitFrames/OnLoad.lua`**): targeted enemy NPCs in instances no longer fall through to `**Unknown**` when `**UnitName**` is secret — keep the secret name for display and cache readable NPC names on unit change; `**healthCalculator**` created per CUF button on Midnight.

## v1.5.2 — 2026-06-10

- Bumped `**## Version**` to **v1.5.2** and internal `**CUF.version`** to **40**.
- **Dependencies:** now requires `**Cell`** and `**!Cell**` (enable all three: **Cell**, **!Cell**, **Cell_UnitFrames**).
- `**!Cell` patch addon** (`Interface/AddOns/!Cell`, r277-beta-cuf1): thin Midnight patch layer on stock Cell — dispel type resolution, secret-safe range/fade, BG/Arena layout refresh, aura cooldown sanitization. `**Util/Compat.lua`** skips the overlapping `**IsInRange**` shim when `**Cell.vars.cufForkVersion**` is set and uses `**Cell.__cufUnitButtonUpdateInRange**` for party/raid fade.
- **Util** (`Util/Utils.lua`): `**UpdateTextWidth`** (name text, cast bar spell text) — on Midnight, `**FontString:GetStringWidth()**` after `**SetText**` can be a secret number; skip the percentage trim loop and show the full string instead of erroring on `**w / maxWidth**`.
- **Slash** (`Core/SlashCommands.lua`): `**/cuf diag`** reports `**fork:**` version when `**!Cell**` is loaded.

## v1.5.1 — 2026-06-10

- Bumped `**## Version**` to **v1.5.1** and internal `**CUF.version`** to **39**.
- **Tags** (`Util/Utils.lua`): `**[perhp]`** / `**[perhp:short]**` and other percentage tags no longer go blank on Midnight when health values are secret — `**Util.FormatText**` falls back to a secret-safe `**cur / max**` display (mirrors the built-in health text widget).
- **Compat — Cell party/raid fade** (`Util/Compat.lua`): `**F.IsInRange`** shim now treats secret in-range values as **in range** (was: out of range via `**ApiBoolToLuaBool`**) so Cell party frames don't grey out next to you; the shim also avoids unguarded `**== nil**` on secret values.
- **Compat** (`Util/Compat.lua`): fallback `**UnitButton_UpdateInRange`** mirrors Cell's fade in/out so frames recover from a stale faded state, and treats secret in-range as in range.
- **Compat** (`Util/Compat.lua`): fallback `**UnitButton_UpdateCombatIcon`** respects Cell's **combatIcon** indicator settings (`**enabled`**, `**hideInCombat**`).
- **Compat** (`Util/Compat.lua`): when the `**debug`** library is available, Cell's captured `**local IsInRange**` upvalue inside `**UnitButton_UpdateInRange**` is retargeted to the shimmed `**F.IsInRange**` (Cell captures it at file load, before the shim exists).
- **Widgets**: aura updater font guard (`**Updater.lua`**); DK rune color fallback (`**ClassBar.lua**`); totem preview respects `**maxIcons**` (`**Totems.lua**`); dispel filter secret booleans (`**Dispels.lua**`); power text widget id (`**PowerText.lua**`); custom tag color-prefix strip (`**CustomFormats.lua**`); cast bar spark orientation (`**CastBar.lua**`).
- **Unit frames**: save-position clamp to screen half (`**UnitButton.lua`**); edit-mode overlays for all units and anchor-to-parent refresh (`**EditMode.lua**`).
- **Menu**: unique global frame names (General / Unit Frames / Fader / Visibility); Visibility `**LoadPageDB`** callback name; `**SetFrameLevel**` on main menu; widget list enabled filter; color import percent sliders; custom text justify reload; aura font color applies live (`**Builder.lua**`, `**ColorTab.lua**`, `**Menu.lua**`, `**WidgetsTab.lua**`, `**VisibilityTab.lua**`, `**GeneralTab.lua**`).
- **DB** (`Data/DBUtil.lua`): restore backup no longer errors when no backup exists.
- **Snippets** (`Snippets/OverrideHideBlizzard.lua`): `**targettarget`** unit id (was `**targetoftarget**`).

## v1.5.0 — 2026-06-02

- Bumped `**## Version**` to **v1.5.0** and internal `**CUF.version`** to **38**.
- **Compat** (`Util/Compat.lua`): Midnight shim on `**Cell.funcs.IsInRange`** — `**pcall**` + `**Util.ApiBoolToLuaBool**` so Cell raid range/fade never stores or boolean-tests secret in-range values (no `**Cell/Utils.lua**` edits). Fallback `**UnitButton_UpdateInRange**` and combat-icon fallback use the same safe helpers.
- **Util** (`Util/Utils.lua`): `**Util.SafeUnitAffectingCombat`** — safe `**UnitAffectingCombat**` for Midnight secret booleans.
- **Widgets**: **Fader** (combat fade), **Power bar** (hide out of combat), **Combat icon**, **Class bar**, **Alt power bar** use `**SafeUnitAffectingCombat`** instead of raw API calls.
- **API** (`API/Common.lua`): `**IsSafeNumber`**, `**SafeUnitAffectingCombat**` for snippets and companion addons.
- **Slash** (`Core/SlashCommands.lua`): `**/cuf diag`** reports `**IsInRange**` compat shim on/off.

## v1.4.9 — 2026-05-15

- Bumped `**## Version**` to **v1.4.9** and internal `**CUF.version`** to **37**.
- **Slash** (`Core/SlashCommands.lua`): restored and completed `**/cuf menu`**, `**backup**`, `**backups**`, `**layout**`, `**debug**` (saved logging only); `**/cuf diag**` includes layout lines; `**/cuf**` help lists every command; empty `**backups**` shows a short hint.
- **DB** (`Data/DBUtil.lua`): default `**CUF_DB.debug`** to `**false**` when missing.
- **Util** (`Util/Utils.lua`): `**Util.IsSafeNumber`** — rejects `**nil**` before `**F.IsValueNonSecret**` (Midnight treats `**nil**` as readable but it is unsafe for math). Used by health/power smooth bars.
- **Cell** (`Indicators/Base.lua`, bundled patch): re-applied `**_SanitizeAuraCooldownNumber`** on all aura `**SetCooldown**` paths (pairs with CUF `**Auras.lua**` non-secret cooldown pass). Re-apply after pulling upstream Cell if you overwrite `**Cell/**`.

## v1.4.8 — 2026-05-15

- Bumped `**## Version**` to **v1.4.8** and internal `**CUF.version`** to **36**.
- **Midnight — SmoothStatusBar** (`Widgets/Bars/HealthBar.lua`, `**Widgets/Bars/PowerBar.lua`**): do not use `**SmoothStatusBarMixin**` when current or max is `**nil**` — `**F.IsValueNonSecret(nil)**` is treated as readable, which led to `**MathUtil.Clamp**` on `**SmoothStatusBar**` with invalid bounds (reported as secret `**max**` in some clients).
- **Midnight — Fader** (`Widgets/Misc/Fader.lua`): wrap `**F.IsInRange`** in `**pcall**`; coerce results with `**Util.ApiBoolToLuaBool**` so `**ShouldFadeIn**` never does `**x or …**` on a secret boolean (Cell `**F.IsInRange**` / `**UnitInRange**` path). Same for `**C_Spell.IsSpellInRange**` fallback.
- **Midnight — Cast bar** (`Widgets/Bars/CastBar.lua`): `**notInterruptible`** from `**UnitCastingInfo**` / `**UnitChannelInfo**` may be secret — `**onlyShowInterrupt**`, stored flag, and colors use `**SafeNotInterruptible**` (no raw boolean tests).
- **API** (`Util/Utils.lua`): `**Util.ApiBoolToLuaBool`** is public (same logic as before for `**SafeUnitExists**` / `**SafeUnitIsUnit**` / `**SafeUnitIsPlayer**`).

## v1.4.7 — 2026-05-15

- Bumped `**## Version**` to **v1.4.7** and internal `**CUF.version`** to **35**.
- **Revise** (`Data/Revise.lua`): post-update popup title uses `**GetAddOnMetadata(..., "Version")`** (matches the TOC token used elsewhere) with a safe fallback when metadata is unavailable.
- **Locales** (`Locales/ruRU.lua`): `**NewVersion`** translated for the Russian client.

## v1.4.6 — 2026-05-03

- Bumped `**## Version**` to **v1.4.6** and internal `**CUF.version`** to **34**.
- **Slash** (`Core/SlashCommands.lua`): `**/cuf diag`** prints a compact snapshot (WoW build, CUF/Cell versions, Midnight, group type, button count, Compat flags) for FPS / bug reports.
- **Cell** (`Indicators/Base.lua`, fork / bundled patch): `**_SanitizeAuraCooldownNumber`** — treat secret aura `**start**` / `**duration**` as `**0**` before comparisons and math in all stock aura `**SetCooldown**` implementations (defense in depth for Cell raid frames and any other caller). Re-apply after pulling upstream Cell if you overwrite `**Cell/**`.

## v1.4.5 — 2026-05-02

- Bumped `**## Version**` to **v1.4.5** and internal `**CUF.version`** to **33**.
- **Slash** (`Core/SlashCommands.lua`): `**/cuf version`** prints TOC version, internal `**CUF.version**`, Cell version, and Midnight yes/no; `**/cuf refresh**` (alias `**repatch**`) calls `**CUF.Compat:RefreshCellMidnightUnitButtonGuidPatches()**` for troubleshooting after group changes; commands normalized with `**strlower**`; `**/cuf resettips**` now works as documented (alias of `**tips**`).
- **API** (`API/Common.lua`): `**GetRevision()`**, `**GetTOCVersion()**`, `**IsMidnightClient()**`, `**GetSafeUnitFullName(unit)**` — stable hooks for snippets and companion addons.

## v1.4.4 — 2026-04-18

- Bumped `**## Version**` to **v1.4.4** and internal `**CUF.version`** to **32**.
- **Policy:** `**Cell/` stays read-only (upstream)** — Midnight work lives in `**Cell_UnitFrames/Util/Compat.lua`** (UTF-8 / `**UpdateTextWidth**`, `**UpdateCustomIndicators**` proxy for secret `**sourceUnit**`, safe unit-button `**OnUpdate**` for secret `**UnitGUID**`). `**RefreshCellMidnightUnitButtonGuidPatches**` after first `**UpdateLayout**`.
- **Compat:** Resolves `**UnitButton_UpdateInRange`** from `**UnitButton_OnTick**` (and DFS by name); patches `**Cell.unitButtons.{party,pet,raid,npc}.units**` because `**F.IterateAllUnitButtons**` skips `**"units"**` (party pet `**3401**` spam).
- **Compat:** Re-patches when `**GetScript("OnUpdate")`** is not our wrapper; `**nups**` heuristic when upvalue names are stripped; `**C_Timer.NewTicker(1)**` retries until token maps fill; `**debug**`-nil guard + `**CUF_Fallback_UnitButtonUpdateInRange**` / `**UpdateCombatIcon**` when `**debug.getupvalue**` is unavailable.
- **Compat:** Wraps `**Cell.funcs.IsPlayer` / `IsPet` / `IsNPC` / `IsVehicle`** so secret GUIDs never hit `**string.find**` (Cell `**ShouldShowPowerText**` path).
- **Names** (`Util/Utils.lua`, `**Widgets/Texts/NameText.lua`**, `**Widgets/Texts/CustomFormats.lua**`): `**Util.SafeUnitFullName**` avoids Cell’s `**F.UnitFullName**` → `**GetUnitName(unit, true)**` on Midnight (Blizzard `**GetUnitName**` can compare a secret realm string when tainted — `**UnitFrame.lua:1088**`). Uses `**GetUnitName(unit, false)**` + safe realm append.

## v1.4.3 — 2026-04-17

- Bumped `**## Version**` to **v1.4.3** and internal `**CUF.version`** to **31**.
- **Compat** (`Util/Compat.lua`): Midnight — wraps `**Cell.iFuncs.UpdateCustomIndicators`** so a secret `**sourceUnit**` is never passed into stock Cell’s `**== "player"**` / `**"pet"**` checks (proxy table omits `**sourceUnit**`). `**castByMe**` is effectively false for those auras; **anyone** / **others** unchanged. No `**Cell/Indicators/Custom.lua`** edits required.
- **Compat**: Midnight — `**string.utf8len` / `string.utf8sub`** shims and `**Cell.funcs.UpdateTextWidth**` wrapper so secret name strings are never indexed by Cell’s UTF-8 helper (`**utf8.lua` / `Utils.lua**` unchanged in `**Cell/**`).
- **Compat**: Midnight — replaces each Cell unit button’s `**OnUpdate`** with a tick that mirrors Cell’s half-second GUID logic but never compares secret `**UnitGUID**` values (`**RaidFrames/UnitButton.lua**` unchanged in `**Cell/**`). `**RefreshCellMidnightUnitButtonGuidPatches**` from `**Core/OnLoad.lua**` after the first `**UpdateLayout**`.

## v1.4.2 — 2026-04-16

- Bumped `**## Version**` to **v1.4.2** and internal `**CUF.version`** to **30**.
- **Cell** (`Indicators/Built-in.lua`) **private auras**: on Midnight **12+**, `C_UnitAuras.AddPrivateAuraAnchor` requires `**isContainer`** — added `**isContainer = false**` (same approach as DBM) to avoid `**bad argument #2**` / `**Current Field: [isContainer]**`. Re-apply after a stock Cell update if the line is overwritten.
- **Compat** (`Util/Compat.lua`): same in `**CUF_PrivateAuras_Impl`** when using the Cell/CUF hook path.

## v1.4.1 — 2026-04-15

- Bumped `**## Version**` to **v1.4.1** and internal `**CUF.version`** to **29** (same fix set as v1.4.0, release date updated).
- **AurasMixin** (`UnitFrames/AurasMixin.lua`): Midnight — `ProcessAura` infers harmful/helpful from `ForEachAura` filter when flags are unreadable; incremental `**UNIT_AURA`** `addedAuras` fall back to `**ParseAllAuras**` when any add is unclassifiable (`None`) or has a secret `spellId` (`F.IsAuraNonSecret`); `**DispelNameNontrivial**` avoids comparing secret `dispelName`; `**QueueAuraUpdate**` runs even while the unit button is hidden so auras refresh after show.
- **Aura icons** (`Widgets/Auras/Auras.lua`): `**CheckFilter`** — if `**personal**` and `**nonPersonal**` are both on (default “any source”) and `**sourceUnit**` is secret (common on hostile **target** in combat), show the aura anyway; `**AuraDataBool`** / `**AuraHarmfulForDispelType**` avoid boolean tests on secret `AuraData` fields; `**SetCooldown**` path does not branch on raw `isHarmful`.
- **Cell** (`RaidFrames/UnitButton.lua`): `**B.SetOrientation`** returns early when bar orientation / rotate flag unchanged — avoids **script ran too long** during `**UpdateLayout`** / `**GROUP_ROSTER_UPDATE**` (many unit buttons × Midnight `StatusBar:SetOrientation`). Re-apply after updating Cell from upstream if you overwrite this file.
- **Cell** (`Indicators/Base.lua`): `**BorderIcon_SetCooldown`** / `**BarIcon_SetCooldown**` — no Lua `**duration == 0**` / threshold math on secret numbers; `**VerticalCooldown_OnUpdate**` / `**ShowCooldown**` guard secret **StatusBar** values. Re-apply after Cell updates if needed.

## v1.4.0 — 2026-04-01

- Superseded by **v1.4.1** (2026-04-02); see **v1.4.1** for the full notes.

## v1.3.0 — 2026-04-01

- Bumped `**## Version`** to **v1.3.0** and internal `**CUF.version`** to **27**.
- **Cell** (`RaidFrames/UnitButton.lua`): Midnight fixes for secret `UnitPowerMax` / power text — `UnitButton_UpdatePowerStates` only clamps when `F.IsValueNonSecret(powerMax)`; `UnitButton_UpdatePowerText` uses `pcall` for `powerMax and power` on Midnight; `UnitButton_UpdatePowerMax` avoids truth-testing secret `powerMax`. (Re-apply after Cell updates if you rely on stock Cell; `Cell_UnitFrames` `debug.setupvalue` shim may not run on all clients.)
- **Highlight** (`Widgets/Misc/Highlight.lua`): `SafeUnitIsUnit` / `SafeUnitExists` / `SafeUnitIsPlayer` (`Util/Utils.lua`) — `ApiBoolToLuaBool` uses `pcall(F.IsValueNonSecret, v)` on Midnight before any `v == nil` / `v == false` check (fixes **secret boolean** compare errors).
- **Cell Targeted Spells** (`Cell/Indicators/TargetedSpells.lua`): Midnight guard — if `spellId` from `UnitCastingInfo` / `UnitChannelInfo` is **secret**, return before `Cell.vars.targetedSpellsList[spellId]` (fixes **table index is secret**). Re-apply after updating Cell from upstream if that file is overwritten.
- **Compat** (`Util/Compat.lua`) **private aura** shim: `RemovePrivateAuraAnchor` / `AddPrivateAuraAnchor` are **blocked in combat** — `pcall` does not hide `ADDON_ACTION_BLOCKED`. Now defers via `**InCombatLockdown()`** + coalesced `**C_Timer**`, and cancels that defer when a new anchor/`SetSize` update is scheduled.

## v1.2.0 — 2026-04-01

- Bumped `**## Version**` to **v1.2.0** and internal `**CUF.version`** to **26** (saved variables, `!CUF:` import prefix, backups).
- No change to gameplay vs v1.1.0; use **stock Cell** — raid-frame mitigations remain in **Cell_UnitFrames** only (`Compat.ApplyCellMidnightRaidFramePatches`, health/power text hooks, etc.; see v1.1.0 notes below).

## v1.1.0 — 2025-03-26

WoW **12 / Midnight** compatibility: secret values, protected UI, and Cell integration shims.

### Bug Fixes (WoW 12 / Midnight)

- **Compat** (`Util/Compat.lua`) — **Cell raid frames without editing Cell**: (1) wrap `Cell.Fire` so `UpdateRequests` for `spellRequest` / `dispelRequest` / full update runs next frame (avoids `ADDON_ACTION_FORBIDDEN` on `RegisterEvent` from options UI). (2) `hooksecurefunc` on `Cell.iFuncs.CreatePrivateAuras` + iterate existing buttons: deferred `UpdatePrivateAuraAnchor` with `pcall` + retry for `RemovePrivateAuraAnchor` / `AddPrivateAuraAnchor` (`ADDON_ACTION_BLOCKED`). (3) optional `debug.setupvalue` on `Cell.bFuncs.UpdatePowerText`’s `UnitButton_UpdatePowerStates` upvalue with a secret-safe implementation (if `debug` APIs are available).
- **Health bar**: when HP is secret, skip smooth-bar mixin (use native `SetValue` / `SetMinMaxValues`) and use **class-colored** bar instead of flat gray.
- **Power bar**: same smooth-vs-native handling when power or max is secret.
- **Name text**: secret `UnitName` → fallback `__unitName`; `UpdateTextWidth` shows secret text as-is (no UTF-8 trim). `FormatName` / `ShortenString` / `GetTranslitCellNickname` pass through secret strings; `GetUnitName` / `GetUnitSubgroup` avoid comparing secret realm names to `""`.
- **Custom Text tags** (`CustomFormats.lua`): all health/power/deficit/absorb/mana tags guard **secret** `UnitHealth` / `UnitPower` / absorbs before `== 0`, subtraction, or `%`; tag compiler never compares tag output to `""` when the value is secret. `FormatText` / `FormatNumber` / percent helpers delegate to `SecretAbbrevNumber` or skip math on secrets.
- **Level text** / **class bar** / **alt power bar**: no Lua comparisons or division on secret levels or power.
- **ColorWrap**: skips wrapping secret strings (no `string.format` on tainted text).
- **Name text**: `UpdateName` no longer compares a secret nickname to `""`.
- **Cast bar**: spell label uses `CastBarPickSpellLabel` (Midnight-safe) instead of `displayName ~= ""`.
- **Resting icon**: `hideAtMaxLevel` skips Lua comparisons when `UnitEffectiveLevel` is secret.
- **Power text**: always calls `SetValue` after non-secret checks so **0 power** (e.g. empty mana) still displays.
- **LibDispel** `GetDispelType`: treats `issecretvalue(dispelName)` like unknown (no string compares).
- **Unit frame tick** (`OnLoad.lua`): `UnitGUID` / cached GUID compares use `pcall` or first-seen init when GUID is secret; `**displayedGuid` vs `__displayedGuid` and `guid` vs `__unitGuid`** use `pcall` on Midnight when either side may be secret (if compare errors, treat as changed); cached player name accepts secret `GetUnitNameWithServer` without comparing to `UNKNOWN`.
- **Aura icons** (`Auras.lua`): `CheckFilter` / whitelist / raid debuff keys skip secret `spellId`; duration filters use `F.IsValueNonSecret`; refresh animation math guarded; sort by `expirationTime` only when both comparable; `SetCooldown` start time avoids secret subtraction; post-hook skips custom duration `OnUpdate` when `start`/`duration` is secret.
- **Totems**: show slot when `GetTotemInfo` duration is secret (cannot use `duration > 0` in Lua). `haveTotem` secret boolean: no `== nil` / `and` on it — use `pcall` for nil check and for `haveTotem and durationShowsTotem`, fallback on Midnight when combine fails. `**SetCooldown`**: Cell `BorderIcon_SetCooldown` does `duration == 0` — wrap in `pcall` on Midnight; on failure call with `0, 0` so the icon still shows without error.
- **AurasMixin** `ProcessAura`: `AuraBoolSafe` + `pcall` pattern for `isNameplateOnly` / `isHarmful` / `isHelpful`; `stealableChanged` uses `AuraBoolSafe(isDispellable)` on Midnight.
- **Cast bar**: `Cell = CUF.Cell`; reject cast when `startTime`/`endTime` (or empower hold) is secret; early exit when `startTime`/`endTime` is `nil` (no `/1000` on nil); empower vs channel uses `numStages ~= nil and F.IsValueNonSecret(numStages)` before `> 0` (`IsValueNonSecret(nil)` is true — avoids compare-with-nil); empower `hold` uses `(hold or 0)` when nil; `CastBarIdsMatch` uses `pcall` for `castID`/`spellID` equality on Midnight.
- **Class bar runes**: skip `GetRuneCooldown` math when `start`/`duration` is secret.
- **Aura filters**: `sourceUnit` compared to `"player"` / `"npc"` only if not `F.IsSecretValue`.
- **Class color** (`GetUnitClassColor`): `UnitSelectionType` branches only if `F.IsValueNonSecret(selectionType)`.
- **LibDispel**: `enrage` / `bleed` / `notype` table lookups skipped when `spellID` is secret.
- `**Util.UnitIsPlayerForSpecEvents`**: use for `PLAYER_SPECIALIZATION_CHANGED` when `UnitGUID` may be secret; **Power text** / **Power bar** `Enable` updated.
- **Power bar**: `powerMax < 0` clamp and `hideIfEmpty` / `hideIfFull` only when values are non-secret (no `==` on secret power/max).
- **Classification tags**: `GetUnitClassification` / `GetUnitClassificationIcon` avoid `L[]` / `typeIcon[]` on secret `UnitClassification`.
- **Highlight** target ring: `CUF.Util.SafeUnitIsUnit` (replaces raw `UnitIsUnit`).
- `**Util.SafeUnitExists` / `Util.SafeUnitIsUnit` / `Util.SafeUnitIsPlayer`**: `pcall` wrappers for `UnitExists` / `UnitIsUnit` / `UnitIsPlayer`.
- `**Util.GetPowerFilterClassAndRole**`: power bar / power text filters no longer call `F.IsPlayer` / `IsPet` / … on **secret** `UnitGUID`; falls back to `UnitPlayerControlled` / class tokens.
- **CustomFormats** alt-mana tags: skip when `UnitPowerType` is secret (no `== Mana` compare). `**classification:icon`**: `SafeUnitIsPlayer`.
- **Name text** / **OnLoad** name cache: `SafeUnitIsPlayer` instead of raw `UnitIsPlayer`.
- `**GetUnitClassColor`**: first branch uses `SafeUnitIsPlayer`. `**UnitIsPlayerForSpecEvents**`: secret-GUID path uses `SafeUnitIsPlayer`.
- **Resting icon**: when `UnitEffectiveLevel` is secret, do not compare to `maxLevel` or event levels; keep icon visible path safe.
- **Dispels**: `UnitIsFriend` / `UnitCanAttack` wrapped in `pcall` on Midnight (friend/hostile branch).
- **Fader**: fade-in checks use `SafeUnitExists` for `"target"` and `unit .. "target"`.
- **EventMixin** (arena/boss unit workaround): `SafeUnitExists` instead of raw `UnitExists`.
- **Class bar** `UpdatePower`: `SafeUnitIsUnit(unit, "player")` for power updates.
- **Health/power text (Midnight)**: `Util.SecretAbbrevNumber` (`AbbreviateNumbers`, secret-safe) + layout per **every** Health Text format (absorbs, merged, deficit-style, absorbs-only, etc.). True `%` / merged sums still can’t be computed in Lua on secrets — those modes show abbreviated **cur / max** (or `cur | cur/max`) instead. Power: abbrev current vs **cur / max** by format. Custom tags use `pcall`. Power **Custom** calls `SetPower_Custom(self)`.
- Cast/power bars: prefer `StatusBar:SetReverseFill`; else `Enum.StatusBarFillStyle` (Midnight drops `UIStatusBarFillStyle` / string fill styles).
- Help tips: own pool + `Acknowledge` / `IsShowing` no longer call `HelpTip` with wrong `self` (fixes pool release errors).
- Shield / health bar / health text / **power text** / **heal absorb** / **heal prediction**: skip arithmetic when API returns secret values; menu previews use fixed demo percents (no `UnitHealth` in preview).
- Cell: health threshold preview tolerates missing `Cell.vars.healthThresholds`.
- **Compat** (`Util/Compat.lua`): Midnight workaround for **Cell raid indicator health / power text** (no Cell core edits): `hooksecurefunc` on `CreateHealthText` / `CreatePowerText` + `IterateAllUnitButtons`. **Health**: wraps `SetValue` / `SetFont` (secret HP / width). **Power**: wraps `SetFormat` so after Cell assigns `SetPower_*`, `SetValue` is wrapped; secret `current`/`max` uses `AbbreviateNumbers` + safe `SetWidth`; `**SetFont`** uses shared safe `SetSize` path.
- **Compat**: `**CheckThresholdMidnight`** stub on `healthThresholds` (Cell calls it but does not ship the method — uses `GetCurrentHealthPercent` + `CheckThreshold` when non-secret, else `Hide`). **Shield bar** indicator: wraps `SetValue` when `percent`/absorb is secret (full bar width fallback, no `>=` / `*` on secrets).

