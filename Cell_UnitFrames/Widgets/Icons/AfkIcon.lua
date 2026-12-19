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

menu:AddWidget(const.WIDGET_KIND.AFK_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateAfkIconWidget(button, unit, setting, subSetting)
    button.widgets.afkIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateAfkIconWidget, const.WIDGET_KIND.AFK_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local afkIcon = button.widgets.afkIcon
    if not afkIcon.enabled then
        afkIcon:Hide()
        return
    end

    if Util.SafeUnitIsAFK(unit) then
        afkIcon:Show()
    elseif afkIcon._isSelected then
        afkIcon:Show()
    else
        afkIcon:Hide()
    end
end

---@param self AfkIconWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_FLAGS_CHANGED", Update)
    return true
end

---@param self AfkIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_FLAGS_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateAfkIcon(button)
    ---@class AfkIconWidget: Frame, BaseWidget
    local afkIcon = CreateFrame("Frame", button:GetName() .. "_AfkIcon", button)
    button.widgets.afkIcon = afkIcon

    afkIcon:SetPoint("TOPLEFT", 0, 0)
    afkIcon.enabled = false
    afkIcon.id = const.WIDGET_KIND.AFK_ICON
    afkIcon._isSelected = false
    afkIcon._owner = button

    afkIcon.tex = afkIcon:CreateTexture(nil, "ARTWORK")
    afkIcon.tex:SetAllPoints(afkIcon)
    afkIcon.tex:SetTexture("Interface\\FriendsFrame\\StatusIcon-Away")

    function afkIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    afkIcon.Enable = Enable
    afkIcon.Disable = Disable
    afkIcon.Update = Update

    afkIcon.SetEnabled = W.SetEnabled
    afkIcon.SetPosition = W.SetPosition
    afkIcon._SetIsSelected = W.SetIsSelected
    afkIcon.SetWidgetSize = W.SetWidgetSize
    afkIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.AFK_ICON, W.CreateAfkIcon)
