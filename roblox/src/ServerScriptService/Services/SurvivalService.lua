--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerStateService)
local Service = {}
local function clamp(value: number) return math.clamp(value, 0, 100) end
function Service.ApplyConsumable(player: Player, itemId: string): (boolean, string)
    local state = PlayerState.Get(player)
    if not state or state.Status ~= "Alive" then return false, "No podés usar eso ahora." end
    if itemId == "water_bottle" then state.Hydration = clamp(state.Hydration + 35); return true, "Hidratación recuperada."
    elseif itemId == "trail_ration" then state.Food = clamp(state.Food + 35); state.Energy = clamp(state.Energy + 10); return true, "Energía y alimentación recuperadas."
    elseif itemId == "field_medkit" then state.Health = math.min(Config.Survival.MaxHealth, state.Health + 40); return true, "Salud recuperada."
    elseif itemId == "bandage" then state.Health = math.min(Config.Survival.MaxHealth, state.Health + 15); return true, "Herida atendida." end
    return false, "Ese objeto no es consumible."
end
function Service.Start()
    task.spawn(function()
        while true do
            task.wait(Config.Survival.TickSeconds)
            for _, player in Players:GetPlayers() do
                local state = PlayerState.Get(player)
                if state and state.Status == "Alive" and not state.IsEliminated then
                    local elapsed = os.clock() - state.LastWorldTick
                    state.LastWorldTick = os.clock()
                    local gameHours = elapsed / Config.Game.RealSecondsPerGameHour
                    state.Hydration = clamp(state.Hydration - gameHours * Config.Survival.HydrationLossPerGameHour)
                    state.Food = clamp(state.Food - gameHours * Config.Survival.FoodLossPerGameHour)
                    state.Energy = clamp(state.Energy - gameHours * 1.5)
                    if state.Hydration <= Config.Survival.CriticalThreshold or state.Food <= Config.Survival.CriticalThreshold then
                        state.Health = math.max(1, state.Health - Config.Survival.DamageWhenCriticalPerTick)
                    end
                    if state.Health <= 0 then state.Status = "Downed" end
                end
            end
        end
    end)
end
return Service