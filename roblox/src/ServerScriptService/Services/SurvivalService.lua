--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerStateService)
local World = require(script.Parent.JurassicWorldService)

local Service = {}

local function clamp(value: number)
    return math.clamp(value, 0, 100)
end

function Service.ApplyDamage(player: Player, amount: number, source: string?): (boolean, string)
    local state = PlayerState.Get(player)
    if not state or state.Status ~= "Alive" or amount <= 0 then
        return false, "El objetivo no puede recibir daño ahora."
    end
    if os.clock() < (state.SpawnProtectionUntil or 0) then
        return false, "El jugador todavía está protegido."
    end
    state.Health = clamp(state.Health - amount)
    if state.Health <= 0 then
        state.Status = "Downed"
        state.DownedAt = os.clock()
        return true, "Downed"
    end
    return true, source or "Damage"
end

function Service.ApplyConsumable(player: Player, itemId: string): (boolean, string)
    local state = PlayerState.Get(player)
    if not state or state.Status ~= "Alive" then
        return false, "No podés usar eso ahora."
    end

    if itemId == "water_bottle" then
        state.Hydration = clamp(state.Hydration + 35)
        return true, "Hidratación recuperada."
    elseif itemId == "trail_ration" then
        state.Food = clamp(state.Food + 35)
        state.Energy = clamp(state.Energy + 10)
        return true, "Energía y alimentación recuperadas."
    elseif itemId == "field_medkit" then
        state.Health = math.min(Config.Survival.MaxHealth, state.Health + 40)
        return true, "Salud recuperada."
    elseif itemId == "bandage" then
        state.Health = math.min(Config.Survival.MaxHealth, state.Health + 15)
        return true, "Herida atendida."
    end

    return false, "Ese objeto no es consumible."
end

function Service.Start()
    task.spawn(function()
        while true do
            task.wait(Config.Survival.TickSeconds)

            for _, player in Players:GetPlayers() do
                local state = PlayerState.Get(player)
                if state and state.Status == "Alive" and not state.IsEliminated then
                    local now = os.clock()
                    local elapsed = math.max(0, now - state.LastWorldTick)
                    state.LastWorldTick = now

                    local gameHours = elapsed / Config.Game.RealSecondsPerGameHour
                    state.Hydration = clamp(
                        state.Hydration - gameHours * Config.Survival.HydrationLossPerGameHour
                    )
                    state.Food = clamp(
                        state.Food - gameHours * Config.Survival.FoodLossPerGameHour
                    )
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local isMoving = humanoid ~= nil and humanoid.MoveDirection.Magnitude > 0.1
                    if isMoving then
                        state.Energy = clamp(state.Energy - gameHours * 1.5)
                    else
                        state.Energy = clamp(
                            state.Energy + gameHours * Config.Survival.EnergyRecoveryPerGameHour
                        )
                    end

                    if root and root:IsA("BasePart") then
                        local gameHour = World.GetGameHour()
                        World.UpdateLighting()
                        local targetTemperature = World.GetTemperatureTarget(root.Position, gameHour)
                        local temperatureStep = math.min(
                            1,
                            gameHours * Config.Survival.TemperatureChangePerGameHour
                        )
                        state.Temperature = clamp(
                            state.Temperature + (targetTemperature - state.Temperature) * temperatureStep
                        )
                    end

                    if state.Temperature >= Config.Survival.HeatThreshold then
                        state.Hydration = clamp(
                            state.Hydration - gameHours * Config.Survival.HeatHydrationLossPerGameHour
                        )
                        state.Energy = clamp(
                            state.Energy - gameHours * Config.Survival.HeatEnergyLossPerGameHour
                        )
                    elseif state.Temperature <= Config.Survival.ColdThreshold then
                        state.Energy = clamp(
                            state.Energy - gameHours * Config.Survival.ColdEnergyLossPerGameHour
                        )
                    end

                    if state.Temperature >= Config.Survival.ExtremeHotThreshold
                        or state.Temperature <= Config.Survival.ExtremeColdThreshold then
                        state.Health = math.max(
                            0,
                            state.Health - Config.Survival.ExtremeTemperatureDamagePerTick
                        )
                    end

                    if state.Hydration <= Config.Survival.CriticalThreshold
                        or state.Food <= Config.Survival.CriticalThreshold then
                        -- La vida puede llegar a cero; antes quedaba trabada en 1
                        -- y el estado Downed nunca se alcanzaba.
                        state.Health = math.max(
                            0,
                            state.Health - Config.Survival.DamageWhenCriticalPerTick
                        )
                    end

                    if state.Health <= 0 then
                        state.Status = "Downed"
                        state.DownedAt = now
                    end
                end
            end
        end
    end)
end

return Service