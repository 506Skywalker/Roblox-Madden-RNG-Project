local GameService = {}

local Workspace = game:GetService("Workspace")
local ServerFolder = script.Parent

local MatchFields = Workspace:WaitForChild("MatchFields")
local FieldService = require(ServerFolder:WaitForChild("FieldService"))

local KickoffService = require(ServerFolder:WaitForChild("KickoffService"))
local FieldGoalService = require(ServerFolder:WaitForChild("FieldGoalService"))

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

function GameService.SpawnMatchPlayers(Match)
    local SpawnPositions = GameService.GetSpawnPositions(Match.Field)

    local HomeCharacter = Match.HomePlayer.Character or Match.HomePlayer.CharacterAdded:Wait()
    local AwayCharacter = Match.AwayPlayer.Character or Match.AwayPlayer.CharacterAdded:Wait()

    if not HomeCharacter or not AwayCharacter then
        return false
    end

    local HomeRoot = HomeCharacter:WaitForChild("HumanoidRootPart", 10)
    local AwayRoot = AwayCharacter:WaitForChild("HumanoidRootPart", 10)

    if not HomeRoot or not AwayRoot then
        return false
    end

    HomeRoot.CFrame = CFrame.new(SpawnPositions.Home)
    AwayRoot.CFrame = CFrame.new(SpawnPositions.Away)

    return true
end

function GameService.SimulateKickoff()
    return KickoffService.SimulateKickoff()
end

function GameService.SimulateFieldGoal(Distance)
    return FieldGoalService.SimulateFieldGoal(Distance)
end

function GameService.StartKickoff(Match, KickingTeam)
    local KickoffResult = GameService.SimulateKickoff()

    local ReceivingTeam = if KickingTeam == "Home" then "Away" else "Home"

    Match.Possession = ReceivingTeam
    Match.BallPosition = math.clamp(
        65 - KickoffResult.NetDistance,
        1,
        50
    )

    Match.Down = 1
    Match.YardsToGo = 10

    Match.LastKickoff = KickoffResult

    return KickoffResult
end

return GameService