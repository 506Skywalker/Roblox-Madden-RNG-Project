local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Find the PullRequest RemoteFunction in ReplicatedStorage
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PullRequest = Remotes:WaitForChild("PullRequest")

-- Function to request a pull from the server
local function requestPull()
    local success, randomPlayer = pcall(function()
        return PullRequest:InvokeServer()
    end)

    if not success then
        warn("Failed to request pull: " .. tostring(randomPlayer))
        return nil
    end

    if not randomPlayer then
        warn("No player data received from server.")
        return nil
    end

    -- Display pulled player data in the console
    print("---------- PLAYER PULLED ----------")
    print("Name:", randomPlayer.Name)
    print("Position:", randomPlayer.Position)
    print("Rarity:", randomPlayer.Rarity)
    print("Rating:", randomPlayer.Rating)
    print("-----------------------------------")
    return randomPlayer
end

-- Temp test
requestPull()