---@class CUF
local CUF = select(2, ...)

local Cell = CUF.Cell
local A = Cell.animations
local F = Cell.funcs

---@class CUF.widgets
local W = CUF.widgets

local DB = CUF.DB
local Handler = CUF.Handler
local const = CUF.constants
local Util = CUF.Util

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.FaderWidget(button, unit, setting, subSetting)
    local fader = button.widgets.fader
    local layoutTable = DB.GetCurrentWidgetTable(const.WIDGET_KIND.FADER, unit) --[[@as FaderWidgetTable]]

    if not setting or setting == "range" then
        fader.range = layoutTable.range
    end
    if not setting or setting == "combat" then
        fader.combat = layoutTable.combat
    end
    if not setting or setting == "hover" then
        fader.hover = layoutTable.hover
    end
    if not setting or setting == "target" then
        fader.target = layoutTable.target
    end
    if not setting or setting == "unitTarget" then
        fader.unitTarget = layoutTable.unitTarget
    end
    if not setting or setting == "casting" then
        fader.casting = layoutTable.casting
    end
    if not setting or setting == "vehicle" then
        fader.vehicle = layoutTable.vehicle
    end
    if not setting or setting == "health" then
        fader.health = layoutTable.health
    end
    if not setting or setting == "dead" then
        fader.dead = layoutTable.dead
    end
    if not setting or setting == "offline" then
        fader.offline = layoutTable.offline
    end
    if not setting or setting == "afk" then
        fader.afk = layoutTable.afk
    end
    if not setting or setting == "dnd" then
        fader.dnd = layoutTable.dnd
    end
    if not setting or setting == "resting" then
        fader.resting = layoutTable.resting
    end
    if not setting or setting == "pvp" then
        fader.pvp = layoutTable.pvp
    end
    if not setting or setting == "aggro" then
        fader.aggro = layoutTable.aggro
    end
    if not setting or setting == "targetYou" then
        fader.targetYou = layoutTable.targetYou
    end
    if not setting or setting == "absorb" then
        fader.absorb = layoutTable.absorb
    end
    if not setting or setting == "stagger" then
        fader.stagger = layoutTable.stagger
    end
    if not setting or setting == "charmed" then
        fader.charmed = layoutTable.charmed
    end
    if not setting or setting == "feign" then
        fader.feign = layoutTable.feign
    end
    if not setting or setting == "enemyPlayer" then
        fader.enemyPlayer = layoutTable.enemyPlayer
    end
    if not setting or setting == "lowHealth" then
        fader.lowHealth = layoutTable.lowHealth
    end
    if not setting or setting == "lowMana" then
        fader.lowMana = layoutTable.lowMana
    end
    if not setting or setting == "friendlyPlayer" then
        fader.friendlyPlayer = layoutTable.friendlyPlayer
    end
    if not setting or setting == "interruptible" then
        fader.interruptible = layoutTable.interruptible
    end
    if not setting or setting == "insecure" then
        fader.insecure = layoutTable.insecure
    end
    if not setting or setting == "stealth" then
        fader.stealth = layoutTable.stealth
    end
    if not setting or setting == "mounted" then
        fader.mounted = layoutTable.mounted
    end
    if not setting or setting == "lossControl" then
        fader.lossControl = layoutTable.lossControl
    end
    if not setting or setting == "guildmate" then
        fader.guildmate = layoutTable.guildmate
    end
    if not setting or setting == "otherParty" then
        fader.otherParty = layoutTable.otherParty
    end
    if not setting or setting == "maxAlpha" or setting == "minAlpha" then
        fader.minAlpha = layoutTable.minAlpha
        fader.maxAlpha = layoutTable.maxAlpha
    end
    if not setting or setting == "fadeDuration" then
        fader.fadeDuration = layoutTable.fadeDuration
    end

    if fader.enabled and button:IsVisible() then
        fader:UpdateListeners()
    end

    fader.Update(button)
end

Handler:RegisterWidget(W.FaderWidget, const.WIDGET_KIND.FADER)

-------------------------------------------------
-- MARK: Checks
-------------------------------------------------

local DEFAULT_HARM_SPELLS = {
    ["WARLOCK"] = 234153, -- Drain Life
    ["EVOKER"] = 361469,  -- Living Flame
}

---@param self FaderWidget
---@param unit UnitToken
local function RangeCheck(self, unit)
    -- Midnight: `F.IsInRange` / `UnitInRange` may throw or return secret booleans — never return a raw secret
    -- into `ShouldFadeIn` (`x or hover` would boolean-test the secret).
    local ok, inRange = pcall(F.IsInRange, unit)
    if not ok then
        return true
    end
    inRange = Util.ApiBoolToLuaBool(inRange)

    -- Hack to circumvent override issue with C_Spell.IsSpellInRange and override spells
    local canAttack
    if Cell.isMidnight then
        local okAtk, atk = pcall(UnitCanAttack, "player", unit)
        canAttack = okAtk and Util.ApiBoolToLuaBool(atk)
    else
        canAttack = UnitCanAttack("player", unit)
    end
    if not inRange and canAttack then
        local overrideSpell = DEFAULT_HARM_SPELLS[UnitClassBase("player")]
        if overrideSpell then
            local okSpell, spellInRange = pcall(C_Spell.IsSpellInRange, overrideSpell, unit)
            if okSpell then
                inRange = Util.ApiBoolToLuaBool(spellInRange)
            end
        end
    end

    return inRange
end

---@param frame Frame
local function IsFrameFocused(frame)
    local focusedFrames = GetMouseFoci()
    return focusedFrames and focusedFrames[1] == frame
end

---@param self FaderWidget
---@param event WowEvent?
---@param unit UnitToken
local function ShouldFadeIn(self, event, unit)
    if self.range then
        return self:RangeCheck(unit) or
            (self.hover and IsFrameFocused(self._owner))
    end

    return (self.combat and Util.SafeUnitAffectingCombat(unit)) or
        (self.casting and Util.SafeUnitCastingOrChanneling(unit)) or
        (self.vehicle and Util.SafeUnitInVehicle(unit)) or
        (self.health and Util.SafeUnitIsInjured(unit)) or
        (self.dead and Util.SafeUnitIsDeadOrGhost(unit)) or
        (self.offline and Util.SafeUnitIsPlayer(unit) and not Util.SafeUnitIsConnected(unit)) or
        (self.afk and Util.SafeUnitIsAFK(unit)) or
        (self.dnd and Util.SafeUnitIsDND(unit)) or
        (self.resting and Util.SafeUnitIsResting(unit)) or
        (self.pvp and (Util.SafeUnitIsPVP(unit) or Util.SafeUnitIsPVPFreeForAll(unit))) or
        (self.aggro and Util.SafeUnitHasAggro(unit)) or
        (self.targetYou and Util.SafeUnitIsTargetingPlayer(unit)) or
        (self.absorb and Util.SafeUnitHasAbsorb(unit)) or
        (self.stagger and Util.SafeUnitHasStagger(unit)) or
        (self.charmed and Util.SafeUnitIsCharmed(unit)) or
        (self.feign and Util.SafeUnitIsFeignDeath(unit)) or
        (self.enemyPlayer and Util.SafeUnitIsEnemyPlayer(unit)) or
        (self.lowHealth and Util.SafeUnitIsLowHealth(unit)) or
        (self.lowMana and Util.SafeUnitIsLowMana(unit)) or
        (self.friendlyPlayer and Util.SafeUnitIsFriendlyPlayer(unit)) or
        (self.interruptible and Util.SafeUnitIsInterruptibleCast(unit)) or
        (self.insecure and Util.SafeUnitHasInsecureThreat(unit)) or
        (self.stealth and Util.SafeUnitIsStealthed(unit)) or
        (self.mounted and Util.SafeUnitIsMounted(unit)) or
        (self.lossControl and Util.SafeUnitHasLossOfControl(unit)) or
        (self.guildmate and Util.SafeUnitIsGuildmate(unit)) or
        (self.otherParty and Util.SafeUnitInOtherParty(unit)) or
        (self.target and Util.SafeUnitExists("target")) or
        (self.unitTarget and Util.SafeUnitExists(unit .. "target")) or
        (self.hover and IsFrameFocused(self._owner))
end

---@param button CUFUnitButton
local function HoverHook(button)
    local fader = button.widgets.fader
    if fader.hover then
        fader.Update(button)
    end
end

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
---@param event? string
---@param unit UnitToken?
local function Update(button, event, unit)
    if not button:IsVisible() then return end
    unit = unit or button.states.unit

    local fader = button.widgets.fader

    if not fader.enabled or fader.optCount == 0 then
        button:SetAlpha(1)
        return
    end

    local shouldFadeIn = fader:ShouldFadeIn(event, unit)
    if shouldFadeIn then
        if fader.isFadedIn ~= shouldFadeIn then
            fader.isFadedIn = true
            A.FrameFadeIn(button, fader.fadeDuration, button:GetAlpha(), fader.maxAlpha)
        end
    else
        if fader.isFadedIn ~= shouldFadeIn then
            fader.isFadedIn = false
            A.FrameFadeOut(button, fader.fadeDuration, button:GetAlpha(), fader.minAlpha)
        end
    end
end

---@param self FaderWidget
local function Enable(self)
    self:UpdateListeners(true)
    self:Show()
    self.Update(self._owner)

    return true
end

---@param self FaderWidget
local function Disable(self)
    self:UpdateListeners(false)
    self.optCount = 0
    self.isFadedIn = false

    -- Reset Alpha
    self._owner:SetAlpha(1)
end

---@param self FaderWidget
---@param enabled boolean?
local function UpdateListeners(self, enabled)
    if enabled == nil then
        enabled = self._isEnabled
    end

    self.optCount = 0
    self.isFadedIn = nil
    local owner = self._owner
    local unit = owner.states.unit

    if self.range and enabled then
        self.optCount = self.optCount + 1

        self:SetScript("OnUpdate", function(_, elapsed)
            self.elapsed = self.elapsed + elapsed
            if self.elapsed >= 0.1 then
                self.elapsed = 0
                self.Update(owner)
            end
        end)
    else
        self:SetScript("OnUpdate", nil)
    end

    if self.combat and enabled then
        self.optCount = self.optCount + 1

        if unit == "player" then
            owner:AddEventListener("PLAYER_REGEN_DISABLED", Update, true)
            owner:AddEventListener("PLAYER_REGEN_ENABLED", Update, true)
        else
            owner:AddEventListener("UNIT_FLAGS", Update)
        end
    else
        owner:RemoveEventListener("PLAYER_REGEN_DISABLED", Update)
        owner:RemoveEventListener("PLAYER_REGEN_ENABLED", Update)
        owner:RemoveEventListener("UNIT_FLAGS", Update)
    end

    if self.target and enabled then
        self.optCount = self.optCount + 1

        owner:AddEventListener("PLAYER_TARGET_CHANGED", Update, true)
    else
        owner:RemoveEventListener("PLAYER_TARGET_CHANGED", Update)
    end

    if self.unitTarget and enabled then
        self.optCount = self.optCount + 1
    end
    if self.targetYou and enabled then
        self.optCount = self.optCount + 1
    end
    if (self.unitTarget or self.targetYou) and enabled then
        owner:AddEventListener("UNIT_TARGET", Update)
    else
        owner:RemoveEventListener("UNIT_TARGET", Update)
    end

    if self.absorb and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("UNIT_ABSORB_AMOUNT_CHANGED", Update)
    else
        owner:RemoveEventListener("UNIT_ABSORB_AMOUNT_CHANGED", Update)
    end

    if self.casting and enabled then
        self.optCount = self.optCount + 1
    end
    if self.interruptible and enabled then
        self.optCount = self.optCount + 1
    end
    if (self.casting or self.interruptible) and enabled then
        owner:AddEventListener("UNIT_SPELLCAST_START", Update)
        owner:AddEventListener("UNIT_SPELLCAST_STOP", Update)
        owner:AddEventListener("UNIT_SPELLCAST_CHANNEL_START", Update)
        owner:AddEventListener("UNIT_SPELLCAST_CHANNEL_STOP", Update)
        owner:AddEventListener("UNIT_SPELLCAST_EMPOWER_START", Update)
        owner:AddEventListener("UNIT_SPELLCAST_EMPOWER_STOP", Update)
        owner:AddEventListener("UNIT_SPELLCAST_INTERRUPTED", Update)
        owner:AddEventListener("UNIT_SPELLCAST_FAILED", Update)
    else
        owner:RemoveEventListener("UNIT_SPELLCAST_START", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_STOP", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_CHANNEL_START", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_CHANNEL_STOP", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_EMPOWER_START", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_EMPOWER_STOP", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_INTERRUPTED", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_FAILED", Update)
    end
    if self.interruptible and enabled then
        owner:AddEventListener("UNIT_SPELLCAST_INTERRUPTIBLE", Update)
        owner:AddEventListener("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", Update)
    else
        owner:RemoveEventListener("UNIT_SPELLCAST_INTERRUPTIBLE", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", Update)
    end

    if self.vehicle and enabled then
        self.optCount = self.optCount + 1

        owner:AddEventListener("UNIT_ENTERED_VEHICLE", Update)
        owner:AddEventListener("UNIT_EXITED_VEHICLE", Update)
    else
        owner:RemoveEventListener("UNIT_ENTERED_VEHICLE", Update)
        owner:RemoveEventListener("UNIT_EXITED_VEHICLE", Update)
    end

    if (self.health or self.dead) and enabled then
        self.optCount = self.optCount + 1
    end
    if self.stagger and enabled then
        self.optCount = self.optCount + 1
    end
    if self.lowHealth and enabled then
        self.optCount = self.optCount + 1
    end
    if (self.health or self.dead or self.stagger or self.lowHealth) and enabled then
        owner:AddEventListener("UNIT_HEALTH", Update)
        owner:AddEventListener("UNIT_MAXHEALTH", Update)
    else
        owner:RemoveEventListener("UNIT_HEALTH", Update)
        owner:RemoveEventListener("UNIT_MAXHEALTH", Update)
    end
    if self.stagger and enabled then
        owner:AddEventListener("UNIT_AURA", Update)
    else
        owner:RemoveEventListener("UNIT_AURA", Update)
    end

    if self.lowMana and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("UNIT_POWER_FREQUENT", Update)
        owner:AddEventListener("UNIT_DISPLAYPOWER", Update)
        owner:AddEventListener("UNIT_MAXPOWER", Update)
    else
        owner:RemoveEventListener("UNIT_POWER_FREQUENT", Update)
        owner:RemoveEventListener("UNIT_DISPLAYPOWER", Update)
        owner:RemoveEventListener("UNIT_MAXPOWER", Update)
    end

    if self.dead and enabled then
        owner:AddEventListener("UNIT_FLAGS", Update)
    elseif not self.combat then
        owner:RemoveEventListener("UNIT_FLAGS", Update)
    end

    if self.offline and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("UNIT_CONNECTION", Update)
        owner:AddEventListener("UNIT_FLAGS", Update)
    else
        owner:RemoveEventListener("UNIT_CONNECTION", Update)
        if not self.combat and not self.dead then
            owner:RemoveEventListener("UNIT_FLAGS", Update)
        end
    end

    if self.charmed and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("UNIT_FLAGS", Update)
    elseif not self.combat and not self.dead and not self.offline then
        owner:RemoveEventListener("UNIT_FLAGS", Update)
    end

    if self.feign and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("UNIT_FLAGS", Update)
    elseif not self.combat and not self.dead and not self.offline and not self.charmed then
        owner:RemoveEventListener("UNIT_FLAGS", Update)
    end

    if (self.afk or self.dnd) and enabled then
        if self.afk then
            self.optCount = self.optCount + 1
        end
        if self.dnd then
            self.optCount = self.optCount + 1
        end
        owner:AddEventListener("PLAYER_FLAGS_CHANGED", Update)
    else
        owner:RemoveEventListener("PLAYER_FLAGS_CHANGED", Update)
    end

    if self.resting and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("PLAYER_UPDATE_RESTING", Update, true)
    else
        owner:RemoveEventListener("PLAYER_UPDATE_RESTING", Update)
    end

    if self.pvp and enabled then
        self.optCount = self.optCount + 1
    end
    if self.enemyPlayer and enabled then
        self.optCount = self.optCount + 1
    end
    if self.friendlyPlayer and enabled then
        self.optCount = self.optCount + 1
    end
    if (self.pvp or self.enemyPlayer or self.friendlyPlayer) and enabled then
        owner:AddEventListener("UNIT_FACTION", Update)
    else
        owner:RemoveEventListener("UNIT_FACTION", Update)
    end

    if self.aggro and enabled then
        self.optCount = self.optCount + 1
    end
    if self.insecure and enabled then
        self.optCount = self.optCount + 1
    end
    if (self.aggro or self.insecure) and enabled then
        owner:AddEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
        owner:AddEventListener("UNIT_THREAT_LIST_UPDATE", Update)
    else
        owner:RemoveEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
        owner:RemoveEventListener("UNIT_THREAT_LIST_UPDATE", Update)
    end

    if self.stealth and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("UPDATE_STEALTH", Update, true)
    else
        owner:RemoveEventListener("UPDATE_STEALTH", Update)
    end

    if self.mounted and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("PLAYER_MOUNT_DISPLAY_CHANGED", Update, true)
        owner:AddEventListener("UPDATE_SHAPESHIFT_FORM", Update, true)
    else
        owner:RemoveEventListener("PLAYER_MOUNT_DISPLAY_CHANGED", Update)
        owner:RemoveEventListener("UPDATE_SHAPESHIFT_FORM", Update)
    end

    if self.lossControl and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("LOSS_OF_CONTROL_ADDED", Update, true)
        owner:AddEventListener("LOSS_OF_CONTROL_UPDATE", Update, true)
    else
        owner:RemoveEventListener("LOSS_OF_CONTROL_ADDED", Update)
        owner:RemoveEventListener("LOSS_OF_CONTROL_UPDATE", Update)
    end

    if self.guildmate and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("UNIT_GUILD_UPDATE", Update)
        owner:AddEventListener("PLAYER_GUILD_UPDATE", Update, true)
    else
        owner:RemoveEventListener("UNIT_GUILD_UPDATE", Update)
        owner:RemoveEventListener("PLAYER_GUILD_UPDATE", Update)
    end

    if self.otherParty and enabled then
        self.optCount = self.optCount + 1
        owner:AddEventListener("GROUP_ROSTER_UPDATE", Update, true)
        owner:AddEventListener("UNIT_NAME_UPDATE", Update)
    else
        owner:RemoveEventListener("GROUP_ROSTER_UPDATE", Update)
        owner:RemoveEventListener("UNIT_NAME_UPDATE", Update)
    end

    if self.hover and enabled then
        self.optCount = self.optCount + 1

        if not self.hoverHooked then
            owner:HookScript("OnEnter", HoverHook)
            owner:HookScript("OnLeave", HoverHook)

            self.hoverHooked = true
        end
    end
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateFader(button)
    ---@class FaderWidget: Frame, BaseWidget
    local fader = CreateFrame("Frame")
    button.widgets.fader = fader

    fader.enabled = false
    fader.id = const.WIDGET_KIND.FADER
    fader._isSelected = false
    fader._owner = button
    fader.elapsed = 0

    fader.range = false
    fader.combat = false
    fader.hover = false
    fader.target = false
    fader.unitTarget = false
    fader.casting = false
    fader.vehicle = false
    fader.health = false
    fader.dead = false
    fader.offline = false
    fader.afk = false
    fader.dnd = false
    fader.resting = false
    fader.pvp = false
    fader.aggro = false
    fader.targetYou = false
    fader.absorb = false
    fader.stagger = false
    fader.charmed = false
    fader.feign = false
    fader.enemyPlayer = false
    fader.lowHealth = false
    fader.lowMana = false
    fader.friendlyPlayer = false
    fader.interruptible = false
    fader.insecure = false
    fader.stealth = false
    fader.mounted = false
    fader.lossControl = false
    fader.guildmate = false
    fader.otherParty = false
    fader.fadeDuration = 0.25
    fader.maxAlpha = 1
    fader.minAlpha = 0.25

    fader.optCount = 0
    fader.isFadedIn = false
    fader.hoverHooked = false

    fader.Enable = Enable
    fader.Disable = Disable
    fader.Update = Update
    fader.UpdateListeners = UpdateListeners
    fader.ShouldFadeIn = ShouldFadeIn

    fader.RangeCheck = RangeCheck

    fader.SetEnabled = W.SetEnabled
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.FADER, W.CreateFader)
