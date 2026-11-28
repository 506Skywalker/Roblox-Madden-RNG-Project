local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlayerDatabase = require(Shared:WaitForChild("PlayerDatabase"))

print("PlayerDatabase loaded with " .. #PlayerDatabase.Players .. " players.")

for _, player in ipairs(PlayerDatabase.Players) do
    print("Player ID: " .. player.Id)
    print("Name: " .. player.Name)
    print("Position: " .. player.Position)
    print("Rarity: " .. player.Rarity)
    print("Rating: " .. player.Rating)
    print("-------------------------")
end

local ServerScriptService = game:GetService("ServerScriptService")
local ServerFolder = ServerScriptService:WaitForChild("Server")
local RNGService = require(
    ServerFolder:WaitForChild("RNGService")
)

for i = 1, 50 do
    local rarity = RNGService:GetRandomRarity()
    print("Random Rarity Roll " .. i .. ": " .. rarity)
end