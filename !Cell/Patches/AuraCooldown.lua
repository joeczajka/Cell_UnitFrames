---@class Cell
local Cell = _G.Cell
if not Cell or not Cell.iFuncs or Cell.__cufAuraCooldownPatched then
    return
end

local F = Cell.funcs
local I = Cell.iFuncs

local function SanitizeAuraCooldownNumber(n)
    if n == nil then
        return 0
    end
    if issecretvalue and issecretvalue(n) then
        return 0
    end
    if F.IsValueNonSecret and not F.IsValueNonSecret(n) then
        return 0
    end
    return n
end

local function WrapSetCooldown(frame)
    if not frame or frame.__cufSetCooldownWrapped or type(frame.SetCooldown) ~= "function" then
        return
    end
    local orig = frame.SetCooldown
    frame.__cufSetCooldownWrapped = true
    frame.SetCooldown = function(self, start, duration, ...)
        start = SanitizeAuraCooldownNumber(start)
        duration = SanitizeAuraCooldownNumber(duration)
        return orig(self, start, duration, ...)
    end
end

if type(I.CreateAura_BorderIcon) == "function" then
    local origCreate = I.CreateAura_BorderIcon
    I.CreateAura_BorderIcon = function(...)
        local auraFrame = origCreate(...)
        WrapSetCooldown(auraFrame)
        return auraFrame
    end
end

Cell.__cufAuraCooldownPatched = true
