---@class CUF
local CUF = select(2, ...)

local Cell = CUF.Cell
local F = Cell.funcs

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local DB = CUF.DB
local Util = CUF.Util

local HOLD_TIME = 0.7
local FADE_TIME = 0.5
local CRITICAL_SCALE = 1.25

-- UNIT_COMBAT miss / avoid events (display localized label, not a number)
local MISS_EVENTS = {
    MISS = true,
    DODGE = true,
    PARRY = true,
    BLOCK = true,
    RESIST = true,
    ABSORB = true,
    IMMUNE = true,
    EVADE = true,
    DEFLECT = true,
    REFLECT = true,
    INTERRUPT = true,
}

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.COMBAT_TEXT,
    Builder.MenuOptions.FullAnchor,
    Builder.MenuOptions.Font,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateCombatTextWidget(button, unit, setting, subSetting)
    local widget = button.widgets.combatText
    if not widget then return end

    if not setting or setting == const.OPTION_KIND.COLOR then
        widget:RefreshColors()
    end
end

Handler:RegisterWidget(W.UpdateCombatTextWidget, const.WIDGET_KIND.COMBAT_TEXT)

-------------------------------------------------
-- MARK: Helpers
-------------------------------------------------

---@param amount number
---@return string
local function FormatAmount(amount)
    if Util.SecretAbbrevNumber and (Cell.isMidnight and not Util.IsSafeNumber(amount)) then
        return Util.SecretAbbrevNumber(amount)
    end
    amount = math.floor(amount + 0.5)
    if amount < 0 then
        amount = -amount
    end
    if F.FormatNumber then
        return F.FormatNumber(amount)
    end
    if amount >= 1000000 then
        return string.format("%.1fm", amount / 1000000)
    elseif amount >= 1000 then
        return string.format("%.1fk", amount / 1000)
    end
    return tostring(amount)
end

---@param combatEvent string
---@return string
local function MissLabel(combatEvent)
    if combatEvent ~= nil and F.IsSecretValue and F.IsSecretValue(combatEvent) then
        return "?"
    end
    local key = "COMBAT_TEXT_" .. combatEvent
    local localized = _G[key]
    if type(localized) == "string" and localized ~= "" then
        return localized
    end
    localized = _G[combatEvent]
    if type(localized) == "string" and localized ~= "" then
        return localized
    end
    return combatEvent
end

-------------------------------------------------
-- MARK: Feedback display
-------------------------------------------------

---@param self CombatTextWidget
---@param text string
---@param r number
---@param g number
---@param b number
---@param critical boolean?
local function ShowFeedback(self, text, r, g, b, critical)
    self.text:SetText(text)
    self.text:SetTextColor(r, g, b, 1)

    local base = self.baseFontSize or 14
    local size = critical and math.floor(base * CRITICAL_SCALE + 0.5) or base
    local font, _, flags = self.text:GetFont()
    if font then
        self.text:SetFont(font, size, flags)
    end

    self:SetAlpha(1)
    self:Show()
    self._elapsed = 0
    self:SetScript("OnUpdate", function(frame, elapsed)
        frame._elapsed = frame._elapsed + elapsed
        if frame._elapsed < HOLD_TIME then
            return
        end
        local t = (frame._elapsed - HOLD_TIME) / FADE_TIME
        if t >= 1 then
            frame:SetScript("OnUpdate", nil)
            frame:Hide()
            frame:SetAlpha(1)
        else
            frame:SetAlpha(1 - t)
        end
    end)
end

-------------------------------------------------
-- MARK: Update / Events
-------------------------------------------------

---@param button CUFUnitButton
---@param event string?
---@param unit UnitToken?
---@param combatEvent string?
---@param flagText string?
---@param amount number?
local function Update(button, event, unit, combatEvent, flagText, amount)
    local combatText = button.widgets.combatText
    if not combatText or not combatText.enabled then
        return
    end

    -- Preview while editing this widget
    if combatText._isSelected and event ~= "UNIT_COMBAT" then
        local c = combatText.colors.healing
        ShowFeedback(combatText, "+1.2k", c[1], c[2], c[3], false)
        return
    end

    if event ~= "UNIT_COMBAT" then
        return
    end

    unit = unit or button.states.unit
    if not unit or not Util.SafeUnitIsUnit(unit, button.states.unit) then
        return
    end

    if combatEvent ~= nil and F.IsSecretValue and F.IsSecretValue(combatEvent) then
        return
    end
    combatEvent = combatEvent or ""
    if flagText ~= nil and F.IsSecretValue and F.IsSecretValue(flagText) then
        flagText = ""
    end
    flagText = flagText or ""
    amount = amount or 0
    local critical = (flagText == "CRITICAL" or flagText == "CRUSHING")
    local colors = combatText.colors

    if combatEvent == "HEAL" then
        if not Util.IsSafeNumber(amount) then
            -- Midnight: still show abbreviated secret amount when possible
            if not (Cell.isMidnight and amount ~= nil) then
                return
            end
        elseif amount <= 0 then
            return
        end
        local c = colors.healing
        ShowFeedback(combatText, "+" .. FormatAmount(amount), c[1], c[2], c[3], critical)
    elseif combatEvent == "WOUND" then
        if not Util.IsSafeNumber(amount) then
            if not (Cell.isMidnight and amount ~= nil) then
                return
            end
        elseif amount <= 0 then
            return
        end
        local c = colors.damage
        ShowFeedback(combatText, "-" .. FormatAmount(amount), c[1], c[2], c[3], critical)
    elseif MISS_EVENTS[combatEvent] then
        local c = colors.miss
        ShowFeedback(combatText, MissLabel(combatEvent), c[1], c[2], c[3], false)
    end
end

---@param self CombatTextWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_COMBAT", Update)
    self:Hide()
    return true
end

---@param self CombatTextWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_COMBAT", Update)
    self:SetScript("OnUpdate", nil)
    self:Hide()
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateCombatText(button)
    ---@class CombatTextWidget: TextWidget
    local combatText = W.CreateBaseTextWidget(button, const.WIDGET_KIND.COMBAT_TEXT)
    button.widgets.combatText = combatText

    combatText.baseFontSize = 14
    combatText.colors = {
        damage = { 1, 0.1, 0.1 },
        healing = { 0.1, 1, 0.1 },
        miss = { 1, 1, 1 },
    }

    ---@param styleTable WidgetTable
    local baseSetFontStyle = combatText.SetFontStyle
    function combatText:SetFontStyle(styleTable)
        baseSetFontStyle(self, styleTable)
        self.baseFontSize = styleTable.font and styleTable.font.size or 14
    end

    function combatText:RefreshColors()
        local colors = DB.GetColors().combatText
        if not colors then return end
        self.colors.damage = colors.damage or self.colors.damage
        self.colors.healing = colors.healing or self.colors.healing
        self.colors.miss = colors.miss or self.colors.miss
    end

    function combatText:_OnIsSelected()
        if self._isSelected and self.enabled then
            Update(button)
        elseif not self._isSelected then
            self:SetScript("OnUpdate", nil)
            self:Hide()
        end
    end

    combatText.ShowFeedback = ShowFeedback
    combatText.Update = Update
    combatText.Enable = Enable
    combatText.Disable = Disable

    combatText:RefreshColors()
    combatText:Hide()
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.COMBAT_TEXT, W.CreateCombatText)
