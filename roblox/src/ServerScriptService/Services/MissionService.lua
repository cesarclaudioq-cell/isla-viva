--!strict
local Service = {}
Service.Definitions = {
    FindFirstWater = { Title = "Encontrá agua", Description = "Conseguí una botella de agua.", Reward = { Petals = 20, XP = 10 } },
    TreatWound = { Title = "Atendé la herida", Description = "Encontrá una venda o un botiquín.", Reward = { Petals = 25, XP = 15 } },
    RecoverAncientKey = { Title = "La llave perdida", Description = "Buscá la llave antigua entre las ruinas jurásicas.", Reward = { Petals = 60, XP = 40 } },
    NightSupplies = { Title = "Incursión nocturna", Description = "Recuperá provisiones de un campamento rival y escapá sin ser detectado.", Reward = { Petals = 45, XP = 30 } },
}
local progress: {[number]: {[string]: boolean}} = {}
function Service.IsComplete(player: Player, missionId: string): boolean
    return progress[player.UserId] ~= nil and progress[player.UserId][missionId] == true
end
function Service.MarkComplete(player: Player, missionId: string): boolean
    if not Service.Definitions[missionId] then return false end
    progress[player.UserId] = progress[player.UserId] or {}
    if progress[player.UserId][missionId] then return false end
    progress[player.UserId][missionId] = true
    return true
end
return Service