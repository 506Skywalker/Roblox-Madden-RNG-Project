local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlayerDatabase = require(Shared:WaitForChild("PlayerDatabase"))

print("PlayerDatabase loaded with " .. #PlayerDatabase.Players .. " players.")

local ServerScriptService = game:GetService("ServerScriptService")
local ServerFolder = ServerScriptService:WaitForChild("Server")
local RNGService = require(
    ServerFolder:WaitForChild("RNGService")
)

for i = 1, 10 do
    local player = RNGService.GetRandomPlayer()
    print(
        "Pull:", i,
        "| Name:", player.Name,
        "| Position:", player.Position,
        "| Rarity:", player.Rarity,
        "| Rating:", player.Rating
    )
end