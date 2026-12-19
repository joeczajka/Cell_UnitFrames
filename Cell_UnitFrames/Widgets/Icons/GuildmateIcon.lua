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

menu:AddWidget(const.WIDGET_KIND.GUILDMATE_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateGuildmateIconWidget(button, unit, setting, subSetting)
    button.widgets.guildmateIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateGuildmateIconWidget, const.WIDGET_KIND.GUILDMATE_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local guildmateIcon = button.widgets.guildmateIcon
    if not guildmateIcon.enabled then
        guildmateIcon:Hide()
        return
    end

    if Util.SafeUnitIsGuildmate(unit) then
        guildmateIcon:Show()
    elseif guildmateIcon._isSelected then
        guildmateIcon:Show()
    else
        guildmateIcon:Hide()
    end
end

---@param self GuildmateIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_GUILD_UPDATE", Update)
    self._owner:AddEventListener("PLAYER_GUILD_UPDATE", Update, true)
    return true
end

---@param self GuildmateIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_GUILD_UPDATE", Update)
    self._owner:RemoveEventListener("PLAYER_GUILD_UPDATE", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateGuildmateIcon(button)
    ---@class GuildmateIconWidget: Frame, BaseWidget
    local guildmateIcon = CreateFrame("Frame", button:GetName() .. "_GuildmateIcon", button)
    button.widgets.guildmateIcon = guildmateIcon

    guildmateIcon:SetPoint("TOPLEFT", -16, 16)
    guildmateIcon.enabled = false
    guildmateIcon.id = const.WIDGET_KIND.GUILDMATE_ICON
    guildmateIcon._isSelected = false
    guildmateIcon._owner = button

    guildmateIcon.tex = guildmateIcon:CreateTexture(nil, "ARTWORK")
    guildmateIcon.tex:SetAllPoints(guildmateIcon)
    guildmateIcon.tex:SetTexture("Interface\\Icons\\INV_Shirt_GuildTabard_01")

    function guildmateIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    guildmateIcon.Enable = Enable
    guildmateIcon.Disable = Disable
    guildmateIcon.Update = Update

    guildmateIcon.SetEnabled = W.SetEnabled
    guildmateIcon.SetPosition = W.SetPosition
    guildmateIcon._SetIsSelected = W.SetIsSelected
    guildmateIcon.SetWidgetSize = W.SetWidgetSize
    guildmateIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.GUILDMATE_ICON, W.CreateGuildmateIcon)
