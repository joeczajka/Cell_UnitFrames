---@class Cell
local Cell = _G.Cell
if not Cell or not Cell.funcs then
    return
end

local F = Cell.funcs
local A = Cell.animations

---@param inRange any
---@return boolean|nil
local function CoerceInRangeBoolean(inRange)
    if inRange == nil then
        return nil
    end
    if Cell.isMidnight and F.IsValueNonSecret then
        local okNs, nonSecret = pcall(F.IsValueNonSecret, inRange)
        if okNs and not nonSecret then
            return nil
        end
    end
    local ok, coerced = pcall(function()
        return (inRange and true) or false
    end)
    if not ok then
        return nil
    end
    return coerced
end

--- Replaces stock UnitButton_UpdateInRange when secret range must not force fade.
---@param self Frame
---@param ir boolean|nil
function Cell.__cufUnitButtonUpdateInRange(self, ir)
    local unit = self.states and self.states.displayedUnit
    if not unit then
        return
    end

    local rawInRange = ir
    if rawInRange == nil then
        rawInRange = F.IsInRange(unit)
    end

    local inRange = CoerceInRangeBoolean(rawInRange)
    if inRange == nil then
        if rawInRange == nil and not Cell.isMidnight then
            inRange = true
        else
            return
        end
    end

    self.states.inRange = inRange
    if not Cell.loaded then
        return
    end

    local wasInRange = self.states.wasInRange
    if wasInRange ~= nil then
        wasInRange = CoerceInRangeBoolean(wasInRange) or wasInRange
    end
    if inRange ~= wasInRange then
        if A and A.FrameFadeIn and A.FrameFadeOut then
            if inRange then
                A.FrameFadeIn(self, 0.25, self:GetAlpha(), 1)
            else
                A.FrameFadeOut(self, 0.25, self:GetAlpha(), CellDB["appearance"]["outOfRangeAlpha"])
            end
        end
    end
    self.states.wasInRange = inRange
end
