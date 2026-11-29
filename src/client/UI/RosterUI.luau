local RosterUI = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local CompatiblePlayersRequest = Remotes:WaitForChild("CompatiblePlayersRequest")
local EquipPlayerRequest = Remotes:WaitForChild("EquipPlayerRequest")
local UnequipPlayerRequest = Remotes:WaitForChild("UnequipPlayerRequest")

local RosterRequest = Remotes:WaitForChild("RosterRequest")

function RosterUI.Create(PlayerGui)
    local SelectedSlot = nil
    local PositionButtons = {}

    -- Main GUI
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "RosterGUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Enabled = false
    ScreenGui.Parent = PlayerGui

    -- Main Frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 700, 0, 500)
    MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    MainFrame.BackgroundColor3 = Color3.fromRGB(16, 27, 44)
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 12)
    MainCorner.Parent = MainFrame

    -- Title
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, 0, 0, 55)
    Title.BackgroundTransparency = 1
    Title.Text = "Roster"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 28
    Title.Font = Enum.Font.GothamBold
    Title.Parent = MainFrame

    -- Offense Button
    local OffenseButton = Instance.new("TextButton")
    OffenseButton.Name = "OffenseButton"
    OffenseButton.Size = UDim2.new(0, 200, 0, 40)
    OffenseButton.Position = UDim2.new(0, 100, 0, 65)
    OffenseButton.BackgroundColor3 = Color3.fromRGB(39, 174, 96)
    OffenseButton.Text = "Offense"
    OffenseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    OffenseButton.TextSize = 18
    OffenseButton.Font = Enum.Font.GothamBold
    OffenseButton.Parent = MainFrame

    local OffCorner = Instance.new("UICorner")
    OffCorner.CornerRadius = UDim.new(0, 12)
    OffCorner.Parent = OffenseButton

    -- Defense Button
    local DefenseButton = Instance.new("TextButton")
    DefenseButton.Name = "DefenseButton"
    DefenseButton.Size = UDim2.new(0, 200, 0, 40)
    DefenseButton.Position = UDim2.new(0, 400, 0, 65)
    DefenseButton.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
    DefenseButton.Text = "Defense"
    DefenseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    DefenseButton.TextSize = 18
    DefenseButton.Font = Enum.Font.GothamBold
    DefenseButton.Parent = MainFrame

    local DefCorner = Instance.new("UICorner")
    DefCorner.CornerRadius = UDim.new(0, 12)
    DefCorner.Parent = DefenseButton

    -- Offense Frame
    local OffenseFrame = Instance.new("Frame")
    OffenseFrame.Name = "OffenseFrame"
    OffenseFrame.Size = UDim2.new(1, -40, 1, -130)
    OffenseFrame.Position = UDim2.new(0, 20, 0, 120)
    OffenseFrame.BackgroundTransparency = 1
    OffenseFrame.Parent = MainFrame

    -- Defense Frame
    local DefenseFrame = Instance.new("Frame")
    DefenseFrame.Name = "DefenseFrame"
    DefenseFrame.Size = UDim2.new(1, -40, 1, -130)
    DefenseFrame.Position = UDim2.new(0, 20, 0, 120)
    DefenseFrame.BackgroundTransparency = 1
    DefenseFrame.Visible = false
    DefenseFrame.Parent = MainFrame

    local OffensePositions = {
        "QB", "RB", "WR1", "WR2", "WR3",
        "TE", "LT", "LG", "C", "RG", "RT"
    }

    local DefensePositions = {
        "LE", "RE", "DT1", "DT2", "MLB",
        "OLB1", "OLB2", "CB1", "CB2", "FS", "SS"
    }

    -- Player Selection Frame
    local SelectionFrame = Instance.new("Frame")
    SelectionFrame.Name = "SelectionFrame"
    SelectionFrame.Size = UDim2.new(0, 400, 0, 400)
    SelectionFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    SelectionFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    SelectionFrame.BackgroundColor3 = Color3.fromRGB(20, 34, 54)
    SelectionFrame.BorderSizePixel = 0
    SelectionFrame.Visible = false
    SelectionFrame.ZIndex = 2
    SelectionFrame.Parent = MainFrame

    local SelectionCorner = Instance.new("UICorner")
    SelectionCorner.CornerRadius = UDim.new(0, 12)
    SelectionCorner.Parent = SelectionFrame

    -- Selection Title
    local SelectionTitle = Instance.new("TextLabel")
    SelectionTitle.Name = "SelectionTitle"
    SelectionTitle.Size = UDim2.new(1, 0, 0, 50)
    SelectionTitle.BackgroundTransparency = 1
    SelectionTitle.Text = "Select a Player"
    SelectionTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    SelectionTitle.TextSize = 22
    SelectionTitle.Font = Enum.Font.GothamBold
    SelectionTitle.ZIndex = 3
    SelectionTitle.Parent = SelectionFrame

    -- Player List
    local PlayerList = Instance.new("ScrollingFrame")
    PlayerList.Name = "PlayerList"
    PlayerList.Size = UDim2.new(1, -20, 1, -110)
    PlayerList.Position = UDim2.new(0, 10, 0, 60)
    PlayerList.BackgroundTransparency = 1
    PlayerList.BorderSizePixel = 0
    PlayerList.ScrollBarThickness = 6
    PlayerList.CanvasSize = UDim2.new(0, 0, 0, 0)
    PlayerList.ZIndex = 3
    PlayerList.Parent = SelectionFrame

    local PlayerListLayout = Instance.new("UIListLayout")
    PlayerListLayout.Padding = UDim.new(0, 8)
    PlayerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PlayerListLayout.Parent = PlayerList

    -- Update Player List Canvas Size
    PlayerListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        PlayerList.CanvasSize = UDim2.new(
            0, 0, 0, PlayerListLayout.AbsoluteContentSize.Y + 10)
    end)

    -- Unequip Button
    local UnequipButton = Instance.new("TextButton")
    UnequipButton.Name = "UnequipButton"
    UnequipButton.Size = UDim2.new(0, 120, 0, 35)
    UnequipButton.Position = UDim2.new(0, 10, 1, -45)
    UnequipButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    UnequipButton.Text = "Unequip"
    UnequipButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    UnequipButton.TextSize = 16
    UnequipButton.Font = Enum.Font.GothamBold
    UnequipButton.Visible = false
    UnequipButton.ZIndex = 4
    UnequipButton.Parent = SelectionFrame

    local UnequipCorner = Instance.new("UICorner")
    UnequipCorner.CornerRadius = UDim.new(0, 8)
    UnequipCorner.Parent = UnequipButton

    -- Clear Player List
    local function ClearPlayerList()
        for _, child in ipairs(PlayerList:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
    end

    -- Load Compatible Players
    local function LoadCompatiblePlayers(slot)
        ClearPlayerList()

        local success, compatiblePlayers = pcall(function()
            return CompatiblePlayersRequest:InvokeServer(slot)
        end)

        if not success then
            warn("Failed to load compatible player: ", compatiblePlayers)
            return
        end

        if #compatiblePlayers == 0 then
            SelectionTitle.Text = "No compatible players"
            return
        end

        SelectionTitle.Text = "Select a " .. slot

        for index, playerData in ipairs(compatiblePlayers) do
            local PlayerButton = Instance.new("TextButton")
            PlayerButton.Name = playerData.Id
            PlayerButton.Size = UDim2.new(1, -10, 0, 60)
            PlayerButton.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
            PlayerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            PlayerButton.TextSize = 16
            PlayerButton.Font = Enum.Font.GothamBold
            PlayerButton.Text = playerData.Name
                .. " | " .. playerData.Position
                .. " | OVR " .. tostring(playerData.Rating)
            PlayerButton.LayoutOrder = index
            PlayerButton.ZIndex = 4
            PlayerButton.Parent = PlayerList

            local PlayerCorner = Instance.new("UICorner")
            PlayerCorner.CornerRadius = UDim.new(0, 8)
            PlayerCorner.Parent = PlayerButton

            PlayerButton.MouseButton1Click:Connect(function()
                local success, equipped = pcall(function()
                    return EquipPlayerRequest:InvokeServer(playerData, SelectedSlot)
                end)

                if not success then
                    warn("Failed to equip player: ", equipped)
                    return
                end

                if equipped then
                    local PositionButton = PositionButtons[SelectedSlot]

                    if PositionButton then
                        PositionButton.Text = SelectedSlot .. "\n"
                            .. playerData.Name .. " | OVR "
                            .. tostring(playerData.Rating)
                    end

                    SelectionFrame.Visible = false
                else
                    warn("Could not equip player.")
                end
            end)
        end
    end

    -- Close Button
    local CloseButton = Instance.new("TextButton")
    CloseButton.Name = "CloseButton"
    CloseButton.Size = UDim2.new(0, 35, 0, 35)
    CloseButton.Position = UDim2.new(1, -45, 0, 8)
    CloseButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    CloseButton.Text = "X"
    CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseButton.TextSize = 18
    CloseButton.Font = Enum.Font.GothamBold
    CloseButton.ZIndex = 4
    CloseButton.Parent = SelectionFrame

    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 8)
    CloseCorner.Parent = CloseButton

    -- Main Roster Close Button
    local RosterCloseButton = Instance.new("TextButton")
    RosterCloseButton.Name = "RosterCloseButton"
    RosterCloseButton.Size = UDim2.new(0, 35, 0, 35)
    RosterCloseButton.Position = UDim2.new(1, -45, 0, 8)
    RosterCloseButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    RosterCloseButton.Text = "X"
    RosterCloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    RosterCloseButton.TextSize = 18
    RosterCloseButton.Font = Enum.Font.GothamBold
    RosterCloseButton.ZIndex = 4
    RosterCloseButton.Parent = MainFrame

    local RosterCloseCorner = Instance.new("UICorner")
    RosterCloseCorner.CornerRadius = UDim.new(0, 8)
    RosterCloseCorner.Parent = RosterCloseButton

    RosterCloseButton.MouseButton1Click:Connect(function()
        ScreenGui.Enabled = false
    end)

    -- Makes the buttons in Roster
    local function CreatePositionButtons(Positions, ParentFrame)
        for index, position in ipairs(Positions) do
            local PositionButton = Instance.new("TextButton")
            PositionButton.Name = position .. "Button"
            PositionButton.Size = UDim2.new(0, 200, 0, 65)

            local col = (index - 1) % 3
            local row = math.floor((index - 1) / 3)

            PositionButton.Position = UDim2.new(0, col * 220, 0, row * 85)

            PositionButton.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
            PositionButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            PositionButton.TextSize = 18
            PositionButton.Font = Enum.Font.GothamBold
            PositionButton.Text = position .. "\nEmpty"
            PositionButton.Parent = ParentFrame

            local PositionCorner = Instance.new("UICorner")
            PositionCorner.CornerRadius = UDim.new(0, 8)
            PositionCorner.Parent = PositionButton

            PositionButtons[position] = PositionButton

            PositionButton.MouseButton1Click:Connect(function()
                SelectedSlot = position
                SelectionFrame.Visible = true
                LoadCompatiblePlayers(position)

                UnequipButton.Visible = not PositionButton.Text:find("Empty")
            end)
        end
    end

    -- Load a saved Roster to the UI
    local function LoadRoster()
        local success, roster = pcall(function(...)
            return RosterRequest:InvokeServer()
        end)

        if not success or not roster then
            warn("Failed to load roster: ", roster)
            return
        end

        for slot, playerData in pairs(roster.Offense) do
            local PositionButton = PositionButtons[slot]

            if PositionButton then
                PositionButton.Text = slot .. "\n"
                .. playerData.Name .. " | OVR "
                .. tostring(playerData.Rating)
            end
        end

        for slot, playerData in pairs(roster.Defense) do
            local PositionButton = PositionButtons[slot]

            if PositionButton then
                PositionButton.Text = slot .. "\n"
                .. playerData.Name .. " | OVR "
                .. tostring(playerData.Rating)
            end
        end
    end

    local function UnequipPlayer(slot)
        local success, unequipped = pcall(function()
            return UnequipPlayerRequest:InvokeServer(slot)
        end)

        if not success then
            warn("Failed to unequip player:", unequipped)
            return
        end

        if unequipped then
            local PositionButton = PositionButtons[slot]

            if PositionButton then
                PositionButton.Text = slot .. "\nEmpty"
            end
        end
    end

    UnequipButton.MouseButton1Click:Connect(function()
        if SelectedSlot then
            local PositionButton = PositionButtons[SelectedSlot]

            UnequipPlayer(SelectedSlot)

            if PositionButton and PositionButton.Text:find("Empty") then
                SelectionFrame.Visible = false
                UnequipButton.Visible = false
            end
        end
    end)

    CloseButton.MouseButton1Click:Connect(function()
        SelectionFrame.Visible = false
    end)

    OffenseButton.MouseButton1Click:Connect(function()
        OffenseFrame.Visible = true
        DefenseFrame.Visible = false

        OffenseButton.BackgroundColor3 = Color3.fromRGB(39, 174, 96)
        DefenseButton.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
    end)

    DefenseButton.MouseButton1Click:Connect(function()
        DefenseFrame.Visible = true
        OffenseFrame.Visible = false

        DefenseButton.BackgroundColor3 = Color3.fromRGB(39, 174, 96)
        OffenseButton.BackgroundColor3 = Color3.fromRGB(28, 43, 64)
    end)

    CreatePositionButtons(OffensePositions, OffenseFrame)
    CreatePositionButtons(DefensePositions, DefenseFrame)

    LoadRoster()

    return ScreenGui
end

return RosterUI