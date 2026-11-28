local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RNGConfig = require(Shared:WaitForChild("RNGConfig"))

local RNGService = {}

local Random = Random.new()

local RarityOrder = {
    "Mythic",
    "Legendary",
    "Epic",
    "Rare",
    "Common"
}

function RNGService:GetRandomRarity()
    local roll = Random:NextNumber(0, 1)
    local totalChance = 0

    for _, rarity in ipairs(RarityOrder) do
        totalChance += RNGConfig.Rarities[rarity]
        if roll <= totalChance then
            return rarity
        end
    end

    return "Common" -- Fallback in case of rounding errors
end

return RNGService