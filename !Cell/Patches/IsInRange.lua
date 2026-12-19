---@class Cell
local Cell = _G.Cell
if not Cell or not Cell.funcs or Cell.__cufIsInRangeWrapped then
    return
end

local F = Cell.funcs

---@param inRange any
---@return boolean|nil
local function CoerceInRangeResult(inRange)
    if inRange == nil then
        return nil
    end
    if Cell.isMidnight then
        if issecretvalue and issecretvalue(inRange) then
            return nil
        end
        if F.IsValueNonSecret and not F.IsValueNonSecret(inRange) then
            return nil
        end
    end
    return inRange
end

local origIsInRange = F.IsInRange
if type(origIsInRange) ~= "function" then
    return
end

Cell.__cufIsInRangeWrapped = true
F.IsInRange = function(unit, check)
    local ok, result = pcall(origIsInRange, unit, check)
    if not ok then
        return nil
    end
    return CoerceInRangeResult(result)
end
