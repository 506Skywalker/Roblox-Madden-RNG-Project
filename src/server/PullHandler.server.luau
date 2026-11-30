local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerFolder = script.Parent
local RNGService = require(ServerFolder:WaitForChild("RNGService"))
local InventoryService = require(ServerFolder:WaitForChild("InventoryService"))
local Players = game:GetService("Players")
local RosterService = require(ServerFolder:WaitForChild("RosterService"))
local MatchService = require(ServerFolder:WaitForChild("MatchService"))

-- Load players
local LoadedPlayers = {}

local PullCooldowns = {}
local PULL_COOLDOWN = 2

local function LoadPlayer(player)
    local success = InventoryService.LoadInventory(player.UserId)

    if not success then
        warn("Failed to load data for " .. player.Name)
        player:Kick("Your data could not be loaded. Please rejoin.")
        return
    end

    local rosterSuccess = RosterService.LoadRoster(player.UserId)

    if not rosterSuccess then
        warn("Failed to load roster for " .. player.Name)
        player:Kick("Your roster data could not be loaded. Please rejoin.")
        return
    end

    LoadedPlayers[player.UserId] = true
    print("Successfully loaded data for " .. player.Name)
end

Players.PlayerAdded:Connect(LoadPlayer)

-- Handle players who joined prior to script and/or error
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(LoadPlayer, player)
end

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

    if not LoadedPlayers[playerId] then
        warn("Player data has not loaded yet: ", player.Name)
        return nil
    end

    local currentTime = os.clock()
    local lastPull = PullCooldowns[playerId] or 0

    if currentTime - lastPull < PULL_COOLDOWN then
        warn("Player is pulling too quickly: ", player.Name)
        return nil
    end

    PullCooldowns[playerId] = currentTime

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

-- Create the InventoryRequest RemoteFunction
local InventoryRequest = Remotes:FindFirstChild("InventoryRequest")

if not InventoryRequest then
    InventoryRequest = Instance.new("RemoteFunction")
    InventoryRequest.Name = "InventoryRequest"
    InventoryRequest.Parent = Remotes
end

-- Create the RosterRequest RemoteFunction
local RosterRequest = Remotes:FindFirstChild("RosterRequest")

if not RosterRequest then
    RosterRequest = Instance.new("RemoteFunction")
    RosterRequest.Name = "RosterRequest"
    RosterRequest.Parent = Remotes
end

-- Create CompatiblePlayersRequest RemoteFunction
local CompatiblePlayersRequest = Remotes:FindFirstChild("CompatiblePlayersRequest")

if not CompatiblePlayersRequest then
    CompatiblePlayersRequest = Instance.new("RemoteFunction")
    CompatiblePlayersRequest.Name = "CompatiblePlayersRequest"
    CompatiblePlayersRequest.Parent = Remotes
end

-- Create the EquipPlayerRequest RemoteFunction
local EquipPlayerRequest = Remotes:FindFirstChild("EquipPlayerRequest")

if not EquipPlayerRequest then
    EquipPlayerRequest = Instance.new("RemoteFunction")
    EquipPlayerRequest.Name = "EquipPlayerRequest"
    EquipPlayerRequest.Parent = Remotes
end

-- Create the UnequipPlayerRequest RemoteFunction
local UnequipPlayerRequest = Remotes:FindFirstChild("UnequipPlayerRequest")

if not UnequipPlayerRequest then
    UnequipPlayerRequest = Instance.new("RemoteFunction")
    UnequipPlayerRequest.Name = "UnequipPlayerRequest"
    UnequipPlayerRequest.Parent = Remotes
end

-- Create the MatchFound RemoteEvent
local MatchFound = Remotes:FindFirstChild("MatchFound")

if not MatchFound then
    MatchFound = Instance.new("RemoteEvent")
    MatchFound.Name = "MatchFound"
    MatchFound.Parent = Remotes
end

-- Create the JoinMatchmaking RemoteEvent
local JoinMatchmaking = Remotes:FindFirstChild("JoinMatchmaking")

if not JoinMatchmaking then
    JoinMatchmaking = Instance.new("RemoteEvent")
    JoinMatchmaking.Name = "JoinMatchmaking"
    JoinMatchmaking.Parent = Remotes
end

-- Create the LeaveMatchmaking RemoteEvent
local LeaveMatchmaking = Remotes:FindFirstChild("LeaveMatchmaking")

if not LeaveMatchmaking then
    LeaveMatchmaking = Instance.new("RemoteEvent")
    LeaveMatchmaking.Name = "LeaveMatchmaking"
    LeaveMatchmaking.Parent = Remotes
end

-- Create the CoinFlipCall RemoteEvent
local CoinFlipCall = Remotes:FindFirstChild("CoinFlipCall")

if not CoinFlipCall then
    CoinFlipCall = Instance.new("RemoteEvent")
    CoinFlipCall.Name = "CoinFlipCall"
    CoinFlipCall.Parent = Remotes
end

-- Create the CoinFlipResult RemoteEvent
local CoinFlipResult = Remotes:FindFirstChild("CoinFlipResult")

if not CoinFlipResult then
    CoinFlipResult = Instance.new("RemoteEvent")
    CoinFlipResult.Name = "CoinFlipResult"
    CoinFlipResult.Parent = Remotes
end

-- Create the CoinFlipChoice RemoteEvent
local CoinFlipChoice = Remotes:FindFirstChild("CoinFlipChoice")

if not CoinFlipChoice then
    CoinFlipChoice = Instance.new("RemoteEvent")
    CoinFlipChoice.Name = "CoinFlipChoice"
    CoinFlipChoice.Parent = Remotes
end

-- Create the ForfeitRequest RemoteEvent
local ForfeitRequest = Remotes:FindFirstChild("ForfeitRequest")

if not ForfeitRequest then
    ForfeitRequest = Instance.new("RemoteEvent")
    ForfeitRequest.Name = "ForfeitRequest"
    ForfeitRequest.Parent = Remotes
end

-- Create the MatchEnded RemoteEvent
local MatchEnded = Remotes:FindFirstChild("MatchEnded")

if not MatchEnded then
    MatchEnded = Instance.new("RemoteEvent")
    MatchEnded.Name = "MatchEnded"
    MatchEnded.Parent = Remotes
end

-- Create the PlayRequest RemoteEvent
local PlayRequest = Remotes:FindFirstChild("PlayRequest")

if not PlayRequest then
    PlayRequest = Instance.new("RemoteEvent")
    PlayRequest.Name = "PlayRequest"
    PlayRequest.Parent = Remotes
end

-- Create the PlayResult RemoteEvent
local PlayResult = Remotes:FindFirstChild("PlayResult")

if not PlayResult then
    PlayResult = Instance.new("RemoteEvent")
    PlayResult.Name = "PlayResult"
    PlayResult.Parent = Remotes
end

-- Create the PassRequest RemoteEvent
local PassRequest = Remotes:FindFirstChild("PassRequest")

if not PassRequest then
    PassRequest = Instance.new("RemoteEvent")
    PassRequest.Name = "PassRequest"
    PassRequest.Parent = Remotes
end

-- Create the RoutePreview RemoteEvent
local RoutePreview = Remotes:FindFirstChild("RoutePreview")

if not RoutePreview then
    RoutePreview = Instance.new("RemoteEvent")
    RoutePreview.Name = "RoutePreview"
    RoutePreview.Parent = Remotes
end

-- Create the HandoffRequest RemoteEvent
local HandoffRequest = Remotes:FindFirstChild("HandoffRequest")

if not HandoffRequest then
    HandoffRequest = Instance.new("RemoteEvent")
    HandoffRequest.Name = "HandoffRequest"
    HandoffRequest.Parent = Remotes
end

-- Create the MatchClock RemoteEvent
local MatchClock = Remotes:FindFirstChild("MatchClock")

if not MatchClock then
    MatchClock = Instance.new("RemoteEvent")
    MatchClock.Name = "MatchClock"
    MatchClock.Parent = Remotes
end

-- Connect match remotes
MatchService.SetPlayResult(PlayResult)
MatchService.SetMatchEnded(MatchEnded)
MatchService.SetMatchClock(MatchClock)
MatchService.SetRoutePreview(RoutePreview)

-- Handle the InventoryRequest calls from clients
InventoryRequest.OnServerInvoke = function(player)
    local playerId = player.UserId

    if not LoadedPlayers[playerId] then
        warn("Player data has not loaded yet: ", player.Name)
        return {}
    end

    -- Get the player's inventory
    local inventory = InventoryService.GetInventory(playerId)

    -- Send the inventory data back to the client
    return inventory
end

-- Save inventory when player leaves
Players.PlayerRemoving:Connect(function(player)
    local playerId = player.UserId
    PullCooldowns[playerId] = nil

    MatchService.RemoveFromQueue(player)

    if LoadedPlayers[playerId] then
        local success = InventoryService.SaveInventory(playerId)
        local rosterSuccess = RosterService.SaveRoster(playerId)

        if not success then
            warn("Could not save inventory for: ", player.Name)
        end

        if not rosterSuccess then
            warn("Could not save roster for: ", player.Name)
        end

        LoadedPlayers[playerId] = nil
    end
end)

-- Backup save for if servers go down
game:BindToClose(function()
    local remainingSaves = 0

    for _, player in ipairs(Players:GetPlayers()) do
        local playerId = player.UserId

        if LoadedPlayers[playerId] then
            remainingSaves += 1
            task.spawn(function()
                local success = InventoryService.SaveInventory(playerId)
                local rosterSuccess = RosterService.SaveRoster(playerId)

                if not success then
                    warn("Shutdown save failed for player: ", player.Name)
                end

                if not rosterSuccess then
                    warn("Shutdown save failed for player: ", player.Name)
                end

                remainingSaves -= 1
            end)
        end
    end

    -- Wait for all saves
    while remainingSaves > 0 do
        task.wait()
    end

    print("All player inventory saves completed.")
end)

-- Handle compatible player requests
CompatiblePlayersRequest.OnServerInvoke = function(player, slot)
    local playerId = player.UserId

    if not LoadedPlayers[playerId] then
        return {}
    end

    return RosterService.GetCompatiblePlayers(playerId, slot)
end

-- Handle player equipping requests
EquipPlayerRequest.OnServerInvoke = function(player, playerData, slot)
    local playerId = player.UserId

    if not LoadedPlayers[playerId] then
        return false
    end

    return RosterService.EquipPlayer(playerId, playerData, slot)
end

-- Handle roster requests
RosterRequest.OnServerInvoke = function(player)
    local playerId = player.UserId

    if not LoadedPlayers[playerId] then
        return nil
    end

    return RosterService.GetRoster(playerId)
end

-- Handle player unequipping requests
UnequipPlayerRequest.OnServerInvoke = function(player, slot)
    local playerId = player.UserId

    if not LoadedPlayers[playerId] then
        return false
    end

    return RosterService.UnequipPlayer(playerId, slot)
end

-- Handle matchmaking requests
JoinMatchmaking.OnServerEvent:Connect(function(player)
    local playerId = player.UserId

    if not LoadedPlayers[playerId] then
        warn("Player data has not loaded yet:", player.Name)
        return
    end

    if MatchService.GetMatch(player) then
        return
    end

    local success = MatchService.AddToQueue(player)

    if not success then
        return
    end

    MatchService.ProcessQueue()

    local Match = MatchService.GetMatch(player)

    if Match then
        MatchFound:FireClient(Match.HomePlayer, {
            MatchId = Match.Id,
            Team = "Home",
            Opponent = Match.AwayPlayer.Name
        })

        MatchFound:FireClient(Match.AwayPlayer, {
            MatchId = Match.Id,
            Team = "Away",
            Opponent = Match.HomePlayer.Name
        })
    end
end)

-- Handle leaving matchmaking
LeaveMatchmaking.OnServerEvent:Connect(function(player)
    MatchService.RemoveFromQueue(player)
end)

-- Handle CoinFlipCall
CoinFlipCall.OnServerEvent:Connect(function(player, Call)
    local Result = MatchService.CallCoinFlip(player, Call)

    if not Result then
        return
    end

    local Match = MatchService.GetMatch(player)

    CoinFlipResult:FireClient(Match.HomePlayer, Result)
    CoinFlipResult:FireClient(Match.AwayPlayer, Result)
end)

-- Handle Coin Flip Choice
CoinFlipChoice.OnServerEvent:Connect(function(player, Choice)
    local Result = MatchService.ChooseKickoff(player, Choice)

    if not Result then
        return
    end

    local Match = MatchService.GetMatch(player)

    CoinFlipResult:FireClient(Match.HomePlayer, Result)
    CoinFlipResult:FireClient(Match.AwayPlayer, Result)
end)

-- Handle a player requesting an offensive play
PlayRequest.OnServerEvent:Connect(function(player)
    -- Process the play on the server
    local Result = MatchService.ProcessPlay(player)

    if not Result then
        return
    end

    -- Find the player's active match
    local Match = MatchService.GetMatch(player)

    if not Match then
        return
    end

    -- Send the result to both players
    PlayResult:FireClient(Match.HomePlayer, Result)
    PlayResult:FireClient(Match.AwayPlayer, Result)
end)

-- Handle a player requesting a pass
PassRequest.OnServerEvent:Connect(function(player, Direction)
    -- Process the pass on the server
    local Result = MatchService.ProcessPass(player, Direction)

    if not Result then
        return
    end

    -- Find the player's active match
    local Match = MatchService.GetMatch(player)

    if not Match then
        return
    end

    -- Send the passing result to both players
    PlayResult:FireClient(Match.HomePlayer, Result)
    PlayResult:FireClient(Match.AwayPlayer, Result)
end)

-- Handle a player requesting a handoff
HandoffRequest.OnServerEvent:Connect(function(player)
    local Result = MatchService.ProcessHandoff(player)

    if not Result then
        return
    end

    local Match = MatchService.GetMatch(player)

    if not Match then
        return
    end

    PlayResult:FireClient(Match.HomePlayer, Result)
    PlayResult:FireClient(Match.AwayPlayer, Result)
end)

-- Handle a player forfeiting their match
ForfeitRequest.OnServerEvent:Connect(function(player)
    -- Find the player's active match
    local Match = MatchService.GetMatch(player)

    if not Match then
        return
    end

    -- End the match and determine the winner
    local Result = MatchService.ForfeitMatch(player)

    if not Result then
        return
    end

    -- Send the result to both players
    MatchEnded:FireClient(Match.HomePlayer, Result)
    MatchEnded:FireClient(Match.AwayPlayer, Result)
end)