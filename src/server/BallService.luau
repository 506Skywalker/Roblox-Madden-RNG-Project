
local BallService = {}

-- Create a physical football
function BallService.CreateBall(Parent, Position)
    local Ball = Instance.new("Part")
    Ball.Name = "Football"
    Ball.Shape = Enum.PartType.Ball
    Ball.Size = Vector3.new(1, 1, 1)
    Ball.Material = Enum.Material.SmoothPlastic
    Ball.Color = Color3.fromRGB(120, 65, 30)
    Ball.Anchored = false
    Ball.CanCollide = true
    Ball.CanTouch = true
    Ball.Massless = false
    Ball.Position = Position
    Ball.Parent = Parent or workspace

    return Ball
end

-- Move the football to a position
function BallService.PositionBall(Ball, Position)
    if not Ball or not Ball.Parent then
        return false
    end

    -- Remove an existing attachment
    local OldWeld = Ball:FindFirstChild("BallWeld")

    if OldWeld then
        OldWeld:Destroy()
    end

    -- Reset the football's physics
    Ball.AssemblyLinearVelocity = Vector3.zero
    Ball.AssemblyAngularVelocity = Vector3.zero
    Ball.Massless = false
    Ball.CanCollide = true

    -- Move the football
    Ball.Position = Position

    return true
end

-- Attach the football to a player's character
function BallService.AttachBall(Ball, Character)
    if not Ball or not Ball.Parent or not Character then
        return false
    end

    local RootPart = Character:FindFirstChild("HumanoidRootPart")

    if not RootPart then
        return false
    end

    -- Remove an existing attachment
    local OldWeld = Ball:FindFirstChild("BallWeld")

    if OldWeld then
        OldWeld:Destroy()
    end

    Ball.AssemblyLinearVelocity = Vector3.zero
    Ball.AssemblyAngularVelocity = Vector3.zero
    Ball.CanCollide = false
    Ball.Massless = true

    -- Position the football in front of the player
    Ball.CFrame = RootPart.CFrame * CFrame.new(0, -0.5, -1.5)

    local Weld = Instance.new("WeldConstraint")
    Weld.Name = "BallWeld"
    Weld.Part0 = RootPart
    Weld.Part1 = Ball
    Weld.Parent = Ball

    return true
end

-- Release the football with a velocity
function BallService.ReleaseBall(Ball, Velocity)
    if not Ball or not Ball.Parent then
        return false
    end

    local Weld = Ball:FindFirstChild("BallWeld")

    if Weld then
        Weld:Destroy()
    end

    Ball.Massless = false
    Ball.CanCollide = true

    Ball.AssemblyLinearVelocity = Velocity or Vector3.zero

    return true
end

-- Remove the football
function BallService.DestroyBall(Ball)
    if not Ball then
        return false
    end

    Ball:Destroy()
    return true
end

return BallService