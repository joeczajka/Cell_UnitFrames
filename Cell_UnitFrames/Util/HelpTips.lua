---@class CUF
local CUF = select(2, ...)

local DB = CUF.DB

---@class CUF.HelpTips
local HelpTips = {}
CUF.HelpTips = HelpTips

HelpTips._active = {}

local function HelpTipReset(framePool, frame)
    frame._cufReleasing = true
    if frame._cufParent then
        HelpTips._active[frame._cufParent] = nil
        frame._cufParent = nil
    end
    frame:ClearAllPoints()
    frame:Hide()
    frame:Reset()
    frame._cufReleasing = nil
end

HelpTips.framePool = CreateFramePool("Frame", UIParent, "HelpTipTemplate", HelpTipReset)

---@param frame HelpTips.Frame
local function HandleAcknowledge(frame)
    DB.SetHelpTip(frame.info.dbKey, true)
    frame.acknowledged = true
    HelpTips.framePool:Release(frame)
end

---@param parent Frame
---@param text string?
function HelpTips:IsShowing(parent, text)
    local f = self._active[parent]
    if not f or not f:IsShown() then
        return false
    end
    if text and f.info and f.info.text ~= text then
        return false
    end
    return true
end

---@param parent Frame
---@param text string?
function HelpTips:Acknowledge(parent, text)
    local f = self._active[parent]
    if not f or not f:IsShown() then
        return
    end
    if text and f.info and f.info.text ~= text then
        return
    end
    HandleAcknowledge(f)
end

---@param parent Frame
---@param info HelpTips.Info
---@param relativeRegion Frame?
---@return boolean showing
function HelpTips:Show(parent, info, relativeRegion)
    if not self:CanShow(info) then
        return false
    end

    if self:IsShowing(parent, info.text) then
        return true
    end

    if not info.buttonStyle then
        info.buttonStyle = HelpTip.ButtonStyle.Okay
    end

    ---@class HelpTips.Frame
    local frame = self.framePool:Acquire()
    frame._cufParent = parent
    self._active[parent] = frame

    frame.width = HelpTip.width + (info.extraRightMarginPadding or 0)
    frame:SetWidth(frame.width)
    frame:Init(parent, info, relativeRegion or parent)

    frame.HandleAcknowledge = HandleAcknowledge

    frame:SetScript("OnHide", function(f)
        if f._cufReleasing then
            return
        end
        if f._cufParent and HelpTips._active[f._cufParent] == f then
            HelpTips.framePool:Release(f)
        end
    end)

    frame:Show()

    return true
end

---@param info HelpTips.Info
---@return boolean
function HelpTips:CanShow(info)
    if DB.GetHelpTip(info.dbKey) then
        return false
    end

    return true
end
