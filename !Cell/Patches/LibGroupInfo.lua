---@class Cell
local Cell = _G.Cell
if not Cell or Cell.__cufLibGroupInfoPatched then
    return
end

local ok, lib = pcall(LibStub, "LibGroupInfo-1.0")
if not ok or not lib or not lib.frame then
    return
end

local frame = lib.frame
local orig = frame.PLAYER_SPECIALIZATION_CHANGED
if type(orig) ~= "function" then
    return
end

function frame:PLAYER_SPECIALIZATION_CHANGED(unit)
    if Cell.isMidnight and unit and issecretvalue and issecretvalue(unit) then
        return
    end
    local guid = unit and UnitGUID(unit)
    if guid and issecretvalue and issecretvalue(guid) then
        return
    end
    return orig(self, unit)
end

Cell.__cufLibGroupInfoPatched = true
