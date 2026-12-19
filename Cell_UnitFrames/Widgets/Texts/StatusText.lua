---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local Util = CUF.Util
local L = CUF.L

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.STATUS_TEXT,
    Builder.MenuOptions.TextColor,
    Builder.MenuOptions.FullAnchor,
    Builder.MenuOptions.Font,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateStatusTextWidget(button, unit, setting, subSetting)
    button.widgets.statusText.Update(button)
end

Handler:RegisterWidget(W.UpdateStatusTextWidget, const.WIDGET_KIND.STATUS_TEXT)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.unit
    if not unit then return end

    local statusText = button.widgets.statusText
    if not statusText.enabled then
        statusText:Hide()
        return
    end

    local text = Util.GetUnitStatusText(unit)
    if text then
        statusText:SetText(text)
        statusText:UpdateTextColor()
        statusText:Show()
    elseif statusText._isSelected then
        statusText:SetText(L.AFK)
        statusText:UpdateTextColor()
        statusText:Show()
    else
        statusText:SetText("")
        statusText:Hide()
    end
end

---@param self StatusTextWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_FLAGS_CHANGED", Update, true)
    self._owner:AddEventListener("UNIT_FLAGS", Update)
    self._owner:AddEventListener("UNIT_HEALTH", Update)
    self._owner:AddEventListener("UNIT_CONNECTION", Update)
    return true
end

---@param self StatusTextWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_FLAGS_CHANGED", Update)
    self._owner:RemoveEventListener("UNIT_FLAGS", Update)
    self._owner:RemoveEventListener("UNIT_HEALTH", Update)
    self._owner:RemoveEventListener("UNIT_CONNECTION", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateStatusText(button)
    ---@class StatusTextWidget: TextWidget
    local statusText = W.CreateBaseTextWidget(button, const.WIDGET_KIND.STATUS_TEXT)
    button.widgets.statusText = statusText

    function statusText:_OnIsSelected()
        self.Update(self._owner)
    end

    statusText.Update = Update
    statusText.Enable = Enable
    statusText.Disable = Disable
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.STATUS_TEXT, W.CreateStatusText)
