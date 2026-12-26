--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerStateService)

local Service = {}
local currentMatch = {
    Id = "prototype-expedition",
    Status = "Lobby",
    Players = {},
    StartedAt = 0,
    Era = "Jurassic",
}

function Service.GetState()
    return currentMatch
end

function Service.Join(player: Player): (boolean, string)
    if currentMatch.Status ~= "Lobby" and currentMatch.Status ~= "Preparing" then
        return false, "La expedición ya comenzó."
    end
    if #currentMatch.Players >= Config.Game.MaxPlayers then
        return false, "La expedición está completa."
    end

    for _, userId in currentMatch.Players do
        if userId == player.UserId then
            return true, "Ya estás anotado."
        end
    end

    local state = PlayerState.Get(player)
    if not state then
        return false, "Todavía se está preparando tu perfil."
    end

    table.insert(currentMatch.Players, player.UserId)
    state.MatchId = currentMatch.Id
    state.Status = "Preparing"
    currentMatch.Status = "Preparing"
    return true, "Te anotaste a la expedición."
end

function Service.Start(era: string): (boolean, string)
    if currentMatch.Status ~= "Lobby" and currentMatch.Status ~= "Preparing" then
        return false, "Ya hay una expedición activa."
    end
    if #currentMatch.Players < 1 then
        return false, "No hay participantes."
    end

    currentMatch.Era = era
    currentMatch.StartedAt = os.time()

    for _, userId in currentMatch.Players do
        local player = Players:GetPlayerByUserId(userId)
        if player then
            PlayerState.ResetForMatch(player, currentMatch.Id)
        end
    end

    currentMatch.Status = "Active"
    return true, "La expedición comenzó."
end

function Service.IsParticipant(player: Player): boolean
    for _, userId in currentMatch.Players do
        if userId == player.UserId then return true end
    end
    return false
end

return Service