local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerFolder = script.Parent
local RNGService = require(ServerFolder:WaitForChild("RNGService"))
local InventoryService = require(ServerFolder:WaitForChild("InventoryService"))

-- Create the Remotes folder
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")

if not Remotes then
    Remotes = Instance.new("Folder")
    Remotes.Name = "Remotes"
    Remotes.Parent = ReplicatedStorage
end

-- Create the PullRequest RemoteFunction
local PullRequest = Remotes:FindFirstChild("PullRequest")

if not PullRequest then
    PullRequest = Instance.new("RemoteFunction")
    PullRequest.Name = "PullRequest"
    PullRequest.Parent = Remotes
end

-- Handle the PullRequest calls from clients
PullRequest.OnServerInvoke = function(player)
    local playerId = player.UserId

    -- Generate a random player and add it to the player's inventory
    local randomPlayer = RNGService.GetRandomPlayer()

    if not randomPlayer then
        warn("No player data available to pull.")
        return nil
    end
    
    InventoryService.AddPlayer(playerId, randomPlayer)

    -- Send the pulled player data back to the client
    return randomPlayer
end