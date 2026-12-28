--!strict
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ProximityPromptService=game:GetService("ProximityPromptService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerScriptService=game:GetService("ServerScriptService")
local Services=ServerScriptService:WaitForChild("Services")
local Config=require(ReplicatedStorage.Shared.Config)

local function remote(name:string):RemoteEvent
 local found=ReplicatedStorage:FindFirstChild(name)
 if found and found:IsA("RemoteEvent") then return found end
 local r=Instance.new("RemoteEvent"); r.Name=name; r.Parent=ReplicatedStorage; return r
end
local ActionRequest=remote("IslaVivaActionRequest")
local StateUpdate=remote("IslaVivaStateUpdate")
local Notification=remote("IslaVivaNotification")
local AllianceInvite=remote("IslaVivaAllianceInvite")
local PlayerState=require(Services.PlayerStateService)
local Survival=require(Services.SurvivalService)
local Inventory=require(Services.InventoryService)
local Match=require(Services.MatchService)
local Alliance=require(Services.AllianceService)
local Missions=require(Services.MissionService)
local World=require(Services.JurassicWorldService)
local DinosaurAI=require(Services.DinosaurAIService)
local Rescue=require(Services.RescueService)
local Profiles=require(Services.ProfileDataService)

PlayerState.Init()
Profiles.Start()
Survival.Start()
World.Build()
World.StartClock()
DinosaurAI.Start()
Rescue.Start()
local buckets={}

local function notify(player:Player,message:string) Notification:FireClient(player,message) end

local function isActiveParticipant(player:Player,state:any):boolean
 local activeMatch=Match.GetState()
 return activeMatch.Status=="Active"
  and activeMatch.Id==state.MatchId
  and Match.IsParticipant(player)
  and not activeMatch.Resolved[player.UserId]
end
local function publish(player:Player)
 local s=PlayerState.Get(player); if not s then return end
 StateUpdate:FireClient(player,{
  Health=s.Health,Hydration=s.Hydration,Food=s.Food,Energy=s.Energy,Temperature=s.Temperature,
  Petals=s.Petals or 0,XP=s.XP or 0,
  Status=s.Status,Inventory=s.Inventory,MatchId=s.MatchId,AllianceId=s.AllianceId,Objective=Missions.GetObjective(player),
 })
end
local function publishParticipants()
 for _,id in Match.GetState().Players do
  local p=Players:GetPlayerByUserId(id); if p then publish(p) end
 end
end
local function startWhenReady(player:Player)
 local m=Match.GetState()
 if m.Status=="Active" then notify(player,"La expedición ya está en marcha."); return end
 if #m.Players<Config.Game.MinPlayers and not ((RunService:IsStudio() and Config.Game.StudioSoloStart and #Players:GetPlayers() == 1)) then
  notify(player,"Quedaste anotado. La expedición comienza cuando se complete el grupo.")
  return
 end
 local ok,msg=Match.Start("Jurassic")
 if not ok then notify(player,msg); return end
 local index=0
 for _,id in m.Players do
  local p=Players:GetPlayerByUserId(id)
  if p then
   index+=1; World.TeleportToJungle(p,index)
   notify(p,"¡Comenzó la expedición jurásica! Encontrá la llave antigua.")
   publish(p)
  end
 end
end

local function handlePrompt(prompt:ProximityPrompt,player:Player)
 local action=prompt:GetAttribute("IslaVivaAction")
 if typeof(action)~="string" then return end
 local target=prompt.Parent; if not target or not target:IsA("BasePart") then return end
 local char=player.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root or not root:IsA("BasePart") then return end
 if (root.Position-target.Position).Magnitude>prompt.MaxActivationDistance+5 then return end

 if action=="JoinExpedition" then
  local ok,msg=Match.Join(player); notify(player,msg)
  if ok then startWhenReady(player); publishParticipants() end
  return
 end

 local state=PlayerState.Get(player)
 if not state or state.Status~="Alive" or not isActiveParticipant(player,state) then
  notify(player,"Primero tenés que estar dentro de una expedición activa.")
  return
 end
 if action=="CollectWater" then
  local ok,msg=Inventory.Add(player,"water_bottle",1)
  notify(player,ok and "Llenaste una botella de agua." or msg)
 elseif action=="FindAncientKey" then
  if Inventory.GetCount(player,"ancient_key")>0 then
   notify(player,"Ya tenés la llave. Buscá el cofre.")
  else
   local ok,msg=Inventory.Add(player,"ancient_key",1)
   if ok then Missions.SetStage(player,"OpenChest"); notify(player,"¡Encontraste la llave antigua! El cofre está en estas ruinas.")
   else notify(player,msg) end
  end
 elseif action=="OpenTreasureChest" then
  if Inventory.GetCount(player,"golden_relic")>0 then
   notify(player,"Ya llevás el tesoro. Llegá al portal de extracción.")
  elseif Inventory.GetCount(player,"ancient_key")<1 then
   notify(player,"El cofre está cerrado. Primero encontrá la llave antigua.")
  else
   local removed=Inventory.Remove(player,"ancient_key",1)
   if removed then
    local ok,msg=Inventory.Add(player,"golden_relic",1)
    if ok then Missions.SetStage(player,"Extract"); notify(player,"¡Tesoro conseguido! Llevá la reliquia al portal.")
    else Inventory.Add(player,"ancient_key",1); notify(player,msg) end
   end
  end
 elseif action=="ExtractTreasure" then
  if Inventory.GetCount(player,"golden_relic")<1 then
   notify(player,"Todavía no tenés el tesoro. Buscá la llave y abrí el cofre.")
  else
   local activeMatch=Match.GetState()
   if activeMatch.Status~="Active" or activeMatch.Id~=state.MatchId
    or activeMatch.Resolved[player.UserId] or not Match.IsParticipant(player) then
    notify(player,"Esta expedición ya no permite esa extracción.")
    return
   end
   Missions.SetStage(player,"Complete")
   local finished=Match.Resolve(player,"Extracted")
   if state.Status~="Extracted" then
    notify(player,"No se pudo confirmar tu extracción. Probá nuevamente.")
    return
   end
   local rewarded,petals,xp=Profiles.AwardExtraction(player,activeMatch.Id)
   if rewarded then
    notify(player,"¡Tesoro asegurado! Recompensa: +"..tostring(petals).." pétalos y +"..tostring(xp).." XP.")
   else
    notify(player,"¡Expedición completada! Aseguraste la reliquia.")
   end
   World.TeleportToStation(player)
   if finished then
    for _,id in Match.GetState().Players do
     local participant=Players:GetPlayerByUserId(id)
     if participant then notify(participant,"La expedición terminó. El grupo ya puede preparar otra ronda.") end
    end
   end
  end
 end
 publish(player)
end

ProximityPromptService.PromptTriggered:Connect(handlePrompt)
local function placeAtStation(player: Player)
 task.spawn(function()
  local character=player.Character or player.CharacterAdded:Wait()
  if player.Parent and character then
   World.TeleportToStation(player)
   publish(player)
  end
 end)
end
Players.PlayerAdded:Connect(placeAtStation)
for _,p in Players:GetPlayers() do task.defer(placeAtStation,p) end

ActionRequest.OnServerEvent:Connect(function(player:Player,action:any,payload:any)
 if typeof(action)~="string" or typeof(payload)~="table" then return end
 local now=os.clock(); local b=buckets[player.UserId] or {Window=now,Count=0}
 if now-b.Window>=1 then b={Window=now,Count=0} end
 b.Count+=1; buckets[player.UserId]=b
 if b.Count>Config.Security.RemoteRequestsPerSecond then return end
 if action=="JoinExpedition" then
  local character=player.Character
  local root=character and character:FindFirstChild("HumanoidRootPart")
  local consolePosition=World.GetJoinConsolePosition()
  if not root or not root:IsA("BasePart")
   or (root.Position-consolePosition).Magnitude>17 then
   notify(player,"Acercate a la consola de la Estación del Tiempo para anotarte.")
  else
   local ok,msg=Match.Join(player); notify(player,msg)
   if ok then startWhenReady(player); publishParticipants() end
  end
 elseif action=="CreateAlliance" then
  local ok=Alliance.Create(player); notify(player,ok and "Alianza creada. Sos el líder del grupo." or "No se pudo crear la alianza.")
 elseif action=="InviteAllianceMember" and typeof(payload.TargetUserId)=="number" and payload.TargetUserId>0 and payload.TargetUserId%1==0 then
  local target=Players:GetPlayerByUserId(payload.TargetUserId)
  if not target then
   notify(player,"Ese jugador ya no está en la expedición.")
  else
   local leaderCharacter=player.Character
   local targetCharacter=target.Character
   local leaderRoot=leaderCharacter and leaderCharacter:FindFirstChild("HumanoidRootPart")
   local targetRoot=targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
   if not leaderRoot or not targetRoot or not leaderRoot:IsA("BasePart") or not targetRoot:IsA("BasePart")
    or (leaderRoot.Position-targetRoot.Position).Magnitude>Config.Security.ActionMaxDistance then
    notify(player,"Acercate al jugador para invitarlo.")
   else
    local ok,msg=Alliance.InviteMember(player,target)
    notify(player,msg)
    if ok then
    AllianceInvite:FireClient(target,{
     FromUserId=player.UserId,
     FromName=player.DisplayName,
     ExpiresIn=Config.Game.AllianceInviteDurationSeconds,
    })
    end
   end
  end
 elseif action=="AcceptAllianceInvite" then
  local ok,msg,leaderId=Alliance.Accept(player)
  notify(player,msg)
  if ok and leaderId then
   local leader=Players:GetPlayerByUserId(leaderId)
   if leader then notify(leader,player.DisplayName.." aceptó tu invitación.") end
  end
 elseif action=="DeclineAllianceInvite" then
  local had=Alliance.Decline(player)
  notify(player,had and "Rechazaste la invitación." or "No tenías invitaciones pendientes.")
 elseif action=="LeaveAlliance" then
  local _,msg=Alliance.Leave(player,true); notify(player,msg)
 elseif action=="UseItem" and typeof(payload.ItemId)=="string" then
  local state=PlayerState.Get(player)
  if not state or state.Status~="Alive" or not isActiveParticipant(player,state) then
   notify(player,"Solo podés usar objetos durante una expedición activa.")
   publish(player)
   return
  end
  local removed,msg=Inventory.Remove(player,payload.ItemId,1)
  if removed then
   local used,result=Survival.ApplyConsumable(player,payload.ItemId)
   if not used then Inventory.Add(player,payload.ItemId,1) end
   notify(player,result)
  else notify(player,msg) end
 end
 publish(player)
end)

task.spawn(function()
 while true do
  task.wait(1)
  local matchState=Match.GetState()
  if matchState.Status=="Active" then
   local timeExpired=os.time()-matchState.StartedAt>=Config.Game.MatchDurationSeconds
   for _,id in matchState.Players do
    local participant=Players:GetPlayerByUserId(id)
    local state=participant and PlayerState.Get(participant)
    if participant and state then
     if timeExpired and not matchState.Resolved[id] then
      local finished=Match.Resolve(participant,"TimeExpired")
      Rescue.DropExpeditionLoot(participant)
      notify(participant,"Se terminó el tiempo. La expedición quedó cerrada; soltaste parte del equipo.")
      World.TeleportToStation(participant)
      if finished then
       for _,memberId in Match.GetState().Players do
        local member=Players:GetPlayerByUserId(memberId)
        if member then notify(member,"La expedición terminó por tiempo.") end
       end
      end
     end
    end
   end
  end
  publishParticipants()
 end
end)
Players.PlayerRemoving:Connect(function(player)
 Profiles.SaveAndRelease(player)
 buckets[player.UserId]=nil; Rescue.RemovePlayer(player); Alliance.RemovePlayer(player); Match.RemovePlayer(player); Missions.RemovePlayer(player)
 PlayerState.Remove(player)
end)
print("[ISLA VIVA] Expedición jurásica 0.6.0-dev preparada; verificar en Studio.")
