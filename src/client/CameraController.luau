local CameraController = {}

local Workspace = game:GetService("Workspace")

local Camera = Workspace.CurrentCamera

-- Set the elevated pre-snap camera
function CameraController.SetPreSnapCamera(Field)
    -- Make sure the field exists
    if not Field then
        return false
    end

    -- Get the center of the field
    local FieldPosition = Field:GetPivot().Position

    -- Position the camera above and behind the field
    local CameraPosition = FieldPosition + Vector3.new(0, 95, 75)

    -- Make the camera look toward the field
    Camera.CameraType = Enum.CameraType.Scriptable
    Camera.CFrame = CFrame.lookAt(
        CameraPosition,
        FieldPosition
    )

    return true
end

-- Set the camera to follow a player
function CameraController.SetPlayerCamera(Character)
    -- Make sure the character exists
    if not Character then
        return false
    end

    -- Find the character's Humanoid
    local Humanoid = Character:FindFirstChildOfClass("Humanoid")

    if not Humanoid then
        return false
    end

    -- Set the camera to follow the character
    Camera.CameraType = Enum.CameraType.Custom
    Camera.CameraSubject = Humanoid

    return true
end

-- Set the camera to follow the ball carrier
function CameraController.SetBallCarrierCamera(Character)
    -- Use the standard player camera to follow the ball carrier
    return CameraController.SetPlayerCamera(Character)
end

-- Reset the camera to the pre-snap view
function CameraController.ResetCamera(Field)
    -- Return to the elevated field camera
    return CameraController.SetPreSnapCamera(Field)
end

return CameraController