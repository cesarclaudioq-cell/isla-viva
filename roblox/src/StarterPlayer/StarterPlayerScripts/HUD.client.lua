--!strict
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local GuiService=game:GetService("GuiService")
local player=Players.LocalPlayer
local StateUpdate=ReplicatedStorage:WaitForChild("IslaVivaStateUpdate") :: RemoteEvent
local Notification=ReplicatedStorage:WaitForChild("IslaVivaNotification") :: RemoteEvent
local ActionRequest=ReplicatedStorage:WaitForChild("IslaVivaActionRequest") :: RemoteEvent
local AllianceInvite=ReplicatedStorage:WaitForChild("IslaVivaAllianceInvite") :: RemoteEvent

local gui=Instance.new("ScreenGui"); gui.Name="IslaVivaHUD"; gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")

local frame=Instance.new("Frame"); frame.Name="SurvivalPanel"
frame.Size=UDim2.fromOffset(270,385); frame.Position=UDim2.new(0,14,0,14)
frame.BackgroundColor3=Color3.fromRGB(18,39,42); frame.BackgroundTransparency=.1
frame.BorderSizePixel=0; frame.Parent=gui
local scale=Instance.new("UIScale"); scale.Parent=frame
local viewportConnection:RBXScriptConnection?=nil
local function fitHudToScreen()
 local camera=Workspace.CurrentCamera
 if not camera then return end
 local viewport=camera.ViewportSize
 local topLeft,bottomRight=GuiService:GetGuiInset()
 local availableHeight=viewport.Y-topLeft.Y-bottomRight.Y-28
 local availableWidth=viewport.X-topLeft.X-bottomRight.X-28
 local heightScale=math.max(220,availableHeight)/385
 local widthScale=math.max(220,availableWidth)/270
 scale.Scale=math.min(1,heightScale,widthScale)
end
local function hookCamera()
 if viewportConnection then viewportConnection:Disconnect(); viewportConnection=nil end
 local camera=Workspace.CurrentCamera
 if camera then
  viewportConnection=camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitHudToScreen)
  fitHudToScreen()
 end
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookCamera)
hookCamera()
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,13); corner.Parent=frame
local stroke=Instance.new("UIStroke"); stroke.Color=Color3.fromRGB(156,190,150); stroke.Transparency=.25; stroke.Parent=frame

local function label(parent:Instance,name:string,text:string,y:number,height:number?,size:number?)
 local l=Instance.new("TextLabel"); l.Name=name; l.Size=UDim2.new(1,-22,0,height or 23)
 l.Position=UDim2.fromOffset(11,y); l.BackgroundTransparency=1
 l.Font=Enum.Font.GothamBold; l.TextSize=size or 13
 l.TextXAlignment=Enum.TextXAlignment.Left; l.TextYAlignment=Enum.TextYAlignment.Center
 l.TextColor3=Color3.fromRGB(242,238,215); l.TextWrapped=true; l.Text=text; l.Parent=parent
 return l
end

local function button(parent:Instance,name:string,text:string,y:number)
 local b=Instance.new("TextButton"); b.Name=name; b.Text=text
 b.Size=UDim2.new(1,-22,0,29); b.Position=UDim2.fromOffset(11,y)
 b.BackgroundColor3=Color3.fromRGB(47,91,73); b.TextColor3=Color3.fromRGB(247,243,224)
 b.Font=Enum.Font.GothamBold; b.TextSize=12; b.AutoButtonColor=true
 b.BorderSizePixel=0; b.Parent=parent
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=b
 return b
end

local function compactButton(parent:Instance,name:string,text:string,x:number,y:number)
 local b=Instance.new("TextButton"); b.Name=name; b.Text=text
 b.Size=UDim2.fromOffset(121,29); b.Position=UDim2.fromOffset(x,y)
 b.BackgroundColor3=Color3.fromRGB(47,91,73); b.TextColor3=Color3.fromRGB(247,243,224)
 b.Font=Enum.Font.GothamBold; b.TextSize=10; b.AutoButtonColor=true
 b.BorderSizePixel=0; b.Parent=parent
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=b
 b.Visible=false
 return b
end

local title=label(frame,"Title","ISLA VIVA · JURÁSICO",8,24,11)
local health=label(frame,"Health","♥ Vida: --",39)
local hydration=label(frame,"Hydration","Agua: --",63)
local food=label(frame,"Food","Comida: --",87)
local energy=label(frame,"Energy","Energía: --",111)
local temperature=label(frame,"Temperature","Índice térmico: --",135)
local objective=label(frame,"Objective","OBJETIVO: explorá la selva.",164,42,12)
objective.TextColor3=Color3.fromRGB(234,197,112); objective.TextYAlignment=Enum.TextYAlignment.Top

local createAlliance=button(frame,"CreateAlliance","CREAR ALIANZA",211)
local inviteNearby=button(frame,"InviteNearby","INVITAR JUGADOR CERCANO",245)
local breakAlliance=button(frame,"BreakAlliance","ROMPER ALIANZA",279)
breakAlliance.BackgroundColor3=Color3.fromRGB(112,63,55)
breakAlliance.Visible=false

local useWater=compactButton(frame,"UseWater","USAR AGUA (0)",11,313)
local useRation=compactButton(frame,"UseRation","USAR RACIÓN (0)",138,313)
local useHealing=button(frame,"UseHealing","USAR CURACIÓN",347)
useHealing.Visible=false
local availableMedkits=0
local availableBandages=0

local notice=Instance.new("TextLabel"); notice.Name="Notification"
notice.Size=UDim2.new(.82,0,0,52); notice.Position=UDim2.new(.09,0,.78,0)
notice.BackgroundColor3=Color3.fromRGB(20,45,48); notice.BackgroundTransparency=.08
notice.TextColor3=Color3.fromRGB(246,241,220); notice.Font=Enum.Font.GothamSemibold
notice.TextSize=14; notice.TextWrapped=true; notice.Visible=false; notice.Parent=gui
local nc=Instance.new("UICorner"); nc.CornerRadius=UDim.new(0,11); nc.Parent=notice

local invitePanel=Instance.new("Frame"); invitePanel.Name="AllianceInvitation"
invitePanel.Size=UDim2.new(.84,0,0,136); invitePanel.AnchorPoint=Vector2.new(.5,.5)
invitePanel.Position=UDim2.new(.5,0,.5,0); invitePanel.BackgroundColor3=Color3.fromRGB(24,49,49)
invitePanel.Visible=false; invitePanel.Parent=gui
local ipc=Instance.new("UICorner"); ipc.CornerRadius=UDim.new(0,14); ipc.Parent=invitePanel
local ips=Instance.new("UIStroke"); ips.Color=Color3.fromRGB(205,171,103); ips.Thickness=2; ips.Parent=invitePanel
local inviteText=label(invitePanel,"InvitationText","INVITACIÓN DE ALIANZA",10,48,14)
inviteText.TextXAlignment=Enum.TextXAlignment.Center
local accept=button(invitePanel,"AcceptInvite","ACEPTAR",69)
accept.Size=UDim2.new(.44,0,0,32); accept.Position=UDim2.new(.04,0,0,80)
local decline=button(invitePanel,"DeclineInvite","RECHAZAR",69)
decline.Size=UDim2.new(.44,0,0,32); decline.Position=UDim2.new(.52,0,0,80)
decline.BackgroundColor3=Color3.fromRGB(92,61,53)

local function showNotice(message:string)
 notice.Text=message; notice.Visible=true
 task.delay(3.5,function() notice.Visible=false end)
end

createAlliance.Activated:Connect(function()
 ActionRequest:FireServer("CreateAlliance",{})
end)

inviteNearby.Activated:Connect(function()
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not root then showNotice("No se encontró tu personaje."); return end

 local nearest:Player?=nil
 local bestDistance=16
 for _,candidate in Players:GetPlayers() do
  if candidate~=player and candidate.Character then
   local otherRoot=candidate.Character:FindFirstChild("HumanoidRootPart")
   if otherRoot and otherRoot:IsA("BasePart") then
    local distance=(root.Position-otherRoot.Position).Magnitude
    if distance<bestDistance then bestDistance=distance; nearest=candidate end
   end
  end
 end
 if not nearest then
  showNotice("No hay otro participante cerca para invitar.")
  return
 end
 ActionRequest:FireServer("InviteAllianceMember",{TargetUserId=nearest.UserId})
end)

accept.Activated:Connect(function()
 ActionRequest:FireServer("AcceptAllianceInvite",{})
 invitePanel.Visible=false
end)
decline.Activated:Connect(function()
 ActionRequest:FireServer("DeclineAllianceInvite",{})
 invitePanel.Visible=false
end)

breakAlliance.Activated:Connect(function()
 ActionRequest:FireServer("LeaveAlliance",{})
end)

useWater.Activated:Connect(function()
 ActionRequest:FireServer("UseItem",{ItemId="water_bottle"})
end)
useRation.Activated:Connect(function()
 ActionRequest:FireServer("UseItem",{ItemId="trail_ration"})
end)
useHealing.Activated:Connect(function()
 local itemId=availableMedkits>0 and "field_medkit" or "bandage"
 ActionRequest:FireServer("UseItem",{ItemId=itemId})
end)

StateUpdate.OnClientEvent:Connect(function(s)
 title.Text=string.format("ISLA VIVA · %d pétalos · %d XP",math.floor(s.Petals or 0),math.floor(s.XP or 0))
 health.Text=string.format("♥ Vida: %d",math.floor(s.Health or 0))
 hydration.Text=string.format("Agua: %d",math.floor(s.Hydration or 0))
 food.Text=string.format("Comida: %d",math.floor(s.Food or 0))
 energy.Text=string.format("Energía: %d",math.floor(s.Energy or 0))
 local thermalIndex=math.floor(s.Temperature or 50)
 if thermalIndex>=88 then
  temperature.Text=string.format("Índice térmico: %d/100 · PELIGRO",thermalIndex)
  temperature.TextColor3=Color3.fromRGB(255,112,92)
 elseif thermalIndex>=62 then
  temperature.Text=string.format("Índice térmico: %d/100 · CALOR",thermalIndex)
  temperature.TextColor3=Color3.fromRGB(245,190,100)
 elseif thermalIndex<=12 then
  temperature.Text=string.format("Índice térmico: %d/100 · PELIGRO",thermalIndex)
  temperature.TextColor3=Color3.fromRGB(125,205,255)
 elseif thermalIndex<=18 then
  temperature.Text=string.format("Índice térmico: %d/100 · FRÍO",thermalIndex)
  temperature.TextColor3=Color3.fromRGB(160,215,245)
 else
  temperature.Text=string.format("Índice térmico: %d/100",thermalIndex)
  temperature.TextColor3=Color3.fromRGB(242,238,215)
 end
 if s.Status=="Downed" then
  objective.Text="¡ESTÁS DERRIBADO! Un compañero puede acercarse y ayudarte a levantarte."
  objective.TextColor3=Color3.fromRGB(255,170,120)
 else
  objective.Text=tostring(s.Objective or "Explorá la expedición.")
  objective.TextColor3=Color3.fromRGB(234,197,112)
 end
 local inventory=typeof(s.Inventory)=="table" and s.Inventory or {}
 local waterCount=math.max(0,math.floor(tonumber(inventory.water_bottle) or 0))
 local rationCount=math.max(0,math.floor(tonumber(inventory.trail_ration) or 0))
 local medkitCount=math.max(0,math.floor(tonumber(inventory.field_medkit) or 0))
 local bandageCount=math.max(0,math.floor(tonumber(inventory.bandage) or 0))
 availableMedkits=medkitCount
 availableBandages=bandageCount
 useWater.Visible=waterCount>0
 useWater.Text="USAR AGUA ("..tostring(waterCount)..")"
 useRation.Visible=rationCount>0
 useRation.Text="USAR RACIÓN ("..tostring(rationCount)..")"
 useHealing.Visible=medkitCount+bandageCount>0
 useHealing.Text=medkitCount>0
  and "USAR BOTIQUÍN ("..tostring(medkitCount)..")"
  or "USAR VENDA ("..tostring(bandageCount)..")"

 local hasAlliance=typeof(s.AllianceId)=="string" and s.AllianceId~=""
 createAlliance.Text=hasAlliance and "ALIANZA CREADA" or "CREAR ALIANZA"
 createAlliance.Active=not hasAlliance
 createAlliance.AutoButtonColor=not hasAlliance
 inviteNearby.Active=hasAlliance
 inviteNearby.AutoButtonColor=hasAlliance
 breakAlliance.Visible=hasAlliance
end)

Notification.OnClientEvent:Connect(function(message) showNotice(tostring(message)) end)
AllianceInvite.OnClientEvent:Connect(function(data)
 local fromName=typeof(data)=="table" and tostring(data.FromName or "Un participante") or "Un participante"
 inviteText.Text=fromName.." te invita a formar una alianza. ¿Aceptás?"
 invitePanel.Visible=true
 task.delay(32,function()
  if invitePanel.Visible then invitePanel.Visible=false end
 end)
end)
