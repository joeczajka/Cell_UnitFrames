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

menu:AddWidget(const.WIDGET_KIND.RESURRECT_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateResurrectIconWidget(button, unit, setting, subSetting)
    button.widgets.resurrectIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateResurrectIconWidget, const.WIDGET_KIND.RESURRECT_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local resurrectIcon = button.widgets.resurrectIcon
    if not resurrectIcon.enabled then
        resurrectIcon:Hide()
        return
    end

    if Util.SafeUnitHasIncomingResurrection(unit) then
        resurrectIcon:Show()
    elseif resurrectIcon._isSelected then
        resurrectIcon:Show()
    else
        resurrectIcon:Hide()
    end
end

---@param self ResurrectIconWidget
local function Enable(self)
    self._owner:AddEventListener("INCOMING_RESURRECT_CHANGED", Update)
    return true
end

---@param self ResurrectIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("INCOMING_RESURRECT_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateResurrectIcon(button)
    ---@class ResurrectIconWidget: Frame, BaseWidget
    local resurrectIcon = CreateFrame("Frame", button:GetName() .. "_ResurrectIcon", button)
    button.widgets.resurrectIcon = resurrectIcon

    resurrectIcon:SetPoint("CENTER", 0, 0)
    resurrectIcon.enabled = false
    resurrectIcon.id = const.WIDGET_KIND.RESURRECT_ICON
    resurrectIcon._isSelected = false
    resurrectIcon._owner = button

    resurrectIcon.tex = resurrectIcon:CreateTexture(nil, "ARTWORK")
    resurrectIcon.tex:SetAllPoints(resurrectIcon)
    resurrectIcon.tex:SetTexture("Interface\\RaidFrame\\Raid-Icon-Rez")

    function resurrectIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    resurrectIcon.Enable = Enable
    resurrectIcon.Disable = Disable
    resurrectIcon.Update = Update

    resurrectIcon.SetEnabled = W.SetEnabled
    resurrectIcon.SetPosition = W.SetPosition
    resurrectIcon._SetIsSelected = W.SetIsSelected
    resurrectIcon.SetWidgetSize = W.SetWidgetSize
    resurrectIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.RESURRECT_ICON, W.CreateResurrectIcon)
