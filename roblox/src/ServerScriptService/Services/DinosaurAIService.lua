--!strict
-- AI de fauna jurásica. Requiere modelos NPC riggeados con Humanoid y HumanoidRootPart
-- etiquetados en Studio con CollectionService tag: IslaVivaDinosaur.
local CollectionService=game:GetService("CollectionService")
local PathfindingService=game:GetService("PathfindingService")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.Config)
local PlayerState=require(script.Parent.PlayerStateService)
local Survival=require(script.Parent.SurvivalService)
local Match=require(script.Parent.MatchService)

local Service={}
local active:{[Model]:boolean}={}

local function getRig(model:Model)
 local humanoid=model:FindFirstChildOfClass("Humanoid")
 local root=model:FindFirstChild("HumanoidRootPart")
 if humanoid and root and root:IsA("BasePart") then
  return humanoid,root
 end
 return nil,nil
end

local function validTarget(player:Player):boolean
 local state=PlayerState.Get(player)
 if not state or state.Status~="Alive" then return false end
 local matchState=Match.GetState()
 if matchState.Status~="Active" or matchState.Era~="Jurassic"
  or state.MatchId~=matchState.Id or not Match.IsParticipant(player)
  or matchState.Resolved[player.UserId] then
  return false
 end
 if os.clock()<(state.SpawnProtectionUntil or 0) then return false end
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local root=character and character:FindFirstChild("HumanoidRootPart")
 return humanoid~=nil and humanoid.Health>0 and root~=nil and root:IsA("BasePart")
end

local function findTarget(origin:Vector3)
 local nearest:Player?=nil
 local bestDistance=Config.Dinosaur.AcquisitionRange
 for _,player in Players:GetPlayers() do
  if validTarget(player) then
   local character=player.Character
   local root=character and character:FindFirstChild("HumanoidRootPart")
   if root and root:IsA("BasePart") then
    local distance=(root.Position-origin).Magnitude
    if distance<bestDistance then nearest=player; bestDistance=distance end
   end
  end
 end
 return nearest,bestDistance
end

local function playRoar(model:Model)
 local sound=model:FindFirstChild("DinoRoar",true)
 if sound and sound:IsA("Sound") and not sound.IsPlaying then
  sound:Play()
 end
end

local function followTarget(model:Model,humanoid:Humanoid,root:BasePart,target:Player)
 local character=target.Character
 local targetRoot=character and character:FindFirstChild("HumanoidRootPart")
 if not targetRoot or not targetRoot:IsA("BasePart") then return end

 humanoid.WalkSpeed=Config.Dinosaur.ChaseSpeed
 model:SetAttribute("DinosaurState","Hunting")
 playRoar(model)

 local path=PathfindingService:CreatePath({
  AgentRadius=3,
  AgentHeight=8,
  AgentCanJump=true,
  WaypointSpacing=8,
 })
 local ok=pcall(function()
  path:ComputeAsync(root.Position,targetRoot.Position)
 end)

 if ok and path.Status==Enum.PathStatus.Success then
  local waypoints=path:GetWaypoints()
  for index=2,math.min(#waypoints,5) do
   if not model.Parent or humanoid.Health<=0 or not validTarget(target) then break end
   local point=waypoints[index]
   if point.Action==Enum.PathWaypointAction.Jump then humanoid.Jump=true end
   humanoid:MoveTo(point.Position)
   task.wait(0.65)
   local currentCharacter=target.Character
   local currentRoot=currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
   if currentRoot and currentRoot:IsA("BasePart")
    and (currentRoot.Position-root.Position).Magnitude<=Config.Dinosaur.AttackRange then
    break
   end
  end
 else
  humanoid:MoveTo(targetRoot.Position)
  task.wait(0.8)
 end
end

local function patrol(model:Model,humanoid:Humanoid,home:Vector3)
 humanoid.WalkSpeed=Config.Dinosaur.WalkSpeed
 model:SetAttribute("DinosaurState","Patrolling")
 local angle=math.random()*math.pi*2
 local distance=math.random(8,Config.Dinosaur.PatrolRadius)
 local destination=home+Vector3.new(math.cos(angle)*distance,0,math.sin(angle)*distance)
 humanoid:MoveTo(destination)
 task.wait(Config.Dinosaur.ThinkSeconds*2)
end

local function runAI(model:Model)
 if active[model] then return end
 local humanoid,root=getRig(model)
 if not humanoid or not root then
  warn("[ISLA VIVA] Dinosaur model missing Humanoid or HumanoidRootPart:",model:GetFullName())
  return
 end

 active[model]=true
 local home=root.Position
 local lastAttack=0
 local previousState=""

 task.spawn(function()
  while model.Parent and humanoid.Parent and humanoid.Health>0 do
   local target,distance=findTarget(root.Position)
   if target then
    local character=target.Character
    local targetHumanoid=character and character:FindFirstChildOfClass("Humanoid")
    local targetRoot=character and character:FindFirstChild("HumanoidRootPart")

    if distance<=Config.Dinosaur.AttackRange and targetHumanoid and targetRoot then
     humanoid:MoveTo(root.Position)
     model:SetAttribute("DinosaurState","Attacking")
     if os.clock()-lastAttack>=Config.Dinosaur.AttackCooldown then
      lastAttack=os.clock()
      Survival.ApplyDamage(target,Config.Dinosaur.Damage,"Dinosaur")
     end
     task.wait(0.35)
    else
     if previousState~="Hunting" then playRoar(model) end
     previousState="Hunting"
     followTarget(model,humanoid,root,target)
    end
   else
    previousState="Patrolling"
    patrol(model,humanoid,home)
   end
   task.wait(Config.Dinosaur.ThinkSeconds)
  end

  model:SetAttribute("DinosaurState","Inactive")
  active[model]=nil
 end)
end

function Service.Start()
 for _,instance in CollectionService:GetTagged("IslaVivaDinosaur") do
  if instance:IsA("Model") then runAI(instance) end
 end
 CollectionService:GetInstanceAddedSignal("IslaVivaDinosaur"):Connect(function(instance)
  if instance:IsA("Model") then task.defer(runAI,instance) end
 end)
 CollectionService:GetInstanceRemovedSignal("IslaVivaDinosaur"):Connect(function(instance)
  if instance:IsA("Model") then active[instance]=nil end
 end)
end

return Service