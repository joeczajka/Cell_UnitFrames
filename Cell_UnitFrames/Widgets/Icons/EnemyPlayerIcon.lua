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

menu:AddWidget(const.WIDGET_KIND.ENEMY_PLAYER_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateEnemyPlayerIconWidget(button, unit, setting, subSetting)
    button.widgets.enemyPlayerIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateEnemyPlayerIconWidget, const.WIDGET_KIND.ENEMY_PLAYER_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local enemyPlayerIcon = button.widgets.enemyPlayerIcon
    if not enemyPlayerIcon.enabled then
        enemyPlayerIcon:Hide()
        return
    end

    if Util.SafeUnitIsEnemyPlayer(unit) then
        enemyPlayerIcon:Show()
    elseif enemyPlayerIcon._isSelected then
        enemyPlayerIcon:Show()
    else
        enemyPlayerIcon:Hide()
    end
end

---@param self EnemyPlayerIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_FACTION", Update)
    return true
end

---@param self EnemyPlayerIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_FACTION", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateEnemyPlayerIcon(button)
    ---@class EnemyPlayerIconWidget: Frame, BaseWidget
    local enemyPlayerIcon = CreateFrame("Frame", button:GetName() .. "_EnemyPlayerIcon", button)
    button.widgets.enemyPlayerIcon = enemyPlayerIcon

    enemyPlayerIcon:SetPoint("LEFT", 0, 0)
    enemyPlayerIcon.enabled = false
    enemyPlayerIcon.id = const.WIDGET_KIND.ENEMY_PLAYER_ICON
    enemyPlayerIcon._isSelected = false
    enemyPlayerIcon._owner = button

    enemyPlayerIcon.tex = enemyPlayerIcon:CreateTexture(nil, "ARTWORK")
    enemyPlayerIcon.tex:SetAllPoints(enemyPlayerIcon)
    enemyPlayerIcon.tex:SetTexture("Interface\\Icons\\INV_BannerPVP_02")

    function enemyPlayerIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    enemyPlayerIcon.Enable = Enable
    enemyPlayerIcon.Disable = Disable
    enemyPlayerIcon.Update = Update

    enemyPlayerIcon.SetEnabled = W.SetEnabled
    enemyPlayerIcon.SetPosition = W.SetPosition
    enemyPlayerIcon._SetIsSelected = W.SetIsSelected
    enemyPlayerIcon.SetWidgetSize = W.SetWidgetSize
    enemyPlayerIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.ENEMY_PLAYER_ICON, W.CreateEnemyPlayerIcon)
