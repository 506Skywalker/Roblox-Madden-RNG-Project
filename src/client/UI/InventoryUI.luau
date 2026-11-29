local InventoryUI = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local InventoryRequest = Remotes:WaitForChild("InventoryRequest")

function InventoryUI.Create(PlayerGui)
    -- Define the rarity order for sorting purposes
    local RarityOrder = {
        Mythic = 1,
        Legendary = 2,
        Epic = 3,
        Rare = 4,
        Common = 5
    }

    local RarityColors = {
        Mythic = Color3.fromRGB(255, 145, 0),       -- Fiery orange
        Legendary = Color3.fromRGB(145, 35, 220),   -- Deep purple
        Epic = Color3.fromRGB(35, 75, 220),         -- Royal blue
        Rare = Color3.fromRGB(15, 145, 85),         -- Emerald green
        Common = Color3.fromRGB(75, 85, 100)        -- Slate gray
    }
    
    -- Create screen GUI
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "InventoryGUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Enabled = false
    ScreenGui.Parent = PlayerGui

    -- Create main frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 550, 0, 400)
    MainFrame.Position = UDim2.new(0.5, -275, 0.5, -200)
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
    TitleLabel.Name = "Title"
    TitleLabel.Size = UDim2.new(1, 0, 0, 55)
    TitleLabel.Position = UDim2.new(0, 0, 0, 5)
    TitleLabel.Text = "Inventory"
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.TextSize = 28
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Parent = MainFrame

    -- Close Button
    local CloseButton = Instance.new("TextButton")
    CloseButton.Name = "CloseButton"
    CloseButton.Size = UDim2.new(0, 40, 0, 40)
    CloseButton.Position = UDim2.new(1, -50, 0, 10)
    CloseButton.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
    CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseButton.TextSize = 20
    CloseButton.Font = Enum.Font.GothamBold
    CloseButton.Text = "X"
    CloseButton.Parent = MainFrame

    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 8)
    CloseCorner.Parent = CloseButton

    -- Connect the close button to hide the inventory UI
    CloseButton.MouseButton1Click:Connect(function()
        ScreenGui.Enabled = false
    end)

    -- Create a scrolling frame for the inventory items
    local InventoryScrollingFrame = Instance.new("ScrollingFrame")
    InventoryScrollingFrame.Name = "InventoryScrollingFrame"
    InventoryScrollingFrame.Size = UDim2.new(1, -40, 1, -85)
    InventoryScrollingFrame.Position = UDim2.new(0, 20, 0, 70)
    InventoryScrollingFrame.BackgroundColor3 = Color3.fromRGB(23, 37, 56)
    InventoryScrollingFrame.BorderSizePixel = 0
    InventoryScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    InventoryScrollingFrame.ScrollBarThickness = 6
    InventoryScrollingFrame.Parent = MainFrame

    local InventoryLayout = Instance.new("UIListLayout")
    InventoryLayout.SortOrder = Enum.SortOrder.LayoutOrder
    InventoryLayout.Padding = UDim.new(0, 10)
    InventoryLayout.Parent = InventoryScrollingFrame

    local InventoryCorner = Instance.new("UICorner")
    InventoryCorner.CornerRadius = UDim.new(0, 8)
    InventoryCorner.Parent = InventoryScrollingFrame

    local InventoryStroke = Instance.new("UIStroke")
    InventoryStroke.Thickness = 1
    InventoryStroke.Color = Color3.fromRGB(65, 95, 125)
    InventoryStroke.Parent = InventoryScrollingFrame

    local InventoryPadding = Instance.new("UIPadding")
    InventoryPadding.PaddingTop = UDim.new(0, 10)
    InventoryPadding.PaddingBottom = UDim.new(0, 10)
    InventoryPadding.PaddingLeft = UDim.new(0, 10)
    InventoryPadding.PaddingRight = UDim.new(0, 10)
    InventoryPadding.Parent = InventoryScrollingFrame

    -- Update the displayed inventory items whenever the inventory changes
    local function RefreshInventory(inventory)
        -- Sort the inventory based on rarity and rating
        table.sort(inventory, function(a, b)
            local rarityA = RarityOrder[a.Rarity] or 999
            local rarityB = RarityOrder[b.Rarity] or 999

            if rarityA == rarityB then
                return a.Name:lower() > b.Name:lower()
            else
                return rarityA < rarityB
            end
        end)
        
        -- Remove old displayed items
        for _, item in ipairs(InventoryScrollingFrame:GetChildren()) do
            if item:IsA("Frame") then
                item:Destroy()
            end
        end

        -- Create new displayed items
        for i, playerData in ipairs(inventory) do
            local PlayerCard = Instance.new("Frame")
            PlayerCard.Name = playerData.Id
            PlayerCard.Size = UDim2.new(1, 0, 0, 75)
            PlayerCard.BackgroundColor3 = RarityColors[playerData.Rarity]
                or Color3.fromRGB(35, 52, 75)
            PlayerCard.BorderSizePixel = 0
            PlayerCard.LayoutOrder = i
            PlayerCard.Parent = InventoryScrollingFrame

            local PlayerCardCorner = Instance.new("UICorner")
            PlayerCardCorner.CornerRadius = UDim.new(0, 8)
            PlayerCardCorner.Parent = PlayerCard

            local PlayerCardStroke = Instance.new("UIStroke")
            PlayerCardStroke.Thickness = 2
            PlayerCardStroke.Color = Color3.fromRGB(255, 255, 255)
            PlayerCardStroke.Parent = PlayerCard

            local PlayerLabel = Instance.new("TextLabel")
            PlayerLabel.Size = UDim2.new(1, -20, 1, 0)
            PlayerLabel.Position = UDim2.new(0, 10, 0, 0)
            PlayerLabel.BackgroundTransparency = 1
            PlayerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            PlayerLabel.TextSize = 18
            PlayerLabel.Font = Enum.Font.Gotham
            PlayerLabel.TextXAlignment = Enum.TextXAlignment.Left

            PlayerLabel.Text = playerData.Name
            .. " | " .. playerData.Position
            .. " | " .. playerData.Rarity
            .. " | " .. playerData.Rating

            PlayerLabel.Parent = PlayerCard
        end

        -- Update the canvas size of the scrolling frame
        InventoryScrollingFrame.CanvasSize = UDim2.new(
            0, 0, 0, InventoryLayout.AbsoluteContentSize.Y + 20)
    end

    -- Refresh the inventory whenever the inventory is opened
    ScreenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
        if ScreenGui.Enabled then
            local success, inventory = pcall(function()
                return InventoryRequest:InvokeServer()
            end)

            if success then
                RefreshInventory(inventory)
            else 
                warn("Failed to retrieve inventory from server.")
            end
        end
    end)

    return ScreenGui
end

return InventoryUI