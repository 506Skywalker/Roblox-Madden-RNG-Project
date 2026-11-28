local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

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

local _ChallengeButton = CreateButton("ChallengeButton", "CHALLENGE")

local _SettingsButton = CreateButton("SettingsButton", "SETTINGS")

-- Connect PullButton to open PullClient GUI
local PullClient = PlayerGui:WaitForChild("PullClientGUI")

_PullButton.MouseButton1Click:Connect(function()
    PullClient.Enabled = not PullClient.Enabled
end)
