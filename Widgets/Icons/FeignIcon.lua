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

menu:AddWidget(const.WIDGET_KIND.FEIGN_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateFeignIconWidget(button, unit, setting, subSetting)
    button.widgets.feignIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateFeignIconWidget, const.WIDGET_KIND.FEIGN_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local feignIcon = button.widgets.feignIcon
    if not feignIcon.enabled then
        feignIcon:Hide()
        return
    end

    if Util.SafeUnitIsFeignDeath(unit) then
        feignIcon:Show()
    elseif feignIcon._isSelected then
        feignIcon:Show()
    else
        feignIcon:Hide()
    end
end

---@param self FeignIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_FLAGS", Update)
    return true
end

---@param self FeignIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_FLAGS", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateFeignIcon(button)
    ---@class FeignIconWidget: Frame, BaseWidget
    local feignIcon = CreateFrame("Frame", button:GetName() .. "_FeignIcon", button)
    button.widgets.feignIcon = feignIcon

    feignIcon:SetPoint("TOPRIGHT", 0, 0)
    feignIcon.enabled = false
    feignIcon.id = const.WIDGET_KIND.FEIGN_ICON
    feignIcon._isSelected = false
    feignIcon._owner = button

    feignIcon.tex = feignIcon:CreateTexture(nil, "ARTWORK")
    feignIcon.tex:SetAllPoints(feignIcon)
    feignIcon.tex:SetTexture("Interface\\Icons\\Ability_Rogue_FeignDeath")

    function feignIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    feignIcon.Enable = Enable
    feignIcon.Disable = Disable
    feignIcon.Update = Update

    feignIcon.SetEnabled = W.SetEnabled
    feignIcon.SetPosition = W.SetPosition
    feignIcon._SetIsSelected = W.SetIsSelected
    feignIcon.SetWidgetSize = W.SetWidgetSize
    feignIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.FEIGN_ICON, W.CreateFeignIcon)
