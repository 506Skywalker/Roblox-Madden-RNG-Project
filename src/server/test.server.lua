local ServerScriptService = game:GetService("ServerScriptService")
local ServerFolder = ServerScriptService:WaitForChild("Server")
local RNGService = require(
    ServerFolder:WaitForChild("RNGService")
)
local InventoryService = require(
    ServerFolder:WaitForChild("InventoryService")
)
local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
    local playerId = player.UserId
    print(player.Name .. " has joined the game with ID: " .. playerId)
    InventoryService.CreateInventory(playerId)
    for i = 1, 10 do
        local randomPlayer = RNGService.GetRandomPlayer()
        InventoryService.AddPlayer(playerId, randomPlayer)
    end

    local inventory = InventoryService.GetInventory(playerId)

    print("----------- Inventory for " .. player.Name .. " -----------")

    for i, playerData in ipairs(inventory) do
        print(
            i,
            playerData.Name,
            playerData.Position,
            playerData.Rarity,
            playerData.Rating
        )
    end

    print("-------------------------------")
end)

Players.PlayerRemoving:Connect(function(player)
    local playerId = player.UserId
    print(player.Name .. " is leaving the game with ID: " .. playerId)
    InventoryService.RemoveInventory(playerId)
end)