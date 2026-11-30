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
local UserInputService = game:GetService("UserInputService")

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

-- Show the snap button when a match starts
MatchFound.OnClientEvent:Connect(function()
    SnapButton.Visible = true
end)

-- Hide the snap button when a match ends
MatchEnded.OnClientEvent:Connect(function()
    SnapButton.Visible = false
end)

-- Request a snap from the server
SnapButton.Activated:Connect(function()
    PlayRequest:FireServer()
end)

-- Request a pass using E
UserInputService.InputBegan:Connect(function(Input, GameProcessed)
    if GameProcessed then
        return
    end

    if Input.KeyCode == Enum.KeyCode.E then
        if not SnapButton.Visible then
            return
        end

        local Character = Player.Character

        if not Character then
            return
        end

        local RootPart = Character:FindFirstChild("HumanoidRootPart")

        if not RootPart then
            return
        end

        PassRequest:FireServer(RootPart.CFrame.LookVector)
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