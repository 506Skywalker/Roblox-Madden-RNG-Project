local Players = game:GetService("Players")
local InventoryUI = require(script.Parent:WaitForChild("UI"):WaitForChild("InventoryUI"))
local RosterUI = require(script.Parent:WaitForChild("UI"):WaitForChild("RosterUI"))
local MatchmakingUI = require(script.Parent:WaitForChild("UI"):WaitForChild("MatchmakingUI"))
local CoinFlipUI = require(script.Parent:WaitForChild("UI"):WaitForChild("CoinFlipUI"))
local MatchHUD = require(script.Parent:WaitForChild("UI"):WaitForChild("MatchHUD"))
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MatchFound = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("MatchFound")
local MatchEnded = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("MatchEnded")
local PlayRequest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PlayRequest")
local PassRequest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PassRequest")
local RoutePreview = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RoutePreview")
local UserInputService = game:GetService("UserInputService")
local HandoffRequest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("HandoffRequest")

local RoutePreviewFolder = Instance.new("Folder")
RoutePreviewFolder.Name = "RoutePreviewLines"
RoutePreviewFolder.Parent = workspace

local ReceiverColors = {
    WR1 = Color3.fromRGB(255, 80, 80),
    WR2 = Color3.fromRGB(80, 170, 255),
    WR3 = Color3.fromRGB(80, 255, 130)
}

-- Remove all existing route preview lines
local function ClearRoutePreview()
    RoutePreviewFolder:ClearAllChildren()
end

-- Find the actual grass height beneath a position
local function GetGroundPosition(Position)
    local MatchFields = workspace:WaitForChild("MatchFields")
    local GrassParts = {}

    -- Only allow the raycast to hit grass
    for _, Field in ipairs(MatchFields:GetChildren()) do
        local Grass = Field:FindFirstChild("Grass")

        if Grass then
            table.insert(GrassParts, Grass)
        end
    end

    local RaycastParams = RaycastParams.new()
    RaycastParams.FilterType = Enum.RaycastFilterType.Include
    RaycastParams.FilterDescendantsInstances = GrassParts

    local RayOrigin = Position + Vector3.new(0, 100, 0)
    local RayDirection = Vector3.new(0, -200, 0)

    local Result = workspace:Raycast(
        RayOrigin,
        RayDirection,
        RaycastParams
    )

    if Result then
        return Result.Position + Vector3.new(0, 0.06, 0)
    end

    return Position
end

-- Draw a route line directly above the grass
local function DrawRouteLine(StartPosition, EndPosition, Color)
    StartPosition = GetGroundPosition(StartPosition)
    EndPosition = GetGroundPosition(EndPosition)

    local Distance = (EndPosition - StartPosition).Magnitude

    if Distance < 0.1 then
        return
    end

    local Line = Instance.new("Part")
    Line.Name = "RouteLine"
    Line.Anchored = true
    Line.CanCollide = false
    Line.CanTouch = false
    Line.CanQuery = false
    Line.Material = Enum.Material.Neon
    Line.Color = Color
    Line.Transparency = 0.15
    Line.Size = Vector3.new(0.2, 0.08, Distance)
    Line.CFrame = CFrame.lookAt(
        (StartPosition + EndPosition) / 2,
        EndPosition
    )
    Line.Parent = RoutePreviewFolder
end

-- Receive and display randomized receiver routes
RoutePreview.OnClientEvent:Connect(function(Data)
    ClearRoutePreview()

    if not Data or not Data.Active or not Data.Routes then
        return
    end

    for ReceiverName, RouteData in pairs(Data.Routes) do
        local Waypoints = RouteData.Waypoints
        local StartPosition = RouteData.StartPosition
        local Color = ReceiverColors[ReceiverName]

        if Waypoints and StartPosition and Color then
            local PreviousPosition = StartPosition

            for _, Waypoint in ipairs(Waypoints) do
                DrawRouteLine(
                    PreviousPosition,
                    Waypoint,
                    Color
                )

                PreviousPosition = Waypoint
            end
        end
    end
end)

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MainGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

-- Top Bar Frame
local TopBarFrame = Instance.new("Frame")
TopBarFrame.Name = "TopBar"
TopBarFrame.Size = UDim2.new(1, 0, 0, 65)
TopBarFrame.Position = UDim2.new(0, 0, 0, 0)
TopBarFrame.AnchorPoint = Vector2.new(0, 0)
TopBarFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
TopBarFrame.BorderSizePixel = 0
TopBarFrame.Parent = ScreenGui

-- Create the snap button
local SnapButton = Instance.new("TextButton")
SnapButton.Name = "SnapButton"
SnapButton.Size = UDim2.fromOffset(180, 60)
SnapButton.Position = UDim2.new(0.5, -90, 1, -100)
SnapButton.BackgroundColor3 = Color3.fromRGB(35, 125, 65)
SnapButton.TextColor3 = Color3.fromRGB(255, 255, 255)
SnapButton.Text = "SNAP"
SnapButton.TextScaled = true
SnapButton.Font = Enum.Font.GothamBold
SnapButton.Visible = false
SnapButton.Parent = ScreenGui

local SnapCorner = Instance.new("UICorner")
SnapCorner.CornerRadius = UDim.new(0, 10)
SnapCorner.Parent = SnapButton

-- Selected receiver
local SelectedReceiver = "WR1"

local ReceiverLabel = Instance.new("TextLabel")
ReceiverLabel.Name = "ReceiverLabel"
ReceiverLabel.Size = UDim2.fromOffset(220, 35)
ReceiverLabel.Position = UDim2.new(0.5, -110, 1, -140)
ReceiverLabel.BackgroundTransparency = 1
ReceiverLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ReceiverLabel.Text = "TARGET: WR1 (1)"
ReceiverLabel.TextScaled = true
ReceiverLabel.Font = Enum.Font.GothamBold
ReceiverLabel.Visible = false
ReceiverLabel.Parent = ScreenGui

-- Show match controls when a match starts
MatchFound.OnClientEvent:Connect(function()
    SnapButton.Visible = true
    ReceiverLabel.Visible = true
    SelectedReceiver = "WR1"
    ReceiverLabel.Text = "TARGET: WR1 (1)"
end)

-- Hide match controls when a match ends
MatchEnded.OnClientEvent:Connect(function()
    SnapButton.Visible = false
    ReceiverLabel.Visible = false
    ClearRoutePreview()
end)

-- Request a snap from the server
SnapButton.Activated:Connect(function()
    PlayRequest:FireServer()
end)

-- Handle receiver selection, passing, and handoffs
UserInputService.InputBegan:Connect(function(Input, GameProcessed)
    if GameProcessed then
        return
    end

    if not SnapButton.Visible then
        return
    end

    -- Select WR1
    if Input.KeyCode == Enum.KeyCode.One then
        SelectedReceiver = "WR1"
        ReceiverLabel.Text = "TARGET: WR1 (1)"

    -- Select WR2
    elseif Input.KeyCode == Enum.KeyCode.Two then
        SelectedReceiver = "WR2"
        ReceiverLabel.Text = "TARGET: WR2 (2)"

    -- Select WR3
    elseif Input.KeyCode == Enum.KeyCode.Three then
        SelectedReceiver = "WR3"
        ReceiverLabel.Text = "TARGET: WR3 (3)"

    -- Hand the football to the RB
    elseif Input.KeyCode == Enum.KeyCode.Four then
        HandoffRequest:FireServer()
        ReceiverLabel.Text = "HANDOFF: RB (4)"

    -- Throw the football
    elseif Input.KeyCode == Enum.KeyCode.E then
        PassRequest:FireServer(SelectedReceiver)
    end
end)

-- Hide the hub bar when a match starts
MatchFound.OnClientEvent:Connect(function()
    TopBarFrame.Visible = false
end)

-- Show the hub bar when a match ends
MatchEnded.OnClientEvent:Connect(function()
    TopBarFrame.Visible = true
end)

-- Button Layout
local buttonLayout = Instance.new("UIListLayout")
buttonLayout.FillDirection = Enum.FillDirection.Horizontal
buttonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
buttonLayout.VerticalAlignment = Enum.VerticalAlignment.Center
buttonLayout.Padding = UDim.new(0, 10)
buttonLayout.Parent = TopBarFrame

-- Buttons
local function CreateButton(name, text)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(0, 150, 0, 45)
    button.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 20
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.Parent = TopBarFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button

    return button
end

-- Navigation Buttons
local _PullButton = CreateButton("PullButton", "PULL")

local _InventoryButton = CreateButton("InventoryButton", "INVENTORY")

local _RosterButton = CreateButton("RosterButton", "ROSTER")

local _ChallengeButton = CreateButton("ChallengeButton", "CHALLENGE")

local _SettingsButton = CreateButton("SettingsButton", "SETTINGS")

-- Initialize the UIs
local pullClient = PlayerGui:WaitForChild("PullClientGUI")
local InventoryGUI = InventoryUI.Create(PlayerGui)
local RosterGUI = RosterUI.Create(PlayerGui)
local MatchmakingGUI = MatchmakingUI.Create(PlayerGui)
local MatchHUDGUI = MatchHUD.Create(PlayerGui)
local CoinFlipGUI = CoinFlipUI.Create(PlayerGui)

-- Tab management
local function OpenTab(TabToOpen)
    -- Remember the last opened tab
    local ShouldOpenTab = not TabToOpen.Enabled

    -- Close all tabs
    pullClient.Enabled = false
    InventoryGUI.Enabled = false
    RosterGUI.Enabled = false
    MatchmakingGUI.Enabled = false

    -- Open the selected tab if it was not already open
    TabToOpen.Enabled = ShouldOpenTab
end

-- Connect button click events
_PullButton.MouseButton1Click:Connect(function()
    OpenTab(pullClient)
end)

_InventoryButton.MouseButton1Click:Connect(function()
    OpenTab(InventoryGUI)
end)

_RosterButton.MouseButton1Click:Connect(function()
    OpenTab(RosterGUI)
end)

_ChallengeButton.MouseButton1Click:Connect(function()
    OpenTab(MatchmakingGUI)
end)