local KickoffService = {}

local MIN_KICK_DISTANCE = 50
local MAX_KICK_DISTANCE = 75

function KickoffService.SimulateKickoff()
    local KickDistance = math.random(
        MIN_KICK_DISTANCE,
        MAX_KICK_DISTANCE
    )

    local ReturnDistance = math.random(0, 25)

    local NetDistance = KickDistance - ReturnDistance

    return {
        KickDistance = KickDistance,
        ReturnDistance = ReturnDistance,
        NetDistance = NetDistance
    }
end

return KickoffService