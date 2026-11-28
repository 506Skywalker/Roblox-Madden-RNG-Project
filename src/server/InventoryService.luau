local InventoryService = {}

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

return InventoryService