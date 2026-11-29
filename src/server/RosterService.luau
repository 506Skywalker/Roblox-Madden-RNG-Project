local RosterService = {}
local Rosters = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RosterConfig = require(Shared:WaitForChild("RosterConfig"))
local ServerFolder = script.Parent
local InventoryService = require(ServerFolder:WaitForChild("InventoryService"))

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
    CB2 = "CB"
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

    if not playerRoster then
        warn("No roster found for player: ", playerId)
        return false
    end

    local playerInventory = InventoryService.GetInventory(playerId)
    local ownsPlayer = false

    for _, ownedPlayer in ipairs(playerInventory) do
        if ownedPlayer.Id == playerData.Id then
            ownsPlayer = true
            break
        end
    end

    if not ownsPlayer then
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

    if playerData.Position ~= requiredPosition then
        warn("Player position does not match roster slot.")
        return false
    end

    -- Check if this player is already equipped elsewhere
    for _, section in pairs(playerRoster) do
        for equippedSlot, equippedPlayer in pairs(section) do
            if equippedPlayer.Id == playerData.Id and equippedSlot ~= slot then
                warn("Player is already equipped in another slot.")
                return false
            end
        end
    end

    rosterSection[slot] = playerData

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

    if not playerInventory then
        return {}
    end

    if not table.find(RosterConfig.Offense, slot)
        and not table.find(RosterConfig.Defense, slot) then
        warn("Invalid roster slot: ", slot)
        return {}
    end

    local requiredPosition = SlotPositions[slot] or slot
    local compatiblePlayers = {}

    for _, playerData in ipairs(playerInventory) do
        if playerData.Position == requiredPosition then
            table.insert(compatiblePlayers, playerData)
        end
    end

    table.sort(compatiblePlayers, function(a, b)
        return a.Rating > b.Rating
    end)

    return compatiblePlayers
end

return RosterService