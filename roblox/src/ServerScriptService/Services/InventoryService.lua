--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemCatalog = require(ReplicatedStorage.Shared.ItemCatalog)
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerStateService)

local Service = {}

function Service.Add(player: Player, itemId: string, amount: number): (boolean, string)
    local def = ItemCatalog[itemId]
    local state = PlayerState.Get(player)
    if not def or not state or amount < 1 or amount > 20 or amount % 1 ~= 0 then
        return false, "Solicitud de objeto no válida."
    end

    local current = state.Inventory[itemId] or 0
    if current + amount > def.StackMax then
        return false, "No hay espacio para más unidades."
    end

    state.Inventory[itemId] = current + amount
    return true, "Objeto agregado."
end

function Service.Remove(player: Player, itemId: string, amount: number): (boolean, string)
    local state = PlayerState.Get(player)
    if not state or amount < 1 or amount % 1 ~= 0 then
        return false, "Solicitud de objeto no válida."
    end

    local current = state.Inventory[itemId] or 0
    if current < amount then
        return false, "No tenés ese objeto en la mochila."
    end

    local remaining = current - amount
    state.Inventory[itemId] = remaining > 0 and remaining or nil
    return true, "Objeto retirado."
end

function Service.DropOnElimination(player: Player)
    local state = PlayerState.Get(player)
    if not state then return {} end

    local dropped = {}
    for itemId, amount in pairs(state.Inventory) do
        local def = ItemCatalog[itemId]
        if def and def.Droppable and amount > 0 then
            local count = math.max(1, math.floor(amount * Config.Loot.DropPercentOnElimination))
            table.insert(dropped, { ItemId = itemId, Amount = count })
            local remaining = amount - count
            state.Inventory[itemId] = remaining > 0 and remaining or nil
        end
    end

    -- Los derechos permanentes se guardan aparte y nunca caen como botín.
    return dropped
end

function Service.HasPermanentEntitlement(player: Player, entitlementId: string): boolean
    local state = PlayerState.Get(player)
    return state ~= nil and state.PermanentEntitlements[entitlementId] == true
end

function Service.SetPermanentEntitlement(player: Player, entitlementId: string)
    local state = PlayerState.Get(player)
    if state then state.PermanentEntitlements[entitlementId] = true end
end

return Service