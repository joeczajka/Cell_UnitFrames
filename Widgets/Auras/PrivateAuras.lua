---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local Util = CUF.Util
local P = CUF.PixelPerfect

local SLOT_COUNT = 2

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.PRIVATE_AURAS,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdatePrivateAurasWidget(button, unit, setting, subSetting)
    button.widgets.privateAuras.Update(button)
end

Handler:RegisterWidget(W.UpdatePrivateAurasWidget, const.WIDGET_KIND.PRIVATE_AURAS)

-------------------------------------------------
-- MARK: Anchors
-------------------------------------------------

---@param self PrivateAurasWidget
local function ClearAnchors(self)
    if not C_UnitAuras or not C_UnitAuras.RemovePrivateAuraAnchor then
        return
    end
    for _, slot in ipairs(self.slots) do
        if slot.auraAnchorID then
            pcall(C_UnitAuras.RemovePrivateAuraAnchor, slot.auraAnchorID)
            slot.auraAnchorID = nil
        end
    end
end

---@param self PrivateAurasWidget
---@param unit UnitToken?
local function ApplyAnchors(self, unit)
    if self._combatTimer then
        self._combatTimer:Cancel()
        self._combatTimer = nil
    end

    if InCombatLockdown() then
        self._pendingUnit = unit
        self._combatTimer = C_Timer.NewTimer(0.25, function()
            self._combatTimer = nil
            ApplyAnchors(self, self._pendingUnit)
        end)
        return
    end

    ClearAnchors(self)

    if not self.enabled or not unit or not C_UnitAuras or not C_UnitAuras.AddPrivateAuraAnchor then
        return
    end

    for i, slot in ipairs(self.slots) do
        local w, h = slot:GetWidth(), slot:GetHeight()
        if w < 1 then w = 24 end
        if h < 1 then h = 24 end
        local ok, anchorId = pcall(C_UnitAuras.AddPrivateAuraAnchor, {
            unitToken = unit,
            auraIndex = i,
            parent = slot,
            showCountdownFrame = true,
            isContainer = false,
            showCountdownNumbers = false,
            iconInfo = {
                iconWidth = w,
                iconHeight = h,
                iconAnchor = {
                    point = "CENTER",
                    relativeTo = slot,
                    relativePoint = "CENTER",
                    offsetX = 0,
                    offsetY = 0,
                },
            },
        })
        if ok then
            slot.auraAnchorID = anchorId
        end
    end
end

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    local privateAuras = button.widgets.privateAuras
    if not privateAuras.enabled then
        privateAuras:Hide()
        ApplyAnchors(privateAuras, nil)
        return
    end

    if not unit or not Util.SafeUnitExists(unit) then
        if privateAuras._isSelected then
            unit = "player"
        else
            privateAuras:Hide()
            ApplyAnchors(privateAuras, nil)
            return
        end
    end

    for _, slot in ipairs(privateAuras.slots) do
        if privateAuras._isSelected then
            slot.preview:Show()
        else
            slot.preview:Hide()
        end
    end

    privateAuras:Show()
    ApplyAnchors(privateAuras, unit)
end

---@param self PrivateAurasWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_REGEN_ENABLED", Update, true)
    Update(self._owner)
    return true
end

---@param self PrivateAurasWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_REGEN_ENABLED", Update)
    if self._combatTimer then
        self._combatTimer:Cancel()
        self._combatTimer = nil
    end
    if not InCombatLockdown() then
        ClearAnchors(self)
    else
        ApplyAnchors(self, nil)
    end
end

---@param self PrivateAurasWidget
---@param styleTable WidgetTable
local function SetWidgetSize(self, styleTable)
    local iconW = styleTable.size.width
    local iconH = styleTable.size.height
    P.Size(self, iconW * SLOT_COUNT + 2, iconH)
    for i, slot in ipairs(self.slots) do
        P.Size(slot, iconW, iconH)
        slot:ClearAllPoints()
        if i == 1 then
            slot:SetPoint("LEFT", self, "LEFT", 0, 0)
        else
            slot:SetPoint("LEFT", self.slots[i - 1], "RIGHT", 2, 0)
        end
    end
    if self.enabled then
        Update(self._owner)
    end
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreatePrivateAuras(button)
    ---@class PrivateAurasWidget: Frame, BaseWidget
    local privateAuras = CreateFrame("Frame", button:GetName() .. "_PrivateAuras", button)
    button.widgets.privateAuras = privateAuras

    privateAuras:SetPoint("CENTER", 0, 0)
    privateAuras.enabled = false
    privateAuras.id = const.WIDGET_KIND.PRIVATE_AURAS
    privateAuras._isSelected = false
    privateAuras._owner = button
    privateAuras._pendingUnit = nil
    privateAuras._combatTimer = nil

    ---@type { auraAnchorID: number?, preview: Texture }[]
    privateAuras.slots = {}
    for i = 1, SLOT_COUNT do
        local slot = CreateFrame("Frame", button:GetName() .. "_PrivateAura" .. i, privateAuras)
        slot.auraAnchorID = nil
        slot.preview = slot:CreateTexture(nil, "ARTWORK")
        slot.preview:SetAllPoints(slot)
        slot.preview:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        slot.preview:SetAlpha(0.35)
        slot.preview:Hide()
        privateAuras.slots[i] = slot
    end

    function privateAuras:_OnIsSelected()
        self.Update(self._owner)
    end

    privateAuras.Enable = Enable
    privateAuras.Disable = Disable
    privateAuras.Update = Update

    privateAuras.SetEnabled = W.SetEnabled
    privateAuras.SetPosition = W.SetPosition
    privateAuras._SetIsSelected = W.SetIsSelected
    privateAuras.SetWidgetSize = SetWidgetSize
    privateAuras.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.PRIVATE_AURAS, W.CreatePrivateAuras)
