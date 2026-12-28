--!strict
-- Perfil persistente: solo guarda progreso permanente, nunca inventario de una ronda.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local PlayerState = require(script.Parent.PlayerStateService)

local Service = {}
local STORE = DataStoreService:GetDataStore("IslaVivaPlayerData_v1")
local SESSION_ID = game.JobId ~= "" and game.JobId or ("studio-" .. HttpService:GenerateGUID(false))
local SESSION_LOCK_SECONDS = 150
local AUTOSAVE_SECONDS = 60
local RETRIES = 3
local loading: {[number]: boolean} = {}
local saving: {[number]: boolean} = {}
local released: {[number]: boolean} = {}

local function keyFor(player: Player): string
    return "user_" .. tostring(player.UserId)
end

local function cleanInteger(value: any, fallback: number): number
    if typeof(value) ~= "number" or value ~= value then return fallback end
    return math.clamp(math.floor(value), 0, 2000000000)
end

local function normalize(raw: any): any
    local data = typeof(raw) == "table" and raw or {}
    local entitlements = {}
    if typeof(data.PermanentEntitlements) == "table" then
        for id, enabled in pairs(data.PermanentEntitlements) do
            if typeof(id) == "string" and #id > 0 and #id <= 80 and enabled == true then
                entitlements[id] = true
            end
        end
    end
    return {
        SchemaVersion = 1,
        Petals = cleanInteger(data.Petals, 0),
        XP = cleanInteger(data.XP, 0),
        PermanentEntitlements = entitlements,
        SessionId = typeof(data.SessionId) == "string" and data.SessionId or nil,
        SessionUpdatedAt = cleanInteger(data.SessionUpdatedAt, 0),
        LastRewardedMatchId = typeof(data.LastRewardedMatchId) == "string"
            and string.sub(data.LastRewardedMatchId, 1, 100) or nil,
    }
end

local function applyProfile(player: Player, raw: any)
    local state = PlayerState.Get(player)
    if not state then return end
    local data = normalize(raw)
    state.Petals = data.Petals
    state.XP = data.XP
    state.PermanentEntitlements = data.PermanentEntitlements
    state.LastRewardedMatchId = data.LastRewardedMatchId
    state.ProfileLoaded = true
    state.ProfileLoadFailed = false
    state.ProfileSaveEnabled = true
end

local function loadPlayer(player: Player)
    if loading[player.UserId] then return end
    loading[player.UserId] = true
    released[player.UserId] = nil
    local state = PlayerState.Get(player)
    for _ = 1, 20 do
        if state or not player.Parent then break end
        task.wait(0.1)
        state = PlayerState.Get(player)
    end
    if not state then
        loading[player.UserId] = nil
        return
    end

    local wasLocked = false
    local lastError = "unknown error"
    for attempt = 1, RETRIES do
        if not player.Parent then break end
        local lockConflict = false
        local ok, result = pcall(function()
            return STORE:UpdateAsync(keyFor(player), function(current)
                local data = normalize(current)
                local lastUpdate = data.SessionUpdatedAt
                if data.SessionId and data.SessionId ~= SESSION_ID
                    and os.time() - lastUpdate < SESSION_LOCK_SECONDS then
                    lockConflict = true
                    return nil
                end
                data.SessionId = SESSION_ID
                data.SessionUpdatedAt = os.time()
                return data
            end)
        end)

        if ok and result then
            if not player.Parent then
                pcall(function()
                    STORE:UpdateAsync(keyFor(player), function(current)
                        local data = normalize(current)
                        if data.SessionId ~= SESSION_ID then return nil end
                        data.SessionId = nil
                        data.SessionUpdatedAt = 0
                        return data
                    end)
                end)
                loading[player.UserId] = nil
                return
            end
            applyProfile(player, result)
            loading[player.UserId] = nil
            print("[ISLA VIVA] Perfil cargado:", player.UserId)
            return
        end
        if lockConflict then
            wasLocked = true
            lastError = "El perfil está activo en otro servidor."
            break
        end
        lastError = tostring(result)
        if attempt < RETRIES then task.wait(attempt * 2) end
    end

    if player.Parent then
        local currentState = PlayerState.Get(player)
        if currentState then
            currentState.ProfileLoaded = true
            currentState.ProfileLoadFailed = not RunService:IsStudio()
            currentState.ProfileSaveEnabled = false
        end
        if RunService:IsStudio() then
            warn("[ISLA VIVA] DataStore no disponible en Studio; se permite prueba local sin guardar.")
        else
            warn("[ISLA VIVA] No se pudo cargar el perfil:", player.UserId, wasLocked and "sesión bloqueada" or lastError)
        end
    end
    loading[player.UserId] = nil
end

local function snapshot(state: any): any
    local entitlements = {}
    for id, enabled in pairs(state.PermanentEntitlements or {}) do
        if typeof(id) == "string" and enabled == true then entitlements[id] = true end
    end
    return {
        SchemaVersion = 1,
        Petals = cleanInteger(state.Petals, 0),
        XP = cleanInteger(state.XP, 0),
        PermanentEntitlements = entitlements,
        LastRewardedMatchId = typeof(state.LastRewardedMatchId) == "string"
            and state.LastRewardedMatchId or nil,
        SessionId = SESSION_ID,
        SessionUpdatedAt = os.time(),
    }
end

local function savePlayer(player: Player, releaseLock: boolean): boolean
    if releaseLock and released[player.UserId] then return true end
    local state = PlayerState.Get(player)
    if not state or state.ProfileSaveEnabled ~= true or state.ProfileLoadFailed then
        return false
    end

    local deadline = os.clock() + 10
    while saving[player.UserId] and os.clock() < deadline do task.wait(0.1) end
    if releaseLock and released[player.UserId] then return true end
    if saving[player.UserId] then return false end
    saving[player.UserId] = true

    local dataToSave = snapshot(state)
    if releaseLock then
        dataToSave.SessionId = nil
        dataToSave.SessionUpdatedAt = 0
    end

    local success = false
    local lastError = "unknown error"
    for attempt = 1, RETRIES do
        local ok, result = pcall(function()
            return STORE:UpdateAsync(keyFor(player), function(current)
                local existing = normalize(current)
                if existing.SessionId ~= SESSION_ID then
                    return nil
                end
                return dataToSave
            end)
        end)
        if ok and result then
            success = true
            break
        end
        lastError = tostring(result)
        if attempt < RETRIES then task.wait(attempt * 2) end
    end

    saving[player.UserId] = nil
    if success and releaseLock then
        released[player.UserId] = true
    elseif not success then
        warn("[ISLA VIVA] Error al guardar perfil:", player.UserId, lastError)
    end
    return success
end

function Service.Start()
    Players.PlayerAdded:Connect(function(player)
        task.spawn(loadPlayer, player)
    end)
    for _, player in Players:GetPlayers() do
        task.spawn(loadPlayer, player)
    end

    task.spawn(function()
        while true do
            task.wait(AUTOSAVE_SECONDS)
            for _, player in Players:GetPlayers() do
                task.spawn(savePlayer, player, false)
            end
        end
    end)

    game:BindToClose(function()
        local active = Players:GetPlayers()
        for _, player in active do
            savePlayer(player, true)
        end
    end)
end

function Service.AwardExtraction(player: Player, matchId: string): (boolean, number, number)
    local state = PlayerState.Get(player)
    if not state or state.ProfileLoaded ~= true
        or state.Status ~= "Extracted" or state.MatchId ~= matchId then
        return false, 0, 0
    end
    if state.LastRewardedMatchId == matchId then
        return false, 0, 0
    end

    local petals = Config.Game.ExtractionReward.Petals
    local xp = Config.Game.ExtractionReward.XP
    state.Petals = math.clamp((state.Petals or 0) + petals, 0, 2000000000)
    state.XP = math.clamp((state.XP or 0) + xp, 0, 2000000000)
    state.LastRewardedMatchId = matchId

    if state.ProfileSaveEnabled == true then
        task.spawn(savePlayer, player, false)
    end
    return true, petals, xp
end

function Service.SaveAndRelease(player: Player): boolean
    return savePlayer(player, true)
end

return Service
