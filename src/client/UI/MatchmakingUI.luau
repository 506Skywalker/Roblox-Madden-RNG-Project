local MatchmakingUI = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local JoinMatchmaking = Remotes:WaitForChild("JoinMatchmaking")
local LeaveMatchmaking = Remotes:WaitForChild("LeaveMatchmaking")
local MatchFound = Remotes:WaitForChild("MatchFound")

function MatchmakingUI.Create(PlayerGui)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MatchmakingGUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = PlayerGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 300, 0, 180)
    MainFrame.Position = UDim2.new(0.5, -150, 0.5, -90)
    MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    MainFrame.Parent = ScreenGui

    local PlayButton = Instance.new("TextButton")
    PlayButton.Name = "PlayButton"
    PlayButton.Size = UDim2.new(0, 200, 0, 50)
    PlayButton.Position = UDim2.new(0.5, -100, 0, 25)
    PlayButton.Text = "Play"
    PlayButton.TextScaled = true
    PlayButton.Parent = MainFrame

    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Name = "StatusLabel"
    StatusLabel.Size = UDim2.new(1, -20, 0, 35)
    StatusLabel.Position = UDim2.new(0, 10, 0, 90)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "Ready to play"
    StatusLabel.TextColor3 = Color3.new(1, 1, 1)
    StatusLabel.TextScaled = true
    StatusLabel.Parent = MainFrame

    local CancelButton = Instance.new("TextButton")
    CancelButton.Name = "CancelButton"
    CancelButton.Size = UDim2.new(0, 120, 0, 35)
    CancelButton.Position = UDim2.new(0.5, -60, 0, 130)
    CancelButton.Text = "Cancel"
    CancelButton.TextScaled = true
    CancelButton.Visible = false
    CancelButton.Parent = MainFrame

    local Searching = false

    PlayButton.MouseButton1Click:Connect(function()
        if Searching then
            return
        end

        Searching = true
        PlayButton.Visible = false
        CancelButton.Visible = true
        StatusLabel.Text = "Searching for opponent..."

        JoinMatchmaking:FireServer()
    end)

    CancelButton.MouseButton1Click:Connect(function()
        if not Searching then
            return
        end

        Searching = false
        PlayButton.Visible = true
        CancelButton.Visible = false
        StatusLabel.Text = "Ready to play"

        LeaveMatchmaking:FireServer()
    end)

    MatchFound.OnClientEvent:Connect(function(MatchData)
        Searching = false
        PlayButton.Visible = true
        CancelButton.Visible = false

        StatusLabel.Text = "Match found! vs " .. MatchData.Opponent
        print("Match found! Match ID:", MatchData.MatchId)
        print("Your team:", MatchData.Team)
    end)

    return ScreenGui
end

return MatchmakingUI