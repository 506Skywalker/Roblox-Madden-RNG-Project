local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer

-- Find the PullRequest RemoteFunction in ReplicatedStorage
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PullRequest = Remotes:WaitForChild("PullRequest")

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PullClientGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Enabled = false
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 600, 0, 400)
MainFrame.Position = UDim2.new(0.5, -300, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 2
MainStroke.Color = Color3.fromRGB(65, 95, 125)
MainStroke.Parent = MainFrame

-- Title Label
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, 0, 0, 50)
TitleLabel.Position = UDim2.new(0, 0, 0, 10)
TitleLabel.Text = "Football RNG"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextSize = 36
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Parent = MainFrame

-- Subtitle Label
local SubtitleLabel = Instance.new("TextLabel")
SubtitleLabel.Name = "Subtitle"
SubtitleLabel.Size = UDim2.new(1, 0, 0, 30)
SubtitleLabel.Position = UDim2.new(0, 0, 0, 60)
SubtitleLabel.Text = "COLLECT  •  BUILD  •  DOMINATE"
SubtitleLabel.TextColor3 = Color3.fromRGB(150, 175, 195)
SubtitleLabel.BackgroundTransparency = 1
SubtitleLabel.TextSize = 18
SubtitleLabel.Font = Enum.Font.Gotham
SubtitleLabel.Parent = MainFrame

-- Result Frame
local ResultFrame = Instance.new("Frame")
ResultFrame.Name = "ResultFrame"
ResultFrame.Size = UDim2.new(0, 360, 0, 200)
ResultFrame.Position = UDim2.new(0.5, -180, 0.5, -100)
ResultFrame.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
ResultFrame.BorderSizePixel = 0
ResultFrame.Parent = MainFrame

local ResultCorner = Instance.new("UICorner")
ResultCorner.CornerRadius = UDim.new(0, 10)
ResultCorner.Parent = ResultFrame

local ResultStroke = Instance.new("UIStroke")
ResultStroke.Thickness = 1
ResultStroke.Color = Color3.fromRGB(75, 105, 135)
ResultStroke.Parent = ResultFrame

-- Result Label
local ResultLabel = Instance.new("TextLabel")
ResultLabel.Name = "ResultLabel"
ResultLabel.Size = UDim2.new(1, -20, 1, -75)
ResultLabel.Position = UDim2.new(0, 10, 0, 10)
ResultLabel.Text = "YOUR NEXT STAR AWAITS"
ResultLabel.TextColor3 = Color3.fromRGB(220, 230, 240)
ResultLabel.BackgroundTransparency = 1
ResultLabel.TextSize = 24
ResultLabel.Font = Enum.Font.GothamBold
ResultLabel.TextWrapped = true
ResultLabel.TextXAlignment = Enum.TextXAlignment.Center
ResultLabel.TextYAlignment = Enum.TextYAlignment.Center
ResultLabel.Parent = ResultFrame

-- Pull Button
local PullButton = Instance.new("TextButton")
PullButton.Name = "PullButton"
PullButton.Size = UDim2.new(0, 200, 0, 50)
PullButton.Position = UDim2.new(0.5, -100, 1, -60)
PullButton.Text = "Pull Player"
PullButton.BackgroundColor3 = Color3.fromRGB(38, 125, 75)
PullButton.TextColor3 = Color3.fromRGB(255, 255, 255)
PullButton.Font = Enum.Font.GothamBold
PullButton.TextSize = 24
PullButton.TextScaled = true
PullButton.AutoButtonColor = true
PullButton.Parent = ResultFrame

local PullButtonCorner = Instance.new("UICorner")
PullButtonCorner.CornerRadius = UDim.new(0, 10)
PullButtonCorner.Parent = PullButton

-- Function to request a pull from the server
local isPulling = false

local function requestPull()
    if isPulling then
        return
    end

    isPulling = true
    PullButton.Text = "Pulling..."
    PullButton.Active = false

    for i = 1, 2 do
        for dots = 1, 3 do
            ResultLabel.Text = "Rolling" .. string.rep(".", dots)
            task.wait(1/3)
        end
    end
    
    local success, randomPlayer = pcall(function()
        return PullRequest:InvokeServer()
    end)

    if not success then
        warn("Failed to request pull: " .. tostring(randomPlayer))
        ResultLabel.Text = "Error: " .. tostring(randomPlayer)
        PullButton.Text = "Pull Player"
        PullButton.Active = true
        isPulling = false
        return nil
    end

    if not randomPlayer then
        warn("No player data received from server.")
        ResultLabel.Text = "No player data received."
        PullButton.Text = "Pull Player"
        PullButton.Active = true
        isPulling = false
        return nil
    end

    -- Display pulled player data in the console
    print("---------- PLAYER PULLED ----------")
    print("Name:", randomPlayer.Name)
    print("Position:", randomPlayer.Position)
    print("Rarity:", randomPlayer.Rarity)
    print("Rating:", randomPlayer.Rating)
    print("-----------------------------------")

    -- Update the ResultLabel with the pulled player data
    ResultLabel.Text =
        "Pulled Player:\n" ..
        "Name: " .. randomPlayer.Name .. "\n" ..
        "Position: " .. randomPlayer.Position .. "\n" ..
        "Rarity: " .. randomPlayer.Rarity .. "\n" ..
        "Rating: " .. randomPlayer.Rating

    PullButton.Text = "Pull Player"
    PullButton.Active = true
    isPulling = false

    return randomPlayer
end

-- Connect the PullButton click event to the requestPull function
PullButton.MouseButton1Click:Connect(requestPull)