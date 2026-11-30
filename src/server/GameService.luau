local GameService = {}

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ServerFolder = script.Parent
local RosterConfig = require(game.ReplicatedStorage.Shared:WaitForChild("RosterConfig"))

local MatchFields = Workspace:WaitForChild("MatchFields")
local FieldService = require(ServerFolder:WaitForChild("FieldService"))

local KickoffService = require(ServerFolder:WaitForChild("KickoffService"))
local FieldGoalService = require(ServerFolder:WaitForChild("FieldGoalService"))
local BallService = require(ServerFolder:WaitForChild("BallService"))

-- Available receiver routes (distances are measured in yards)
local ReceiverRoutes = {
    Go = {
        Vector3.new(0, 0, 8),
        Vector3.new(0, 0, 20),
        Vector3.new(0, 0, 30)
    },

    Slant = {
        Vector3.new(3, 0, 5),
        Vector3.new(9, 0, 12),
        Vector3.new(14, 0, 20)
    },

    Out = {
        Vector3.new(0, 0, 7),
        Vector3.new(0, 0, 12),
        Vector3.new(10, 0, 12)
    },

    In = {
        Vector3.new(0, 0, 7),
        Vector3.new(0, 0, 12),
        Vector3.new(-10, 0, 18)
    },

    Curl = {
        Vector3.new(0, 0, 10),
        Vector3.new(0, 0, 18),
        Vector3.new(-2, 0, 14)
    },

    Post = {
        Vector3.new(0, 0, 8),
        Vector3.new(0, 0, 15),
        Vector3.new(-9, 0, 25)
    },

    Corner = {
        Vector3.new(0, 0, 8),
        Vector3.new(0, 0, 15),
        Vector3.new(10, 0, 24)
    },

    Drag = {
        Vector3.new(0, 0, 5),
        Vector3.new(-8, 0, 7),
        Vector3.new(-16, 0, 8)
    },

    Comeback = {
        Vector3.new(0, 0, 10),
        Vector3.new(0, 0, 20),
        Vector3.new(0, 0, 14)
    },

    ZigZag = {
        Vector3.new(0, 0, 7),
        Vector3.new(7, 0, 12),
        Vector3.new(-5, 0, 20)
    }
}

-- Create an AI player using a Roblox avatar rig
function GameService.CreateAIPlayer(Position, SpawnPosition, Parent, Side)
    -- Create a basic R15 character rig
    local AIPlayer = Players:CreateHumanoidModelFromDescription(
        Instance.new("HumanoidDescription"),
        Enum.HumanoidRigType.R15
    )

    -- Set the AI player's name
    AIPlayer.Name = Position

    -- Determine which direction this team faces
    local Direction = if Side == "Home" then -1 else 1
    local LookPosition = SpawnPosition + Vector3.new(0, 0, Direction)

    -- Place the AI player on the field
    AIPlayer:PivotTo(CFrame.lookAt(SpawnPosition, LookPosition))

    -- Add the AI player to the match field
    AIPlayer.Parent = Parent

    return AIPlayer
end

-- Get the world position of the line of scrimmage
function GameService.GetLineOfScrimmagePosition(Match)
    -- Make sure the match and field exist
    if not Match or not Match.Field then
        return nil
    end

    -- Get the center of the field
    local FieldPosition = Match.Field:GetPivot().Position

    -- Determine which direction the offense is attacking
    local Direction = if Match.Possession == "Home" then -1 else 1

    -- Convert the ball position from yards into studs
    local ZOffset = (Match.BallPosition - 50) * 4 * Direction

    -- Return the line of scrimmage position
    return FieldPosition + Vector3.new(0, 0, ZOffset)
end

-- Update the line of scrimmage and first-down markers
function GameService.UpdateFieldMarkers(Match)
    -- Make sure the match and field exist
    if not Match or not Match.Field then
        return false
    end

    -- Get the current line of scrimmage
    local LinePosition = GameService.GetLineOfScrimmagePosition(Match)

    if not LinePosition then
        return false
    end

    -- Determine which direction the offense is attacking
    local Direction = if Match.Possession == "Home" then -1 else 1

    -- Calculate where the first-down line should be
    local FirstDownPosition = LinePosition + Vector3.new(
        0,
        0,
        (Match.YardsToGo or 10) * 4 * Direction
    )

    -- Update both field markers
    FieldService.UpdateFieldMarkers(
        Match.Field,
        LinePosition,
        FirstDownPosition
    )

    return true
end

-- Get the formation positions for a team
function GameService.GetFormationPositions(Field, Team, Side, Match)
    -- Get the line of scrimmage position
    local FieldPosition = if Match
        then GameService.GetLineOfScrimmagePosition(Match)
        else Field:GetPivot().Position

    if not FieldPosition then
        return {}
    end

    local Positions = {}

    -- Determine which direction this side faces
    local Direction = if Side == "Home" then 1 else -1

    -- Offensive formation positions
    if Team == "Offense" then
        Positions = {
            QB = Vector3.new(0, 3, 15),
            RB = Vector3.new(0, 3, 22),
            WR1 = Vector3.new(-25, 3, 0),
            WR2 = Vector3.new(25, 3, 0),
            WR3 = Vector3.new(-15, 3, 0),
            TE = Vector3.new(14, 3, 0),
            LT = Vector3.new(-6, 3, 0),
            LG = Vector3.new(-2, 3, 0),
            C = Vector3.new(2, 3, 0),
            RG = Vector3.new(6, 3, 0),
            RT = Vector3.new(10, 3, 0)
        }
    else
        -- Defensive formation positions
        Positions = {
            LE = Vector3.new(-8, 3, 5),
            RE = Vector3.new(8, 3, 5),
            DT1 = Vector3.new(-3, 3, 5),
            DT2 = Vector3.new(3, 3, 5),
            MLB = Vector3.new(0, 3, 12),
            OLB1 = Vector3.new(-12, 3, 12),
            OLB2 = Vector3.new(12, 3, 12),
            CB1 = Vector3.new(-25, 3, 8),
            CB2 = Vector3.new(25, 3, 8),
            FS = Vector3.new(-8, 3, 22),
            SS = Vector3.new(8, 3, 22)
        }
    end

    -- Move the formation relative to the line of scrimmage
    for Position, Offset in pairs(Positions) do
        Positions[Position] = FieldPosition + Vector3.new(
            Offset.X,
            Offset.Y,
            Offset.Z * Direction
        )
    end

    return Positions
end

-- Spawn AI players for one team
function GameService.SpawnAITeam(Match, Team, HumanPosition, Side)
    -- Get the formation positions
    local FormationPositions = GameService.GetFormationPositions(
        Match.Field,
        Team,
        Side,
        Match
    )

    -- Get the correct roster positions
    local Roster = RosterConfig[Team]

    -- Find or create this side's AI folder
    local FolderName = Side .. Team .. "AI"
    local TeamFolder = Match.Field:FindFirstChild(FolderName)

    if not TeamFolder then
        TeamFolder = Instance.new("Folder")
        TeamFolder.Name = FolderName
        TeamFolder.Parent = Match.Field
    end

    -- Clear previous AI players
    TeamFolder:ClearAllChildren()

    -- Spawn each player except the human-controlled position
    for _, Position in ipairs(Roster) do
        local SpawnPosition = FormationPositions[Position]

        if Position ~= HumanPosition and SpawnPosition then
            GameService.CreateAIPlayer(
                Position,
                SpawnPosition,
                TeamFolder,
                Side
            )
        end
    end

    return TeamFolder
end

-- Get an offensive receiver by position
function GameService.GetReceiver(Match, ReceiverName)
    -- Make sure the match and field exist
    if not Match or not Match.Field then
        return nil
    end

    -- Find the offensive AI folder
    local FolderName = Match.Possession .. "OffenseAI"
    local OffenseFolder = Match.Field:FindFirstChild(FolderName)

    if not OffenseFolder then
        return nil
    end

    -- Find the selected receiver
    local Receiver = OffenseFolder:FindFirstChild(ReceiverName)

    if not Receiver then
        return nil
    end

    -- Find the receiver's root part
    local Root = Receiver:FindFirstChild("HumanoidRootPart")

    if not Root then
        return nil
    end

    return Receiver, Root
end

-- Randomly assign routes to the three receivers
function GameService.PrepareReceiverRoutes(Match)
    -- Make sure the match and field exist
    if not Match or not Match.Field then
        return false
    end

    -- Find the offensive AI folder
    local FolderName = Match.Possession .. "OffenseAI"
    local OffenseFolder = Match.Field:FindFirstChild(FolderName)

    if not OffenseFolder then
        return false
    end

    -- Create a shuffled list of route names
    local RouteNames = {}

    for RouteName in pairs(ReceiverRoutes) do
        table.insert(RouteNames, RouteName)
    end

    for i = #RouteNames, 2, -1 do
        local RandomIndex = math.random(1, i)

        RouteNames[i], RouteNames[RandomIndex] =
            RouteNames[RandomIndex], RouteNames[i]
    end

    -- Store the assigned routes
    Match.ReceiverRoutes = {}

    -- Determine the direction the offense is attacking
    local Direction = if Match.Possession == "Home" then -1 else 1

    -- Assign a different route to each receiver
    for i, ReceiverName in ipairs({"WR1", "WR2", "WR3"}) do
        local Receiver = OffenseFolder:FindFirstChild(ReceiverName)

        if Receiver then
            local Root = Receiver:FindFirstChild("HumanoidRootPart")

            if Root then
                local RouteName = RouteNames[i]
                local RoutePoints = ReceiverRoutes[RouteName]
                local WorldWaypoints = {}

                -- Convert route distances into world positions
                for _, Point in ipairs(RoutePoints) do
                    local Waypoint = Root.Position + Vector3.new(
                        Point.X * 4,
                        0,
                        Point.Z * 4 * Direction
                    )

                    table.insert(WorldWaypoints, Waypoint)
                end

                Match.ReceiverRoutes[ReceiverName] = {
                    Name = RouteName,
                    StartPosition = Root.Position,
                    Waypoints = WorldWaypoints
                }
            end
        end
    end

    -- Increase the route version to invalidate previous routes
    Match.RouteVersion = (Match.RouteVersion or 0) + 1

    return true
end

-- Start all assigned receiver routes after the snap
function GameService.StartReceiverRoutes(Match)
    -- Make sure routes exist
    if not Match or not Match.ReceiverRoutes then
        return false
    end

    -- Save the current route version
    local RouteVersion = Match.RouteVersion

    -- Find the offensive AI folder
    local FolderName = Match.Possession .. "OffenseAI"
    local OffenseFolder = Match.Field:FindFirstChild(FolderName)

    if not OffenseFolder then
        return false
    end

    -- Start each receiver's route
    for ReceiverName, RouteData in pairs(Match.ReceiverRoutes) do
        local Receiver = OffenseFolder:FindFirstChild(ReceiverName)

        if Receiver then
            local Humanoid = Receiver:FindFirstChildOfClass("Humanoid")

            if Humanoid then
                task.spawn(function()
                    -- Follow each waypoint in order
                    for _, Waypoint in ipairs(RouteData.Waypoints) do
                        -- Stop if a new play has replaced these routes
                        if Match.RouteVersion ~= RouteVersion then
                            return
                        end

                        if not Receiver.Parent or not Humanoid.Parent then
                            return
                        end

                        Humanoid:MoveTo(Waypoint)
                        Humanoid.MoveToFinished:Wait()
                    end
                end)
            end
        end
    end

    return true
end

-- Start the defensive AI after the snap
function GameService.StartDefensiveAI(Match)
    -- Make sure the play is active
    if not Match or not Match.Field then
        return false
    end

    local DefenseTeam = if Match.Possession == "Home" then "Away" else "Home"
    local FolderName = DefenseTeam .. "DefenseAI"
    local DefenseFolder = Match.Field:FindFirstChild(FolderName)

    if not DefenseFolder then
        return false
    end

    -- Save the current play so the AI stops when it ends
    task.spawn(function()
        while Match.PlayActive and Match.Field and Match.Field.Parent do
            local Carrier = Match.BallCarrier
            local TargetRoot = Carrier and Carrier:FindFirstChild("HumanoidRootPart")

            if TargetRoot then
                -- Make every defensive AI player pursue the ball carrier
                for _, Defender in ipairs(DefenseFolder:GetChildren()) do
                    local Humanoid = Defender:FindFirstChildOfClass("Humanoid")

                    if Humanoid then
                        Humanoid:MoveTo(TargetRoot.Position)
                    end
                end
            end

            task.wait(0.4)
        end
    end)

    return true
end

function GameService.CreateMatchField(MatchId, Position)
    local FieldName = "Match_" .. tostring(MatchId)

    local Field = FieldService.CreateField(
        MatchFields,
        Position or Vector3.zero,
        FieldName
    )

    return Field
end

function GameService.RemoveMatchField(Field)
    if Field and Field.Parent then
        Field:Destroy()
    end
end

function GameService.GetSpawnPositions(Field)
    local FieldPosition = Field:GetPivot().Position

    return {
        Home = FieldPosition + Vector3.new(0, 3, -180),
        Away = FieldPosition + Vector3.new(0, 3, 180)
    }
end

-- Get the player and roster belonging to a team
function GameService.GetTeamData(Match, Team)
    if Team == "Home" then
        return Match.HomePlayer, Match.HomeRoster
    else
        return Match.AwayPlayer, Match.AwayRoster
    end
end

-- Position a human player in their team's formation
function GameService.PositionHumanPlayer(Match, Team, Position)
    -- Get the human player and team roster
    local Player = GameService.GetTeamData(Match, Team)

    if not Player then
        return false
    end

    -- Determine which formation the player belongs to
    local FormationType = if Position == "QB" then "Offense" else "Defense"

    -- Get the formation positions for this team's side
    local FormationPositions = GameService.GetFormationPositions(
        Match.Field,
        FormationType,
        Team,
        Match
    )

    -- Find the human player's character
    local Character = Player.Character or Player.CharacterAdded:Wait()

    if not Character then
        return false
    end

    -- Find the character's root part
    local Root = Character:WaitForChild("HumanoidRootPart", 10)

    if not Root then
        return false
    end

    -- Find the human player's formation position
    local SpawnPosition = FormationPositions[Position]

    if not SpawnPosition then
        return false
    end

    -- Determine which direction this team faces
    local Direction = if Team == "Home" then -1 else 1
    local LookPosition = SpawnPosition + Vector3.new(0, 0, Direction)

    -- Move the human player into formation
    Character:PivotTo(CFrame.lookAt(SpawnPosition, LookPosition))

    return true
end

-- Create or reposition the match football
function GameService.CreateMatchBall(Match)
    -- Make sure the match and field exist
    if not Match or not Match.Field then
        return false
    end

    -- Get the line of scrimmage
    local LinePosition = GameService.GetLineOfScrimmagePosition(Match)

    if not LinePosition then
        return false
    end

    -- Position the football slightly above the field
    local BallPosition = LinePosition + Vector3.new(0, 2, 0)

    -- Create the football if it doesn't exist
    if not Match.BallPart or not Match.BallPart.Parent then
        Match.BallPart = BallService.CreateBall(
            Match.Field,
            BallPosition
        )
    else
        -- Otherwise, reposition the existing football
        BallService.PositionBall(
            Match.BallPart,
            BallPosition
        )
    end

    return Match.BallPart ~= nil
end


function GameService.SpawnMatchPlayers(Match)
    -- Make sure the match has a field
    if not Match.Field then
        return false
    end

    -- Remove all previous AI formations
    local OldFolders = {
        "HomeOffenseAI",
        "HomeDefenseAI",
        "AwayOffenseAI",
        "AwayDefenseAI"
    }

    for _, FolderName in ipairs(OldFolders) do
        local OldFolder = Match.Field:FindFirstChild(FolderName)

        if OldFolder then
            OldFolder:Destroy()
        end
    end

    -- Determine which team is offense and defense
    local OffenseTeam = Match.Possession
    local DefenseTeam = if OffenseTeam == "Home" then "Away" else "Home"

    -- Position the human offensive player at QB
    local QBSpawned = GameService.PositionHumanPlayer(
        Match,
        OffenseTeam,
        "QB"
    )

    -- Position the human defensive player at MLB
    local MLBSpawned = GameService.PositionHumanPlayer(
        Match,
        DefenseTeam,
        "MLB"
    )

    -- Stop if either human player could not be positioned
    if not QBSpawned or not MLBSpawned then
        return false
    end

    -- Spawn offensive AI players
    local OffenseFolder = GameService.SpawnAITeam(
        Match,
        "Offense",
        "QB",
        OffenseTeam
    )

    -- Spawn defensive AI players
    local DefenseFolder = GameService.SpawnAITeam(
        Match,
        "Defense",
        "MLB",
        DefenseTeam
    )

    -- Confirm both AI teams were created
    if not OffenseFolder or not DefenseFolder then
        return false
    end

    -- Create or reposition the football
    local BallCreated = GameService.CreateMatchBall(Match)

    if not BallCreated then
        warn("Could not create football for match:", Match.Id)
        return false
    end

    -- Randomize receiver routes before the snap
    local RoutesPrepared = GameService.PrepareReceiverRoutes(Match)

    if not RoutesPrepared then
        warn("Could not prepare receiver routes for match:", Match.Id)
        return false
    end

    -- Update the line of scrimmage and first-down markers
    local MarkersUpdated = GameService.UpdateFieldMarkers(Match)

    if not MarkersUpdated then
        warn("Could not update field markers for match:", Match.Id)
        return false
    end

    return true
end

function GameService.SimulateKickoff()
    return KickoffService.SimulateKickoff()
end

function GameService.SimulateFieldGoal(Distance)
    return FieldGoalService.SimulateFieldGoal(Distance)
end

-- Simulate an extra-point attempt
function GameService.SimulateExtraPoint()
    local SuccessChance = 90
    local Roll = math.random(1, 100)

    return {
        Success = Roll <= SuccessChance,
        Chance = SuccessChance,
        Roll = Roll
    }
end

function GameService.StartKickoff(Match, KickingTeam)
    local KickoffResult = GameService.SimulateKickoff()

    local ReceivingTeam = if KickingTeam == "Home" then "Away" else "Home"

    Match.Possession = ReceivingTeam
    Match.BallPosition = math.clamp(
        65 - KickoffResult.NetDistance,
        15,
        30
    )

    Match.Down = 1
    Match.YardsToGo = 10

    Match.LastKickoff = KickoffResult

    return KickoffResult
end

-- Simulate an offensive play
function GameService.SimulatePlay(Match)
    -- Make sure the match is currently active
    if Match.Status ~= "InGame" then
        return nil
    end

    -- Generate a random number of yards gained or lost
    local YardsGained = math.random(-5, 20)

    -- Update the ball position
    Match.BallPosition += YardsGained

    -- Prevent the ball from going outside the field
    Match.BallPosition = math.clamp(Match.BallPosition, 0, 100)

    -- Check whether the offense scored a touchdown
    if Match.BallPosition >= 100 then
        return {
            YardsGained = YardsGained,
            Result = "Touchdown",
            BallPosition = Match.BallPosition
        }
    end

    -- Check whether the offense gained a first down
    if YardsGained >= Match.YardsToGo then
        Match.Down = 1
        Match.YardsToGo = 10

        return {
            YardsGained = YardsGained,
            Result = "FirstDown",
            BallPosition = Match.BallPosition,
            Down = Match.Down,
            YardsToGo = Match.YardsToGo
        }
    end

    -- Update the down and distance
    Match.Down += 1
    Match.YardsToGo -= YardsGained

    -- Check for a turnover on downs
    if Match.Down > 4 then
        Match.Down = 1
        Match.YardsToGo = 10

        -- Switch possession
        Match.Possession = if Match.Possession == "Home" then "Away" else "Home"

        -- Reverse the field position for the new offense
        Match.BallPosition = 100 - Match.BallPosition

        return {
            YardsGained = YardsGained,
            Result = "TurnoverOnDowns",
            BallPosition = Match.BallPosition
        }
    end

    -- Return the play results
    return {
        YardsGained = YardsGained,
        Result = "Normal",
        BallPosition = Match.BallPosition,
        Down = Match.Down,
        YardsToGo = Match.YardsToGo
    }
end

return GameService