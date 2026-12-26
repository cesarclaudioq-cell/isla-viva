--!strict
local Items = {
    water_bottle = { DisplayName = "Botella de agua", Category = "Consumable", StackMax = 5, Premium = false, Droppable = true },
    trail_ration = { DisplayName = "Ración de expedición", Category = "Consumable", StackMax = 5, Premium = false, Droppable = true },
    field_medkit = { DisplayName = "Botiquín", Category = "Medical", StackMax = 2, Premium = false, Droppable = true },
    bandage = { DisplayName = "Venda", Category = "Medical", StackMax = 5, Premium = false, Droppable = true },
    ancient_map = { DisplayName = "Mapa antiguo", Category = "Quest", StackMax = 1, Premium = false, Droppable = true },
    compass = { DisplayName = "Brújula", Category = "Tool", StackMax = 1, Premium = false, Droppable = true },
    lantern = { DisplayName = "Linterna", Category = "Tool", StackMax = 1, Premium = false, Droppable = true },
    rope = { DisplayName = "Cuerda", Category = "Tool", StackMax = 2, Premium = false, Droppable = true },
    camo_outfit = { DisplayName = "Traje de camuflaje", Category = "Cosmetic", StackMax = 1, Premium = true, Droppable = false },
    premium_pack = { DisplayName = "Mochila de expedición", Category = "PermanentEntitlement", StackMax = 1, Premium = true, Droppable = false },
    flare_tool = { DisplayName = "Señal luminosa", Category = "Tool", StackMax = 2, Premium = false, Droppable = true },
}
return Items