---@class CUF
local CUF = select(2, ...)

---@class CUF.API
local API = CUF.API

--- Returns a frame by either its unit name or frame name.
---
--- This function searches for the frame using the given unit name (e.g., "player")
--- or the full frame name (e.g., "CUF_Player"). If no valid frame is found, it returns `nil`.
---
--- Example usage:
--- ```
--- local frame = API:GetUnitFrame("player")
--- local frame = API:GetUnitFrame("CUF_Player")
--- ```
---@param name string Unit or frame name
---@return CUFUnitButton? unitFrame corresponding unit frame or nil if not found
---@return string? lowerCaseUnitName lower case unit name
function API:GetUnitFrame(name)
    if not API:ValidateParms("GetUnitFrame", { { name, "string", "name" } }) then return end

    local unitFrame = CUF.unitButtons[name]
    if not unitFrame then
        unitFrame = _G[name]
        if not unitFrame then
            CUF:Warn("Cannot find valid unit frame for '" .. name .. "'.")
            return
        end
    end

    return unitFrame, unitFrame._baseUnit
end

--- Returns all unit frames as an indexed table.
---
--- This function retrieves all unit frames and returns them in a table where the keys
--- are unit names and the values are the corresponding unit frames.
---
--- Example usage:
--- ```
--- local frames = API:GetAllUnitFrames()
--- ```
--- @return table<string, CUFUnitButton> unitFrames table mapping unit names to their respective frames
function API:GetAllUnitFrames()
    return CUF.unitButtons
end

--- Saved-variables migration / changelog revision (**`CUF.version`** in **`Core/Init.lua`**).
---@return number
function API:GetRevision()
    return CUF.version
end

--- **`## Version`** from the addon TOC (e.g. **`v1.5.0`**), or **`nil`** if metadata is unavailable.
---@return string|nil
function API:GetTOCVersion()
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        return C_AddOns.GetAddOnMetadata("Cell_UnitFrames", "Version")
    end
    return nil
end

--- WoW **Midnight** path Cell exposes (**`Cell.isMidnight`**).
---@return boolean
function API:IsMidnightClient()
    return CUF.Cell and CUF.Cell.isMidnight == true
end

--- Player full name with realm when safe on Midnight (delegates to **`CUF.Util.SafeUnitFullName`**).
---@param unit UnitToken?
---@return string|nil
function API:GetSafeUnitFullName(unit)
    if not API:ValidateParms("GetSafeUnitFullName", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitFullName(unit)
end

--- Midnight-safe numeric check for bars / math (rejects **`nil`** and secret values).
---@param n any
---@return boolean
function API:IsSafeNumber(n)
    return CUF.Util.IsSafeNumber(n)
end

--- Midnight-safe **`UnitAffectingCombat`** (no boolean test on secret return values).
---@param unit UnitToken?
---@return boolean
function API:SafeUnitAffectingCombat(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitAffectingCombat", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitAffectingCombat(unit)
end

--- Priority status label (Ghost > Dead > Offline > AFK > DND), Midnight-safe.
---@param unit UnitToken?
---@return string|nil
function API:GetUnitStatusText(unit)
    if unit ~= nil and not API:ValidateParms("GetUnitStatusText", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.GetUnitStatusText(unit)
end

--- Midnight-safe threat status (`0`–`3`), or **`nil`** when unavailable / secret.
---@param unit UnitToken?
---@param mobUnit UnitToken?
---@return number|nil
function API:SafeUnitThreatSituation(unit, mobUnit)
    if unit ~= nil and not API:ValidateParms("SafeUnitThreatSituation", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitThreatSituation(unit, mobUnit)
end

--- Midnight-safe incoming resurrection check.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitHasIncomingResurrection(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHasIncomingResurrection", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitHasIncomingResurrection(unit)
end

--- Localized class name and file token. Nil when unavailable / secret.
---@param unit UnitToken?
---@return string? className
---@return string? classFile
function API:SafeUnitClass(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitClass", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitClass(unit)
end

--- Incoming raid/group summon: `"pending"` / `"accepted"` / `"declined"`, or **`nil`**.
---@param unit UnitToken?
---@return "pending"|"accepted"|"declined"|nil
function API:SafeIncomingSummonKind(unit)
    if unit ~= nil and not API:ValidateParms("SafeIncomingSummonKind", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeIncomingSummonKind(unit)
end

--- Player spec name and icon. Nil for other units.
---@param unit UnitToken?
---@return string? specName
---@return number|string|nil specIcon
function API:SafeUnitSpec(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitSpec", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitSpec(unit)
end

---@param unit UnitToken?
---@return number|nil
function API:SafeUnitIncomingHeals(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIncomingHeals", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitIncomingHeals(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitRace(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitRace", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitRace(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitGuild(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitGuild", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitGuild(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitRealm(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitRealm", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitRealm(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitPlus(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitPlus", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitPlus(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitCreatureType(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitCreatureType", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitCreatureType(unit)
end

---@param unit UnitToken?
---@return number|nil
function API:SafeUnitReaction(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitReaction", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitReaction(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitReactionText(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitReactionText", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitReactionText(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitTitle(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitTitle", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitTitle(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitSmartLevel(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitSmartLevel", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitSmartLevel(unit)
end

---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsSoftTarget(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsSoftTarget", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsSoftTarget(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitSex(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitSex", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitSex(unit)
end

---@param unit UnitToken?
---@return number|nil
function API:SafeUnitThreatPercent(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitThreatPercent", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitThreatPercent(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitSmartClass(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitSmartClass", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitSmartClass(unit)
end

---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsTapDenied(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsTapDenied", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsTapDenied(unit)
end

---@param unit UnitToken?
---@return number|nil
function API:SafeUnitSpeedPercent(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitSpeedPercent", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitSpeedPercent(unit)
end

---@param unit UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function API:SafeUnitDifficultyColor(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitDifficultyColor", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitDifficultyColor(unit)
end

---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsMouseover(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsMouseover", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsMouseover(unit)
end

---@param unit UnitToken?
---@return boolean
function API:SafeUnitHasAggro(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHasAggro", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitHasAggro(unit)
end

---@param unit UnitToken?
---@return number|nil
function API:SafeUnitHealthPercent(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHealthPercent", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitHealthPercent(unit)
end

---@param unit UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function API:SafeUnitHealthColor(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHealthColor", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitHealthColor(unit)
end

---@param unit UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function API:SafeUnitPowerColor(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitPowerColor", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitPowerColor(unit)
end

---@param unit UnitToken?
---@return number|nil current
---@return number|nil maxPower
function API:SafeUnitAlternatePower(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitAlternatePower", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitAlternatePower(unit)
end

---@param unit UnitToken?
---@return number|nil
function API:SafeUnitAlternatePowerPercent(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitAlternatePowerPercent", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitAlternatePowerPercent(unit)
end

---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsTargetingPlayer(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsTargetingPlayer", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsTargetingPlayer(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitPowerName(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitPowerName", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitPowerName(unit)
end

---@param unit UnitToken?
---@return string?
function API:SafeUnitAlternatePowerName(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitAlternatePowerName", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitAlternatePowerName(unit)
end

--- Total absorb shield on the unit, or nil when there is none.
---@param unit UnitToken?
---@return number?
function API:SafeUnitTotalAbsorbs(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitTotalAbsorbs", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitTotalAbsorbs(unit)
end

--- True when the unit has a positive absorb shield.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitHasAbsorb(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHasAbsorb", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitHasAbsorb(unit)
end

--- Creature family, or nil for players and unavailable values.
---@param unit UnitToken?
---@return string?
function API:SafeUnitCreatureFamily(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitCreatureFamily", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitCreatureFamily(unit)
end

--- Rested XP for the player unit, or nil otherwise.
---@param unit UnitToken?
---@return number?
function API:SafeUnitRestedXP(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitRestedXP", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitRestedXP(unit)
end

--- Rested XP as a percent of one level.
---@param unit UnitToken?
---@return number?
function API:SafeUnitRestedPercent(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitRestedPercent", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitRestedPercent(unit)
end

--- Current stagger pool, or nil when the unit has none.
---@param unit UnitToken?
---@return number?
function API:SafeUnitStagger(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitStagger", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitStagger(unit)
end

--- True when the unit has a positive stagger pool.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitHasStagger(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHasStagger", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitHasStagger(unit)
end

--- Stagger as a percent of max health.
---@param unit UnitToken?
---@return number?
function API:SafeUnitStaggerPercent(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitStaggerPercent", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitStaggerPercent(unit)
end

--- True when the unit is charmed.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsCharmed(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsCharmed", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsCharmed(unit)
end

--- True when the unit is possessed.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsPossessed(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsPossessed", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsPossessed(unit)
end

--- True when a player controls the unit.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitPlayerControlled(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitPlayerControlled", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitPlayerControlled(unit)
end

--- True when the unit is feigning death.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsFeignDeath(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsFeignDeath", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsFeignDeath(unit)
end

--- True, false, or nil when visibility is unavailable.
---@param unit UnitToken?
---@return boolean|nil
function API:SafeUnitIsVisible(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsVisible", { { unit, "string", "unit" } }) then
        return
    end
    return CUF.Util.SafeUnitIsVisible(unit)
end

--- True when the unit is on a taxi.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitOnTaxi(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitOnTaxi", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitOnTaxi(unit)
end

--- True when the unit is hostile to the player.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsEnemy(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsEnemy", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsEnemy(unit)
end

--- True when the unit is a hostile player.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsEnemyPlayer(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsEnemyPlayer", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsEnemyPlayer(unit)
end

--- True when the player can attack the unit.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitCanAttack(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitCanAttack", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitCanAttack(unit)
end

--- True when the player can assist the unit.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitCanAssist(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitCanAssist", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitCanAssist(unit)
end

--- Alive and at or below a health percent.
---@param unit UnitToken?
---@param threshold number
---@return boolean
function API:SafeUnitIsHealthAtMost(unit, threshold)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsHealthAtMost", { { unit, "string", "unit" } }) then
        return false
    end
    if type(threshold) ~= "number" then
        return false
    end
    return CUF.Util.SafeUnitIsHealthAtMost(unit, threshold)
end

--- Alive and at or below 35% health.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsLowHealth(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsLowHealth", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsLowHealth(unit)
end

--- Alive and at or below 20% health.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsExecuteHealth(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsExecuteHealth", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsExecuteHealth(unit)
end

--- Alive and at or below 10% health.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsDying(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsDying", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsDying(unit)
end

--- Current and max mana, or nil when unavailable.
---@param unit UnitToken?
---@return number|nil current
---@return number|nil maxMana
function API:SafeUnitMana(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitMana", { { unit, "string", "unit" } }) then
        return nil, nil
    end
    return CUF.Util.SafeUnitMana(unit)
end

--- Mana percent, or nil when unavailable.
---@param unit UnitToken?
---@return number|nil
function API:SafeUnitManaPercent(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitManaPercent", { { unit, "string", "unit" } }) then
        return nil
    end
    return CUF.Util.SafeUnitManaPercent(unit)
end

--- Living mana user at or below 20% mana.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsLowMana(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsLowMana", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsLowMana(unit)
end

--- Living mana user with no mana left.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsOutOfMana(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsOutOfMana", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsOutOfMana(unit)
end

--- Mana color from full blue to empty red.
---@param unit UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function API:SafeUnitManaColor(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitManaColor", { { unit, "string", "unit" } }) then
        return nil
    end
    return CUF.Util.SafeUnitManaColor(unit)
end

--- True when the unit is friendly to the player.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsFriend(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsFriend", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsFriend(unit)
end

--- True for a friendly player other than yourself.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsFriendlyPlayer(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsFriendlyPlayer", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsFriendlyPlayer(unit)
end

--- True when another unit is in your party.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitInParty(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitInParty", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitInParty(unit)
end

--- True when another unit is in your raid.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitInRaid(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitInRaid", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitInRaid(unit)
end

--- True while a cast or channel is known to be interruptible.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsInterruptibleCast(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsInterruptibleCast", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsInterruptibleCast(unit)
end

--- True while a cast or channel is known to be uninterruptible.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsUninterruptibleCast(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsUninterruptibleCast", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsUninterruptibleCast(unit)
end

--- True while the unit is empowering a spell.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsEmpowering(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsEmpowering", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsEmpowering(unit)
end

--- True while the unit is insecurely tanking (threat status 2).
---@param unit UnitToken?
---@return boolean
function API:SafeUnitHasInsecureThreat(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHasInsecureThreat", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitHasInsecureThreat(unit)
end

--- True while the unit is overtaking the tank (threat status 1).
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsOvertaking(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsOvertaking", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsOvertaking(unit)
end

--- True while scaled threat is at least 90% and the unit is not securely tanking.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsPullingThreat(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsPullingThreat", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsPullingThreat(unit)
end

--- True while you are stealthed.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsStealthed(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsStealthed", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsStealthed(unit)
end

--- True while you are flying.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsFlying(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsFlying", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsFlying(unit)
end

--- True while you are swimming.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsSwimming(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsSwimming", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsSwimming(unit)
end

--- True while you are mounted.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsMounted(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsMounted", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsMounted(unit)
end

--- True while you are indoors.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsIndoors(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsIndoors", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsIndoors(unit)
end

--- True while you are outdoors.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsOutdoors(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsOutdoors", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsOutdoors(unit)
end

--- Active loss-of-control type for you, or nil.
---@param unit UnitToken?
---@return string|nil
function API:SafeUnitLossOfControl(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitLossOfControl", { { unit, "string", "unit" } }) then
        return nil
    end
    return CUF.Util.SafeUnitLossOfControl(unit)
end

--- True while you have any loss of control.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitHasLossOfControl(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitHasLossOfControl", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitHasLossOfControl(unit)
end

--- True when your loss-of-control type contains the given plain text.
---@param unit UnitToken?
---@param needle string
---@return boolean
function API:SafeUnitLossOfControlHas(unit, needle)
    if unit ~= nil and not API:ValidateParms("SafeUnitLossOfControlHas", { { unit, "string", "unit" } }) then
        return false
    end
    if type(needle) ~= "string" then
        return false
    end
    return CUF.Util.SafeUnitLossOfControlHas(unit, needle)
end

--- True when the unit is in your guild.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitInMyGuild(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitInMyGuild", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitInMyGuild(unit)
end

--- True for another unit in your guild.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsGuildmate(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsGuildmate", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsGuildmate(unit)
end

--- True while you are in a guild.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsInGuild(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsInGuild", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsInGuild(unit)
end

--- True while you lead your guild.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsGuildLeader(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsGuildLeader", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsGuildLeader(unit)
end

--- True when the unit is in a party other than yours.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitInOtherParty(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitInOtherParty", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitInOtherParty(unit)
end

--- True while you are in a party or raid.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsGrouped(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsGrouped", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsGrouped(unit)
end

--- True while you are not in a party or raid.
---@param unit UnitToken?
---@return boolean
function API:SafeUnitIsSolo(unit)
    if unit ~= nil and not API:ValidateParms("SafeUnitIsSolo", { { unit, "string", "unit" } }) then
        return false
    end
    return CUF.Util.SafeUnitIsSolo(unit)
end

------------------------------------------------------------
-- MARK: Validation
-- Private functions that the user should not call directly.
------------------------------------------------------------

---@param point FramePoint
---@return true|string
local function IsValidPoint(point)
    local isValidPoint = type(point) == "string" and
        (point == "TOPLEFT"
            or point == "TOPRIGHT"
            or point == "BOTTOMLEFT"
            or point == "BOTTOMRIGHT"
            or point == "CENTER"
            or point == "TOP"
            or point == "BOTTOM"
            or point == "LEFT"
            or point == "RIGHT")

    if not isValidPoint then
        return "FramePoint"
    end

    return isValidPoint
end

---@param frame Frame
---@return true|string
local function IsValidFrame(frame)
    local isValidFrame = type(frame) == "table" and
        frame.GetName ~= nil

    if not isValidFrame then
        return "Frame"
    end

    return isValidFrame
end

--- Validates the types of the given parameters.
---@param functionName string The name of the function being called.
---@param params table A table of parameters to check, with each entry being {value, expectedType, paramName}.
---@return boolean isValid all types are valid.
function API:ValidateParms(functionName, params)
    local errorMsg

    for _, param in ipairs(params) do
        local value, expectedType, paramName = unpack(param)
        local maybeErr

        if type(value) == "nil" then
            maybeErr = string.format("Missing param '%s'.", paramName)
        elseif type(expectedType) == "function" then
            local isValid = expectedType(value)
            if type(isValid) == "string" then
                maybeErr = string.format("Invalid type for param '%s'. Expected type '%s'.",
                    paramName,
                    isValid)
            end
        elseif expectedType == "Frame" then
            local isValid = IsValidFrame(value)
            if type(isValid) == "string" then
                maybeErr = string.format("Invalid type for param '%s'. Expected type '%s'.",
                    paramName,
                    isValid)
            end
        elseif expectedType == "FramePoint" then
            local isValid = IsValidPoint(value)
            if type(isValid) == "string" then
                maybeErr = string.format("Invalid type for param '%s'. Expected type '%s'.",
                    paramName,
                    isValid)
            end
        elseif type(value) ~= expectedType then
            maybeErr = string.format("Invalid type for param '%s'. Expected type '%s', got '%s'.",
                paramName,
                expectedType,
                type(value))
        end

        if type(maybeErr) == "string" then
            if not errorMsg then
                errorMsg = maybeErr
            else
                errorMsg = errorMsg .. "\n" .. maybeErr
            end
        end
    end

    if errorMsg then
        CUF:Warn("Error in API function '" .. functionName .. "'" .. ":\n" .. errorMsg)
        return false
    end

    return true
end
