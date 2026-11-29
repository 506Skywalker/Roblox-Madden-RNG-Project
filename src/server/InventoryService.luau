local InventoryService = {}

local DataStoreService = game:GetService("DataStoreService")
local PlayerDataStore = DataStoreService:GetDataStore("PlayerInventory_V1")

local Inventory = {}

function InventoryService.CreateInventory(playerId)
    Inventory[playerId] = {}
end

function InventoryService.AddPlayer(playerId, playerData)
    local playerInventory = Inventory[playerId]
    
    if not playerInventory then
        InventoryService.CreateInventory(playerId)
        playerInventory = Inventory[playerId]
    end

    table.insert(playerInventory, playerData)

    print("Added ",
     playerData.Name, "to inventory of player with ID: ", playerId)
end

function InventoryService.GetInventory(playerId)
    return Inventory[playerId] or {}
end

function InventoryService.RemovePlayer(playerId, playerData)
    local playerInventory = Inventory[playerId]
    
    if not playerInventory then
        print("No inventory found for player with ID: ", playerId)
        return
    end

    for i, item in ipairs(playerInventory) do
        if item.Id == playerData.Id then
            table.remove(playerInventory, i)
            print("Removed ",
             playerData.Name, "from inventory of player with ID: ", playerId)
            return
        end
    end

    print("Player data not found in inventory for player with ID: ", playerId)
end

function InventoryService.ClearInventory(playerId)
    if not Inventory[playerId] then
        print("No inventory found for player with ID: ", playerId)
        return false
    end
    
    Inventory[playerId] = {}
    print("Cleared inventory for player with ID: ", playerId)

    return true
end

function InventoryService.RemoveInventory(playerId)
    if not Inventory[playerId] then
        print("No inventory found for player with ID: ", playerId)
        return false
    end

    Inventory[playerId] = nil
    print("Removed inventory for player with ID: ", playerId)
    return true
end

function InventoryService.LoadInventory(playerId)
    local success, data = pcall(function()
        return PlayerDataStore:GetAsync(tostring(playerId))
    end)

    if success then
        if type(data) == "table" then
            Inventory[playerId] = data
            print("Loaded inventory for player with ID: ", playerId)
        else
            print("No inventory data found for player with ID: ", playerId)
            Inventory[playerId] = {}
        end

        return true
    else
        warn("Failed to load inventory: ", data)
        return false
    end
end

function InventoryService.SaveInventory(playerId)
    local playerInventory = Inventory[playerId]

    if not playerInventory then
        warn("Cannot save: No inventory found for player: ", playerId)
        return false
    end

    local success, errorMessage = pcall(function()
        PlayerDataStore:SetAsync(
            tostring(playerId), playerInventory
        )
    end)

    if success then
        print("Saved inventory for player: ", playerId)
        return true
    else
        warn("Failed to save inventory: ", errorMessage)
        return false
    end
end

return InventoryService