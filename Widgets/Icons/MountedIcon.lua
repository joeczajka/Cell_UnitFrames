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

menu:AddWidget(const.WIDGET_KIND.MOUNTED_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateMountedIconWidget(button, unit, setting, subSetting)
    button.widgets.mountedIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateMountedIconWidget, const.WIDGET_KIND.MOUNTED_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local mountedIcon = button.widgets.mountedIcon
    if not mountedIcon.enabled then
        mountedIcon:Hide()
        return
    end

    if Util.SafeUnitIsMounted(unit) then
        mountedIcon:Show()
    elseif mountedIcon._isSelected then
        mountedIcon:Show()
    else
        mountedIcon:Hide()
    end
end

---@param self MountedIconWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_MOUNT_DISPLAY_CHANGED", Update, true)
    self._owner:AddEventListener("UPDATE_SHAPESHIFT_FORM", Update, true)
    return true
end

---@param self MountedIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_MOUNT_DISPLAY_CHANGED", Update)
    self._owner:RemoveEventListener("UPDATE_SHAPESHIFT_FORM", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateMountedIcon(button)
    ---@class MountedIconWidget: Frame, BaseWidget
    local mountedIcon = CreateFrame("Frame", button:GetName() .. "_MountedIcon", button)
    button.widgets.mountedIcon = mountedIcon

    mountedIcon:SetPoint("BOTTOM", 0, 0)
    mountedIcon.enabled = false
    mountedIcon.id = const.WIDGET_KIND.MOUNTED_ICON
    mountedIcon._isSelected = false
    mountedIcon._owner = button

    mountedIcon.tex = mountedIcon:CreateTexture(nil, "ARTWORK")
    mountedIcon.tex:SetAllPoints(mountedIcon)
    mountedIcon.tex:SetTexture("Interface\\Icons\\Ability_Mount_RidingHorse")

    function mountedIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    mountedIcon.Enable = Enable
    mountedIcon.Disable = Disable
    mountedIcon.Update = Update

    mountedIcon.SetEnabled = W.SetEnabled
    mountedIcon.SetPosition = W.SetPosition
    mountedIcon._SetIsSelected = W.SetIsSelected
    mountedIcon.SetWidgetSize = W.SetWidgetSize
    mountedIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.MOUNTED_ICON, W.CreateMountedIcon)
