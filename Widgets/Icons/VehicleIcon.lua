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

menu:AddWidget(const.WIDGET_KIND.VEHICLE_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateVehicleIconWidget(button, unit, setting, subSetting)
    button.widgets.vehicleIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateVehicleIconWidget, const.WIDGET_KIND.VEHICLE_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local vehicleIcon = button.widgets.vehicleIcon
    if not vehicleIcon.enabled then
        vehicleIcon:Hide()
        return
    end

    if Util.SafeUnitInVehicle(unit) then
        vehicleIcon:Show()
    elseif vehicleIcon._isSelected then
        vehicleIcon:Show()
    else
        vehicleIcon:Hide()
    end
end

---@param self VehicleIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_ENTERED_VEHICLE", Update)
    self._owner:AddEventListener("UNIT_EXITED_VEHICLE", Update)
    return true
end

---@param self VehicleIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_ENTERED_VEHICLE", Update)
    self._owner:RemoveEventListener("UNIT_EXITED_VEHICLE", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateVehicleIcon(button)
    ---@class VehicleIconWidget: Frame, BaseWidget
    local vehicleIcon = CreateFrame("Frame", button:GetName() .. "_VehicleIcon", button)
    button.widgets.vehicleIcon = vehicleIcon

    vehicleIcon:SetPoint("LEFT", 0, 0)
    vehicleIcon.enabled = false
    vehicleIcon.id = const.WIDGET_KIND.VEHICLE_ICON
    vehicleIcon._isSelected = false
    vehicleIcon._owner = button

    vehicleIcon.tex = vehicleIcon:CreateTexture(nil, "ARTWORK")
    vehicleIcon.tex:SetAllPoints(vehicleIcon)
    vehicleIcon.tex:SetTexture("Interface\\Vehicles\\UI-Vehicles-Button-Exit-Up")

    function vehicleIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    vehicleIcon.Enable = Enable
    vehicleIcon.Disable = Disable
    vehicleIcon.Update = Update

    vehicleIcon.SetEnabled = W.SetEnabled
    vehicleIcon.SetPosition = W.SetPosition
    vehicleIcon._SetIsSelected = W.SetIsSelected
    vehicleIcon.SetWidgetSize = W.SetWidgetSize
    vehicleIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.VEHICLE_ICON, W.CreateVehicleIcon)
