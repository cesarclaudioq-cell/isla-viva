--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerStateService)
local Service = {}
local currentMatch = { Id = "prototype-expedition", Status = "Lobby", Players = {}, StartedAt = 0, Era = "Jurassic" }
function Service.GetState() return currentMatch end
function Service.Join(player: Player): (boolean, string)
    if currentMatch.Status ~= "Lobby" and currentMatch.Status ~= "Preparing" then return false, "La expedición ya comenzó." end
    if #currentMatch.Players >= Config.Game.MaxPlayers then return false, "La expedición está completa." end
    for _, id in currentMatch.Players do if id == player.UserId then return true, "Ya estás anotado." end end
    table.insert(currentMatch.Players, player.UserId)
    local state = PlayerState.Get(player)
    if state then state.MatchId = currentMatch.Id; state.Status = "Preparing" end
    return true, "Te anotaste a la expedición."
end
function Service.Start(era: string): (boolean, string)
    if currentMatch.Status ~= "Lobby" and currentMatch.Status ~= "Preparing" then return false, "Ya hay una expedición activa." end
    if #currentMatch.Players < 1 then return false, "No hay participantes." end
    currentMatch.Status = "Active"
    currentMatch.Era = era
    currentMatch.StartedAt = os.time()
    for _, id in currentMatch.Players do
        local player = Players:GetPlayerByUserId(id)
        if player then PlayerState.ResetForMatch(player) end
    end
    return true, "La expedición comenzó."
end
function Service.IsParticipant(player: Player): boolean
    for _, id in currentMatch.Players do if id == player.UserId then return true end end
    return false
end
return Service