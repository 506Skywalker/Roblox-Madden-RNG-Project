local FieldGoalService = {}

local BASE_ACCURACY = 85
local MIN_ACCURACY = 50
local MAX_ACCURACY = 99

function FieldGoalService.SimulateFieldGoal(Distance)
    local Accuracy = math.random(MIN_ACCURACY, MAX_ACCURACY)
    local SuccessChance = math.clamp(
        BASE_ACCURACY + (Accuracy - 75) * 0.5 - (Distance - 30) * 1.5,
        5,
        99
    )

    local IsGood = math.random(1, 100) <= SuccessChance

    return {
        Distance = Distance,
        SuccessChance = SuccessChance,
        IsGood = IsGood
    }
end

return FieldGoalService