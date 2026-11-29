local FieldService = {}

local FIELD_LENGTH = 120
local FIELD_WIDTH = 53.33
local YARD_SIZE = 4
local ENDZONE_LENGTH = 10
local PLAYING_LENGTH = FIELD_LENGTH - (ENDZONE_LENGTH * 2)

function FieldService.CreateField()
    local Field = Instance.new("Folder")
    Field.Name = "FootballField"
    Field.Parent = workspace

    -- Surface
    local Grass = Instance.new("Part")
    Grass.Name = "Grass"
    Grass.Size = Vector3.new(FIELD_WIDTH * YARD_SIZE, 1, FIELD_LENGTH * YARD_SIZE)
    Grass.Position = Vector3.new(0, 0, 0)
    Grass.Anchored = true
    Grass.Color = Color3.fromRGB(45, 125, 55)
    Grass.Material = Enum.Material.Grass
    Grass.Parent = Field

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
end

return FieldService