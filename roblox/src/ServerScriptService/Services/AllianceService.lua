--!strict
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerStateService)
local Service = {}
local alliances: {[string]: {Members: {[number]: boolean}, CreatedAt: number}} = {}
function Service.Create(player: Player): (boolean, string?)
    local state = PlayerState.Get(player)
    if not state or state.Status ~= "Alive" or state.AllianceId then return false, nil end
    local id = HttpService:GenerateGUID(false)
    alliances[id] = { Members = {[player.UserId] = true}, CreatedAt = os.time() }
    state.AllianceId = id
    return true, id
end
function Service.InviteMember(leader: Player, target: Player): (boolean, string)
    local a, b = PlayerState.Get(leader), PlayerState.Get(target)
    if not a or not b or not a.AllianceId then return false, "No existe una alianza activa." end
    if b.AllianceId or b.Status ~= "Alive" then return false, "Ese jugador no puede unirse ahora." end
    local group = alliances[a.AllianceId]
    if not group then return false, "La alianza ya no existe." end
    local count = 0
    for _ in pairs(group.Members) do count += 1 end
    if count >= Config.Game.MaxAllianceSize then return false, "La alianza está completa." end
    group.Members[target.UserId] = true
    b.AllianceId = a.AllianceId
    return true, "Jugador unido a la alianza."
end
function Service.Leave(player: Player, betrayed: boolean?): (boolean, string)
    local state = PlayerState.Get(player)
    if not state or not state.AllianceId then return false, "No tenés una alianza." end
    local id = state.AllianceId
    local group = alliances[id]
    if group then group.Members[player.UserId] = nil end
    state.AllianceId = nil
    if group then
        local remaining = 0
        for _ in pairs(group.Members) do remaining += 1 end
        if remaining == 0 then alliances[id] = nil end
    end
    return true, betrayed and "Rompiste la alianza. Tus excompañeros ya no son aliados." or "Saliste de la alianza."
end
function Service.AreAllies(playerA: Player, playerB: Player): boolean
    local a, b = PlayerState.Get(playerA), PlayerState.Get(playerB)
    return a ~= nil and b ~= nil and a.AllianceId ~= nil and a.AllianceId == b.AllianceId
end
return Service