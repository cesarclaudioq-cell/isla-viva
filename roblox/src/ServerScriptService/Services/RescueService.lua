--!strict
-- Sistema de derribo, reanimación entre participantes y botín recuperable.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local Config=require(ReplicatedStorage.Shared.Config)
local ItemCatalog=require(ReplicatedStorage.Shared.ItemCatalog)
local Services=script.Parent
local PlayerState=require(Services.PlayerStateService)
local Inventory=require(Services.InventoryService)
local Match=require(Services.MatchService)
local World=require(Services.JurassicWorldService)
local Notification=ReplicatedStorage:WaitForChild("IslaVivaNotification") :: RemoteEvent
local Service={}
local prompts:{[number]:ProximityPrompt}={}
local movement:{[number]:{WalkSpeed:number,JumpPower:number,JumpHeight:number,AutoRotate:boolean}}={}
local lootFolder:Folder?=nil

local function notify(player:Player,message:string)
 Notification:FireClient(player,message)
end

local function getLootFolder():Folder
 if lootFolder and lootFolder.Parent then return lootFolder end
 local found=Workspace:FindFirstChild("IslaVivaDroppedLoot")
 if found and found:IsA("Folder") then lootFolder=found; return found end
 local folder=Instance.new("Folder"); folder.Name="IslaVivaDroppedLoot"; folder.Parent=Workspace
 lootFolder=folder; return folder
end

local function restoreMovement(player:Player)
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not humanoid then return end
 local saved=movement[player.UserId]
 if saved then
  humanoid.WalkSpeed=saved.WalkSpeed
  humanoid.JumpPower=saved.JumpPower
  humanoid.JumpHeight=saved.JumpHeight
  humanoid.AutoRotate=saved.AutoRotate
  movement[player.UserId]=nil
 else
  humanoid.WalkSpeed=16; humanoid.JumpPower=50; humanoid.JumpHeight=7.2; humanoid.AutoRotate=true
 end
end

local function removePrompt(player:Player)
 local prompt=prompts[player.UserId]
 if prompt then prompt:Destroy(); prompts[player.UserId]=nil end
end

local function tryRevive(reviver:Player,downed:Player)
 if reviver==downed then return end
 local rescuerState=PlayerState.Get(reviver)
 local downedState=PlayerState.Get(downed)
 if not rescuerState or not downedState then return end
 if rescuerState.Status~="Alive" or downedState.Status~="Downed" then return end
 if not rescuerState.MatchId or rescuerState.MatchId~=downedState.MatchId then
  notify(reviver,"Solo podés ayudar a alguien de tu misma expedición."); return
 end
 if not Match.IsParticipant(reviver) or not Match.IsParticipant(downed) then return end
 local rescuerCharacter=reviver.Character
 local downedCharacter=downed.Character
 local rescuerRoot=rescuerCharacter and rescuerCharacter:FindFirstChild("HumanoidRootPart")
 local downedRoot=downedCharacter and downedCharacter:FindFirstChild("HumanoidRootPart")
 local downedHumanoid=downedCharacter and downedCharacter:FindFirstChildOfClass("Humanoid")
 if not rescuerRoot or not downedRoot or not downedHumanoid
  or not rescuerRoot:IsA("BasePart") or not downedRoot:IsA("BasePart") then return end
 if (rescuerRoot.Position-downedRoot.Position).Magnitude>Config.Rescue.Distance+2 then return end

 downedState.Health=Config.Rescue.ReviveHealth
 downedState.Energy=math.max(downedState.Energy,Config.Rescue.ReviveEnergy)
 downedState.Status="Alive"
 downedState.DownedAt=nil
 downedState.LastWorldTick=os.clock()
 downedState.SpawnProtectionUntil=os.clock()+Config.Rescue.PostReviveProtectionSeconds
 downedHumanoid.Health=downedHumanoid.MaxHealth
 downedHumanoid.PlatformStand=false
 downedHumanoid.Sit=false
 downedHumanoid:SetAttribute("IslaVivaDowned",false)
 restoreMovement(downed)
 removePrompt(downed)
 notify(downed,reviver.DisplayName.." te ayudó a levantarte. ¡Seguí la expedición!")
 notify(reviver,"Reanimaste a "..downed.DisplayName..".")
end

local function ensureDowned(player:Player,state:any)
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not humanoid or not root or not root:IsA("BasePart") then return end
 if not state.DownedAt then state.DownedAt=os.clock() end

 if not movement[player.UserId] then
  movement[player.UserId]={WalkSpeed=humanoid.WalkSpeed,JumpPower=humanoid.JumpPower,JumpHeight=humanoid.JumpHeight,AutoRotate=humanoid.AutoRotate}
  humanoid.WalkSpeed=0; humanoid.JumpPower=0; humanoid.JumpHeight=0; humanoid.AutoRotate=false
  humanoid:SetAttribute("IslaVivaDowned",true)
 end
 if not prompts[player.UserId] or not prompts[player.UserId].Parent then
  local prompt=Instance.new("ProximityPrompt")
  prompt.Name="RevivirParticipante"
  prompt.ActionText="Ayudar a levantarse"
  prompt.ObjectText=player.DisplayName.." está derribado"
  prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
  prompt.HoldDuration=Config.Rescue.HoldSeconds
  prompt.MaxActivationDistance=Config.Rescue.Distance
  prompt.RequiresLineOfSight=false; prompt.ClickablePrompt=true; prompt.Parent=root
  prompt.Triggered:Connect(function(reviver) tryRevive(reviver,player) end)
  prompts[player.UserId]=prompt
 end
end

local function spawnDroppedLoot(player:Player)
 local state=PlayerState.Get(player)
 if not state or state.LootDropped then return end
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not root or not root:IsA("BasePart") then return end
 state.LootDropped=true
 local dropped=Inventory.DropOnElimination(player)
 for index,entry in dropped do
  local def=ItemCatalog[entry.ItemId]
  if def then
   local angle=(index-1)*math.pi*.7
   local offset=Vector3.new(math.cos(angle)*3,1.2,math.sin(angle)*3)
   local bag=Instance.new("Part")
   bag.Name="BotinDeExpedicion"; bag.Shape=Enum.PartType.Ball
   bag.Size=Vector3.new(2,1.6,2); bag.Material=Enum.Material.Metal
   bag.Color=entry.ItemId=="golden_relic" and Color3.fromRGB(232,185,73) or Color3.fromRGB(95,128,100)
   bag.Anchored=true; bag.CanCollide=true; bag.CFrame=CFrame.new(root.Position+offset)
   bag:SetAttribute("ItemId",entry.ItemId); bag:SetAttribute("Amount",entry.Amount)
   bag:SetAttribute("MatchId",state.MatchId); bag:SetAttribute("OwnerUserId",player.UserId)
   bag.Parent=getLootFolder()

   local prompt=Instance.new("ProximityPrompt")
   prompt.Name="RecogerBotin"; prompt.ActionText="Recoger x"..tostring(entry.Amount)
   prompt.ObjectText=def.DisplayName; prompt.KeyboardKeyCode=Enum.KeyCode.E
   prompt.GamepadKeyCode=Enum.KeyCode.ButtonX; prompt.HoldDuration=.8
   prompt.MaxActivationDistance=10; prompt.RequiresLineOfSight=false
   prompt.ClickablePrompt=true; prompt.Enabled=false; prompt.Parent=bag
   task.delay(Config.Loot.LootPickupLockSeconds,function() if prompt.Parent then prompt.Enabled=true end end)

   prompt.Triggered:Connect(function(picker)
    if not bag.Parent or not prompt.Enabled then return end
    local pickerState=PlayerState.Get(picker)
    if not pickerState or pickerState.Status~="Alive" or pickerState.MatchId~=state.MatchId then
     notify(picker,"Ese botín pertenece a otra expedición."); return
    end
    local pickerCharacter=picker.Character
    local pickerRoot=pickerCharacter and pickerCharacter:FindFirstChild("HumanoidRootPart")
    if not pickerRoot or not pickerRoot:IsA("BasePart")
     or (pickerRoot.Position-bag.Position).Magnitude>12 then return end
    local itemId=bag:GetAttribute("ItemId")
    local amount=bag:GetAttribute("Amount")
    if typeof(itemId)~="string" or typeof(amount)~="number" then return end
    local ok,message=Inventory.Add(picker,itemId,amount)
    if ok then notify(picker,"Recogiste "..def.DisplayName.."."); bag:Destroy()
    else notify(picker,message) end
   end)
  end
 end
end

local function eliminate(player:Player)
 local state=PlayerState.Get(player)
 if not state or state.Status~="Downed" then return end
 local finished=Match.Resolve(player,"Eliminated")
 spawnDroppedLoot(player)
 removePrompt(player); restoreMovement(player)
 notify(player,"Se terminó el tiempo de ayuda. Quedaste eliminado y soltaste parte del equipo.")
 World.TeleportToStation(player)
 if finished then
  for _,userId in Match.GetState().Players do
   local member=Players:GetPlayerByUserId(userId)
   if member then notify(member,"La expedición terminó.") end
  end
 end
end

function Service.DropExpeditionLoot(player:Player)
 spawnDroppedLoot(player)
end

function Service.Start()
 task.spawn(function()
  while true do
   task.wait(.5)
   for _,player in Players:GetPlayers() do
    local state=PlayerState.Get(player)
    if state and state.Status=="Downed" then
     ensureDowned(player,state)
     if state.DownedAt and os.clock()-state.DownedAt>=Config.Loot.DownedDurationSeconds then eliminate(player) end
    elseif prompts[player.UserId] then
     removePrompt(player); restoreMovement(player)
    end
   end
  end
 end)
end

function Service.RemovePlayer(player:Player)
 removePrompt(player); movement[player.UserId]=nil
end
return Service