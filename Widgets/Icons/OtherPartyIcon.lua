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

menu:AddWidget(const.WIDGET_KIND.OTHER_PARTY_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateOtherPartyIconWidget(button, unit, setting, subSetting)
    button.widgets.otherPartyIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateOtherPartyIconWidget, const.WIDGET_KIND.OTHER_PARTY_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local otherPartyIcon = button.widgets.otherPartyIcon
    if not otherPartyIcon.enabled then
        otherPartyIcon:Hide()
        return
    end

    if Util.SafeUnitInOtherParty(unit) then
        otherPartyIcon:Show()
    elseif otherPartyIcon._isSelected then
        otherPartyIcon:Show()
    else
        otherPartyIcon:Hide()
    end
end

---@param self OtherPartyIconWidget
local function Enable(self)
    self._owner:AddEventListener("GROUP_ROSTER_UPDATE", Update, true)
    self._owner:AddEventListener("UNIT_NAME_UPDATE", Update)
    return true
end

---@param self OtherPartyIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("GROUP_ROSTER_UPDATE", Update)
    self._owner:RemoveEventListener("UNIT_NAME_UPDATE", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateOtherPartyIcon(button)
    ---@class OtherPartyIconWidget: Frame, BaseWidget
    local otherPartyIcon = CreateFrame("Frame", button:GetName() .. "_OtherPartyIcon", button)
    button.widgets.otherPartyIcon = otherPartyIcon

    otherPartyIcon:SetPoint("TOPRIGHT", 16, -16)
    otherPartyIcon.enabled = false
    otherPartyIcon.id = const.WIDGET_KIND.OTHER_PARTY_ICON
    otherPartyIcon._isSelected = false
    otherPartyIcon._owner = button

    otherPartyIcon.tex = otherPartyIcon:CreateTexture(nil, "ARTWORK")
    otherPartyIcon.tex:SetAllPoints(otherPartyIcon)
    otherPartyIcon.tex:SetTexture("Interface\\Icons\\INV_Misc_GroupNeedMore")

    function otherPartyIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    otherPartyIcon.Enable = Enable
    otherPartyIcon.Disable = Disable
    otherPartyIcon.Update = Update

    otherPartyIcon.SetEnabled = W.SetEnabled
    otherPartyIcon.SetPosition = W.SetPosition
    otherPartyIcon._SetIsSelected = W.SetIsSelected
    otherPartyIcon.SetWidgetSize = W.SetWidgetSize
    otherPartyIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.OTHER_PARTY_ICON, W.CreateOtherPartyIcon)
