local MatchService = {}

local WaitingPlayers = {}
local ActiveMatches = {}

local MatchIdCounter = 0

local ServerFolder = script.Parent
local RosterService = require(ServerFolder:WaitForChild("RosterService"))
local RosterConfig = require(game.ReplicatedStorage.Shared:WaitForChild("RosterConfig"))
local GameService = require(ServerFolder:WaitForChild("GameService"))

function MatchService.GetCompleteRoster(player)
    local Roster = RosterService.GetRoster(player.UserId)

    if not Roster then
        return nil
    end

    local MatchRoster = {
        Offense = {},
        Defense = {}
    }

    for _, Slot in ipairs(RosterConfig.Offense) do
        MatchRoster.Offense[Slot] = Roster.Offense[Slot] or {
            Id = "john_doe",
            Name = "John Doe",
            Position = Slot,
            Rarity = "Common",
            Rating = 50
        }
    end

    for _, Slot in ipairs(RosterConfig.Defense) do
        MatchRoster.Defense[Slot] = Roster.Defense[Slot] or {
            Id = "john_doe",
            Name = "John Doe",
            Position = Slot,
            Rarity = "Common",
            Rating = 50
        }
    end

    return MatchRoster
end

function MatchService.AddToQueue(player)
    -- Prevent multiple entries
    if table.find(WaitingPlayers, player) then
        return false
    end

    table.insert(WaitingPlayers, player)

    print (player.Name .. " joined the matchmaking queue.")

    return true
end

function MatchService.RemoveFromQueue(player)
    local PlayerIndex = table.find(WaitingPlayers, player)

    if not PlayerIndex then
        return false
    end

    table.remove(WaitingPlayers, PlayerIndex)

    print(player.Name .. " left the matchmaking queue.")
    return true
end

function MatchService.ProcessQueue()
    while #WaitingPlayers >= 2 do
        local Player1 = table.remove(WaitingPlayers, 1)
        local Player2 = table.remove(WaitingPlayers, 1)

        if Player1 and Player2
            and Player1.Parent == game.Players
            and Player2.Parent == game.Players then

            local Match = MatchService.CreateMatch(Player1, Player2)

            if not Match then
                warn("Failed to create match.")
            end
        end
    end
end

function MatchService.CreateMatch(Player1, Player2)
    local HomeRoster = MatchService.GetCompleteRoster(Player1)
    local AwayRoster = MatchService.GetCompleteRoster(Player2)

    if not HomeRoster or not AwayRoster then
        warn("Cannot create match: One or both players have incomplete rosters.")
        return nil
    end

    MatchIdCounter += 1

    local MatchId = MatchIdCounter
    local FieldPosition = Vector3.new(1000 + (MatchId - 1) * 600, 11, 1000)
    local MatchField = GameService.CreateMatchField(MatchId, FieldPosition)

    ActiveMatches[MatchId] = {
        Id = MatchId,
        Field = MatchField,

        HomePlayer = Player1,
        AwayPlayer = Player2,

        HomeRoster = HomeRoster,
        AwayRoster = AwayRoster,

        Possession = "Away",
        Status = "CoinFlip",
        CoinFlipCall = nil,
        CoinFlipWinner = nil,
        KickoffTeam = nil,

        Score = {
            Home = 0,
            Away = 0
        },

        BallPosition = 25,
        Quarter = 1,
        Down = 1,
        YardsToGo = 10
    }

    print("Match created:", MatchId)

    local Spawned = GameService.SpawnMatchPlayers(ActiveMatches[MatchId])

    if not Spawned then
        warn("Could not spawn both players for match:", MatchId)
    end

    return ActiveMatches[MatchId]
end

function MatchService.GetMatch(player)
    for _, Match in pairs(ActiveMatches) do
        if Match.HomePlayer == player or Match.AwayPlayer == player then
            return Match
        end
    end

    return nil
end

-- Handle a player forfeiting their match
function MatchService.ForfeitMatch(player)
    -- Find the player's active match
    local Match = MatchService.GetMatch(player)

    if not Match or Match.Status == "Ended" then
        return nil
    end

    -- Determine the winning player and team
    local Winner
    local WinnerTeam

    if player == Match.HomePlayer then
        Winner = Match.AwayPlayer
        WinnerTeam = "Away"
    else
        Winner = Match.HomePlayer
        WinnerTeam = "Home"
    end

    -- Prepare the match result
    local Result = {
        MatchId = Match.Id,
        Winner = Winner.Name,
        WinnerTeam = WinnerTeam,
        Loser = player.Name,
        Reason = "Forfeit",
        Score = Match.Score
    }

    -- Mark the match as ended
    Match.Status = "Ended"

    -- Return both players to the hub
    for _, MatchPlayer in ipairs({Match.HomePlayer, Match.AwayPlayer}) do
        local Character = MatchPlayer.Character

        if Character then
            Character:PivotTo(CFrame.new(0, 5, 0))
        end
    end

    -- Remove the match and its field
    MatchService.EndMatch(Match.Id)

    return Result
end

function MatchService.EndMatch(MatchId)
    local Match = ActiveMatches[MatchId]

    if not Match then
        return false
    end

    GameService.RemoveMatchField(Match.Field)

    ActiveMatches[MatchId] = nil

    print("Match ended:", MatchId)

    return true
end

function MatchService.CallCoinFlip(player, Call)
    local Match = MatchService.GetMatch(player)

    if not Match or Match.Status ~= "CoinFlip" then
        return nil
    end

    -- Only the Home player calls the coin flip
    if player ~= Match.HomePlayer then
        return nil
    end

    Call = string.lower(Call)

    if Call ~= "heads" and Call ~= "tails" then
        return nil
    end

    local Flip = if math.random(1, 2) == 1 then "Heads" else "Tails"

    local Winner

    if string.lower(Flip) == Call then
        Winner = Match.HomePlayer
    else
        Winner = Match.AwayPlayer
    end

    Match.CoinFlipCall = Call
    Match.CoinFlipWinner = Winner
    Match.Status = "CoinFlipChoice"

    return {
        Stage = "Flip",
        Call = Call,
        Flip = Flip,
        Winner = Winner.Name
    }
end

function MatchService.ChooseKickoff(player, Choice)
    local Match = MatchService.GetMatch(player)

    if not Match or Match.Status ~= "CoinFlipChoice" then
        return nil
    end

    if player ~= Match.CoinFlipWinner then
        return nil
    end

    Choice = string.lower(Choice)

    if Choice ~= "kick" and Choice ~= "receive" then
        return nil
    end

    local WinnerTeam = if player == Match.HomePlayer then "Home" else "Away"

    if Choice == "kick" then
        Match.KickoffTeam = WinnerTeam
    else
        Match.KickoffTeam = if WinnerTeam == "Home" then "Away" else "Home"
    end

    Match.Possession = if Match.KickoffTeam == "Home" then "Away" else "Home"
    Match.Status = "ReadyForKickoff"

    return {
        Stage = "Choice",
        Winner = player.Name,
        Choice = Choice,
        KickoffTeam = Match.KickoffTeam
    }
end

return MatchService