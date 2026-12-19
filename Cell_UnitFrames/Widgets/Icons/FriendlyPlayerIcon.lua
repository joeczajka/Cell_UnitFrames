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

menu:AddWidget(const.WIDGET_KIND.FRIENDLY_PLAYER_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateFriendlyPlayerIconWidget(button, unit, setting, subSetting)
    button.widgets.friendlyPlayerIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateFriendlyPlayerIconWidget, const.WIDGET_KIND.FRIENDLY_PLAYER_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local friendlyPlayerIcon = button.widgets.friendlyPlayerIcon
    if not friendlyPlayerIcon.enabled then
        friendlyPlayerIcon:Hide()
        return
    end

    if Util.SafeUnitIsFriendlyPlayer(unit) then
        friendlyPlayerIcon:Show()
    elseif friendlyPlayerIcon._isSelected then
        friendlyPlayerIcon:Show()
    else
        friendlyPlayerIcon:Hide()
    end
end

---@param self FriendlyPlayerIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_FACTION", Update)
    return true
end

---@param self FriendlyPlayerIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_FACTION", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateFriendlyPlayerIcon(button)
    ---@class FriendlyPlayerIconWidget: Frame, BaseWidget
    local friendlyPlayerIcon = CreateFrame("Frame", button:GetName() .. "_FriendlyPlayerIcon", button)
    button.widgets.friendlyPlayerIcon = friendlyPlayerIcon

    friendlyPlayerIcon:SetPoint("TOP", 0, 0)
    friendlyPlayerIcon.enabled = false
    friendlyPlayerIcon.id = const.WIDGET_KIND.FRIENDLY_PLAYER_ICON
    friendlyPlayerIcon._isSelected = false
    friendlyPlayerIcon._owner = button

    friendlyPlayerIcon.tex = friendlyPlayerIcon:CreateTexture(nil, "ARTWORK")
    friendlyPlayerIcon.tex:SetAllPoints(friendlyPlayerIcon)
    friendlyPlayerIcon.tex:SetTexture("Interface\\Icons\\INV_BannerPVP_01")

    function friendlyPlayerIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    friendlyPlayerIcon.Enable = Enable
    friendlyPlayerIcon.Disable = Disable
    friendlyPlayerIcon.Update = Update

    friendlyPlayerIcon.SetEnabled = W.SetEnabled
    friendlyPlayerIcon.SetPosition = W.SetPosition
    friendlyPlayerIcon._SetIsSelected = W.SetIsSelected
    friendlyPlayerIcon.SetWidgetSize = W.SetWidgetSize
    friendlyPlayerIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.FRIENDLY_PLAYER_ICON, W.CreateFriendlyPlayerIcon)
