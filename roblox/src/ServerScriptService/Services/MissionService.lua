--!strict
local Service={}
Service.Definitions={
 FindFirstWater={Title="Encontrá agua",Description="Conseguí una botella en el manantial.",Reward={Petals=20,XP=10}},
 TreatWound={Title="Atendé la herida",Description="Encontrá una venda o un botiquín.",Reward={Petals=25,XP=15}},
 RecoverAncientKey={Title="La llave perdida",Description="Examiná la estela en las ruinas jurásicas.",Reward={Petals=60,XP=40}},
 NightSupplies={Title="Incursión nocturna",Description="Recuperá provisiones del campamento rival y escapá.",Reward={Petals=45,XP=30}},
}
local objectives={
 FindKey="OBJETIVO: encontrá la llave antigua en las ruinas.",
 OpenChest="OBJETIVO: usá la llave para abrir el cofre.",
 Extract="OBJETIVO: llevá el tesoro al portal de extracción.",
 Complete="EXPEDICIÓN COMPLETADA: aseguraste el tesoro.",
}
local progress={}
local function get(player)
 progress[player.UserId]=progress[player.UserId] or {Completed={},Stage="FindKey"}
 return progress[player.UserId]
end
function Service.GetObjective(player:Player):string
 return objectives[get(player).Stage] or objectives.FindKey
end
function Service.SetStage(player:Player,stage:string):boolean
 if not objectives[stage] then return false end
 get(player).Stage=stage; return true
end
function Service.IsComplete(player:Player,id:string):boolean
 return progress[player.UserId]~=nil and progress[player.UserId].Completed[id]==true
end
function Service.MarkComplete(player:Player,id:string):boolean
 if not Service.Definitions[id] then return false end
 local p=get(player); if p.Completed[id] then return false end
 p.Completed[id]=true; return true
end
function Service.RemovePlayer(player:Player) progress[player.UserId]=nil end
return Service