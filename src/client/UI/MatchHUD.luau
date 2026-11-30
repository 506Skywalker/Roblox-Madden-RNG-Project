-- Get the forfeit remotes
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local ForfeitRequest = Remotes:WaitForChild("ForfeitRequest")
local MatchEnded = Remotes:WaitForChild("MatchEnded")
local PlayResult = Remotes:WaitForChild("PlayResult")
local MatchClock = Remotes:WaitForChild("MatchClock")

local MatchHUD = {}

function MatchHUD.Create(PlayerGui)
    -- Create screen GUI
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MatchHUD"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Enabled = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = PlayerGui

    -- Create top HUD frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 650, 0, 85)
    MainFrame.Position = UDim2.new(0.5, 0, 0, 0)
    MainFrame.AnchorPoint = Vector2.new(0.5, 0)
    MainFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui

    -- Round the HUD corners
    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 12)
    MainCorner.Parent = MainFrame

    -- Add a border to the HUD
    local MainStroke = Instance.new("UIStroke")
    MainStroke.Thickness = 2
    MainStroke.Color = Color3.fromRGB(65, 95, 125)
    MainStroke.Parent = MainFrame

    -- Create Home team label
    local HomeLabel = Instance.new("TextLabel")
    HomeLabel.Name = "HomeLabel"
    HomeLabel.Size = UDim2.fromOffset(150, 35)
    HomeLabel.Position = UDim2.fromOffset(15, 10)
    HomeLabel.BackgroundTransparency = 1
    HomeLabel.Text = "HOME"
    HomeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    HomeLabel.TextSize = 22
    HomeLabel.Font = Enum.Font.GothamBold
    HomeLabel.Parent = MainFrame

    -- Create score label
    local ScoreLabel = Instance.new("TextLabel")
    ScoreLabel.Name = "ScoreLabel"
    ScoreLabel.Size = UDim2.fromOffset(150, 35)
    ScoreLabel.Position = UDim2.fromOffset(250, 8)
    ScoreLabel.BackgroundTransparency = 1
    ScoreLabel.Text = "0 - 0"
    ScoreLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    ScoreLabel.TextSize = 28
    ScoreLabel.Font = Enum.Font.GothamBold
    ScoreLabel.Parent = MainFrame

    -- Update the score when a play ends
    PlayResult.OnClientEvent:Connect(function(Result)
        if Result.Score then
            ScoreLabel.Text = Result.Score.Home .. " - " .. Result.Score.Away
        end
    end)

    -- Create Away team label
    local AwayLabel = Instance.new("TextLabel")
    AwayLabel.Name = "AwayLabel"
    AwayLabel.Size = UDim2.fromOffset(150, 35)
    AwayLabel.Position = UDim2.fromOffset(485, 10)
    AwayLabel.BackgroundTransparency = 1
    AwayLabel.Text = "AWAY"
    AwayLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    AwayLabel.TextSize = 22
    AwayLabel.Font = Enum.Font.GothamBold
    AwayLabel.Parent = MainFrame

    -- Create quarter and clock label
    local GameInfoLabel = Instance.new("TextLabel")
    GameInfoLabel.Name = "GameInfoLabel"
    GameInfoLabel.Size = UDim2.fromOffset(250, 25)
    GameInfoLabel.Position = UDim2.new(0.5, -125, 0, 48)
    GameInfoLabel.BackgroundTransparency = 1
    GameInfoLabel.Text = "Q1  |  10:00"
    GameInfoLabel.TextColor3 = Color3.fromRGB(190, 205, 220)
    GameInfoLabel.TextSize = 17
    GameInfoLabel.Font = Enum.Font.Gotham
    GameInfoLabel.Parent = MainFrame

    -- Update the game clock
    MatchClock.OnClientEvent:Connect(function(Data)
        -- Get the time from the server's table
        local TimeRemaining = Data.TimeRemaining

        if typeof(TimeRemaining) ~= "number" then
            warn("Invalid match clock data received")
            return
        end

        local Minutes = math.floor(TimeRemaining / 60)
        local Seconds = TimeRemaining % 60

        GameInfoLabel.Text = string.format(
            "Q1  |  %d:%02d",
            Minutes,
            Seconds
        )
    end)
    
    -- Create dropdown menu button
    local MenuButton = Instance.new("TextButton")
    MenuButton.Name = "MenuButton"
    MenuButton.Size = UDim2.fromOffset(45, 45)
    MenuButton.Position = UDim2.new(1, -55, 0, 20)
    MenuButton.BackgroundColor3 = Color3.fromRGB(45, 65, 90)
    MenuButton.Text = "☰"
    MenuButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    MenuButton.TextSize = 25
    MenuButton.Font = Enum.Font.GothamBold
    MenuButton.Parent = MainFrame

    -- Round the menu button corners
    local MenuCorner = Instance.new("UICorner")
    MenuCorner.CornerRadius = UDim.new(0, 8)
    MenuCorner.Parent = MenuButton

    -- Create dropdown frame
    local DropdownFrame = Instance.new("Frame")
    DropdownFrame.Name = "DropdownFrame"
    DropdownFrame.Size = UDim2.fromOffset(160, 115)
    DropdownFrame.Position = UDim2.new(1, -160, 1, 10)
    DropdownFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    MainFrame.ClipsDescendants = false
    DropdownFrame.BorderSizePixel = 0
    DropdownFrame.Visible = false
    DropdownFrame.ZIndex = 10
    DropdownFrame.Parent = MainFrame

    -- Round the dropdown corners
    local DropdownCorner = Instance.new("UICorner")
    DropdownCorner.CornerRadius = UDim.new(0, 10)
    DropdownCorner.Parent = DropdownFrame

    -- Create dropdown border
    local DropdownStroke = Instance.new("UIStroke")
    DropdownStroke.Thickness = 2
    DropdownStroke.Color = Color3.fromRGB(65, 95, 125)
    DropdownStroke.Parent = DropdownFrame

    -- Create Settings option
    local SettingsLabel = Instance.new("TextButton")
    SettingsLabel.Name = "SettingsLabel"
    SettingsLabel.Size = UDim2.new(1, -6, 0, 49)
    SettingsLabel.Position = UDim2.fromOffset(3, 3)
    SettingsLabel.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    SettingsLabel.BackgroundTransparency = 0
    SettingsLabel.AutoButtonColor = false
    SettingsLabel.Text = "SETTINGS"
    SettingsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    SettingsLabel.TextSize = 18
    SettingsLabel.Font = Enum.Font.GothamBold
    SettingsLabel.ZIndex = 11
    SettingsLabel.Parent = DropdownFrame

    -- Round Settings button corners
    local SettingsCorner = Instance.new("UICorner")
    SettingsCorner.CornerRadius = UDim.new(0, 8)
    SettingsCorner.Parent = SettingsLabel

    -- Create Forfeit option
    local ForfeitButton = Instance.new("TextButton")
    ForfeitButton.Name = "ForfeitButton"
    ForfeitButton.Size = UDim2.new(1, -6, 0, 49)
    ForfeitButton.Position = UDim2.fromOffset(3, 58)
    ForfeitButton.BackgroundTransparency = 0
    ForfeitButton.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    ForfeitButton.AutoButtonColor = false
    ForfeitButton.Text = "FORFEIT"
    ForfeitButton.TextColor3 = Color3.fromRGB(255, 100, 100)
    ForfeitButton.TextSize = 18
    ForfeitButton.Font = Enum.Font.GothamBold
    ForfeitButton.ZIndex = 11
    ForfeitButton.Parent = DropdownFrame

    -- Round Forfeit button corners
    local ForfeitCorner = Instance.new("UICorner")
    ForfeitCorner.CornerRadius = UDim.new(0, 8)
    ForfeitCorner.Parent = ForfeitButton

    -- Create forfeit confirmation frame
    local ConfirmFrame = Instance.new("Frame")
    ConfirmFrame.Name = "ConfirmFrame"
    ConfirmFrame.Size = UDim2.fromOffset(350, 180)
    ConfirmFrame.Position = UDim2.fromScale(0.5, 0.5)
    ConfirmFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    ConfirmFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    ConfirmFrame.BorderSizePixel = 0
    ConfirmFrame.Visible = false
    ConfirmFrame.Parent = ScreenGui

    -- Round the confirmation frame corners
    local ConfirmCorner = Instance.new("UICorner")
    ConfirmCorner.CornerRadius = UDim.new(0, 12)
    ConfirmCorner.Parent = ConfirmFrame

    -- Add confirmation frame border
    local ConfirmStroke = Instance.new("UIStroke")
    ConfirmStroke.Thickness = 2
    ConfirmStroke.Color = Color3.fromRGB(65, 95, 125)
    ConfirmStroke.Parent = ConfirmFrame

    -- Create confirmation message
    local ConfirmLabel = Instance.new("TextLabel")
    ConfirmLabel.Name = "ConfirmLabel"
    ConfirmLabel.Size = UDim2.new(1, -20, 0, 65)
    ConfirmLabel.Position = UDim2.fromOffset(10, 15)
    ConfirmLabel.BackgroundTransparency = 1
    ConfirmLabel.Text = "Are you sure you want to forfeit?"
    ConfirmLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    ConfirmLabel.TextSize = 20
    ConfirmLabel.Font = Enum.Font.GothamBold
    ConfirmLabel.Parent = ConfirmFrame

    -- Create Cancel button
    local CancelButton = Instance.new("TextButton")
    CancelButton.Name = "CancelButton"
    CancelButton.Size = UDim2.fromOffset(130, 45)
    CancelButton.Position = UDim2.fromOffset(25, 110)
    CancelButton.BackgroundColor3 = Color3.fromRGB(45, 110, 190)
    CancelButton.Text = "CANCEL"
    CancelButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CancelButton.TextSize = 18
    CancelButton.Font = Enum.Font.GothamBold
    CancelButton.AutoButtonColor = false
    CancelButton.Parent = ConfirmFrame

    -- Round the Cancel button corners
    local CancelCorner = Instance.new("UICorner")
    CancelCorner.CornerRadius = UDim.new(0, 8)
    CancelCorner.Parent = CancelButton

    -- Create Confirm button
    local ConfirmButton = Instance.new("TextButton")
    ConfirmButton.Name = "ConfirmButton"
    ConfirmButton.Size = UDim2.fromOffset(130, 45)
    ConfirmButton.Position = UDim2.fromOffset(195, 110)
    ConfirmButton.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
    ConfirmButton.Text = "FORFEIT"
    ConfirmButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ConfirmButton.TextSize = 18
    ConfirmButton.Font = Enum.Font.GothamBold
    ConfirmButton.AutoButtonColor = false
    ConfirmButton.Parent = ConfirmFrame

    -- Round the Confirm button corners
    local ConfirmCornerButton = Instance.new("UICorner")
    ConfirmCornerButton.CornerRadius = UDim.new(0, 8)
    ConfirmCornerButton.Parent = ConfirmButton

    -- Toggle the dropdown menu
    MenuButton.MouseButton1Click:Connect(function()
        DropdownFrame.Visible = not DropdownFrame.Visible
    end)

    -- Open the forfeit confirmation
    ForfeitButton.MouseButton1Click:Connect(function()
        DropdownFrame.Visible = false
        ConfirmFrame.Visible = true
    end)

    -- Close the confirmation popup
    CancelButton.MouseButton1Click:Connect(function()
        ConfirmFrame.Visible = false
        ConfirmButton.Active = true
    end)

    -- Confirm the forfeit
    ConfirmButton.MouseButton1Click:Connect(function()
        ConfirmButton.Active = false
        ForfeitRequest:FireServer()
        ConfirmFrame.Visible = false
    end)

    -- Handle the match ending
    MatchEnded.OnClientEvent:Connect(function(Result)
        -- Hide the match HUD and confirmation menus
        ScreenGui.Enabled = false
        ConfirmFrame.Visible = false
        DropdownFrame.Visible = false

        -- Print the match result
        print("Match ended!")
        print("Winner:", Result.Winner)
        print("Reason:", Result.Reason)
        print("Final score:", Result.Score.Home, "-", Result.Score.Away)
    end)

    -- Add hover effects to menu buttons
    local function AddHoverEffect(Button, NormalColor, HoverColor)
        Button.MouseEnter:Connect(function()
            Button.BackgroundColor3 = HoverColor
        end)

        Button.MouseLeave:Connect(function()
            Button.BackgroundColor3 = NormalColor
        end)
    end

    -- Menu button hover effect
    AddHoverEffect(
        MenuButton,
        Color3.fromRGB(45, 65, 90),
        Color3.fromRGB(70, 100, 135)
    )

    -- Forfeit button hover effect
    AddHoverEffect(
        ForfeitButton,
        Color3.fromRGB(16, 27, 44),
        Color3.fromRGB(55, 35, 45)
    )

    -- Cancel button hover effect
    AddHoverEffect(
        CancelButton,
        Color3.fromRGB(45, 110, 190),
        Color3.fromRGB(65, 140, 225)
    )

    -- Confirm button hover effect
    AddHoverEffect(
        ConfirmButton,
        Color3.fromRGB(180, 55, 55),
        Color3.fromRGB(220, 75, 75)
    )

    -- Settings button hover effect
    AddHoverEffect(
        SettingsLabel,
        Color3.fromRGB(16, 27, 44),
        Color3.fromRGB(55, 75, 100)
    )

    return ScreenGui
end

return MatchHUD