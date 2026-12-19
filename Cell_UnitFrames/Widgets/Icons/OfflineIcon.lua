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

menu:AddWidget(const.WIDGET_KIND.OFFLINE_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateOfflineIconWidget(button, unit, setting, subSetting)
    button.widgets.offlineIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateOfflineIconWidget, const.WIDGET_KIND.OFFLINE_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local offlineIcon = button.widgets.offlineIcon
    if not offlineIcon.enabled then
        offlineIcon:Hide()
        return
    end

    local offline = Util.SafeUnitIsPlayer(unit) and not Util.SafeUnitIsConnected(unit)
    if offline then
        offlineIcon:Show()
    elseif offlineIcon._isSelected then
        offlineIcon:Show()
    else
        offlineIcon:Hide()
    end
end

---@param self OfflineIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_CONNECTION", Update)
    self._owner:AddEventListener("UNIT_FLAGS", Update)
    return true
end

---@param self OfflineIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_CONNECTION", Update)
    self._owner:RemoveEventListener("UNIT_FLAGS", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateOfflineIcon(button)
    ---@class OfflineIconWidget: Frame, BaseWidget
    local offlineIcon = CreateFrame("Frame", button:GetName() .. "_OfflineIcon", button)
    button.widgets.offlineIcon = offlineIcon

    offlineIcon:SetPoint("CENTER", 0, 0)
    offlineIcon.enabled = false
    offlineIcon.id = const.WIDGET_KIND.OFFLINE_ICON
    offlineIcon._isSelected = false
    offlineIcon._owner = button

    offlineIcon.tex = offlineIcon:CreateTexture(nil, "ARTWORK")
    offlineIcon.tex:SetAllPoints(offlineIcon)
    offlineIcon.tex:SetTexture("Interface\\CharacterFrame\\Disconnect-Icon")

    function offlineIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    offlineIcon.Enable = Enable
    offlineIcon.Disable = Disable
    offlineIcon.Update = Update

    offlineIcon.SetEnabled = W.SetEnabled
    offlineIcon.SetPosition = W.SetPosition
    offlineIcon._SetIsSelected = W.SetIsSelected
    offlineIcon.SetWidgetSize = W.SetWidgetSize
    offlineIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.OFFLINE_ICON, W.CreateOfflineIcon)
