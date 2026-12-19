---@class Cell
local Cell = _G.Cell
if not Cell then
    return
end

Cell.vars.cufForkVersion = "r277-beta-cuf1"

local F = Cell.funcs

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(_, event)
    if event ~= "PLAYER_ENTERING_WORLD" then
        return
    end
    local isIn, iType = IsInInstance()
    if not isIn or (iType ~= "pvp" and iType ~= "arena") then
        return
    end
    -- BG/Arena: group/layout state may settle after the first PEW tick.
    C_Timer.After(2, function()
        local isIn2, iType2 = IsInInstance()
        if not isIn2 or (iType2 ~= "pvp" and iType2 ~= "arena") then
            return
        end
        Cell.vars.inInstance = true
        Cell.vars.instanceType = iType2
        Cell.Fire("EnterInstance", iType2)
        if F and F.IterateAllUnitButtons then
            F.IterateAllUnitButtons(function(b)
                b._updateRequired = 1
                b._powerUpdateRequired = 1
                b._indicatorsReady = nil
            end, true)
        end
        Cell.Fire("UpdateLayout", Cell.vars.currentLayout)
        Cell.Fire("UpdateIndicators")
    end)
end)
