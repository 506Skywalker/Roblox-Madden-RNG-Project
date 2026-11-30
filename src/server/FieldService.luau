local FieldService = {}

local FIELD_LENGTH = 120
local FIELD_WIDTH = 53.33
local YARD_SIZE = 4
local ENDZONE_LENGTH = 10
local PLAYING_LENGTH = FIELD_LENGTH - (ENDZONE_LENGTH * 2)

function FieldService.UpdateFieldMarkers(Field, LineOfScrimmagePosition, FirstDownPosition)
    if not Field then
        return
    end

    local LineOfScrimmage = Field:FindFirstChild("LineOfScrimmage")
    local FirstDownLine = Field:FindFirstChild("FirstDownLine")
    local Grass = Field:FindFirstChild("Grass")

    if not LineOfScrimmage or not FirstDownLine or not Grass then
        return
    end

    -- Get the actual grass surface height
    local GroundY = Grass.Position.Y + Grass.Size.Y / 2

    -- Position both lines just above the grass
    local LineY = GroundY + 0.03

    LineOfScrimmage.Position = Vector3.new(
        LineOfScrimmagePosition.X,
        LineY,
        LineOfScrimmagePosition.Z
    )

    FirstDownLine.Position = Vector3.new(
        FirstDownPosition.X,
        LineY,
        FirstDownPosition.Z
    )
end

function FieldService.CreateField(Parent, Position, Name)
    local Field = Instance.new("Model")
    Field.Name = Name or "FootballField"
    Field.Parent = Parent or workspace

    -- Surface
    local Grass = Instance.new("Part")
    Grass.Name = "Grass"
    Grass.Size = Vector3.new(FIELD_WIDTH * YARD_SIZE, 1, FIELD_LENGTH * YARD_SIZE)
    Grass.Position = Vector3.new(0, 0, 0)
    Grass.Anchored = true
    Grass.Color = Color3.fromRGB(45, 125, 55)
    Grass.Material = Enum.Material.Grass
    Grass.Parent = Field

    -- Line of Scrimmage
    local LineOfScrimmage = Instance.new("Part")
    LineOfScrimmage.Name = "LineOfScrimmage"
    LineOfScrimmage.Size = Vector3.new(FIELD_WIDTH * YARD_SIZE, 0.05, 0.5)
    LineOfScrimmage.Position = Vector3.new(0, 0.53, 0)
    LineOfScrimmage.Anchored = true
    LineOfScrimmage.CanCollide = false
    LineOfScrimmage.CanTouch = false
    LineOfScrimmage.CanQuery = false
    LineOfScrimmage.Color = Color3.fromRGB(40, 140, 255)
    LineOfScrimmage.Material = Enum.Material.Neon
    LineOfScrimmage.Parent = Field

    -- First Down Line
    local FirstDownLine = Instance.new("Part")
    FirstDownLine.Name = "FirstDownLine"
    FirstDownLine.Size = Vector3.new(FIELD_WIDTH * YARD_SIZE, 0.05, 0.5)
    FirstDownLine.Position = Vector3.new(0, 0.55, 0)
    FirstDownLine.Anchored = true
    FirstDownLine.CanCollide = false
    FirstDownLine.CanTouch = false
    FirstDownLine.CanQuery = false
    FirstDownLine.Color = Color3.fromRGB(255, 220, 40)
    FirstDownLine.Material = Enum.Material.Neon
    FirstDownLine.Parent = Field

    -- Yard Lines
    for Yard = 0, PLAYING_LENGTH, 5 do
        local Line = Instance.new("Part")
        Line.Name = "YardLine_" .. Yard
        Line.Size = Vector3.new(FIELD_WIDTH * YARD_SIZE, 0.1, 0.2)
        Line.Position = Vector3.new(
            0,
            0.56,
            (Yard - PLAYING_LENGTH / 2) * YARD_SIZE
        )
        Line.Anchored = true
        Line.CanCollide = false
        Line.Color = Color3.fromRGB(240, 240, 240)
        Line.Material = Enum.Material.SmoothPlastic
        Line.Parent = Field
    end

    -- End Zones
    for _, ZPosition in ipairs({
        -(PLAYING_LENGTH / 2 + ENDZONE_LENGTH / 2) * YARD_SIZE,
        (PLAYING_LENGTH / 2 + ENDZONE_LENGTH / 2) * YARD_SIZE
    }) do
        local EndZone = Instance.new("Part")
        EndZone.Name = "EndZone"
        EndZone.Size = Vector3.new(
            FIELD_WIDTH * YARD_SIZE,
            0.1,
            ENDZONE_LENGTH * YARD_SIZE
        )
        EndZone.Position = Vector3.new(0, 0.56, ZPosition)
        EndZone.Anchored = true
        EndZone.CanCollide = false
        EndZone.Color = Color3.fromRGB(30, 70, 160)
        EndZone.Material = Enum.Material.SmoothPlastic
        EndZone.Parent = Field
    end

    -- Center Hash Marks
    local HASH_LENGTH = 2.67
    local HASH_POSITION = 18.5 * 4 / 3
    local FIELD_CENTER = 0

    for Yard = 0, PLAYING_LENGTH do
        local ZPosition = (Yard - PLAYING_LENGTH / 2) * YARD_SIZE

        for _, Side in ipairs({-1, 1}) do
            local HashMark = Instance.new("Part")
            HashMark.Name = "HashMark"
            HashMark.Size = Vector3.new(
                HASH_LENGTH,
                0.1,
                0.2
            )
            HashMark.Position = Vector3.new(
                FIELD_CENTER + Side * (HASH_POSITION - HASH_LENGTH / 2),
                0.58,
                ZPosition
            )
            HashMark.Anchored = true
            HashMark.CanCollide = false
            HashMark.Color = Color3.fromRGB(240, 240, 240)
            HashMark.Material = Enum.Material.SmoothPlastic
            HashMark.Parent = Field
        end
    end

    -- Yard Numbers
    for Yard = 10, 90, 10 do
        for _, XPosition in ipairs({-70, 70}) do
            local Number = Instance.new("Part")
            Number.Name = "YardNumber"
            Number.Size = Vector3.new(24, 0.2, 18)
            Number.Position = Vector3.new(
                XPosition,
                0.62,
                (Yard - PLAYING_LENGTH / 2) * YARD_SIZE
            )

            Number.Anchored = true
            Number.CanCollide = false
            Number.Transparency = 1
            Number.Parent = Field

            local Surface = Instance.new("SurfaceGui")
            Surface.Face = Enum.NormalId.Top
            Surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
            Surface.PixelsPerStud = 15
            Surface.AlwaysOnTop = false
            Surface.Parent = Number

            local Label = Instance.new("TextLabel")
            Label.Size = UDim2.fromScale(1, 1)
            Label.BackgroundTransparency = 1
            Label.Text = tostring(Yard)
            Label.TextColor3 = Color3.fromRGB(255, 255, 255)
            Label.TextScaled = true
            Label.Font = Enum.Font.GothamBlack
            Label.Rotation = if XPosition < 0 then 180 else 0
            Label.Parent = Surface
        end
    end

    -- Goalposts
    for _, ZPosition in ipairs({
        -FIELD_LENGTH / 2 * YARD_SIZE,
        FIELD_LENGTH / 2 * YARD_SIZE
    }) do

        local Goalpost = Instance.new("Folder")
        Goalpost.Name = "Goalpost"
        Goalpost.Parent = Field

        -- Vertical Support
        local Support = Instance.new("Part")
        Support.Size = Vector3.new(0.8, 19.5, 0.8)
        Support.Position = Vector3.new(0, 10.5, ZPosition)
        Support.Anchored = true
        Support.Color = Color3.fromRGB(255, 200, 0)
        Support.Parent = Goalpost

        -- Crossbar
        local Crossbar = Instance.new("Part")
        Crossbar.Size = Vector3.new(24.5, 0.8, 0.8)
        Crossbar.Position = Vector3.new(0, 20, ZPosition)
        Crossbar.Anchored = true
        Crossbar.Color = Color3.fromRGB(255, 200, 0)
        Crossbar.Parent = Goalpost

        -- Left Upright
        local LeftPost = Instance.new("Part")
        LeftPost.Size = Vector3.new(0.8, 18, 0.8)
        LeftPost.Position = Vector3.new(-12, 29, ZPosition)
        LeftPost.Anchored = true
        LeftPost.Color = Color3.fromRGB(255, 200, 0)
        LeftPost.Parent = Goalpost

        -- Right Upright
        local RightPost = Instance.new("Part")
        RightPost.Size = Vector3.new(0.8, 18, 0.8)
        RightPost.Position = Vector3.new(12, 29, ZPosition)
        RightPost.Anchored = true
        RightPost.Color = Color3.fromRGB(255, 200, 0)
        RightPost.Parent = Goalpost
    end

    -- Sidelines
    for _, XPosition in ipairs({
        -(FIELD_WIDTH * YARD_SIZE / 2),
        FIELD_WIDTH * YARD_SIZE / 2
    }) do
        local Sideline = Instance.new("Part")
        Sideline.Name = "Sideline"
        Sideline.Size = Vector3.new(0.3, 0.1, FIELD_LENGTH * YARD_SIZE)
        Sideline.Position = Vector3.new(XPosition, 0.57, 0)
        Sideline.Anchored = true
        Sideline.CanCollide = false
        Sideline.Color = Color3.fromRGB(255, 255, 255)
        Sideline.Parent = Field
    end

    -- Sideline Hash Marks
    local SIDELINE_HASH_LENGTH = 2.67
    local FIELD_EDGE = FIELD_WIDTH * YARD_SIZE / 2

    for Yard = 0, PLAYING_LENGTH do
        local ZPosition = (Yard - PLAYING_LENGTH / 2) * YARD_SIZE

        for _, Side in ipairs({-1, 1}) do
            local HashMark = Instance.new("Part")
            HashMark.Name = "SidelineHash"
            HashMark.Size = Vector3.new(
                SIDELINE_HASH_LENGTH,
                0.1,
                0.2
            )
            HashMark.Position = Vector3.new(
                Side * (FIELD_EDGE - SIDELINE_HASH_LENGTH / 2),
                0.58,
                ZPosition
            )
            HashMark.Anchored = true
            HashMark.CanCollide = false
            HashMark.Color = Color3.fromRGB(240, 240, 240)
            HashMark.Material = Enum.Material.SmoothPlastic
            HashMark.Parent = Field
        end
    end

    Field:PivotTo(CFrame.new(Position or Vector3.zero))

    return Field
end

return FieldService