--!strict
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local StateUpdate=ReplicatedStorage:WaitForChild("IslaVivaStateUpdate") :: RemoteEvent
local Notification=ReplicatedStorage:WaitForChild("IslaVivaNotification") :: RemoteEvent
local gui=Instance.new("ScreenGui"); gui.Name="IslaVivaHUD"; gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local frame=Instance.new("Frame"); frame.Name="SurvivalPanel"
frame.Size=UDim2.fromOffset(270,222); frame.Position=UDim2.new(0,14,0,14)
frame.BackgroundColor3=Color3.fromRGB(18,39,42); frame.BackgroundTransparency=.1
frame.BorderSizePixel=0; frame.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,13); corner.Parent=frame
local stroke=Instance.new("UIStroke"); stroke.Color=Color3.fromRGB(156,190,150); stroke.Transparency=.25; stroke.Parent=frame
local function label(name,text,y,height,size)
 local l=Instance.new("TextLabel"); l.Name=name; l.Size=UDim2.new(1,-22,0,height or 23)
 l.Position=UDim2.fromOffset(11,y); l.BackgroundTransparency=1
 l.Font=Enum.Font.GothamBold; l.TextSize=size or 13
 l.TextXAlignment=Enum.TextXAlignment.Left; l.TextYAlignment=Enum.TextYAlignment.Center
 l.TextColor3=Color3.fromRGB(242,238,215); l.TextWrapped=true; l.Text=text; l.Parent=frame
 return l
end
label("Title","ISLA VIVA  ·  JURÁSICO",8,24,14)
local health=label("Health","♥ Vida: --",39)
local hydration=label("Hydration","Agua: --",63)
local food=label("Food","Comida: --",87)
local energy=label("Energy","Energía: --",111)
local temperature=label("Temperature","Temperatura: --",135)
local objective=label("Objective","OBJETIVO: explorá la selva.",164,48,12)
objective.TextColor3=Color3.fromRGB(234,197,112); objective.TextYAlignment=Enum.TextYAlignment.Top
local notice=Instance.new("TextLabel"); notice.Name="Notification"
notice.Size=UDim2.new(.82,0,0,52); notice.Position=UDim2.new(.09,0,.78,0)
notice.BackgroundColor3=Color3.fromRGB(20,45,48); notice.BackgroundTransparency=.08
notice.TextColor3=Color3.fromRGB(246,241,220); notice.Font=Enum.Font.GothamSemibold
notice.TextSize=14; notice.TextWrapped=true; notice.Visible=false; notice.Parent=gui
local nc=Instance.new("UICorner"); nc.CornerRadius=UDim.new(0,11); nc.Parent=notice
StateUpdate.OnClientEvent:Connect(function(s)
 health.Text=string.format("♥ Vida: %d",math.floor(s.Health or 0))
 hydration.Text=string.format("Agua: %d",math.floor(s.Hydration or 0))
 food.Text=string.format("Comida: %d",math.floor(s.Food or 0))
 energy.Text=string.format("Energía: %d",math.floor(s.Energy or 0))
 temperature.Text=string.format("Temperatura: %d",math.floor(s.Temperature or 0))
 objective.Text=tostring(s.Objective or "Explorá la expedición.")
end)
Notification.OnClientEvent:Connect(function(message)
 notice.Text=tostring(message); notice.Visible=true
 task.delay(3.5,function() notice.Visible=false end)
end)