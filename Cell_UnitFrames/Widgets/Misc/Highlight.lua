---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local DB = CUF.DB
local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local P = CUF.PixelPerfect

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.HIGHLIGHT,
    Builder.MenuOptions.Highlight)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.HighlightWidget(button, unit, setting, subSetting)
    local widget = button.widgets.highlight
    local styleTable = DB.GetCurrentWidgetTable(const.WIDGET_KIND.HIGHLIGHT, unit) --[[@as HighlightWidgetTable]]

    if not setting or setting == const.OPTION_KIND.SIZE then
        widget:SetSize(styleTable.size)
    end
    if not setting or setting == const.OPTION_KIND.COLOR then
        widget:SetColor()
    end
    if not setting or setting == const.OPTION_KIND.TARGET then
        widget:SetTarget(styleTable.target)
    end
    if not setting or setting == const.OPTION_KIND.HOVER then
        widget:SetHover(styleTable.hover)
    end
    if not setting or setting == const.OPTION_KIND.FOCUS then
        widget:SetFocus(styleTable.focus)
    end
    if not setting or setting == const.OPTION_KIND.SOFT_TARGET then
        widget:SetSoftTarget(styleTable.softTarget)
    end
    if not setting or setting == const.OPTION_KIND.AGGRO then
        widget:SetAggro(styleTable.aggro)
    end
    if not setting or setting == const.OPTION_KIND.MOUSEOVER then
        widget:SetMouseover(styleTable.mouseover)
    end
    if not setting or setting == const.OPTION_KIND.TARGET_YOU then
        widget:SetTargetYou(styleTable.targetYou)
    end
    if not setting or setting == const.OPTION_KIND.ABSORB then
        widget:SetAbsorb(styleTable.absorb)
    end
    if not setting or setting == const.OPTION_KIND.STAGGER then
        widget:SetStagger(styleTable.stagger)
    end
    if not setting or setting == const.OPTION_KIND.CHARMED then
        widget:SetCharmed(styleTable.charmed)
    end
    if not setting or setting == const.OPTION_KIND.FEIGN then
        widget:SetFeign(styleTable.feign)
    end
    if not setting or setting == const.OPTION_KIND.ENEMY_PLAYER then
        widget:SetEnemyPlayer(styleTable.enemyPlayer)
    end
    if not setting or setting == const.OPTION_KIND.LOW_HEALTH then
        widget:SetLowHealth(styleTable.lowHealth)
    end
    if not setting or setting == const.OPTION_KIND.LOW_MANA then
        widget:SetLowMana(styleTable.lowMana)
    end
    if not setting or setting == const.OPTION_KIND.FRIENDLY_PLAYER then
        widget:SetFriendlyPlayer(styleTable.friendlyPlayer)
    end
    if not setting or setting == const.OPTION_KIND.INTERRUPTIBLE then
        widget:SetInterruptible(styleTable.interruptible)
    end
    if not setting or setting == const.OPTION_KIND.INSECURE then
        widget:SetInsecure(styleTable.insecure)
    end
    if not setting or setting == const.OPTION_KIND.STEALTH then
        widget:SetStealth(styleTable.stealth)
    end
    if not setting or setting == const.OPTION_KIND.MOUNTED then
        widget:SetMounted(styleTable.mounted)
    end
    if not setting or setting == const.OPTION_KIND.LOSS_CONTROL then
        widget:SetLossControl(styleTable.lossControl)
    end
    if not setting or setting == const.OPTION_KIND.GUILDMATE then
        widget:SetGuildmate(styleTable.guildmate)
    end
    if not setting or setting == const.OPTION_KIND.OTHER_PARTY then
        widget:SetOtherParty(styleTable.otherParty)
    end
    if not setting or setting == const.OPTION_KIND.COLOR then
        widget:SetColor()
    end

    widget.Update(button)
end

Handler:RegisterWidget(W.HighlightWidget, const.WIDGET_KIND.HIGHLIGHT)

-------------------------------------------------
-- MARK: Checks
-------------------------------------------------

---@param button CUFUnitButton
local function HoverHook(button)
    local highlight = button.widgets.highlight
    if highlight.hover then
        highlight.Update(button)
    end
end

---@param frame Frame
local function IsFrameFocused(frame)
    local focusedFrames = GetMouseFoci()
    return focusedFrames and focusedFrames[1] == frame
end

---@param self HighlightWidget
local function TargetCheck(self)
    local isTarget = CUF.Util.SafeUnitIsUnit(self._owner.states.unit, "target")
    if self.target and isTarget then
        self.targetGlow:Show()
    else
        self.targetGlow:Hide()
    end
end

---@param self HighlightWidget
local function FocusCheck(self)
    local isFocus = CUF.Util.SafeUnitIsUnit(self._owner.states.unit, "focus")
    if self.focus and isFocus then
        self.focusGlow:Show()
    else
        self.focusGlow:Hide()
    end
end

---@param self HighlightWidget
local function SoftTargetCheck(self)
    local isSoft = CUF.Util.SafeUnitIsSoftTarget(self._owner.states.unit)
    if self.softTarget and isSoft then
        self.softTargetGlow:Show()
    else
        self.softTargetGlow:Hide()
    end
end

---@param self HighlightWidget
local function AggroCheck(self)
    local hasAggro = CUF.Util.SafeUnitHasAggro(self._owner.states.unit)
    if self.aggro and hasAggro then
        self.aggroGlow:Show()
    else
        self.aggroGlow:Hide()
    end
end

---@param self HighlightWidget
local function UnitMouseoverCheck(self)
    local isMouseover = CUF.Util.SafeUnitIsMouseover(self._owner.states.unit)
    if self.mouseover and isMouseover then
        self.unitMouseoverGlow:Show()
    else
        self.unitMouseoverGlow:Hide()
    end
end

---@param self HighlightWidget
local function TargetYouCheck(self)
    local targetingPlayer = CUF.Util.SafeUnitIsTargetingPlayer(self._owner.states.unit)
    if self.targetYou and targetingPlayer then
        self.targetYouGlow:Show()
    else
        self.targetYouGlow:Hide()
    end
end

---@param self HighlightWidget
local function AbsorbCheck(self)
    local hasAbsorb = CUF.Util.SafeUnitHasAbsorb(self._owner.states.unit)
    if self.absorb and hasAbsorb then
        self.absorbGlow:Show()
    else
        self.absorbGlow:Hide()
    end
end

---@param self HighlightWidget
local function StaggerCheck(self)
    local hasStagger = CUF.Util.SafeUnitHasStagger(self._owner.states.unit)
    if self.stagger and hasStagger then
        self.staggerGlow:Show()
    else
        self.staggerGlow:Hide()
    end
end

---@param self HighlightWidget
local function CharmedCheck(self)
    local charmed = CUF.Util.SafeUnitIsCharmed(self._owner.states.unit)
    if self.charmed and charmed then
        self.charmedGlow:Show()
    else
        self.charmedGlow:Hide()
    end
end

---@param self HighlightWidget
local function FeignCheck(self)
    local feigning = CUF.Util.SafeUnitIsFeignDeath(self._owner.states.unit)
    if self.feign and feigning then
        self.feignGlow:Show()
    else
        self.feignGlow:Hide()
    end
end

---@param self HighlightWidget
local function EnemyPlayerCheck(self)
    local enemyPlayer = CUF.Util.SafeUnitIsEnemyPlayer(self._owner.states.unit)
    if self.enemyPlayer and enemyPlayer then
        self.enemyPlayerGlow:Show()
    else
        self.enemyPlayerGlow:Hide()
    end
end

---@param self HighlightWidget
local function LowHealthCheck(self)
    local lowHealth = CUF.Util.SafeUnitIsLowHealth(self._owner.states.unit)
    if self.lowHealth and lowHealth then
        self.lowHealthGlow:Show()
    else
        self.lowHealthGlow:Hide()
    end
end

---@param self HighlightWidget
local function LowManaCheck(self)
    local lowMana = CUF.Util.SafeUnitIsLowMana(self._owner.states.unit)
    if self.lowMana and lowMana then
        self.lowManaGlow:Show()
    else
        self.lowManaGlow:Hide()
    end
end

---@param self HighlightWidget
local function FriendlyPlayerCheck(self)
    local friendlyPlayer = CUF.Util.SafeUnitIsFriendlyPlayer(self._owner.states.unit)
    if self.friendlyPlayer and friendlyPlayer then
        self.friendlyPlayerGlow:Show()
    else
        self.friendlyPlayerGlow:Hide()
    end
end

---@param self HighlightWidget
local function InterruptibleCheck(self)
    local interruptible = CUF.Util.SafeUnitIsInterruptibleCast(self._owner.states.unit)
    if self.interruptible and interruptible then
        self.interruptibleGlow:Show()
    else
        self.interruptibleGlow:Hide()
    end
end

---@param self HighlightWidget
local function InsecureCheck(self)
    local insecure = CUF.Util.SafeUnitHasInsecureThreat(self._owner.states.unit)
    if self.insecure and insecure then
        self.insecureGlow:Show()
    else
        self.insecureGlow:Hide()
    end
end

---@param self HighlightWidget
local function StealthCheck(self)
    local stealthed = CUF.Util.SafeUnitIsStealthed(self._owner.states.unit)
    if self.stealth and stealthed then
        self.stealthGlow:Show()
    else
        self.stealthGlow:Hide()
    end
end

---@param self HighlightWidget
local function MountedCheck(self)
    local mounted = CUF.Util.SafeUnitIsMounted(self._owner.states.unit)
    if self.mounted and mounted then
        self.mountedGlow:Show()
    else
        self.mountedGlow:Hide()
    end
end

---@param self HighlightWidget
local function LossControlCheck(self)
    local lossControl = CUF.Util.SafeUnitHasLossOfControl(self._owner.states.unit)
    if self.lossControl and lossControl then
        self.lossControlGlow:Show()
    else
        self.lossControlGlow:Hide()
    end
end

---@param self HighlightWidget
local function GuildmateCheck(self)
    local guildmate = CUF.Util.SafeUnitIsGuildmate(self._owner.states.unit)
    if self.guildmate and guildmate then
        self.guildmateGlow:Show()
    else
        self.guildmateGlow:Hide()
    end
end

---@param self HighlightWidget
local function OtherPartyCheck(self)
    local otherParty = CUF.Util.SafeUnitInOtherParty(self._owner.states.unit)
    if self.otherParty and otherParty then
        self.otherPartyGlow:Show()
    else
        self.otherPartyGlow:Hide()
    end
end

---@param self HighlightWidget
local function MouseOverCheck(self)
    if self.hover and IsFrameFocused(self._owner) then
        self.mouseoverGlow:Show()
    else
        self.mouseoverGlow:Hide()
    end
end

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
---@param event? string
local function Update(button, event)
    if not button:IsVisible() then return end

    local highlight = button.widgets.highlight

    highlight:TargetCheck()
    highlight:FocusCheck()
    highlight:SoftTargetCheck()
    highlight:AggroCheck()
    highlight:UnitMouseoverCheck()
    highlight:TargetYouCheck()
    highlight:AbsorbCheck()
    highlight:StaggerCheck()
    highlight:CharmedCheck()
    highlight:FeignCheck()
    highlight:EnemyPlayerCheck()
    highlight:LowHealthCheck()
    highlight:LowManaCheck()
    highlight:FriendlyPlayerCheck()
    highlight:InterruptibleCheck()
    highlight:InsecureCheck()
    highlight:StealthCheck()
    highlight:MountedCheck()
    highlight:LossControlCheck()
    highlight:GuildmateCheck()
    highlight:OtherPartyCheck()
    highlight:MouseOverCheck()
end

---@param self HighlightWidget
local function Enable(self)
    self:UpdateListeners(true)

    return true
end

---@param self HighlightWidget
local function Disable(self)
    self:UpdateListeners(false)
end

---@param self HighlightWidget
---@param enabled boolean?
local function UpdateListeners(self, enabled)
    if enabled == nil then
        enabled = self._isEnabled
    end
    enabled = enabled and self.size ~= 0

    local owner = self._owner

    if self.target and enabled then
        owner:AddEventListener("PLAYER_TARGET_CHANGED", Update, true)
    else
        owner:RemoveEventListener("PLAYER_TARGET_CHANGED", Update)
    end

    if self.focus and enabled then
        owner:AddEventListener("PLAYER_FOCUS_CHANGED", Update, true)
    else
        owner:RemoveEventListener("PLAYER_FOCUS_CHANGED", Update)
    end

    if self.softTarget and enabled then
        owner:AddEventListener("PLAYER_SOFT_ENEMY_CHANGED", Update, true)
        owner:AddEventListener("PLAYER_SOFT_FRIEND_CHANGED", Update, true)
        owner:AddEventListener("PLAYER_SOFT_INTERACT_CHANGED", Update, true)
    else
        owner:RemoveEventListener("PLAYER_SOFT_ENEMY_CHANGED", Update)
        owner:RemoveEventListener("PLAYER_SOFT_FRIEND_CHANGED", Update)
        owner:RemoveEventListener("PLAYER_SOFT_INTERACT_CHANGED", Update)
    end

    if (self.aggro or self.insecure) and enabled then
        owner:AddEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
        owner:AddEventListener("UNIT_THREAT_LIST_UPDATE", Update)
    else
        owner:RemoveEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
        owner:RemoveEventListener("UNIT_THREAT_LIST_UPDATE", Update)
    end

    if self.stealth and enabled then
        owner:AddEventListener("UPDATE_STEALTH", Update, true)
    else
        owner:RemoveEventListener("UPDATE_STEALTH", Update)
    end

    if self.mounted and enabled then
        owner:AddEventListener("PLAYER_MOUNT_DISPLAY_CHANGED", Update, true)
        owner:AddEventListener("UPDATE_SHAPESHIFT_FORM", Update, true)
    else
        owner:RemoveEventListener("PLAYER_MOUNT_DISPLAY_CHANGED", Update)
        owner:RemoveEventListener("UPDATE_SHAPESHIFT_FORM", Update)
    end

    if self.lossControl and enabled then
        owner:AddEventListener("LOSS_OF_CONTROL_ADDED", Update, true)
        owner:AddEventListener("LOSS_OF_CONTROL_UPDATE", Update, true)
    else
        owner:RemoveEventListener("LOSS_OF_CONTROL_ADDED", Update)
        owner:RemoveEventListener("LOSS_OF_CONTROL_UPDATE", Update)
    end

    if self.guildmate and enabled then
        owner:AddEventListener("UNIT_GUILD_UPDATE", Update)
        owner:AddEventListener("PLAYER_GUILD_UPDATE", Update, true)
    else
        owner:RemoveEventListener("UNIT_GUILD_UPDATE", Update)
        owner:RemoveEventListener("PLAYER_GUILD_UPDATE", Update)
    end

    if self.otherParty and enabled then
        owner:AddEventListener("GROUP_ROSTER_UPDATE", Update, true)
        owner:AddEventListener("UNIT_NAME_UPDATE", Update)
    else
        owner:RemoveEventListener("GROUP_ROSTER_UPDATE", Update)
        owner:RemoveEventListener("UNIT_NAME_UPDATE", Update)
    end

    if self.mouseover and enabled then
        owner:AddEventListener("UPDATE_MOUSEOVER_UNIT", Update, true)
    else
        owner:RemoveEventListener("UPDATE_MOUSEOVER_UNIT", Update)
    end

    if self.targetYou and enabled then
        owner:AddEventListener("UNIT_TARGET", Update)
    else
        owner:RemoveEventListener("UNIT_TARGET", Update)
    end

    if self.absorb and enabled then
        owner:AddEventListener("UNIT_ABSORB_AMOUNT_CHANGED", Update)
    else
        owner:RemoveEventListener("UNIT_ABSORB_AMOUNT_CHANGED", Update)
    end

    if (self.stagger or self.lowHealth) and enabled then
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
        owner:AddEventListener("UNIT_POWER_FREQUENT", Update)
        owner:AddEventListener("UNIT_DISPLAYPOWER", Update)
        owner:AddEventListener("UNIT_MAXPOWER", Update)
    else
        owner:RemoveEventListener("UNIT_POWER_FREQUENT", Update)
        owner:RemoveEventListener("UNIT_DISPLAYPOWER", Update)
        owner:RemoveEventListener("UNIT_MAXPOWER", Update)
    end

    if (self.charmed or self.feign) and enabled then
        owner:AddEventListener("UNIT_FLAGS", Update)
    else
        owner:RemoveEventListener("UNIT_FLAGS", Update)
    end

    if (self.enemyPlayer or self.friendlyPlayer) and enabled then
        owner:AddEventListener("UNIT_FACTION", Update)
    else
        owner:RemoveEventListener("UNIT_FACTION", Update)
    end

    if self.interruptible and enabled then
        owner:AddEventListener("UNIT_SPELLCAST_START", Update)
        owner:AddEventListener("UNIT_SPELLCAST_STOP", Update)
        owner:AddEventListener("UNIT_SPELLCAST_CHANNEL_START", Update)
        owner:AddEventListener("UNIT_SPELLCAST_CHANNEL_STOP", Update)
        owner:AddEventListener("UNIT_SPELLCAST_EMPOWER_START", Update)
        owner:AddEventListener("UNIT_SPELLCAST_EMPOWER_STOP", Update)
        owner:AddEventListener("UNIT_SPELLCAST_INTERRUPTED", Update)
        owner:AddEventListener("UNIT_SPELLCAST_FAILED", Update)
        owner:AddEventListener("UNIT_SPELLCAST_INTERRUPTIBLE", Update)
        owner:AddEventListener("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", Update)
    else
        owner:RemoveEventListener("UNIT_SPELLCAST_START", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_STOP", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_CHANNEL_START", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_CHANNEL_STOP", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_EMPOWER_START", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_EMPOWER_STOP", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_INTERRUPTED", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_FAILED", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_INTERRUPTIBLE", Update)
        owner:RemoveEventListener("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", Update)
    end

    if self.hover and enabled then
        if not self.hoverHooked then
            owner:HookScript("OnEnter", HoverHook)
            owner:HookScript("OnLeave", HoverHook)

            self.hoverHooked = true
        end
    end

    if enabled then
        self:Show()
    else
        self:Hide()
    end
end

-------------------------------------------------
-- MARK: Setters
-------------------------------------------------

---@param self HighlightWidget
---@param size number
local function SetSize(self, size)
    self.size = size

    P.ClearPoints(self.targetGlow)
    P.ClearPoints(self.focusGlow)
    P.ClearPoints(self.softTargetGlow)
    P.ClearPoints(self.aggroGlow)
    P.ClearPoints(self.unitMouseoverGlow)
    P.ClearPoints(self.targetYouGlow)
    P.ClearPoints(self.absorbGlow)
    P.ClearPoints(self.staggerGlow)
    P.ClearPoints(self.charmedGlow)
    P.ClearPoints(self.feignGlow)
    P.ClearPoints(self.enemyPlayerGlow)
    P.ClearPoints(self.lowHealthGlow)
    P.ClearPoints(self.lowManaGlow)
    P.ClearPoints(self.friendlyPlayerGlow)
    P.ClearPoints(self.interruptibleGlow)
    P.ClearPoints(self.insecureGlow)
    P.ClearPoints(self.stealthGlow)
    P.ClearPoints(self.mountedGlow)
    P.ClearPoints(self.lossControlGlow)
    P.ClearPoints(self.guildmateGlow)
    P.ClearPoints(self.otherPartyGlow)
    P.ClearPoints(self.mouseoverGlow)

    if size < 0 then
        size = math.abs(size)
        P.Point(self.targetGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.targetGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.focusGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.focusGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.softTargetGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.softTargetGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.aggroGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.aggroGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.unitMouseoverGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.unitMouseoverGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.targetYouGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.targetYouGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.absorbGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.absorbGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.staggerGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.staggerGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.charmedGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.charmedGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.feignGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.feignGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.enemyPlayerGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.enemyPlayerGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.lowHealthGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.lowHealthGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.lowManaGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.lowManaGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.friendlyPlayerGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.friendlyPlayerGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.interruptibleGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.interruptibleGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.insecureGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.insecureGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.stealthGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.stealthGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.mountedGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.mountedGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.lossControlGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.lossControlGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.guildmateGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.guildmateGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.otherPartyGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.otherPartyGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
        P.Point(self.mouseoverGlow, "TOPLEFT", self._owner, "TOPLEFT")
        P.Point(self.mouseoverGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT")
    else
        P.Point(self.targetGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.targetGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.focusGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.focusGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.softTargetGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.softTargetGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.aggroGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.aggroGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.unitMouseoverGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.unitMouseoverGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.targetYouGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.targetYouGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.absorbGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.absorbGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.staggerGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.staggerGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.charmedGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.charmedGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.feignGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.feignGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.enemyPlayerGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.enemyPlayerGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.lowHealthGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.lowHealthGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.lowManaGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.lowManaGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.friendlyPlayerGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.friendlyPlayerGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.interruptibleGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.interruptibleGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.insecureGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.insecureGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.stealthGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.stealthGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.mountedGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.mountedGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.lossControlGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.lossControlGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.guildmateGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.guildmateGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.otherPartyGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.otherPartyGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
        P.Point(self.mouseoverGlow, "TOPLEFT", self._owner, "TOPLEFT", -size, size)
        P.Point(self.mouseoverGlow, "BOTTOMRIGHT", self._owner, "BOTTOMRIGHT", size, -size)
    end

    self.targetGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.focusGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.softTargetGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.aggroGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.unitMouseoverGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.targetYouGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.absorbGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.staggerGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.charmedGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.feignGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.enemyPlayerGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.lowHealthGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.lowManaGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.friendlyPlayerGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.interruptibleGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.insecureGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.stealthGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.mountedGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.lossControlGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.guildmateGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.otherPartyGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self.mouseoverGlow:SetBackdrop({ edgeFile = Cell.vars.whiteTexture, edgeSize = P.Scale(size) })
    self:SetColor()

    self:UpdateListeners()
end

---@param self HighlightWidget
local function SetColor(self)
    local colors = DB.GetColors().highlight
    self.targetGlow:SetBackdropBorderColor(unpack(colors.target))
    self.mouseoverGlow:SetBackdropBorderColor(unpack(colors.hover))
    local focusColor = colors.focus or { 1, 0.82, 0, 1 }
    self.focusGlow:SetBackdropBorderColor(unpack(focusColor))
    local softTargetColor = colors.softTarget or { 0.25, 0.85, 1, 1 }
    self.softTargetGlow:SetBackdropBorderColor(unpack(softTargetColor))
    local aggroColor = colors.aggro or { 1, 0.45, 0, 1 }
    self.aggroGlow:SetBackdropBorderColor(unpack(aggroColor))
    local mouseoverColor = colors.mouseover or { 0.55, 0.85, 1, 1 }
    self.unitMouseoverGlow:SetBackdropBorderColor(unpack(mouseoverColor))
    local targetYouColor = colors.targetYou or { 0.85, 0.2, 1, 1 }
    self.targetYouGlow:SetBackdropBorderColor(unpack(targetYouColor))
    local absorbColor = colors.absorb or { 0.65, 0.85, 1, 1 }
    self.absorbGlow:SetBackdropBorderColor(unpack(absorbColor))
    local staggerColor = colors.stagger or { 1, 0.62, 0.12, 1 }
    self.staggerGlow:SetBackdropBorderColor(unpack(staggerColor))
    local charmedColor = colors.charmed or { 0.72, 0.35, 0.95, 1 }
    self.charmedGlow:SetBackdropBorderColor(unpack(charmedColor))
    local feignColor = colors.feign or { 0.8, 0.68, 0.28, 1 }
    self.feignGlow:SetBackdropBorderColor(unpack(feignColor))
    local enemyPlayerColor = colors.enemyPlayer or { 0.9, 0.12, 0.18, 1 }
    self.enemyPlayerGlow:SetBackdropBorderColor(unpack(enemyPlayerColor))
    local lowHealthColor = colors.lowHealth or { 0.62, 0.04, 0.06, 1 }
    self.lowHealthGlow:SetBackdropBorderColor(unpack(lowHealthColor))
    local lowManaColor = colors.lowMana or { 0.15, 0.4, 0.95, 1 }
    self.lowManaGlow:SetBackdropBorderColor(unpack(lowManaColor))
    local friendlyPlayerColor = colors.friendlyPlayer or { 0.2, 0.82, 0.35, 1 }
    self.friendlyPlayerGlow:SetBackdropBorderColor(unpack(friendlyPlayerColor))
    local interruptibleColor = colors.interruptible or { 0.1, 0.95, 0.8, 1 }
    self.interruptibleGlow:SetBackdropBorderColor(unpack(interruptibleColor))
    local insecureColor = colors.insecure or { 0.85, 1, 0.15, 1 }
    self.insecureGlow:SetBackdropBorderColor(unpack(insecureColor))
    local stealthColor = colors.stealth or { 0.55, 0.4, 0.95, 1 }
    self.stealthGlow:SetBackdropBorderColor(unpack(stealthColor))
    local mountedColor = colors.mounted or { 0.62, 0.38, 0.16, 1 }
    self.mountedGlow:SetBackdropBorderColor(unpack(mountedColor))
    local lossControlColor = colors.lossControl or { 0.85, 0.45, 0.55, 1 }
    self.lossControlGlow:SetBackdropBorderColor(unpack(lossControlColor))
    local guildmateColor = colors.guildmate or { 0.93, 0.78, 0.32, 1 }
    self.guildmateGlow:SetBackdropBorderColor(unpack(guildmateColor))
    local otherPartyColor = colors.otherParty or { 0.45, 0.62, 0.82, 1 }
    self.otherPartyGlow:SetBackdropBorderColor(unpack(otherPartyColor))
end

---@param self HighlightWidget
---@param enabled boolean
local function SetLowMana(self, enabled)
    self.lowMana = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetFriendlyPlayer(self, enabled)
    self.friendlyPlayer = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetInterruptible(self, enabled)
    self.interruptible = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetInsecure(self, enabled)
    self.insecure = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetStealth(self, enabled)
    self.stealth = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetMounted(self, enabled)
    self.mounted = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetLossControl(self, enabled)
    self.lossControl = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetGuildmate(self, enabled)
    self.guildmate = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetOtherParty(self, enabled)
    self.otherParty = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetLowHealth(self, enabled)
    self.lowHealth = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetEnemyPlayer(self, enabled)
    self.enemyPlayer = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetFeign(self, enabled)
    self.feign = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetCharmed(self, enabled)
    self.charmed = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetStagger(self, enabled)
    self.stagger = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetAbsorb(self, enabled)
    self.absorb = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetTargetYou(self, enabled)
    self.targetYou = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetMouseover(self, enabled)
    self.mouseover = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetAggro(self, enabled)
    self.aggro = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetSoftTarget(self, enabled)
    self.softTarget = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetFocus(self, enabled)
    self.focus = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetTarget(self, enabled)
    self.target = enabled
    self:UpdateListeners()
end

---@param self HighlightWidget
---@param enabled boolean
local function SetHover(self, enabled)
    self.hover = enabled
    self:UpdateListeners()
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateHighlight(button)
    ---@class HighlightWidget: Frame, BaseWidget
    local highlight = CreateFrame("Frame", nil, button)
    button.widgets.highlight = highlight

    local targetGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    targetGlow:SetIgnoreParentAlpha(true)
    targetGlow:SetFrameLevel(button:GetFrameLevel() + 2)
    targetGlow:Hide()
    highlight.targetGlow = targetGlow

    local focusGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    focusGlow:SetIgnoreParentAlpha(true)
    focusGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    focusGlow:Hide()
    highlight.focusGlow = focusGlow

    local softTargetGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    softTargetGlow:SetIgnoreParentAlpha(true)
    softTargetGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    softTargetGlow:Hide()
    highlight.softTargetGlow = softTargetGlow

    local aggroGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    aggroGlow:SetIgnoreParentAlpha(true)
    aggroGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    aggroGlow:Hide()
    highlight.aggroGlow = aggroGlow

    local unitMouseoverGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    unitMouseoverGlow:SetIgnoreParentAlpha(true)
    unitMouseoverGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    unitMouseoverGlow:Hide()
    highlight.unitMouseoverGlow = unitMouseoverGlow

    local targetYouGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    targetYouGlow:SetIgnoreParentAlpha(true)
    targetYouGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    targetYouGlow:Hide()
    highlight.targetYouGlow = targetYouGlow

    local absorbGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    absorbGlow:SetIgnoreParentAlpha(true)
    absorbGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    absorbGlow:Hide()
    highlight.absorbGlow = absorbGlow

    local staggerGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    staggerGlow:SetIgnoreParentAlpha(true)
    staggerGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    staggerGlow:Hide()
    highlight.staggerGlow = staggerGlow

    local charmedGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    charmedGlow:SetIgnoreParentAlpha(true)
    charmedGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    charmedGlow:Hide()
    highlight.charmedGlow = charmedGlow

    local feignGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    feignGlow:SetIgnoreParentAlpha(true)
    feignGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    feignGlow:Hide()
    highlight.feignGlow = feignGlow

    local enemyPlayerGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    enemyPlayerGlow:SetIgnoreParentAlpha(true)
    enemyPlayerGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    enemyPlayerGlow:Hide()
    highlight.enemyPlayerGlow = enemyPlayerGlow

    local lowHealthGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    lowHealthGlow:SetIgnoreParentAlpha(true)
    lowHealthGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    lowHealthGlow:Hide()
    highlight.lowHealthGlow = lowHealthGlow

    local lowManaGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    lowManaGlow:SetIgnoreParentAlpha(true)
    lowManaGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    lowManaGlow:Hide()
    highlight.lowManaGlow = lowManaGlow

    local friendlyPlayerGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    friendlyPlayerGlow:SetIgnoreParentAlpha(true)
    friendlyPlayerGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    friendlyPlayerGlow:Hide()
    highlight.friendlyPlayerGlow = friendlyPlayerGlow

    local interruptibleGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    interruptibleGlow:SetIgnoreParentAlpha(true)
    interruptibleGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    interruptibleGlow:Hide()
    highlight.interruptibleGlow = interruptibleGlow

    local insecureGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    insecureGlow:SetIgnoreParentAlpha(true)
    insecureGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    insecureGlow:Hide()
    highlight.insecureGlow = insecureGlow

    local stealthGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    stealthGlow:SetIgnoreParentAlpha(true)
    stealthGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    stealthGlow:Hide()
    highlight.stealthGlow = stealthGlow

    local mountedGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    mountedGlow:SetIgnoreParentAlpha(true)
    mountedGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    mountedGlow:Hide()
    highlight.mountedGlow = mountedGlow

    local lossControlGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    lossControlGlow:SetIgnoreParentAlpha(true)
    lossControlGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    lossControlGlow:Hide()
    highlight.lossControlGlow = lossControlGlow

    local guildmateGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    guildmateGlow:SetIgnoreParentAlpha(true)
    guildmateGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    guildmateGlow:Hide()
    highlight.guildmateGlow = guildmateGlow

    local otherPartyGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    otherPartyGlow:SetIgnoreParentAlpha(true)
    otherPartyGlow:SetFrameLevel(button:GetFrameLevel() + 3)
    otherPartyGlow:Hide()
    highlight.otherPartyGlow = otherPartyGlow

    local mouseoverGlow = CreateFrame("Frame", nil, highlight, "BackdropTemplate")
    mouseoverGlow:SetIgnoreParentAlpha(true)
    mouseoverGlow:SetFrameLevel(button:GetFrameLevel() + 4)
    mouseoverGlow:Hide()
    highlight.mouseoverGlow = mouseoverGlow

    highlight.enabled = false
    highlight.id = const.WIDGET_KIND.HIGHLIGHT
    highlight._isSelected = false
    highlight._owner = button

    highlight.hover = true
    highlight.target = true
    highlight.focus = false
    highlight.softTarget = false
    highlight.aggro = false
    highlight.mouseover = false
    highlight.targetYou = false
    highlight.absorb = false
    highlight.stagger = false
    highlight.charmed = false
    highlight.feign = false
    highlight.enemyPlayer = false
    highlight.lowHealth = false
    highlight.lowMana = false
    highlight.friendlyPlayer = false
    highlight.interruptible = false
    highlight.insecure = false
    highlight.stealth = false
    highlight.mounted = false
    highlight.lossControl = false
    highlight.guildmate = false
    highlight.otherParty = false
    highlight.size = 1

    highlight.hoverHooked = false

    highlight.TargetCheck = TargetCheck
    highlight.FocusCheck = FocusCheck
    highlight.SoftTargetCheck = SoftTargetCheck
    highlight.AggroCheck = AggroCheck
    highlight.UnitMouseoverCheck = UnitMouseoverCheck
    highlight.TargetYouCheck = TargetYouCheck
    highlight.AbsorbCheck = AbsorbCheck
    highlight.StaggerCheck = StaggerCheck
    highlight.CharmedCheck = CharmedCheck
    highlight.FeignCheck = FeignCheck
    highlight.EnemyPlayerCheck = EnemyPlayerCheck
    highlight.LowHealthCheck = LowHealthCheck
    highlight.LowManaCheck = LowManaCheck
    highlight.FriendlyPlayerCheck = FriendlyPlayerCheck
    highlight.InterruptibleCheck = InterruptibleCheck
    highlight.InsecureCheck = InsecureCheck
    highlight.StealthCheck = StealthCheck
    highlight.MountedCheck = MountedCheck
    highlight.LossControlCheck = LossControlCheck
    highlight.GuildmateCheck = GuildmateCheck
    highlight.OtherPartyCheck = OtherPartyCheck
    highlight.MouseOverCheck = MouseOverCheck

    highlight.Update = Update
    highlight.Enable = Enable
    highlight.Disable = Disable
    highlight.UpdateListeners = UpdateListeners

    highlight.SetSize = SetSize
    highlight.SetColor = SetColor
    highlight.SetHover = SetHover
    highlight.SetTarget = SetTarget
    highlight.SetFocus = SetFocus
    highlight.SetSoftTarget = SetSoftTarget
    highlight.SetAggro = SetAggro
    highlight.SetMouseover = SetMouseover
    highlight.SetTargetYou = SetTargetYou
    highlight.SetAbsorb = SetAbsorb
    highlight.SetStagger = SetStagger
    highlight.SetCharmed = SetCharmed
    highlight.SetFeign = SetFeign
    highlight.SetEnemyPlayer = SetEnemyPlayer
    highlight.SetLowHealth = SetLowHealth
    highlight.SetLowMana = SetLowMana
    highlight.SetFriendlyPlayer = SetFriendlyPlayer
    highlight.SetInterruptible = SetInterruptible
    highlight.SetInsecure = SetInsecure
    highlight.SetStealth = SetStealth
    highlight.SetMounted = SetMounted
    highlight.SetLossControl = SetLossControl
    highlight.SetGuildmate = SetGuildmate
    highlight.SetOtherParty = SetOtherParty
    highlight.SetEnabled = W.SetEnabled
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.HIGHLIGHT, W.CreateHighlight)
