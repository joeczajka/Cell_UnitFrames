---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local Util = CUF.Util

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.STEALTH_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateStealthIconWidget(button, unit, setting, subSetting)
    button.widgets.stealthIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateStealthIconWidget, const.WIDGET_KIND.STEALTH_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local stealthIcon = button.widgets.stealthIcon
    if not stealthIcon.enabled then
        stealthIcon:Hide()
        return
    end

    if Util.SafeUnitIsStealthed(unit) then
        stealthIcon:Show()
    elseif stealthIcon._isSelected then
        stealthIcon:Show()
    else
        stealthIcon:Hide()
    end
end

---@param self StealthIconWidget
local function Enable(self)
    self._owner:AddEventListener("UPDATE_STEALTH", Update, true)
    return true
end

---@param self StealthIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UPDATE_STEALTH", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateStealthIcon(button)
    ---@class StealthIconWidget: Frame, BaseWidget
    local stealthIcon = CreateFrame("Frame", button:GetName() .. "_StealthIcon", button)
    button.widgets.stealthIcon = stealthIcon

    stealthIcon:SetPoint("BOTTOM", 0, 0)
    stealthIcon.enabled = false
    stealthIcon.id = const.WIDGET_KIND.STEALTH_ICON
    stealthIcon._isSelected = false
    stealthIcon._owner = button

    stealthIcon.tex = stealthIcon:CreateTexture(nil, "ARTWORK")
    stealthIcon.tex:SetAllPoints(stealthIcon)
    stealthIcon.tex:SetTexture("Interface\\Icons\\Ability_Stealth")

    function stealthIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    stealthIcon.Enable = Enable
    stealthIcon.Disable = Disable
    stealthIcon.Update = Update

    stealthIcon.SetEnabled = W.SetEnabled
    stealthIcon.SetPosition = W.SetPosition
    stealthIcon._SetIsSelected = W.SetIsSelected
    stealthIcon.SetWidgetSize = W.SetWidgetSize
    stealthIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.STEALTH_ICON, W.CreateStealthIcon)
