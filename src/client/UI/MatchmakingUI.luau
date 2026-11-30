local MatchmakingUI = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local JoinMatchmaking = Remotes:WaitForChild("JoinMatchmaking")
local LeaveMatchmaking = Remotes:WaitForChild("LeaveMatchmaking")
local MatchFound = Remotes:WaitForChild("MatchFound")
local MatchEnded = Remotes:WaitForChild("MatchEnded")

function MatchmakingUI.Create(PlayerGui)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MatchmakingGUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Enabled = false
    ScreenGui.Parent = PlayerGui

    -- Main Panel
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 500, 0, 350)
    MainFrame.Position = UDim2.new(0.5, -250, 0.5, -175)
    MainFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 10)
    MainCorner.Parent = MainFrame

    -- Title Bar
    local TitleBar = Instance.new("Frame")
    TitleBar.Name = "TitleBar"
    TitleBar.Size = UDim2.new(1, 0, 0, 55)
    TitleBar.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame

    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 10)
    TitleCorner.Parent = TitleBar

    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, -60, 1, 0)
    Title.Position = UDim2.new(0, 20, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "QUICK MATCH"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 24
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TitleBar

    -- Close Button
    local CloseButton = Instance.new("TextButton")
    CloseButton.Name = "CloseButton"
    CloseButton.Size = UDim2.new(0, 35, 0, 35)
    CloseButton.Position = UDim2.new(1, -45, 0, 10)
    CloseButton.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    CloseButton.Text = "X"
    CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseButton.TextSize = 20
    CloseButton.Font = Enum.Font.GothamBold
    CloseButton.Parent = TitleBar

    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 8)
    CloseCorner.Parent = CloseButton

    -- Description
    local Description = Instance.new("TextLabel")
    Description.Name = "Description"
    Description.Size = UDim2.new(1, -40, 0, 50)
    Description.Position = UDim2.new(0, 20, 0, 85)
    Description.BackgroundTransparency = 1
    Description.Text = "Find another player and compete using your roster!"
    Description.TextColor3 = Color3.fromRGB(190, 200, 215)
    Description.TextSize = 17
    Description.Font = Enum.Font.Gotham
    Description.TextWrapped = true
    Description.Parent = MainFrame

    -- Status
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Name = "StatusLabel"
    StatusLabel.Size = UDim2.new(1, -40, 0, 45)
    StatusLabel.Position = UDim2.new(0, 20, 0, 155)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "READY TO PLAY"
    StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    StatusLabel.TextSize = 20
    StatusLabel.Font = Enum.Font.GothamBold
    StatusLabel.Parent = MainFrame

    -- Play Button
    local PlayButton = Instance.new("TextButton")
    PlayButton.Name = "PlayButton"
    PlayButton.Size = UDim2.new(0, 220, 0, 55)
    PlayButton.Position = UDim2.new(0.5, -110, 0, 220)
    PlayButton.BackgroundColor3 = Color3.fromRGB(35, 125, 85)
    PlayButton.Text = "PLAY"
    PlayButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    PlayButton.TextSize = 24
    PlayButton.Font = Enum.Font.GothamBold
    PlayButton.Parent = MainFrame

    local PlayCorner = Instance.new("UICorner")
    PlayCorner.CornerRadius = UDim.new(0, 8)
    PlayCorner.Parent = PlayButton

    -- Cancel Button
    local CancelButton = Instance.new("TextButton")
    CancelButton.Name = "CancelButton"
    CancelButton.Size = UDim2.new(0, 180, 0, 45)
    CancelButton.Position = UDim2.new(0.5, -90, 0, 225)
    CancelButton.BackgroundColor3 = Color3.fromRGB(150, 55, 55)
    CancelButton.Text = "CANCEL"
    CancelButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CancelButton.TextSize = 20
    CancelButton.Font = Enum.Font.GothamBold
    CancelButton.Visible = false
    CancelButton.Parent = MainFrame

    local CancelCorner = Instance.new("UICorner")
    CancelCorner.CornerRadius = UDim.new(0, 8)
    CancelCorner.Parent = CancelButton

    local Searching = false
    local SearchAnimationRunning = false

    local function StartSearchAnimation()
        SearchAnimationRunning = true

        task.spawn(function()
            local Dots = 1

            while Searching and SearchAnimationRunning do
                StatusLabel.Text = "SEARCHING FOR OPPONENT" .. string.rep(".", Dots)

                Dots = (Dots % 3) + 1

                task.wait(0.5)
            end
        end)
    end

    PlayButton.MouseButton1Click:Connect(function()
        if Searching then
            return
        end

        Searching = true
        PlayButton.Visible = false
        CancelButton.Visible = true
        StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 90)
        StartSearchAnimation()

        JoinMatchmaking:FireServer()
    end)

    CancelButton.MouseButton1Click:Connect(function()
        if not Searching then
            return
        end

        Searching = false
        PlayButton.Visible = true
        CancelButton.Visible = false
        SearchAnimationRunning = false
        StatusLabel.Text = "READY TO PLAY"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

        LeaveMatchmaking:FireServer()
    end)

    MatchFound.OnClientEvent:Connect(function(MatchData)
        Searching = false
        SearchAnimationRunning = false
        ScreenGui.Enabled = false

        StatusLabel.Text = "MATCH FOUND! VS " .. MatchData.Opponent
        StatusLabel.TextColor3 = Color3.fromRGB(100, 220, 140)

        print("Match found! Match ID:", MatchData.MatchId)
        print("Your team:", MatchData.Team)
    end)

    -- Reset matchmaking when a match ends
    MatchEnded.OnClientEvent:Connect(function()
        Searching = false
        SearchAnimationRunning = false

        PlayButton.Visible = true
        CancelButton.Visible = false

        StatusLabel.Text = "READY TO PLAY"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

        ScreenGui.Enabled = false
    end)

    CloseButton.MouseButton1Click:Connect(function()
        if Searching then
            Searching = false
            SearchAnimationRunning = false
            LeaveMatchmaking:FireServer()
        end

        ScreenGui.Enabled = false
    end)

    return ScreenGui
end

return MatchmakingUI