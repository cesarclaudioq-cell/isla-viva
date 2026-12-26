--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("Services")
local Config = require(ReplicatedStorage.Shared.Config)

local function getOrCreateRemote(name: string): RemoteEvent
    local found = ReplicatedStorage:FindFirstChild(name)
    if found and found:IsA("RemoteEvent") then return found end

    local remote = Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = ReplicatedStorage
    return remote
end

local ActionRequest = getOrCreateRemote("IslaVivaActionRequest")
local StateUpdate = getOrCreateRemote("IslaVivaStateUpdate")
local Notification = getOrCreateRemote("IslaVivaNotification")

local PlayerState = require(Services.PlayerStateService)
local Survival = require(Services.SurvivalService)
local Inventory = require(Services.InventoryService)
local Match = require(Services.MatchService)
local Alliance = require(Services.AllianceService)
local Missions = require(Services.MissionService)

PlayerState.Init()
Survival.Start()

local buckets: {[number]: {Window: number, Count: number}} = {}

local function notify(player: Player, message: string)
    Notification:FireClient(player, message)
end

local function publishState(player: Player)
    local state = PlayerState.Get(player)
    if not state then return end

    StateUpdate:FireClient(player, {
        Health = state.Health,
        Hydration = state.Hydration,
        Food = state.Food,
        Energy = state.Energy,
        Temperature = state.Temperature,
        Status = state.Status,
        Inventory = state.Inventory,
        MatchId = state.MatchId,
    })
end

Players.PlayerAdded:Connect(function(player)
    task.delay(1, function()
        if player.Parent then publishState(player) end
    end)
end)

for _, player in Players:GetPlayers() do
    task.defer(publishState, player)
end

ActionRequest.OnServerEvent:Connect(function(player: Player, action: any, payload: any)
    if typeof(action) ~= "string" or typeof(payload) ~= "table" then return end

    local now = os.clock()
    local bucket = buckets[player.UserId] or {Window = now, Count = 0}
    if now - bucket.Window >= 1 then
        bucket = {Window = now, Count = 0}
    end
    bucket.Count += 1
    buckets[player.UserId] = bucket
    if bucket.Count > Config.Security.RemoteRequestsPerSecond then return end

    if action == "JoinExpedition" then
        local _, message = Match.Join(player)
        notify(player, message)
    elseif action == "CreateAlliance" then
        local ok = Alliance.Create(player)
        notify(player, ok and "Alianza creada." or "No se pudo crear la alianza.")
    elseif action == "LeaveAlliance" then
        local _, message = Alliance.Leave(player, true)
        notify(player, message)
    elseif action == "UseItem" and typeof(payload.ItemId) == "string" then
        local ok, message = Inventory.Remove(player, payload.ItemId, 1)
        if ok then
            local used, result = Survival.ApplyConsumable(player, payload.ItemId)
            if not used then
                Inventory.Add(player, payload.ItemId, 1)
            end
            notify(player, result)
        else
            notify(player, message)
        end
    elseif action == "CompletePrototypeMission" and typeof(payload.MissionId) == "string" then
        local ok = Missions.MarkComplete(player, payload.MissionId)
        notify(player, ok and "Misión completada." or "Misión no disponible o ya completada.")
    end

    publishState(player)
end)

-- El HUD recibe valores iniciales y actualizaciones automáticas sin necesitar
-- que el jugador pulse un botón o ejecute una acción.
task.spawn(function()
    while true do
        task.wait(1)
        for _, player in Players:GetPlayers() do
            publishState(player)
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    buckets[player.UserId] = nil
end)

print("[ISLA VIVA] Servicios de prototipo iniciados. Versión 0.2.0-dev")