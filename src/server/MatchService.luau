    local MatchService = {}

    local PlayResult
    local RoutePreview

    local MatchEnded
    local MatchClock

    function MatchService.SetMatchEnded(Remote)
        MatchEnded = Remote
    end

    function MatchService.SetMatchClock(Remote)
        MatchClock = Remote
    end

    function MatchService.SetPlayResult(Remote)
        PlayResult = Remote
    end

    function MatchService.SetRoutePreview(Remote)
        RoutePreview = Remote
    end

    -- Send receiver routes only to the offensive player
    local function SendRoutePreview(Match, Active)
        if not RoutePreview then
            return
        end

        local OffensePlayer = if Match.Possession == "Home"
            then Match.HomePlayer
            else Match.AwayPlayer

        local Result = {
            Active = Active,
            Routes = {}
        }

        if Active then
            for ReceiverName, RouteData in pairs(Match.ReceiverRoutes or {}) do
                Result.Routes[ReceiverName] = {
                    Name = RouteData.Name,
                    StartPosition = RouteData.StartPosition,
                    Waypoints = RouteData.Waypoints
                }
            end
        end

        if OffensePlayer then
            RoutePreview:FireClient(OffensePlayer, Result)
        end
    end

    local WaitingPlayers = {}
    local ActiveMatches = {}

    -- Finish a match and announce the final result
    local function FinishMatch(Match, Reason)
        if not Match or Match.Status == "Ended" then
            return false
        end

        Match.Status = "Ended"

        local Winner
        local WinnerTeam

        if Match.Score.Home > Match.Score.Away then
            Winner = Match.HomePlayer
            WinnerTeam = "Home"
        elseif Match.Score.Away > Match.Score.Home then
            Winner = Match.AwayPlayer
            WinnerTeam = "Away"
        else
            Winner = nil
            WinnerTeam = nil
        end

        local Result = {
            MatchId = Match.Id,
            Winner = if Winner then Winner.Name else "Tie",
            WinnerTeam = WinnerTeam,
            Loser = if Winner then (if WinnerTeam == "Home"
                then Match.AwayPlayer.Name
                else Match.HomePlayer.Name) else nil,
            Reason = Reason,
            Score = Match.Score
        }

        if MatchEnded then
            MatchEnded:FireClient(Match.HomePlayer, Result)
            MatchEnded:FireClient(Match.AwayPlayer, Result)
        end

        for _, MatchPlayer in ipairs({Match.HomePlayer, Match.AwayPlayer}) do
            local Character = MatchPlayer.Character

            if Character then
                Character:PivotTo(CFrame.new(0, 5, 0))
            end
        end

        MatchService.EndMatch(Match.Id)

        return true
    end

    local MatchIdCounter = 0

    local ServerFolder = script.Parent
    local RosterService = require(ServerFolder:WaitForChild("RosterService"))
    local RosterConfig = require(game.ReplicatedStorage.Shared:WaitForChild("RosterConfig"))
    local GameService = require(ServerFolder:WaitForChild("GameService"))
    local BallService = require(ServerFolder:WaitForChild("BallService"))

    -- Set up the pre-snap line of scrimmage barrier
    local function SetupPreSnapBarrier(Match)
        -- Remove any previous barrier and connection
        if Match.PreSnapConnection then
            Match.PreSnapConnection:Disconnect()
            Match.PreSnapConnection = nil
        end

        if Match.PreSnapBarrier then
            Match.PreSnapBarrier:Destroy()
            Match.PreSnapBarrier = nil
        end

        -- Get the line of scrimmage
        local LinePosition = GameService.GetLineOfScrimmagePosition(Match)

        if not LinePosition then
            return
        end

        -- Use the existing field marking; do not create another line
        Match.PreSnapPenaltyActive = false

        -- Record which side of the line each human player starts on
        local StartingSides = {}

        for _, Player in ipairs({Match.HomePlayer, Match.AwayPlayer}) do
            local Character = Player.Character
            local Root = Character and Character:FindFirstChild("HumanoidRootPart")

            if Root then
                StartingSides[Player] = math.sign(
                    Root.Position.Z - LinePosition.Z
                )
            end
        end

        -- Watch for either player crossing before the snap
        Match.PreSnapConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if Match.PlayActive or Match.Status ~= "InGame"
                or Match.PreSnapPenaltyActive then
                return
            end

            for Player, StartingSide in pairs(StartingSides) do
                local Character = Player.Character
                local Root = Character and Character:FindFirstChild("HumanoidRootPart")

                if Root and StartingSide ~= 0 then
                    local CurrentDistance = Root.Position.Z - LinePosition.Z

                    -- Check whether the player crossed the line
                    if CurrentDistance * StartingSide <= -1 then
                        Match.PreSnapPenaltyActive = true

                        -- Determine the penalty
                        local PlayerTeam = if Player == Match.HomePlayer
                            then "Home"
                            else "Away"

                        local Penalty = if PlayerTeam == Match.Possession
                            then "FalseStart"
                            else "Offsides"

                        -- Adjust the ball position
                        if Penalty == "FalseStart" then
                            Match.BallPosition = math.clamp(
                                Match.BallPosition - 5,
                                0,
                                100
                            )

                            Match.YardsToGo += 5
                        else
                            Match.BallPosition = math.clamp(
                                Match.BallPosition + 5,
                                0,
                                100
                            )

                            Match.YardsToGo -= 5

                            -- A defensive penalty can award a first down
                            if Match.YardsToGo <= 0 then
                                Match.Down = 1
                                Match.YardsToGo = 10
                            end
                        end

                        -- Remove the barrier and stop monitoring
                        Match.PreSnapConnection:Disconnect()
                        Match.PreSnapConnection = nil

                        if Match.PreSnapBarrier then
                            Match.PreSnapBarrier:Destroy()
                            Match.PreSnapBarrier = nil
                        end

                        -- Reposition everyone for the replayed down
                        local Spawned = GameService.SpawnMatchPlayers(Match)

                        if Spawned then
                            SendRoutePreview(Match, true)
                            SetupPreSnapBarrier(Match)
                        end

                        -- Tell both players about the penalty
                        local Result = {
                            Result = "Penalty",
                            Penalty = Penalty,
                            PenaltyTeam = PlayerTeam,
                            Yards = 5,
                            BallPosition = Match.BallPosition,
                            Down = Match.Down,
                            YardsToGo = Match.YardsToGo,
                            Possession = Match.Possession
                        }

                        if PlayResult then
                            PlayResult:FireClient(Match.HomePlayer, Result)
                            PlayResult:FireClient(Match.AwayPlayer, Result)
                        end

                        return
                    end
                end
            end
        end)
    end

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

    -- Create invisible out-of-bounds borders
    local function SetupOutOfBoundsDetection(Match)
        if Match.OutOfBoundsConnections then
            return
        end

        local Grass = Match.Field:WaitForChild("Grass")

        local BorderHeight = 100
        local BorderThickness = 12

        -- Get the actual field dimensions
        local FieldCenter = Grass.Position
        local FieldWidth = Grass.Size.X
        local FieldLength = Grass.Size.Z

        -- Calculate the barrier positions outside the grass
        local HalfWidth = FieldWidth / 2
        local HalfLength = FieldLength / 2

        local BorderCenterY = Grass.Position.Y
            + Grass.Size.Y / 2
            + BorderHeight / 2

        -- Walls overlap at the corners to prevent gaps
        local Borders = {
            {
                Name = "LeftBorder",
                Size = Vector3.new(
                    BorderThickness,
                    BorderHeight,
                    FieldLength + BorderThickness * 2
                ),
                Position = Vector3.new(
                    FieldCenter.X - HalfWidth - BorderThickness / 2,
                    BorderCenterY,
                    FieldCenter.Z
                )
            },
            {
                Name = "RightBorder",
                Size = Vector3.new(
                    BorderThickness,
                    BorderHeight,
                    FieldLength + BorderThickness * 2
                ),
                Position = Vector3.new(
                    FieldCenter.X + HalfWidth + BorderThickness / 2,
                    BorderCenterY,
                    FieldCenter.Z
                )
            },
            {
                Name = "FrontBorder",
                Size = Vector3.new(
                    FieldWidth + BorderThickness * 2,
                    BorderHeight,
                    BorderThickness
                ),
                Position = Vector3.new(
                    FieldCenter.X,
                    BorderCenterY,
                    FieldCenter.Z - HalfLength - BorderThickness / 2
                )
            },
            {
                Name = "BackBorder",
                Size = Vector3.new(
                    FieldWidth + BorderThickness * 2,
                    BorderHeight,
                    BorderThickness
                ),
                Position = Vector3.new(
                    FieldCenter.X,
                    BorderCenterY,
                    FieldCenter.Z + HalfLength + BorderThickness / 2
                )
            }
        }

        Match.OutOfBoundsConnections = {}
        Match.OutOfBoundsBorders = {}

        for _, BorderData in ipairs(Borders) do
            local Border = Instance.new("Part")
            Border.Name = BorderData.Name
            Border.Size = BorderData.Size
            Border.Position = BorderData.Position
            Border.Transparency = 1
            Border.Anchored = true
            Border.CanCollide = true
            Border.CanTouch = true
            Border.CanQuery = false
            Border.CollisionGroup = "Default"
            Border.Parent = Match.Field

            table.insert(Match.OutOfBoundsBorders, Border)

            local Connection = Border.Touched:Connect(function(HitPart)
                if not Match.PlayActive or Match.TackleActive or not Match.BallCarrier then
                    return
                end

                local HitCharacter = HitPart

                while HitCharacter and HitCharacter ~= Match.Field do
                    if HitCharacter:IsA("Model")
                        and HitCharacter:FindFirstChildOfClass("Humanoid") then
                        break
                    end

                    HitCharacter = HitCharacter.Parent
                end

                if HitCharacter == Match.BallCarrier then
                    MatchService.TacklePlayer(Match, Match.BallCarrier)
                end
            end)

            table.insert(Match.OutOfBoundsConnections, Connection)
        end
    end

    -- Set up tackle detection for a ball carrier
    local function SetupTackleDetection(Match, Character)
        SetupOutOfBoundsDetection(Match)
        -- Disconnect previous tackle connections
        if Match.TackleConnections then
            for _, Connection in ipairs(Match.TackleConnections) do
                Connection:Disconnect()
            end
        end

        -- Remember who is carrying the football
        Match.BallCarrier = Character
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

                    -- Determine the other character's team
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
    end

    -- Check whether the ball carrier scored a touchdown
    local function CheckTouchdown(Match, Carrier)
        if not Match or not Carrier or not Carrier.Parent then
            return false
        end

        local RootPart = Carrier:FindFirstChild("HumanoidRootPart")

        if not RootPart then
            return false
        end

        local FieldPosition = Match.Field:GetPivot().Position
        local Direction = if Match.Possession == "Home" then -1 else 1

        local RelativePosition = (RootPart.Position.Z - FieldPosition.Z) * Direction

        return RelativePosition >= 200
    end

    -- Process a snap request
    function MatchService.ProcessPlay(player)
        -- Find the player's active match
        local Match = MatchService.GetMatch(player)

        -- Make sure the match is active
        if not Match or Match.Status ~= "InGame" or Match.TimeExpired then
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

        -- Remove the pre-snap barrier
        if Match.PreSnapConnection then
            Match.PreSnapConnection:Disconnect()
            Match.PreSnapConnection = nil
        end

        if Match.PreSnapBarrier then
            Match.PreSnapBarrier:Destroy()
            Match.PreSnapBarrier = nil
        end

        -- Mark the play as active
        Match.PlayActive = true

        -- Hide the route previews
        SendRoutePreview(Match, false)

        -- Start the randomized receiver routes
        local RoutesStarted = GameService.StartReceiverRoutes(Match)

        if not RoutesStarted then
            warn("Could not start receiver routes for match:", Match.Id)
        end

        -- Set up tackle detection for the quarterback
        SetupTackleDetection(Match, Character)
        GameService.StartDefensiveAI(Match)

        Match.QuarterbackCharacter = Character

        -- Monitor the ball carrier for touchdowns
        if Match.TouchdownConnection then
            Match.TouchdownConnection:Disconnect()
        end

        Match.TouchdownConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if not Match.PlayActive or Match.BallInAir then
                return
            end

            local Carrier = Match.BallCarrier

            if Carrier and CheckTouchdown(Match, Carrier) then
                MatchService.TacklePlayer(Match, Carrier, true)
            end
        end)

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
            if Character:IsA("Model")
                and Character:FindFirstChildOfClass("Humanoid") then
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
        if Match.PassThrower and Character == Match.PassThrower.Character then
            return
        end

        -- Find the football
        local Ball = Match.BallPart

        if not Ball or not Ball.Parent then
            return
        end

        -- Find the player who should control the ball carrier
        local ControllingPlayer = if CharacterTeam == "Home"
            then Match.HomePlayer
            else Match.AwayPlayer

        local PlayerCharacter = ControllingPlayer.Character

        if not PlayerCharacter then
            return
        end

        local PlayerHumanoid = PlayerCharacter:FindFirstChildOfClass("Humanoid")
        local PlayerRoot = PlayerCharacter:FindFirstChild("HumanoidRootPart")

        if not PlayerHumanoid or not PlayerRoot then
            return
        end

        -- Remember the receiver's position and name
        local ReceiverPosition = Character:GetPivot()
        local ReceiverName = Character.Name

        -- Stop additional catch attempts
        Match.BallInAir = false

        -- Move the controlling player's character to the receiver
        if Character ~= PlayerCharacter then
            PlayerCharacter:PivotTo(ReceiverPosition)

            -- Remove the AI receiver
            Character:Destroy()
        end

        -- Attach the football to the player's character
        local Attached = BallService.AttachBall(Ball, PlayerCharacter)

        if not Attached then
            Match.BallInAir = true
            warn("Could not attach football to controlling player:", ControllingPlayer.Name)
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

        -- Set up tackle detection for the player-controlled character
        SetupTackleDetection(Match, PlayerCharacter)

        Match.PassInProgress = false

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
            Receiver = ReceiverName
        }

        if PlayResult then
            PlayResult:FireClient(Match.HomePlayer, Result)
            PlayResult:FireClient(Match.AwayPlayer, Result)
        end
    end

    -- End a play when the ball carrier is tackled
    function MatchService.TacklePlayer(Match, Carrier, IsTouchdown)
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

        -- Disconnect touchdown detection
        if Match.TouchdownConnection then
            Match.TouchdownConnection:Disconnect()
            Match.TouchdownConnection = nil
        end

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
        local Touchdown = IsTouchdown or NewBallPosition >= 100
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
        Match.QuarterbackCharacter = nil
        Match.TackleActive = false

        -- Reposition players only if the match is continuing
        if not Match.TimeExpired then
            local PlayersSpawned = GameService.SpawnMatchPlayers(Match)

            if not PlayersSpawned then
                warn("Could not reposition players after tackle:", Match.Id)
            else
                SendRoutePreview(Match, true)
                SetupPreSnapBarrier(Match)
            end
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

        if Match.TimeExpired then
            FinishMatch(Match, "TimeExpired")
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

        -- Disconnect all tackle connections
        if Match.TackleConnections then
            for _, Connection in ipairs(Match.TackleConnections) do
                Connection:Disconnect()
            end

            Match.TackleConnections = nil
        end

        -- End the play
        Match.BallInAir = false
        Match.PassInProgress = false
        Match.PlayActive = false
        Match.BallCarrier = nil
        Match.QuarterbackCharacter = nil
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

        -- Reposition players only if the match is continuing
        if not Match.TimeExpired then
            local PlayersSpawned = GameService.SpawnMatchPlayers(Match)

            if not PlayersSpawned then
                warn("Could not reposition players after incomplete pass:", Match.Id)
            else
                SendRoutePreview(Match, true)
                SetupPreSnapBarrier(Match)
            end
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

        if Match.TimeExpired then
            FinishMatch(Match, "TimeExpired")
        end

        return true
    end

    -- Process a handoff to the running back
    function MatchService.ProcessHandoff(player)
        local Match = MatchService.GetMatch(player)

        if not Match or Match.Status ~= "InGame" or Match.TimeExpired then
            return nil
        end

        local PlayerTeam = if player == Match.HomePlayer then "Home" else "Away"

        if PlayerTeam ~= Match.Possession then
            return nil
        end

        if not Match.PlayActive or Match.PassInProgress or Match.BallInAir then
            return nil
        end

        local Character = player.Character

        if not Character
            or Match.BallCarrier ~= Character
            or Match.QuarterbackCharacter ~= Character then
            return nil
        end

        local Ball = Match.BallPart

        if not Ball or not Ball.Parent then
            return nil
        end

        local RunningBack, RunningBackRoot = GameService.GetReceiver(Match, "RB")

        if not RunningBack or not RunningBackRoot then
            return nil
        end

        local ReceiverPosition = RunningBack:GetPivot()

        -- Move the player to the running back's position
        Character:PivotTo(ReceiverPosition)

        -- Remove the AI running back
        RunningBack:Destroy()

        -- Attach the football to the player
        local Attached = BallService.AttachBall(Ball, Character)

        if not Attached then
            warn("Could not attach football during handoff:", player.Name)
            return nil
        end

        -- The player is now the running back and cannot throw
        Match.QuarterbackCharacter = nil

        SetupTackleDetection(Match, Character)

        return {
            Result = "Handoff",
            MatchId = Match.Id,
            Possession = Match.Possession
        }
    end

    -- Process a pass request
    function MatchService.ProcessPass(player, ReceiverName)
        -- Find the player's active match
        local Match = MatchService.GetMatch(player)

        -- Make sure the match is active
        if not Match or Match.Status ~= "InGame" or Match.TimeExpired then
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

        -- Prevent multiple passes during the same play
        if Match.PassInProgress or Match.BallInAir then
            return nil
        end

        -- Validate the selected receiver
        local AllowedReceivers = {
            WR1 = true,
            WR2 = true,
            WR3 = true
        }

        if typeof(ReceiverName) ~= "string"
            or not AllowedReceivers[ReceiverName] then
            return nil
        end

        -- Find the selected receiver
        local Receiver, ReceiverRoot = GameService.GetReceiver(
            Match,
            ReceiverName
        )

        if not Receiver or not ReceiverRoot then
            return nil
        end

        -- Find the football
        local Ball = Match.BallPart

        if not Ball or not Ball.Parent then
            return nil
        end

        -- Make sure this player currently has the football
        local Character = player.Character

        if not Character or Match.BallCarrier ~= Character then
            return nil
        end

        -- Only allow the quarterback to throw
        if not Match.QuarterbackCharacter
            or Character ~= Match.QuarterbackCharacter then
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

        -- Calculate the direction toward the receiver
        local Direction = ReceiverRoot.Position - Ball.Position

        if Direction.Magnitude < 0.1 then
            return nil
        end

        Direction = Direction.Unit

        -- Prevent throws from going directly downward
        Direction = Vector3.new(
            Direction.X,
            math.max(Direction.Y, -0.2),
            Direction.Z
        ).Unit

        -- Mark the pass as in progress
        Match.PassInProgress = true
        Match.BallInAir = true
        Match.PassThrower = player

        -- Release the football
        local ThrowPower = 180
        local ThrowHeight = 45

        local Velocity = (Direction * ThrowPower)
            + Vector3.new(0, ThrowHeight, 0)

        local Released = BallService.ReleaseBall(Ball, Velocity)

        if not Released then
            Match.PassInProgress = false
            Match.BallInAir = false
            Match.PassThrower = nil
            return nil
        end

        -- Remove any previous touch connection
        if Match.PassTouchConnection then
            Match.PassTouchConnection:Disconnect()
        end

        -- Detect when a player catches the football or it hits the field
        Match.PassTouchConnection = Ball.Touched:Connect(function(HitPart)
            -- Ignore the football touching itself or other parts of the ball
            if HitPart == Ball or not Match.BallInAir then
                return
            end

            -- Check whether the football hit the playing surface
            if HitPart:IsDescendantOf(Match.Field) then
                local Character = HitPart

                while Character and Character ~= Match.Field do
                    if Character:IsA("Model")
                        and Character:FindFirstChildOfClass("Humanoid") then
                        break
                    end

                    Character = Character.Parent
                end

                -- Only treat field objects that are not characters as incomplete passes
                if not Character or Character == Match.Field then
                    HandleIncompletePass(Match)
                    return
                end
            end

            -- Otherwise, check for a catch or interception
            MatchService.HandleBallTouch(Match, HitPart)
        end)

        -- End the pass if nobody catches it within 6 seconds
        task.delay(6, function()
            if Match.PlayActive and Match.BallInAir then
                HandleIncompletePass(Match)
            end
        end)

        return {
            Result = "Pass",
            MatchId = Match.Id,
            Possession = Match.Possession,
            Receiver = ReceiverName
        }
    end

    -- Start the 10-minute match clock
    local function StartMatchClock(Match)
        Match.TimeRemaining = 600
        Match.TimeExpired = false

        if MatchClock then
            MatchClock:FireClient(Match.HomePlayer, {
                TimeRemaining = Match.TimeRemaining
            })

            MatchClock:FireClient(Match.AwayPlayer, {
                TimeRemaining = Match.TimeRemaining
            })
        end

        task.spawn(function()
            while Match.Status == "InGame" and Match.TimeRemaining > 0 do
                task.wait(1)

                if Match.Status ~= "InGame" then
                    return
                end

                Match.TimeRemaining -= 1

                if MatchClock then
                    MatchClock:FireClient(Match.HomePlayer, {
                        TimeRemaining = Match.TimeRemaining
                    })

                    MatchClock:FireClient(Match.AwayPlayer, {
                        TimeRemaining = Match.TimeRemaining
                    })
                end
            end

            if Match.Status ~= "InGame" then
                return
            end

            Match.TimeRemaining = 0
            Match.TimeExpired = true

            -- Let the current play finish before ending the match
            if not Match.PlayActive then
                FinishMatch(Match, "TimeExpired")
            end
        end)
    end

    function MatchService.EndMatch(MatchId)
        local Match = ActiveMatches[MatchId]

        if not Match then
            return false
        end

        if Match.OutOfBoundsConnections then
            for _, Connection in ipairs(Match.OutOfBoundsConnections) do
                Connection:Disconnect()
            end

            Match.OutOfBoundsConnections = nil
        end

        -- Remove the pre-snap barrier and stop its connection
        if Match.PreSnapConnection then
            Match.PreSnapConnection:Disconnect()
            Match.PreSnapConnection = nil
        end

        if Match.PreSnapBarrier then
            Match.PreSnapBarrier:Destroy()
            Match.PreSnapBarrier = nil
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

        -- Create solid field boundaries immediately
        SetupOutOfBoundsDetection(Match)

        StartMatchClock(Match)

        -- Spawn players in their correct offensive and defensive positions
        local Spawned = GameService.SpawnMatchPlayers(Match)

        if not Spawned then
            warn("Could not spawn players for match:", Match.Id)
        else
            SendRoutePreview(Match, true)
            SetupPreSnapBarrier(Match)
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