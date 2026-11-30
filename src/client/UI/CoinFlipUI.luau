
local CoinFlipUI = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Get the required remotes
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local MatchFound = Remotes:WaitForChild("MatchFound")
local CoinFlipCall = Remotes:WaitForChild("CoinFlipCall")
local CoinFlipChoice = Remotes:WaitForChild("CoinFlipChoice")
local CoinFlipResult = Remotes:WaitForChild("CoinFlipResult")

local Player = Players.LocalPlayer

function CoinFlipUI.Create(PlayerGui)
    -- Create screen GUI
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "CoinFlipGUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Enabled = false
    ScreenGui.Parent = PlayerGui

    local MatchHUDGUI = PlayerGui:WaitForChild("MatchHUD")

    -- Create main frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.fromOffset(450, 300)
    MainFrame.Position = UDim2.fromScale(0.5, 0.5)
    MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    MainFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui

    -- Round the corners of the main frame
    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 12)
    MainCorner.Parent = MainFrame

    -- Add a UIStroke to the main frame
    local MainStroke = Instance.new("UIStroke")
    MainStroke.Thickness = 2
    MainStroke.Color = Color3.fromRGB(65, 95, 125)
    MainStroke.Parent = MainFrame

    -- Create title label
    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Name = "TitleLabel"
    TitleLabel.Size = UDim2.new(1, 0, 0, 55)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = "COIN FLIP"
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.TextSize = 28
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Parent = MainFrame

    -- Create status label
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Name = "StatusLabel"
    StatusLabel.Size = UDim2.new(1, -30, 0, 65)
    StatusLabel.Position = UDim2.fromOffset(15, 65)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "Waiting for coin flip..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    StatusLabel.TextScaled = true
    StatusLabel.Font = Enum.Font.GothamBold
    StatusLabel.Parent = MainFrame

    -- Create a reusable function for creating buttons
    local function CreateButton(Name, Text, Position)
        local Button = Instance.new("TextButton")
        Button.Name = Name
        Button.Size = UDim2.fromOffset(170, 60)
        Button.Position = Position
        Button.BackgroundColor3 = Color3.fromRGB(45, 110, 190)
        Button.Text = Text
        Button.TextColor3 = Color3.fromRGB(255, 255, 255)
        Button.TextScaled = true
        Button.Font = Enum.Font.GothamBold
        Button.Parent = MainFrame

        -- Round the button corners
        local ButtonCorner = Instance.new("UICorner")
        ButtonCorner.CornerRadius = UDim.new(0, 8)
        ButtonCorner.Parent = Button

        return Button
    end

    -- Create Heads and Tails buttons
    local HeadsButton = CreateButton(
        "HeadsButton",
        "HEADS",
        UDim2.new(0, 35, 0, 190)
    )

    local TailsButton = CreateButton(
        "TailsButton",
        "TAILS",
        UDim2.new(1, -205, 0, 190)
    )

    -- Create Kick and Receive buttons
    local KickButton = CreateButton(
        "KickButton",
        "KICK",
        UDim2.new(0, 35, 0, 190)
    )

    local ReceiveButton = CreateButton(
        "ReceiveButton",
        "RECEIVE",
        UDim2.new(1, -205, 0, 190)
    )

    -- Hide the kickoff choice buttons until the coin flip is finished
    KickButton.Visible = false
    ReceiveButton.Visible = false

    -- Track the player's match role and coin flip status
    local IsHome = false
    local IsWinner = false
    local HasCalled = false
    local HasChosen = false
    local PlayerTeam = nil
    local OpponentName = nil

    -- Send the Heads call to the server
    HeadsButton.MouseButton1Click:Connect(function()
        if IsHome and not HasCalled then
            HasCalled = true
            CoinFlipCall:FireServer("Heads")

            HeadsButton.Visible = false
            TailsButton.Visible = false
            StatusLabel.Text = "You called HEADS!"
        end
    end)

    -- Send the Tails call to the server
    TailsButton.MouseButton1Click:Connect(function()
        if IsHome and not HasCalled then
            HasCalled = true
            CoinFlipCall:FireServer("Tails")

            HeadsButton.Visible = false
            TailsButton.Visible = false
            StatusLabel.Text = "You called TAILS!"
        end
    end)

    -- Send the Kick choice to the server
    KickButton.MouseButton1Click:Connect(function()
        if IsWinner and not HasChosen then
            HasChosen = true
            CoinFlipChoice:FireServer("Kick")

            KickButton.Visible = false
            ReceiveButton.Visible = false
            StatusLabel.Text = "You chose to KICK!"
        end
    end)

    -- Send the Receive choice to the server
    ReceiveButton.MouseButton1Click:Connect(function()
        if IsWinner and not HasChosen then
            HasChosen = true
            CoinFlipChoice:FireServer("Receive")

            KickButton.Visible = false
            ReceiveButton.Visible = false
            StatusLabel.Text = "You chose to RECEIVE!"
        end
    end)

    -- Show the coin flip UI when a match is found
    MatchFound.OnClientEvent:Connect(function(Data)
        IsHome = Data.Team == "Home"
        PlayerTeam = Data.Team
        OpponentName = Data.Opponent

        IsWinner = false
        HasCalled = false
        HasChosen = false

        ScreenGui.Enabled = true

        HeadsButton.Visible = IsHome
        TailsButton.Visible = IsHome
        KickButton.Visible = false
        ReceiveButton.Visible = false

        if IsHome then
            StatusLabel.Text = "Choose HEADS or TAILS!"
        else
            StatusLabel.Text = "Waiting for the coin flip..."
        end
    end)

    -- Display the coin flip result or kickoff result
    CoinFlipResult.OnClientEvent:Connect(function(Data)
        if Data.Stage == "Flip" then
            IsWinner = Data.Winner == Player.Name

            StatusLabel.Text = Data.Flip .. "! " .. Data.Winner .. " won!"

            if IsWinner then
                KickButton.Visible = true
                ReceiveButton.Visible = true
            end

        elseif Data.Stage == "Choice" then
            KickButton.Visible = false
            ReceiveButton.Visible = false

            -- Determine which team is kicking and receiving
            local KickingTeam = Data.KickoffTeam
            local ReceivingTeam = Data.Possession

            local KickingPlayer = if KickingTeam == PlayerTeam
                then Player.Name
                else OpponentName

            local ReceivingPlayer = if ReceivingTeam == PlayerTeam
                then Player.Name
                else OpponentName

            -- Get the kickoff distance
            local KickoffDistance = Data.KickoffResult.NetDistance

            -- Display the kickoff information
            TitleLabel.Text = "KICKOFF!"
            StatusLabel.Text = KickingPlayer .. " kicks!\n" ..
                ReceivingPlayer .. " receives!\n\n" ..
                "Net kickoff distance: " .. KickoffDistance .. " yards"

            -- Show the match HUD after displaying the result
            task.wait(4)

            ScreenGui.Enabled = false
            MatchHUDGUI.Enabled = true
        end
    end)

    return ScreenGui
end

return CoinFlipUI