---@class CUF
local CUF = select(2, ...)

local Cell = CUF.Cell

---@class CUF.Compat
local Compat = CUF.Compat

--- `!Cell` fork ships Midnight range/dispel fixes in core — skip overlapping shims.
local function IsCellCufFork()
    return Cell and Cell.vars and Cell.vars.cufForkVersion ~= nil
end

local dummyAnchors = {}

-------------------------------------------------
-- Cell raid indicator health text (Midnight secret HP)
-- Cell core `HealthText_SetValue` compares `maxHealth == 0` before checking secret values;
-- that errors when not `IsAuraRestricted` (e.g. pet). We wrap `SetValue` from our addon.
-- `HealthText_SetFont` / `PowerText_SetFont` end with `SetSize(GetStringWidth(), size)` — width can be secret.
-- Power text `SetPower_*` compares secret `current` to 0 / max in `hideIfEmptyOrFull`.
-- `healthThresholds:CheckThresholdMidnight` is called from Cell UnitButton but not defined in Built-in (beta gap).
-- Indicator shield bar `SetValue` compares/multiplies secret absorb `percent`.
-------------------------------------------------

local patchedHealthTextFrames = {}
local patchedPowerTextFrames = {}
local patchedHealthThresholdsFrames = {}
local patchedShieldBarFrames = {}

--- Mirrors Cell indicator `*Text_SetFont` but never passes secret values to `SetSize`.
---@param self Frame
---@param font string
---@param size number
---@param outline string
---@param shadow boolean
---@param F CellFuncs
local function SafeCellIndicatorTextSetFont(self, font, size, outline, shadow, F)
    font = F.GetFont(font)

    local flags
    if outline == "None" then
        flags = ""
    elseif outline == "Outline" then
        flags = "OUTLINE"
    else
        flags = "OUTLINE,MONOCHROME"
    end

    self.text:SetFont(font, size, flags)

    if shadow then
        self.text:SetShadowOffset(1, -1)
        self.text:SetShadowColor(0, 0, 0, 1)
    else
        self.text:SetShadowOffset(0, 0)
        self.text:SetShadowColor(0, 0, 0, 0)
    end

    local w = self.text:GetStringWidth()
    if w and F.IsValueNonSecret(w) and size ~= nil and F.IsValueNonSecret(size) then
        self:SetSize(w, size)
    elseif size ~= nil and F.IsValueNonSecret(size) then
        self:SetHeight(size)
    end
end

---@param healthText Frame
local function WrapCellIndicatorHealthTextSetFont(healthText)
    local orig = healthText.SetFont
    if type(orig) ~= "function" or healthText.__CUF_setFontWrapped then return end
    healthText.__CUF_setFontWrapped = true

    healthText.SetFont = function(self, font, size, outline, shadow)
        if not Cell.isMidnight then
            return orig(self, font, size, outline, shadow)
        end
        local F = Cell.funcs
        if not F.IsValueNonSecret then
            return orig(self, font, size, outline, shadow)
        end
        return SafeCellIndicatorTextSetFont(self, font, size, outline, shadow, F)
    end
end

---@param healthText Frame
local function WrapCellIndicatorHealthTextSetValue(healthText)
    if not healthText or patchedHealthTextFrames[healthText] then return end
    local orig = healthText.SetValue
    if type(orig) ~= "function" then return end

    healthText.SetValue = function(self, health, maxHealth, shields, healAbsorbs)
        if not Cell.isMidnight then
            return orig(self, health, maxHealth, shields, healAbsorbs)
        end
        local F = Cell.funcs
        if not F.IsValueNonSecret then
            return orig(self, health, maxHealth, shields, healAbsorbs)
        end
        local numsOk = (health == nil or F.IsValueNonSecret(health))
            and (maxHealth == nil or F.IsValueNonSecret(maxHealth))
            and (shields == nil or F.IsValueNonSecret(shields))
            and (healAbsorbs == nil or F.IsValueNonSecret(healAbsorbs))
        local auraRestricted = F.IsAuraRestricted and F.IsAuraRestricted()
        if auraRestricted or not numsOk then
            local healthStr = AbbreviateNumbers and AbbreviateNumbers(health) or tostring(health)
            self.text:SetText(healthStr)
            -- GetStringWidth() can be a secret on Midnight; SetWidth rejects secret args.
            local w = self.text:GetStringWidth()
            if w and F.IsValueNonSecret(w) then
                self:SetWidth(w)
            end
            return
        end
        return orig(self, health, maxHealth, shields, healAbsorbs)
    end

    WrapCellIndicatorHealthTextSetFont(healthText)

    patchedHealthTextFrames[healthText] = true
end

--- Cell `SetPower_*` uses `current == 0 or current == max`; `SetFormat` replaces `SetValue` — must re-wrap after each format.
---@param powerText Frame
local function InstallCellPowerTextSetValueWrapper(powerText)
    local inner = powerText.SetValue
    if type(inner) ~= "function" then return end

    powerText.SetValue = function(self, current, max)
        if not Cell.isMidnight then
            return inner(self, current, max)
        end
        local F = Cell.funcs
        if not F.IsValueNonSecret then
            return inner(self, current, max)
        end
        local curOk = current == nil or F.IsValueNonSecret(current)
        local maxOk = max == nil or F.IsValueNonSecret(max)
        if curOk and maxOk then
            return inner(self, current, max)
        end
        local s = AbbreviateNumbers and AbbreviateNumbers(current) or tostring(current)
        self.text:SetText(s)
        local w = self.text:GetStringWidth()
        if w and F.IsValueNonSecret(w) then
            self:SetWidth(w)
        end
        self:Show()
    end
end

---@param powerText Frame
local function PatchCellIndicatorPowerText(powerText)
    if not powerText or patchedPowerTextFrames[powerText] then return end

    local origSetFormat = powerText.SetFormat
    if type(origSetFormat) == "function" then
        powerText.SetFormat = function(self, format)
            origSetFormat(self, format)
            InstallCellPowerTextSetValueWrapper(self)
        end
    end

    InstallCellPowerTextSetValueWrapper(powerText)

    local origSetFont = powerText.SetFont
    if type(origSetFont) == "function" and not powerText.__CUF_powerSetFontWrapped then
        powerText.__CUF_powerSetFontWrapped = true
        powerText.SetFont = function(self, font, size, outline, shadow)
            if not Cell.isMidnight then
                return origSetFont(self, font, size, outline, shadow)
            end
            local F = Cell.funcs
            if not F.IsValueNonSecret then
                return origSetFont(self, font, size, outline, shadow)
            end
            return SafeCellIndicatorTextSetFont(self, font, size, outline, shadow, F)
        end
    end

    patchedPowerTextFrames[powerText] = true
end

local function PatchAllCellUnitButtonHealthTexts()
    if not Cell.funcs or not Cell.funcs.IterateAllUnitButtons then return end
    Cell.funcs.IterateAllUnitButtons(function(button)
        if button.indicators and button.indicators.healthText then
            WrapCellIndicatorHealthTextSetValue(button.indicators.healthText)
        end
    end)
end

local function PatchAllCellUnitButtonPowerTexts()
    if not Cell.funcs or not Cell.funcs.IterateAllUnitButtons then return end
    Cell.funcs.IterateAllUnitButtons(function(button)
        if button.indicators and button.indicators.powerText then
            PatchCellIndicatorPowerText(button.indicators.powerText)
        end
    end)
end

-- Cell `UnitButton.lua` calls `healthThresholds:CheckThresholdMidnight(calc)` but Built-in.lua never defines it (beta gap).
---@param ht Frame
local function PatchCellHealthThresholdsMidnight(ht)
    if not ht or patchedHealthThresholdsFrames[ht] then return end
    if type(ht.CheckThresholdMidnight) == "function" then
        patchedHealthThresholdsFrames[ht] = true
        return
    end
    function ht:CheckThresholdMidnight(calc)
        local F = Cell.funcs
        if not calc then
            self:Hide()
            return
        end
        local pct = calc.GetCurrentHealthPercent and calc:GetCurrentHealthPercent()
        if pct and F.IsValueNonSecret(pct) and self.CheckThreshold then
            self:CheckThreshold(pct)
        else
            self:Hide()
        end
    end
    patchedHealthThresholdsFrames[ht] = true
end

-- `ShieldBar_SetHorizontalValue` does `percent >= 1` and `maxWidth * percent`; `percent` can be secret (absorb amount on Midnight).
---@param bar Frame
local function PatchCellIndicatorShieldBar(bar)
    if not bar or patchedShieldBarFrames[bar] then return end
    local orig = bar.SetValue
    if type(orig) ~= "function" then return end

    bar.SetValue = function(self, percent)
        if not Cell.isMidnight then
            return orig(self, percent)
        end
        local F = Cell.funcs
        if not F.IsValueNonSecret then
            return orig(self, percent)
        end
        if percent == nil or F.IsValueNonSecret(percent) then
            return orig(self, percent)
        end
        local maxW = self.parentHealthBar and self.parentHealthBar:GetWidth()
        if maxW and F.IsValueNonSecret(maxW) then
            self:SetWidth(math.max(maxW, 3))
        else
            self:SetWidth(3)
        end
    end
    patchedShieldBarFrames[bar] = true
end

local function PatchAllCellUnitButtonThresholdsAndShield()
    if not Cell.funcs or not Cell.funcs.IterateAllUnitButtons then return end
    Cell.funcs.IterateAllUnitButtons(function(button)
        if not button.indicators then return end
        if button.indicators.healthThresholds then
            PatchCellHealthThresholdsMidnight(button.indicators.healthThresholds)
        end
        if button.indicators.shieldBar then
            PatchCellIndicatorShieldBar(button.indicators.shieldBar)
        end
    end)
end

-------------------------------------------------
-- Cell raid frames (Midnight) — no Cell file edits: hooks + debug.upvalue
-------------------------------------------------

local function CUF_PrivateAuras_Impl(self, unit)
    -- WoW 12+: RemovePrivateAuraAnchor / AddPrivateAuraAnchor are protected in combat.
    -- `pcall` does not suppress ADDON_ACTION_BLOCKED — never call while InCombatLockdown().
    if InCombatLockdown() then
        if self._cufPrivateAuraCombatTimer then
            self._cufPrivateAuraCombatTimer:Cancel()
            self._cufPrivateAuraCombatTimer = nil
        end
        self._cufPrivateAuraCombatTimer = C_Timer.NewTimer(0.25, function()
            self._cufPrivateAuraCombatTimer = nil
            CUF_PrivateAuras_Impl(self, self._cufPrivateAuraPendingUnit)
        end)
        return
    end

    if self.auraAnchorID then
        C_UnitAuras.RemovePrivateAuraAnchor(self.auraAnchorID)
        self.unit = nil
        self.auraAnchorID = nil
    end
    if not unit then
        return
    end
    local _showCountdownFrame, _showCountdownNumbers = true, false
    if type(self.showCountdownFrame) == "boolean" then
        _showCountdownFrame = self.showCountdownFrame
    end
    if type(self.showCountdownNumbers) == "boolean" then
        _showCountdownNumbers = self.showCountdownNumbers
    end
    local anchorId = C_UnitAuras.AddPrivateAuraAnchor({
        unitToken = unit,
        auraIndex = 1,
        parent = self,
        showCountdownFrame = _showCountdownFrame,
        isContainer = false,
        showCountdownNumbers = _showCountdownNumbers,
        iconInfo = {
            iconWidth = self:GetWidth(),
            iconHeight = self:GetHeight(),
            iconAnchor = {
                point = "CENTER",
                relativeTo = self,
                relativePoint = "CENTER",
                offsetX = 0,
                offsetY = 0,
            },
        },
    })
    if anchorId then
        self.unit = unit
        self.auraAnchorID = anchorId
    end
end

local function CUF_PrivateAuras_Schedule(self, unit)
    if self._cufPrivateAuraTimer then
        self._cufPrivateAuraTimer:Cancel()
        self._cufPrivateAuraTimer = nil
    end
    if self._cufPrivateAuraCombatTimer then
        self._cufPrivateAuraCombatTimer:Cancel()
        self._cufPrivateAuraCombatTimer = nil
    end
    self._cufPrivateAuraPendingUnit = unit
    self._cufPrivateAuraTimer = C_Timer.NewTimer(0, function()
        self._cufPrivateAuraTimer = nil
        CUF_PrivateAuras_Impl(self, self._cufPrivateAuraPendingUnit)
    end)
end

---@param pa Frame
local function PatchCellPrivateAurasFrame(pa)
    if not pa or pa.__cufPrivateAuraPatched then
        return
    end
    pa.__cufPrivateAuraPatched = true
    pa.UpdatePrivateAuraAnchor = CUF_PrivateAuras_Schedule
    pa.SetSize = function(self, w, h)
        self:_SetSize(w, h)
        CUF_PrivateAuras_Schedule(self, self.unit)
    end
end

local function PatchAllCellPrivateAuraParents()
    if not Cell.funcs or not Cell.funcs.IterateAllUnitButtons then
        return
    end
    Cell.funcs.IterateAllUnitButtons(function(button)
        if button.indicators and button.indicators.privateAuras then
            PatchCellPrivateAurasFrame(button.indicators.privateAuras)
        end
    end)
end

--- Safe replacement for Cell's local `UnitButton_UpdatePowerStates` (secret `UnitPowerMax`).
local function CUF_SafeUnitButton_UpdatePowerStates(self)
    local unit = self.states.displayedUnit
    if not unit then
        return
    end
    local F = Cell.funcs
    self.states.power = UnitPower(unit)
    self.states.powerMax = UnitPowerMax(unit)
    if F.IsValueNonSecret and F.IsValueNonSecret(self.states.powerMax) then
        if not (Cell.isMidnight and F.IsAuraRestricted and F.IsAuraRestricted()) then
            if self.states.powerMax <= 0 then
                self.states.powerMax = 1
            end
        end
    end
end

--- Replace shared upvalue `UnitButton_UpdatePowerStates` inside Cell raid `UnitButton.lua` closures.
local function TryPatchCellUnitButtonPowerStatesUpvalue()
    local B = Cell.bFuncs
    if not B or B.__cufPowerStatesUpvaluePatched then
        return
    end
    if not debug or not debug.getupvalue or not debug.setupvalue then
        return
    end
    local targets = {}
    if type(B.UpdatePowerText) == "function" then
        targets[#targets + 1] = B.UpdatePowerText
    end
    if type(B.UpdateAll) == "function" then
        targets[#targets + 1] = B.UpdateAll
    end
    for _, target in ipairs(targets) do
        local i = 1
        while true do
            local name, val = debug.getupvalue(target, i)
            if not name then
                break
            end
            if name == "UnitButton_UpdatePowerStates" and type(val) == "function" then
                debug.setupvalue(target, i, CUF_SafeUnitButton_UpdatePowerStates)
                B.__cufPowerStatesUpvaluePatched = true
                return
            end
            i = i + 1
        end
        i = 1
        while true do
            local name, val = debug.getupvalue(target, i)
            if not name then
                break
            end
            if type(val) == "function" then
                local info = debug.getinfo(val, "n")
                if info and info.name == "UnitButton_UpdatePowerStates" then
                    debug.setupvalue(target, i, CUF_SafeUnitButton_UpdatePowerStates)
                    B.__cufPowerStatesUpvaluePatched = true
                    return
                end
            end
            i = i + 1
        end
    end
end

-------------------------------------------------
-- Midnight: secret strings / GUIDs (Cell core must stay unmodified — all shims live here)
-------------------------------------------------

local function ApplyCellUtf8SecretShims()
    if not Cell.isMidnight or Cell.__cufUtf8StringShims then
        return
    end
    Cell.__cufUtf8StringShims = true
    if not issecretvalue then
        return
    end
    if string.utf8len and not string.__cuf_utf8len_wrapped then
        string.__cuf_utf8len_wrapped = true
        local origLen = string.utf8len
        string.utf8len = function(s)
            if type(s) == "string" and issecretvalue and issecretvalue(s) then
                return 0
            end
            return origLen(s)
        end
    end
    if string.utf8sub and not string.__cuf_utf8sub_wrapped then
        string.__cuf_utf8sub_wrapped = true
        local origSub = string.utf8sub
        string.utf8sub = function(s, ...)
            if type(s) == "string" and issecretvalue and issecretvalue(s) then
                return ""
            end
            return origSub(s, ...)
        end
    end
end

local function ApplyCellUpdateTextWidthMidnightShim()
    if not Cell.isMidnight or Cell.__cufUpdateTextWidthWrapped then
        return
    end
    local F = Cell.funcs
    if not F or type(F.UpdateTextWidth) ~= "function" then
        return
    end
    Cell.__cufUpdateTextWidthWrapped = true
    local orig = F.UpdateTextWidth
    F.UpdateTextWidth = function(fs, text, width, relativeTo)
        if text and issecretvalue and issecretvalue(text) then
            fs:SetText("")
            return
        end
        return orig(fs, text, width, relativeTo)
    end
end

local function ApplyCellUpdateCustomIndicatorsMidnightShim()
    if not Cell.isMidnight or Cell.__cufUpdateCustomIndicatorsWrapped then
        return
    end
    local I = Cell.iFuncs
    if not I or type(I.UpdateCustomIndicators) ~= "function" then
        return
    end
    Cell.__cufUpdateCustomIndicatorsWrapped = true
    local orig = I.UpdateCustomIndicators
    I.UpdateCustomIndicators = function(unitButton, auraInfo)
        local su = auraInfo.sourceUnit
        if su and issecretvalue and issecretvalue(su) then
            local proxy = {}
            for k, v in pairs(auraInfo) do
                if k ~= "sourceUnit" then
                    proxy[k] = v
                end
            end
            return orig(unitButton, proxy)
        end
        return orig(unitButton, auraInfo)
    end
end

---@param fn function
---@param wantName string
---@return any
local function CUF_GetUpvalueByName(fn, wantName)
    if not debug or not debug.getupvalue or type(fn) ~= "function" then
        return nil
    end
    local i = 1
    while true do
        local name, val = debug.getupvalue(fn, i)
        if not name then
            break
        end
        if name == wantName then
            return val
        end
        i = i + 1
    end
    return nil
end

--- `UnitButton_OnUpdate` only closes over `UnitButton_OnTick` + `UnitButton_UpdateCombatIcon`;
--- `UnitButton_UpdateInRange` lives inside `UnitButton_OnTick`. Some builds strip debug names — DFS fallback.
---@param fn function
---@param wantName string
---@param maxDepth number
---@param visited table
---@return any
local function CUF_FindUpvalueByNameDeep(fn, wantName, maxDepth, visited)
    if maxDepth <= 0 or not fn or type(fn) ~= "function" or not debug or not debug.getupvalue then
        return nil
    end
    if visited[fn] then
        return nil
    end
    visited[fn] = true
    local i = 1
    while true do
        local name, val = debug.getupvalue(fn, i)
        if not name then
            break
        end
        if name == wantName then
            return val
        end
        if type(val) == "function" then
            local inner = CUF_FindUpvalueByNameDeep(val, wantName, maxDepth - 1, visited)
            if inner ~= nil then
                return inner
            end
        end
        i = i + 1
    end
    return nil
end

---@param origOnUpdate function
---@return function|nil, function|nil
local function CUF_ResolveUnitButtonOnUpdateHookFns(origOnUpdate)
    local updateCombatIcon = CUF_GetUpvalueByName(origOnUpdate, "UnitButton_UpdateCombatIcon")
    local updateInRange = CUF_GetUpvalueByName(origOnUpdate, "UnitButton_UpdateInRange")
    if type(updateInRange) ~= "function" then
        local onTick = CUF_GetUpvalueByName(origOnUpdate, "UnitButton_OnTick")
        if type(onTick) == "function" then
            updateInRange = CUF_GetUpvalueByName(onTick, "UnitButton_UpdateInRange")
        end
    end
    if type(updateInRange) ~= "function" then
        updateInRange = CUF_FindUpvalueByNameDeep(origOnUpdate, "UnitButton_UpdateInRange", 10, {})
    end
    if type(updateCombatIcon) ~= "function" then
        updateCombatIcon = CUF_FindUpvalueByNameDeep(origOnUpdate, "UnitButton_UpdateCombatIcon", 10, {})
    end
    -- Stripped debug names: `UnitButton_OnUpdate` only closes over OnTick + combat icon — pick by upvalue count.
    -- Retail may omit the `debug` library for addons (`debug == nil`) — never index it unchecked.
    if (type(updateInRange) ~= "function" or type(updateCombatIcon) ~= "function") and debug and debug.getupvalue and debug.getinfo then
        local funcUpvals = {}
        local idx = 1
        while true do
            local name, val2 = debug.getupvalue(origOnUpdate, idx)
            if not name then
                break
            end
            if type(val2) == "function" then
                funcUpvals[#funcUpvals + 1] = val2
            end
            idx = idx + 1
        end
        if #funcUpvals >= 2 then
            table.sort(funcUpvals, function(a, b)
                local na = (debug.getinfo(a, "u") or {}).nups or 0
                local nb = (debug.getinfo(b, "u") or {}).nups or 0
                return na > nb
            end)
            local onTickGuess = funcUpvals[1]
            local combatGuess = funcUpvals[2]
            if type(updateCombatIcon) ~= "function" then
                updateCombatIcon = combatGuess
            end
            if type(updateInRange) ~= "function" then
                updateInRange = CUF_GetUpvalueByName(onTickGuess, "UnitButton_UpdateInRange")
                    or CUF_FindUpvalueByNameDeep(onTickGuess, "UnitButton_UpdateInRange", 12, {})
            end
        end
    end
    return updateInRange, updateCombatIcon
end

--- Reads an indicator settings table from Cell's current layout (mirrors how Cell builds `enabledIndicators`).
---@param indicatorName string
---@return table|nil
local function CUF_GetCellIndicatorTable(indicatorName)
    local layoutTable = Cell.vars.currentLayoutTable
    local indicators = layoutTable and layoutTable["indicators"]
    if type(indicators) ~= "table" then
        return nil
    end
    for _, t in next, indicators do
        if t["indicatorName"] == indicatorName then
            return t
        end
    end
end

--- When `debug` is unavailable, we cannot read Cell's local closures — minimal stand-ins (no fade curve).
local function CUF_Fallback_UnitButtonUpdateInRange(self)
    local unit = self.states and self.states.displayedUnit
    if not unit then
        return
    end
    local F = Cell.funcs
    local ok, inRange = pcall(F.IsInRange, unit)
    if not ok then
        inRange = IsCellCufFork() and nil or true
    else
        -- Midnight: result may be secret — never `== nil` / boolean-test it unguarded.
        local okB, coerced = pcall(function()
            if inRange == nil then return nil end
            return (inRange and true) or false
        end)
        if okB then
            inRange = coerced
        else
            inRange = IsCellCufFork() and nil or true
        end
    end
    if inRange == nil then
        if IsCellCufFork() then
            return
        end
        inRange = true
    end
    self.states.inRange = inRange
    if Cell.loaded then
        -- Mirror Cell's UnitButton_UpdateInRange fade so frames recover from a stale faded state
        if self.states.wasInRange ~= inRange then
            local A = Cell.animations
            if A and A.FrameFadeIn and A.FrameFadeOut then
                if inRange then
                    A.FrameFadeIn(self, 0.25, self:GetAlpha(), 1)
                else
                    A.FrameFadeOut(self, 0.25, self:GetAlpha(), CellDB["appearance"]["outOfRangeAlpha"])
                end
            end
        end
        self.states.wasInRange = inRange
    end
end

local function CUF_Fallback_UnitButtonUpdateCombatIcon(self)
    if not self.indicators or not self.indicators.combatIcon then
        return
    end
    -- Mirror Cell: bail out when the indicator is disabled (Cell hides it on settings change)
    local indicatorTable = CUF_GetCellIndicatorTable("combatIcon")
    if not indicatorTable or not indicatorTable["enabled"] then
        return
    end
    local unit = self.states and self.states.displayedUnit
    if not unit then
        return
    end
    if not (indicatorTable["hideInCombat"] and InCombatLockdown()) and CUF.Util.SafeUnitAffectingCombat(unit) then
        self.indicators.combatIcon:Show()
    else
        self.indicators.combatIcon:Hide()
    end
end

--- Cell `F.IsInRange` / `UnitInRange` may return secret booleans — raid fade and range indicators boolean-test the result.
local function ApplyCellMidnightIsInRangeShim()
    if IsCellCufFork() or not Cell.isMidnight or Cell.__cufIsInRangeWrapped then
        return
    end
    local F = Cell.funcs
    if not F or type(F.IsInRange) ~= "function" then
        return
    end
    Cell.__cufIsInRangeWrapped = true
    local orig = F.IsInRange
    F.IsInRange = function(unit, check)
        local ok, inRange = pcall(orig, unit, check)
        if not ok then
            return true
        end
        if F.IsValueNonSecret then
            local okNs, nonSecret = pcall(F.IsValueNonSecret, inRange)
            if not okNs or not nonSecret then
                -- Secret in-range value: assume in range so frames don't grey out incorrectly
                -- (mirrors Cell's own nil-safety default in UnitButton_UpdateInRange)
                return true
            end
        end
        if inRange == nil then
            return true
        end
        return (inRange and true) or false
    end
end

--- Cell `F.IsPlayer` / `IsPet` / `IsNPC` / `IsVehicle` use `string.find` on GUIDs — errors on Midnight secret strings.
local function ApplyCellGuidInspectFuncsMidnightShim()
    if not Cell.isMidnight or Cell.__cufGuidInspectFuncsWrapped then
        return
    end
    if not issecretvalue then
        return
    end
    local F = Cell.funcs
    if not F then
        return
    end
    Cell.__cufGuidInspectFuncsWrapped = true

    local origIsPlayer = F.IsPlayer
    F.IsPlayer = function(guid)
        if guid and issecretvalue(guid) then
            return nil
        end
        return origIsPlayer(guid)
    end

    local origIsPet = F.IsPet
    F.IsPet = function(guid, unit)
        if guid and issecretvalue(guid) then
            return nil
        end
        if unit and issecretvalue(unit) then
            return nil
        end
        return origIsPet(guid, unit)
    end

    local origIsNPC = F.IsNPC
    F.IsNPC = function(guid)
        if guid and issecretvalue(guid) then
            return nil
        end
        return origIsNPC(guid)
    end

    local origIsVehicle = F.IsVehicle
    F.IsVehicle = function(guid)
        if guid and issecretvalue(guid) then
            return nil
        end
        return origIsVehicle(guid)
    end
end

--- Safe `UnitButton_OnTick` body: never compares secret `UnitGUID` strings; mirrors Cell r275 logic.
---@param self Frame
---@param unitButtonUpdateInRange function
local function CUF_CellUnitButtonOnTickSafe(self, unitButtonUpdateInRange)
    local F = Cell.funcs
    local UNKNOWN = _G.UNKNOWN
    local UNKNOWNOBJECT = _G.UNKNOWNOBJECT

    local e = (self.__tickCount or 0) + 1
    if e >= 2 then
        e = 0

        if self.states.unit and self.states.displayedUnit then
            local displayedGuid = UnitGUID(self.states.displayedUnit)
            local prevDisplayedGuid = self.__displayedGuid
            local displayedComparable = (displayedGuid == nil or F.IsValueNonSecret(displayedGuid))
                and (prevDisplayedGuid == nil or F.IsValueNonSecret(prevDisplayedGuid))
            if displayedComparable then
                if displayedGuid ~= prevDisplayedGuid then
                    F.RemoveElementsExceptKeys(self.states, "unit", "displayedUnit")
                    self.__displayedGuid = displayedGuid
                    if displayedGuid then
                        self._updateRequired = 1
                        self._powerUpdateRequired = 1
                    end
                end
            elseif displayedGuid and not F.IsValueNonSecret(displayedGuid) then
                if prevDisplayedGuid and F.IsValueNonSecret(prevDisplayedGuid) then
                    F.RemoveElementsExceptKeys(self.states, "unit", "displayedUnit")
                    self._updateRequired = 1
                    self._powerUpdateRequired = 1
                end
                self.__displayedGuid = nil
            elseif displayedGuid and F.IsValueNonSecret(displayedGuid) and prevDisplayedGuid and not F.IsValueNonSecret(prevDisplayedGuid) then
                F.RemoveElementsExceptKeys(self.states, "unit", "displayedUnit")
                self.__displayedGuid = displayedGuid
                self._updateRequired = 1
                self._powerUpdateRequired = 1
            end

            local guid = UnitGUID(self.states.unit)
            if guid and F.IsValueNonSecret(guid) and (self.__unitGuid == nil or F.IsValueNonSecret(self.__unitGuid)) then
                if guid ~= self.__unitGuid then
                    self.__unitGuid = guid
                    if not self.isSpotlight then
                        Cell.vars.guids[guid] = self.states.unit
                    end

                    if UnitIsPlayer(self.states.unit) then
                        local name = GetUnitName(self.states.unit, true)
                        if (name and self.__nameRetries and self.__nameRetries >= 4) or (name and name ~= UNKNOWN and name ~= UNKNOWNOBJECT) then
                            self.__unitName = name
                            if not self.isSpotlight then
                                Cell.vars.names[name] = self.states.unit
                            end
                            self.__nameRetries = nil
                        else
                            self.__nameRetries = (self.__nameRetries or 0) + 1
                            self.__unitGuid = nil
                        end
                    end
                end
            elseif guid and not F.IsValueNonSecret(guid) then
                if self.__unitGuid and F.IsValueNonSecret(self.__unitGuid) and not self.isSpotlight then
                    Cell.vars.guids[self.__unitGuid] = nil
                end
                self.__unitGuid = nil
            elseif guid and F.IsValueNonSecret(guid) and self.__unitGuid and not F.IsValueNonSecret(self.__unitGuid) then
                self.__unitGuid = guid
                if not self.isSpotlight then
                    Cell.vars.guids[guid] = self.states.unit
                end
                if UnitIsPlayer(self.states.unit) then
                    local name = GetUnitName(self.states.unit, true)
                    if (name and self.__nameRetries and self.__nameRetries >= 4) or (name and name ~= UNKNOWN and name ~= UNKNOWNOBJECT) then
                        self.__unitName = name
                        if not self.isSpotlight then
                            Cell.vars.names[name] = self.states.unit
                        end
                        self.__nameRetries = nil
                    else
                        self.__nameRetries = (self.__nameRetries or 0) + 1
                        self.__unitGuid = nil
                    end
                end
            end
        end
    end

    self.__tickCount = e

    if type(unitButtonUpdateInRange) == "function" then
        unitButtonUpdateInRange(self)
    end

    if self._updateRequired and self._indicatorsReady then
        self._updateRequired = nil
        Cell.bFuncs.UpdateAll(self)
    end

    if self:GetAttribute("refreshOnUpdate") then
        Cell.bFuncs.UpdateAll(self)
    end
end

--- Cell's `UnitButton_UpdateInRange` captures `local IsInRange = F.IsInRange` at file load —
--- before our IsInRange shim exists. Retarget that upvalue to the shimmed function when possible.
---@param updateInRangeFn function
local function CUF_RetargetCellIsInRangeUpvalue(updateInRangeFn)
    if type(updateInRangeFn) ~= "function" or not debug or not debug.getupvalue or not debug.setupvalue then
        return
    end
    local F = Cell.funcs
    if not F or type(F.IsInRange) ~= "function" then
        return
    end
    local i = 1
    while true do
        local name, val = debug.getupvalue(updateInRangeFn, i)
        if not name then
            break
        end
        if name == "IsInRange" then
            if val ~= F.IsInRange then
                debug.setupvalue(updateInRangeFn, i, F.IsInRange)
            end
            return
        end
        i = i + 1
    end
end

---@param button Frame
local function PatchCellUnitButtonOnUpdateForMidnightGuids(button)
    if not button or not button.GetScript then
        return
    end
    -- Stock Cell (or other code) may replace OnUpdate after we patch — only skip if our wrapper is still active.
    if button.__cufCellSafeOnUpdateFn and button:GetScript("OnUpdate") == button.__cufCellSafeOnUpdateFn then
        return
    end
    local orig = button:GetScript("OnUpdate")
    if type(orig) ~= "function" then
        return
    end
    local updateInRange, updateCombatIcon = CUF_ResolveUnitButtonOnUpdateHookFns(orig)
    if IsCellCufFork() and type(Cell.__cufUnitButtonUpdateInRange) == "function" then
        updateInRange = Cell.__cufUnitButtonUpdateInRange
    elseif type(updateInRange) == "function" then
        CUF_RetargetCellIsInRangeUpvalue(updateInRange)
    else
        updateInRange = CUF_Fallback_UnitButtonUpdateInRange
    end
    if type(updateCombatIcon) ~= "function" then
        updateCombatIcon = CUF_Fallback_UnitButtonUpdateCombatIcon
    end
    local wrapper
    wrapper = function(self, elapsed)
        local ev = (self.__updateElapsed or 0) + elapsed
        if ev > 0.25 then
            ev = 0
            CUF_CellUnitButtonOnTickSafe(self, updateInRange)
            updateCombatIcon(self)
        end
        self.__updateElapsed = ev
    end
    button.__cufCellSafeOnUpdateFn = wrapper
    button.__cufGuidSafeOnUpdate = true
    button:SetScript("OnUpdate", wrapper)
end

--- Cell `F.IterateAllUnitButtons` skips tables keyed `"units"` on party/pet — those hold the real header buttons
--- (e.g. `CellPartyFrameHeaderUnitButton4Pet` in `Cell.unitButtons.party.units["partypet4"]`).
local function PatchCellUnitButtonsFromTokenMaps()
    if not Cell.unitButtons then
        return
    end
    local function patchMap(map)
        if type(map) ~= "table" then
            return
        end
        for _, b in pairs(map) do
            if b and b.GetObjectType and b.GetScript then
                PatchCellUnitButtonOnUpdateForMidnightGuids(b)
            end
        end
    end
    if Cell.unitButtons.party and Cell.unitButtons.party.units then
        patchMap(Cell.unitButtons.party.units)
    end
    if Cell.unitButtons.pet and Cell.unitButtons.pet.units then
        patchMap(Cell.unitButtons.pet.units)
    end
    if Cell.unitButtons.raid and Cell.unitButtons.raid.units then
        patchMap(Cell.unitButtons.raid.units)
    end
    if Cell.unitButtons.npc and Cell.unitButtons.npc.units then
        patchMap(Cell.unitButtons.npc.units)
    end
end

local function PatchAllCellUnitButtonOnUpdatesForMidnightGuids()
    if not Cell.isMidnight or not Cell.funcs or not Cell.funcs.IterateAllUnitButtons then
        return
    end
    Cell.funcs.IterateAllUnitButtons(function(button)
        PatchCellUnitButtonOnUpdateForMidnightGuids(button)
    end)
    PatchCellUnitButtonsFromTokenMaps()
end

--- `party.units` / `raid.units` fill after SecureGroupHeader runs `UpdateButtonUnit`; retry so pets get patched once slots exist.
local function StartCufMidnightGuidRepatchTicker()
    if Cell.__cufMidnightGuidRepatchTicker then
        return
    end
    Cell.__cufMidnightGuidRepatchTicker = true
    if C_Timer and C_Timer.NewTicker then
        C_Timer.NewTicker(1.0, function()
            if Cell and Cell.isMidnight then
                PatchAllCellUnitButtonOnUpdatesForMidnightGuids()
            end
        end)
    end
end

--- Re-scan unit buttons (e.g. after `UpdateLayout` / group change) so new headers get the safe OnUpdate.
function Compat:RefreshCellMidnightUnitButtonGuidPatches()
    if not Cell or not Cell.isMidnight then
        return
    end
    PatchAllCellUnitButtonOnUpdatesForMidnightGuids()
end

--- Defer `Cell.Fire("UpdateRequests", …)` when it would call protected `RegisterEvent` from insecure UI (WoW 12+).
local function ApplyCellFireDeferForUpdateRequests()
    if not Cell or Cell.__cufFireUpdateRequestsWrapped then
        return
    end
    if not Cell.Fire then
        return
    end
    Cell.__cufFireUpdateRequestsWrapped = true
    local orig = Cell.Fire
    Cell.Fire = function(eventName, ...)
        if Cell.isMidnight and eventName == "UpdateRequests" then
            local which = ...
            if which == nil or which == "spellRequest" or which == "dispelRequest" then
                local args = { ... }
                C_Timer.After(0, function()
                    orig(eventName, unpack(args))
                end)
                return
            end
        end
        return orig(eventName, ...)
    end
end

--- Midnight-only: private aura anchors, deferred UpdateRequests, power state upvalue.
function Compat:ApplyCellMidnightRaidFramePatches()
    if not Cell.isMidnight then
        return
    end

    ApplyCellUtf8SecretShims()
    ApplyCellUpdateTextWidthMidnightShim()
    ApplyCellUpdateCustomIndicatorsMidnightShim()
    ApplyCellMidnightIsInRangeShim()
    ApplyCellGuidInspectFuncsMidnightShim()
    PatchAllCellUnitButtonOnUpdatesForMidnightGuids()
    C_Timer.After(0, PatchAllCellUnitButtonOnUpdatesForMidnightGuids)
    C_Timer.After(0.5, PatchAllCellUnitButtonOnUpdatesForMidnightGuids)
    StartCufMidnightGuidRepatchTicker()

    ApplyCellFireDeferForUpdateRequests()

    if not self._cellPrivateAurasHooked then
        self._cellPrivateAurasHooked = true
        local I = Cell.iFuncs
        if I and I.CreatePrivateAuras then
            hooksecurefunc(I, "CreatePrivateAuras", function(parent)
                if parent and parent.indicators and parent.indicators.privateAuras then
                    PatchCellPrivateAurasFrame(parent.indicators.privateAuras)
                end
            end)
        end
    end

    PatchAllCellPrivateAuraParents()
    C_Timer.After(0, PatchAllCellPrivateAuraParents)
    C_Timer.After(0.5, PatchAllCellPrivateAuraParents)

    pcall(TryPatchCellUnitButtonPowerStatesUpvalue)
end

--- Temporary Midnight workaround for Cell `Indicators/Built-in.lua` health / power text (no Cell core edits).
function Compat:ApplyCellRaidHealthTextMidnightSecretPatch()
    if not Cell.isMidnight then return end

    if not self._cellHealthTextHooked then
        self._cellHealthTextHooked = true
        local I = Cell.iFuncs
        if I and I.CreateHealthText then
            hooksecurefunc(I, "CreateHealthText", function(parent)
                if parent and parent.indicators and parent.indicators.healthText then
                    WrapCellIndicatorHealthTextSetValue(parent.indicators.healthText)
                end
            end)
        end
        if I and I.CreatePowerText then
            hooksecurefunc(I, "CreatePowerText", function(parent)
                if parent and parent.indicators and parent.indicators.powerText then
                    PatchCellIndicatorPowerText(parent.indicators.powerText)
                end
            end)
        end
        if I and I.CreateHealthThresholds then
            hooksecurefunc(I, "CreateHealthThresholds", function(parent)
                if parent and parent.indicators and parent.indicators.healthThresholds then
                    PatchCellHealthThresholdsMidnight(parent.indicators.healthThresholds)
                end
            end)
        end
        if I and I.CreateShieldBar then
            hooksecurefunc(I, "CreateShieldBar", function(parent)
                if parent and parent.indicators and parent.indicators.shieldBar then
                    PatchCellIndicatorShieldBar(parent.indicators.shieldBar)
                end
            end)
        end
    end

    PatchAllCellUnitButtonHealthTexts()
    PatchAllCellUnitButtonPowerTexts()
    PatchAllCellUnitButtonThresholdsAndShield()
    -- Buttons may not exist yet on the first callback tick; schedule once.
    if not self._cellHealthTextDeferredScheduled then
        self._cellHealthTextDeferredScheduled = true
        C_Timer.After(0, function()
            PatchAllCellUnitButtonHealthTexts()
            PatchAllCellUnitButtonPowerTexts()
            PatchAllCellUnitButtonThresholdsAndShield()
        end)
        C_Timer.After(0.5, function()
            PatchAllCellUnitButtonHealthTexts()
            PatchAllCellUnitButtonPowerTexts()
            PatchAllCellUnitButtonThresholdsAndShield()
        end)
    end
end

---@param name string
---@param parent string
function Compat:CreateDummyAnchor(name, parent)
    if type(name) ~= "string" then
        CUF:Warn("Invalid dummy anchor name:", "'" .. name .. "'")
        return
    end

    if type(parent) ~= "string" then
        CUF:Warn("Invalid dummy anchor parent:", "'" .. parent .. "'")
        return
    end
    if not _G[parent] then
        CUF:Warn("Parent frame with name:", "'" .. parent .. "'", "does not exist! Unable to create dummy anchor.")
        return
    end

    if dummyAnchors[name] then
        CUF:Log("Anchor with name:", "'" .. name .. "'", "already created.")
        dummyAnchors[name]:SetAllPoints(_G[parent])
        return
    end

    if _G[name] then
        CUF:Warn("Frame with name:", "'" .. name .. "'", "already exists! Unable to create dummy anchor.")
        return
    end

    local dummy = CreateFrame("Frame", name, _G[parent])
    dummy:SetAllPoints(_G[parent])
    CUF:Log("Created dummy anchor:", "'" .. name .. "'")

    dummyAnchors[name] = dummy
end

function Compat:InitDummyAnchors()
    for parent, anchor in pairs(CUF_DB.dummyAnchors) do
        if anchor.enabled then
            Compat:CreateDummyAnchor(anchor.dummyName, parent)
        end
    end
end
