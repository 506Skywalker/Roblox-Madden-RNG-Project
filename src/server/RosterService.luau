local RosterService = {}
local Rosters = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RosterConfig = require(Shared:WaitForChild("RosterConfig"))
local ServerFolder = script.Parent
local InventoryService = require(ServerFolder:WaitForChild("InventoryService"))
local DataStoreService = game:GetService("DataStoreService")
local RosterDataStore = DataStoreService:GetDataStore("PlayerRosters_V1")

local SlotPositions = {
    WR1 = "WR",
    WR2 = "WR",
    WR3 = "WR",

    DT1 = "DT",
    DT2 = "DT",

    OLB1 = "LB",
    OLB2 = "LB",
    MLB = "LB",

    CB1 = "CB",
    CB2 = "CB",

    LE = "DE",
    RE = "DE"
}

function RosterService.CreateRoster(playerId)
    Rosters[playerId] = {
        Offense = {}, Defense = {}
    }
end

function RosterService.GetRoster(playerId)
    return Rosters[playerId]
end

function RosterService.EquipPlayer(playerId, playerData, slot)
    local playerRoster = Rosters[playerId]
    local playerInventory = InventoryService.GetInventory(playerId)

    if not playerRoster or not playerInventory then
        warn("No roster found for player: ", playerId)
        return false
    end

    if type(playerData) ~= "table" or type(playerData.Id) ~= "string" then
        warn("Invalid player data.")
        return false
    end

    -- Find the player in inventory
    local ownedPlayer = nil

    for _, inventoryPlayer in ipairs(playerInventory) do
        if inventoryPlayer.Id == playerData.Id then
            ownedPlayer = inventoryPlayer
            break
        end
    end

    if not ownedPlayer then
        warn("Player does not own this football player.")
        return false
    end

    local rosterSection

    if table.find(RosterConfig.Offense, slot) then
        rosterSection = playerRoster.Offense
    elseif table.find(RosterConfig.Defense, slot) then
        rosterSection = playerRoster.Defense
    else
        warn("Invalid roster slot: ", slot)
        return false
    end

    local requiredPosition = SlotPositions[slot] or slot

    if ownedPlayer.Position ~= requiredPosition then
        warn("Player position does not match roster slot.")
        return false
    end

    -- Check if this player is already equipped elsewhere
    for _, section in pairs(playerRoster) do
        for equippedSlot, equippedPlayer in pairs(section) do
            if equippedPlayer.Id == ownedPlayer.Id and equippedSlot ~= slot then
                warn("Player is already equipped in another slot.")
                return false
            end
        end
    end

    rosterSection[slot] = ownedPlayer

    return true
end

function RosterService.UnequipPlayer(playerId, slot)
    local playerRoster = Rosters[playerId]

    if not playerRoster then
        warn("No roster found for player: ", playerId)
        return false
    end
    
    local rosterSection

    if table.find(RosterConfig.Offense, slot) then
        rosterSection = playerRoster.Offense
    elseif table.find(RosterConfig.Defense, slot) then
        rosterSection = playerRoster.Defense
    else
        warn("Invalid roster slot: ", slot)
        return false
    end

    if not rosterSection[slot] then
        warn("No player equipped in slot: ", slot)
        return false
    end

    rosterSection[slot] = nil

    return true
end

function RosterService.GetCompatiblePlayers(playerId, slot)
    local playerInventory = InventoryService.GetInventory(playerId)
    local playerRoster = Rosters[playerId]

    if not playerInventory or not playerRoster then
        return {}
    end

    if not table.find(RosterConfig.Offense, slot)
        and not table.find(RosterConfig.Defense, slot) then
        warn("Invalid roster slot: ", slot)
        return {}
    end

    local requiredPosition = SlotPositions[slot] or slot
    local compatiblePlayers = {}
    local equippedPlayers = {}

    -- Find already equipped
    for _, section in pairs(playerRoster) do
        for equippedSlot, equippedPlayer in pairs(section) do
            if equippedSlot ~= slot then
                equippedPlayers[equippedPlayer.Id] = true
            end
        end
    end

    -- Find compatible players
    for _, playerData in ipairs(playerInventory) do
        if playerData.Position == requiredPosition
            and not equippedPlayers[playerData.Id] then
            table.insert(compatiblePlayers, playerData)
        end
    end

    table.sort(compatiblePlayers, function(a, b)
        return a.Rating > b.Rating
    end)

    return compatiblePlayers
end

function RosterService.LoadRoster(playerId)
    local success, data = pcall(function(...)
        return RosterDataStore:GetAsync(tostring(playerId))
    end)

    if not success then
        warn("Failed to load roster for player: ", playerId)
        return false
    end

    if type(data) == "table" then
        Rosters[playerId] = {
            Offense = type(data.Offense) == "table" and data.Offense or {},
            Defense = type(data.Defense) == "table" and data.Defense or {}
        }
    else
        RosterService.CreateRoster(playerId)
    end

    print("Loaded roster for player: ", playerId)
    return true
end

function RosterService.SaveRoster(playerId)
    local playerRoster = Rosters[playerId]

    if not playerRoster then
        warn("Cannot save: No roster found for player: ", playerId)
        return false
    end

    local success, errorMessage = pcall(function()
        RosterDataStore.SetAsync(tostring(playerId), playerRoster)
    end)

    if not success then
        warn("Failed to save roster: ", errorMessage)
        return false
    end

    print("Saved roster for player: ", playerId)
    return true
end

return RosterService