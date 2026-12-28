--!strict
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Service = {}
local states: {[number]: any} = {}

local function newState()
    return {
        Health = Config.Survival.MaxHealth,
        Hydration = Config.Survival.MaxHydration,
        Food = Config.Survival.MaxFood,
        Energy = Config.Survival.MaxEnergy,
        Temperature = 50,
        Status = "Lobby",
        Inventory = {},
        PermanentEntitlements = {},
        MatchId = nil,
        AllianceId = nil,
        LastWorldTick = os.clock(),
        SpawnProtectionUntil = 0,
        IsEliminated = false,
        DownedAt = nil,
        Petals = 0,
        XP = 0,
        ProfileLoaded = false,
        ProfileLoadFailed = false,
        ProfileSaveEnabled = false,
    }
end

function Service.Init()
    Players.PlayerAdded:Connect(function(player)
        states[player.UserId] = newState()
    end)
    for _, player in Players:GetPlayers() do
        states[player.UserId] = states[player.UserId] or newState()
    end
end

function Service.Get(player: Player)
    return states[player.UserId]
end

function Service.Remove(player: Player)
    states[player.UserId] = nil
end

function Service.GetAll()
    return states
end

function Service.SetStatus(player: Player, status: string)
    local state = states[player.UserId]
    if not state then return false end
    state.Status = status
    return true
end

-- Resetea únicamente los datos de expedición. Los derechos permanentes
-- permanecen intactos y el MatchId se asigna explícitamente al iniciar.
function Service.ResetForMatch(player: Player, matchId: string?)
    local state = states[player.UserId]
    if not state then return false end

    state.Health = Config.Survival.MaxHealth
    state.Hydration = Config.Survival.MaxHydration
    state.Food = Config.Survival.MaxFood
    state.Energy = Config.Survival.MaxEnergy
    state.Temperature = 50
    state.Status = "Alive"
    state.Inventory = {}
    state.MatchId = matchId
    state.AllianceId = nil
    state.LastWorldTick = os.clock()
    state.SpawnProtectionUntil = os.clock() + Config.Game.SafeSpawnDurationSeconds
    state.IsEliminated = false
    state.DownedAt = nil
    state.LootDropped = false
    return true
end

return Service