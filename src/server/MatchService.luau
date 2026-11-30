local MatchService = {}

local PlayResult

function MatchService.SetPlayResult(Remote)
    PlayResult = Remote
end

local WaitingPlayers = {}
local ActiveMatches = {}

local MatchIdCounter = 0

local ServerFolder = script.Parent
local RosterService = require(ServerFolder:WaitForChild("RosterService"))
local RosterConfig = require(game.ReplicatedStorage.Shared:WaitForChild("RosterConfig"))
local GameService = require(ServerFolder:WaitForChild("GameService"))
local BallService = require(ServerFolder:WaitForChild("BallService"))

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

-- Process a snap request
function MatchService.ProcessPlay(player)
    -- Find the player's active match
    local Match = MatchService.GetMatch(player)

    -- Make sure the match is active
    if not Match or Match.Status ~= "InGame" then
        return nil
    end

    -- Determine which team the player belongs to
    local PlayerTeam = if player == Match.HomePlayer then "Home" else "Away"

    -- Only allow the team with possession to snap
    if PlayerTeam ~= Match.Possession then
        return nil
    end

    -- Prevent another snap while a play is active
    if Match.PlayActive then
        return nil
    end

    -- Find the quarterback
    local Character = player.Character

    if not Character then
        return nil
    end

    -- Find the football
    local Ball = Match.BallPart

    if not Ball or not Ball.Parent then
        return nil
    end

    -- Give the quarterback possession of the football
    local Attached = BallService.AttachBall(Ball, Character)

    if not Attached then
        return nil
    end

    -- Mark the play as active
    Match.PlayActive = true

    return {
        Result = "Snap",
        MatchId = Match.Id,
        Possession = Match.Possession,
        Down = Match.Down,
        YardsToGo = Match.YardsToGo
    }
end

-- Handle a player or AI catching the football
function MatchService.HandleBallTouch(Match, HitPart)
    -- Make sure the football is currently in the air
    if not Match.BallInAir then
        return
    end

    -- Find the character that touched the football
    local Character = HitPart

    while Character and Character ~= Match.Field do
        if Character:IsA("Model") and Character:FindFirstChildOfClass("Humanoid") then
            break
        end

        Character = Character.Parent
    end

    if not Character or Character == Match.Field then
        return
    end

    -- Determine which team the character belongs to
    local CharacterTeam

    if Character == Match.HomePlayer.Character then
        CharacterTeam = "Home"
    elseif Character == Match.AwayPlayer.Character then
        CharacterTeam = "Away"
    else
        local TeamFolder = Character

        while TeamFolder.Parent and TeamFolder.Parent ~= Match.Field do
            TeamFolder = TeamFolder.Parent
        end

        if TeamFolder.Parent == Match.Field then
            if string.sub(TeamFolder.Name, 1, 4) == "Home" then
                CharacterTeam = "Home"
            elseif string.sub(TeamFolder.Name, 1, 4) == "Away" then
                CharacterTeam = "Away"
            end
        end
    end

    if not CharacterTeam then
        return
    end

    -- Prevent the quarterback from catching their own pass
    if Character == Match.PassThrower.Character then
        return
    end

    -- Find the football
    local Ball = Match.BallPart

    if not Ball or not Ball.Parent then
        return
    end

    -- Stop additional catch attempts
    Match.BallInAir = false

    -- Attach the football to the receiver
    local Attached = BallService.AttachBall(Ball, Character)

    if not Attached then
        Match.BallInAir = true
        return
    end

    -- Determine whether this was a catch or interception
    local ResultType = if CharacterTeam == Match.Possession
        then "Catch"
        else "Interception"

    -- Change possession if the defense intercepted the pass
    if ResultType == "Interception" then
        -- Calculate where the interception happened
        local FieldPosition = Match.Field:GetPivot().Position
        local Direction = if Match.Possession == "Home" then -1 else 1

        local InterceptionPosition = 50 + (
            (Ball.Position.Z - FieldPosition.Z) * Direction / 4
        )

        InterceptionPosition = math.clamp(InterceptionPosition, 0, 100)

        -- Switch to the new team's perspective
        Match.Possession = CharacterTeam
        Match.BallPosition = 100 - InterceptionPosition

        -- Give the new team a fresh set of downs
        Match.Down = 1
        Match.YardsToGo = 10

        Match.InterceptionReturn = true
    end

    -- Remember who is carrying the football
    Match.BallCarrier = Character
    Match.PassInProgress = false

    -- Prepare tackle detection
    Match.TackleConnections = {}

    -- Check for opposing players touching the carrier
    for _, Part in ipairs(Character:GetDescendants()) do
        if Part:IsA("BasePart") then
            local Connection = Part.Touched:Connect(function(HitPart)
                if not Match.PlayActive or Match.TackleActive then
                    return
                end

                -- Find the character that touched the carrier
                local OtherCharacter = HitPart

                while OtherCharacter and OtherCharacter ~= Match.Field do
                    if OtherCharacter:IsA("Model")
                        and OtherCharacter:FindFirstChildOfClass("Humanoid") then
                        break
                    end

                    OtherCharacter = OtherCharacter.Parent
                end

                if not OtherCharacter or OtherCharacter == Match.Field then
                    return
                end

                -- Ignore the carrier touching themselves
                if OtherCharacter == Character then
                    return
                end

                -- Determine whether the other character belongs to the opposing team
                local OtherTeam

                if OtherCharacter == Match.HomePlayer.Character then
                    OtherTeam = "Home"
                elseif OtherCharacter == Match.AwayPlayer.Character then
                    OtherTeam = "Away"
                else
                    local TeamFolder = OtherCharacter

                    while TeamFolder.Parent and TeamFolder.Parent ~= Match.Field do
                        TeamFolder = TeamFolder.Parent
                    end

                    if TeamFolder.Parent == Match.Field then
                        if string.sub(TeamFolder.Name, 1, 4) == "Home" then
                            OtherTeam = "Home"
                        elseif string.sub(TeamFolder.Name, 1, 4) == "Away" then
                            OtherTeam = "Away"
                        end
                    end
                end

                if OtherTeam and OtherTeam ~= Match.Possession then
                    MatchService.TacklePlayer(Match, Character)
                end
            end)

            table.insert(Match.TackleConnections, Connection)
        end
    end

    -- Disconnect the touch listener
    if Match.PassTouchConnection then
        Match.PassTouchConnection:Disconnect()
        Match.PassTouchConnection = nil
    end

    -- Send the result to both players
    local Result = {
        Result = ResultType,
        MatchId = Match.Id,
        Possession = Match.Possession,
        Receiver = Character.Name
    }

    if PlayResult then
        PlayResult:FireClient(Match.HomePlayer, Result)
        PlayResult:FireClient(Match.AwayPlayer, Result)
    end
end


-- End a play when the ball carrier is tackled
function MatchService.TacklePlayer(Match, Carrier)
    -- Make sure the play is active
    if not Match or not Match.PlayActive then
        return false
    end

    if Match.TackleActive then
        return false
    end

    -- Make sure the carrier exists
    if not Carrier or not Carrier.Parent then
        return false
    end

    local RootPart = Carrier:FindFirstChild("HumanoidRootPart")

    if not RootPart then
        return false
    end

    Match.TackleActive = true

    -- Disconnect all tackle connections
    if Match.TackleConnections then
        for _, Connection in ipairs(Match.TackleConnections) do
            Connection:Disconnect()
        end

        Match.TackleConnections = nil
    end

    -- Disconnect the pass connection
    if Match.PassTouchConnection then
        Match.PassTouchConnection:Disconnect()
        Match.PassTouchConnection = nil
    end

    -- Calculate the new ball position
    local FieldPosition = Match.Field:GetPivot().Position
    local Direction = if Match.Possession == "Home" then -1 else 1

    local NewBallPosition = 50 + (
        (RootPart.Position.Z - FieldPosition.Z) * Direction / 4
    )

    NewBallPosition = math.clamp(NewBallPosition, 0, 100)

    local YardsGained = math.floor(NewBallPosition - Match.BallPosition)

    Match.BallPosition = NewBallPosition

    -- Check for a touchdown
    local Touchdown = NewBallPosition >= 100
    local ScoringTeam = Match.Possession
    local KickoffResult
    local ExtraPointResult
    local Turnover = false

    if Touchdown then
        -- Award six points
        Match.Score[ScoringTeam] += 6

        -- Attempt the extra point
        ExtraPointResult = GameService.SimulateExtraPoint()

        if ExtraPointResult.Success then
            Match.Score[ScoringTeam] += 1
        end

        -- Reset interception return
        Match.InterceptionReturn = false

        -- Start a kickoff with the scoring team kicking
        KickoffResult = GameService.StartKickoff(Match, ScoringTeam)

    elseif Match.InterceptionReturn then
        Match.Down = 1
        Match.YardsToGo = 10
        Match.InterceptionReturn = false

    elseif YardsGained >= Match.YardsToGo then
        Match.Down = 1
        Match.YardsToGo = 10

    else
        Match.Down += 1
        Match.YardsToGo -= YardsGained
    end

    -- Check for a turnover on downs
    if not Touchdown and Match.Down > 4 then
        Turnover = true

        Match.Possession = if Match.Possession == "Home" then "Away" else "Home"

        Match.BallPosition = 100 - Match.BallPosition

        Match.Down = 1
        Match.YardsToGo = 10
    end

    -- End the play
    Match.PlayActive = false
    Match.BallInAir = false
    Match.PassInProgress = false
    Match.BallCarrier = nil
    Match.PassThrower = nil
    Match.TackleActive = false

    -- Reposition players and the football for the next snap
    local PlayersSpawned = GameService.SpawnMatchPlayers(Match)

    if not PlayersSpawned then
        warn("Could not reposition players after tackle:", Match.Id)
    end

    -- Send the play result
    local Result = {
        Result = if Touchdown then "Touchdown"
            elseif Turnover then "TurnoverOnDowns"
            else "Tackle",

        MatchId = Match.Id,
        YardsGained = YardsGained,
        BallPosition = Match.BallPosition,
        Down = Match.Down,
        YardsToGo = Match.YardsToGo,
        Possession = Match.Possession,
        Score = Match.Score,
        KickoffResult = KickoffResult,
        ExtraPointResult = ExtraPointResult
    }

    if PlayResult then
        PlayResult:FireClient(Match.HomePlayer, Result)
        PlayResult:FireClient(Match.AwayPlayer, Result)
    end

    return true
end

-- End a play when a pass hits the ground
local function HandleIncompletePass(Match)
    -- Make sure the pass is still active
    if not Match or not Match.PlayActive or not Match.BallInAir then
        return false
    end

    -- Stop the football
    local Ball = Match.BallPart

    if Ball and Ball.Parent then
        Ball.AssemblyLinearVelocity = Vector3.zero
        Ball.AssemblyAngularVelocity = Vector3.zero
    end

    -- Disconnect the pass connection
    if Match.PassTouchConnection then
        Match.PassTouchConnection:Disconnect()
        Match.PassTouchConnection = nil
    end

    -- End the play
    Match.BallInAir = false
    Match.PassInProgress = false
    Match.PlayActive = false
    Match.BallCarrier = nil
    Match.PassThrower = nil

    -- An incomplete pass does not gain any yards
    local Turnover = false

    Match.Down += 1

    -- Check for a turnover on downs
    if Match.Down > 4 then
        Turnover = true

        Match.Possession = if Match.Possession == "Home"
            then "Away"
            else "Home"

        Match.BallPosition = 100 - Match.BallPosition

        Match.Down = 1
        Match.YardsToGo = 10
    end

    -- Reposition players and the football
    local PlayersSpawned = GameService.SpawnMatchPlayers(Match)

    if not PlayersSpawned then
        warn("Could not reposition players after incomplete pass:", Match.Id)
    end

    -- Send the result to both players
    local Result = {
        Result = if Turnover then "TurnoverOnDowns" else "Incomplete",
        MatchId = Match.Id,
        YardsGained = 0,
        BallPosition = Match.BallPosition,
        Down = Match.Down,
        YardsToGo = Match.YardsToGo,
        Possession = Match.Possession
    }

    if PlayResult then
        PlayResult:FireClient(Match.HomePlayer, Result)
        PlayResult:FireClient(Match.AwayPlayer, Result)
    end

    return true
end

-- Process a pass request
function MatchService.ProcessPass(player, Direction)
    -- Find the player's active match
    local Match = MatchService.GetMatch(player)

    -- Make sure the match is active
    if not Match or Match.Status ~= "InGame" then
        return nil
    end

    -- Only allow the team with possession to pass
    local PlayerTeam = if player == Match.HomePlayer then "Home" else "Away"

    if PlayerTeam ~= Match.Possession then
        return nil
    end

    -- Make sure a play is currently active
    if not Match.PlayActive then
        return nil
    end

    -- Validate the requested direction
    if typeof(Direction) ~= "Vector3" then
        return nil
    end

    if Direction.Magnitude < 0.1 then
        return nil
    end

    -- Find the football
    local Ball = Match.BallPart

    if not Ball or not Ball.Parent then
        return nil
    end

    -- Make sure this player currently has the football
    local Character = player.Character

    if not Character then
        return nil
    end

    local RootPart = Character:FindFirstChild("HumanoidRootPart")

    if not RootPart then
        return nil
    end

    local BallWeld = Ball:FindFirstChild("BallWeld")

    if not BallWeld or BallWeld.Part0 ~= RootPart then
        return nil
    end

    -- Limit the pass direction to a unit vector
    Direction = Direction.Unit

    -- Release the football
    local Velocity = (Direction * 85) + Vector3.new(0, 25, 0)

    local Released = BallService.ReleaseBall(Ball, Velocity)

    if not Released then
        return nil
    end

    -- Mark the pass as in progress
    Match.BallInAir = true
    Match.PassInProgress = true
    Match.PassThrower = player

    -- Remove any previous touch connection
    if Match.PassTouchConnection then
        Match.PassTouchConnection:Disconnect()
    end

    -- Detect when a player catches the football or it hits the ground
    Match.PassTouchConnection = Ball.Touched:Connect(function(HitPart)
        -- Check whether the football hit the playing surface
        local Grass = Match.Field:FindFirstChild("Grass")

        if HitPart == Grass then
            HandleIncompletePass(Match)
            return
        end

        -- Otherwise, check for a catch or interception
        MatchService.HandleBallTouch(Match, HitPart)
    end)

    return {
        Result = "Pass",
        MatchId = Match.Id,
        Possession = Match.Possession
    }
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

-- Handle the coin flip winner choosing kick or receive
function MatchService.ChooseKickoff(player, Choice)
    -- Find the player's active match
    local Match = MatchService.GetMatch(player)

    if not Match or Match.Status ~= "CoinFlipChoice" then
        return nil
    end

    -- Only the coin flip winner can choose
    if player ~= Match.CoinFlipWinner then
        return nil
    end

    -- Validate the choice
    Choice = string.lower(Choice)

    if Choice ~= "kick" and Choice ~= "receive" then
        return nil
    end

    -- Determine the winner's team
    local WinnerTeam = if player == Match.HomePlayer then "Home" else "Away"

    -- Determine which team kicks off
    if Choice == "kick" then
        Match.KickoffTeam = WinnerTeam
    else
        Match.KickoffTeam = if WinnerTeam == "Home" then "Away" else "Home"
    end

    -- Simulate the kickoff
    local KickoffResult = GameService.StartKickoff(
        Match,
        Match.KickoffTeam
    )

    -- Begin the game
    Match.Status = "InGame"

    -- Spawn players in their correct offensive and defensive positions
    local Spawned = GameService.SpawnMatchPlayers(Match)

    if not Spawned then
        warn("Could not spawn players for match:", Match.Id)
    end

    -- Send the kickoff results to both players
    return {
        Stage = "Choice",
        MatchId = Match.Id,
        Winner = player.Name,
        Choice = Choice,
        KickoffTeam = Match.KickoffTeam,
        Possession = Match.Possession,
        BallPosition = Match.BallPosition,
        KickoffResult = KickoffResult
    }
end

return MatchService