--!strict
-- Primera expedición jurásica: entorno de prototipo y puntos interactivos.
-- Los modelos de alta fidelidad se importarán como assets finales en Studio.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Service = {}
local worldStartedAt = os.clock()
local clockStarted = false

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?)
    local p = Instance.new("Part")
    p.Name = name; p.Size = size; p.CFrame = cf
    p.Color = color; p.Material = material; p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
    p.CastShadow = true
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local function prompt(target: BasePart, action: string, actionText: string, objectText: string, hold: number?)
    local p = Instance.new("ProximityPrompt")
    p.Name = action .. "Prompt"; p.ActionText = actionText; p.ObjectText = objectText
    p.KeyboardKeyCode = Enum.KeyCode.E; p.GamepadKeyCode = Enum.KeyCode.ButtonX
    p.HoldDuration = hold or 0.8; p.MaxActivationDistance = 12
    p.RequiresLineOfSight = false; p.ClickablePrompt = true
    p:SetAttribute("IslaVivaAction", action)
    p.Parent = target
    return p
end

local function tree(parent: Instance, pos: Vector3, height: number, seed: number)
    local rng = Random.new(seed)
    part(parent, "TroncoDeSelva", Vector3.new(height,height*.12,height*.12),
        CFrame.new(pos + Vector3.new(0,height/2,0)) * CFrame.Angles(0,0,math.pi/2),
        Color3.fromRGB(91,62,40), Enum.Material.Wood, Enum.PartType.Cylinder)
    for i=1,4 do
        local a = i*math.pi/2 + rng:NextNumber(-.3,.3)
        local crown = part(parent, "CopaDeArbol", Vector3.new(height*.42,height*.34,height*.42),
            CFrame.new(pos + Vector3.new(math.cos(a)*height*.15,height*.78,math.sin(a)*height*.15)),
            i%2==0 and Color3.fromRGB(81,127,63) or Color3.fromRGB(47,91,54),
            Enum.Material.Grass, Enum.PartType.Ball)
        crown.CanCollide = false
    end
end

local function makeStation(root: Instance)
    local f=Instance.new("Folder"); f.Name="EstacionDelTiempo"; f.Parent=root
    part(f,"PlataformaTemporal",Vector3.new(4,68,68),CFrame.new(-155,2,-175)*CFrame.Angles(0,0,math.pi/2),
        Color3.fromRGB(43,60,67),Enum.Material.Metal,Enum.PartType.Cylinder)
    part(f,"AnilloDeEnergia",Vector3.new(1,72,72),CFrame.new(-155,4.2,-175)*CFrame.Angles(0,0,math.pi/2),
        Color3.fromRGB(65,211,214),Enum.Material.Neon,Enum.PartType.Cylinder)
    part(f,"PortalIzquierdo",Vector3.new(5,32,5),CFrame.new(-176,20,-175),
        Color3.fromRGB(61,88,100),Enum.Material.Metal)
    part(f,"PortalDerecho",Vector3.new(5,32,5),CFrame.new(-134,20,-175),
        Color3.fromRGB(61,88,100),Enum.Material.Metal)
    part(f,"PortalSuperior",Vector3.new(47,5,5),CFrame.new(-155,38,-175),
        Color3.fromRGB(61,88,100),Enum.Material.Metal)
    part(f,"EnergiaDelPortal",Vector3.new(31,25,.6),CFrame.new(-155,20,-172),
        Color3.fromRGB(47,193,211),Enum.Material.Neon)
    local console=part(f,"ConsolaDeExpedicion",Vector3.new(8,5,3),CFrame.new(-155,6,-215),
        Color3.fromRGB(27,45,52),Enum.Material.Metal)
    part(f,"PanelDeLaConsola",Vector3.new(6,.3,.25),CFrame.new(-155,8.7,-213.4),
        Color3.fromRGB(65,220,220),Enum.Material.Neon)
    prompt(console,"JoinExpedition","Iniciar expedición","Estación del Tiempo",1)
    local spawn=Instance.new("SpawnLocation")
    spawn.Name="SpawnEstacion"; spawn.Size=Vector3.new(10,1,10)
    spawn.CFrame=CFrame.new(-155,5,-190); spawn.Anchored=true
    spawn.Neutral=true; spawn.Transparency=1; spawn.CanCollide=false
    spawn.Duration=0; spawn.Parent=f
end

local function makeCamp(root: Instance)
    local f=Instance.new("Folder"); f.Name="CampamentoRival"; f.Parent=root
    part(f,"Fogon",Vector3.new(1,7,7),CFrame.new(165,.5,65)*CFrame.Angles(0,0,math.pi/2),
        Color3.fromRGB(81,65,52),Enum.Material.Slate,Enum.PartType.Cylinder)
    local ember=part(f,"Brasas",Vector3.new(2,2.5,2),CFrame.new(165,2,65),
        Color3.fromRGB(255,124,48),Enum.Material.Neon,Enum.PartType.Ball)
    ember.CanCollide=false
    local fire=Instance.new("Fire"); fire.Size=4; fire.Heat=6; fire.Parent=ember
    local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,143,76)
    light.Range=22; light.Brightness=1.5; light.Parent=ember
    for i=1,2 do
        local x=165+(i==1 and -18 or 18)
        part(f,"RefugioDeLona",Vector3.new(15,8,12),CFrame.new(x,4,78),
            Color3.fromRGB(153,111,70),Enum.Material.Fabric)
        part(f,"EntradaDelRefugio",Vector3.new(5,5,.5),CFrame.new(x,2.8,71),
            Color3.fromRGB(80,58,42),Enum.Material.Fabric)
        local shelter=part(f,"ZonaRefugio",Vector3.new(22,12,20),CFrame.new(x,5,78),
            Color3.fromRGB(80,140,100),Enum.Material.ForceField)
        shelter.Transparency=1; shelter.CanCollide=false; shelter.CanTouch=false
        shelter.CastShadow=false
    end
    for i=1,5 do
        part(f,"CajaDeProvisiones",Vector3.new(4,3,4),CFrame.new(175+(i%2)*5,1.5,55+i*3),
            Color3.fromRGB(112,78,46),Enum.Material.WoodPlanks)
    end
end

local function makeRuins(root: Instance)
    local f=Instance.new("Folder"); f.Name="RuinasJurassicas"; f.Parent=root
    local x,z=170,225
    part(f,"PlataformaDeTemplo",Vector3.new(76,2,58),CFrame.new(x,1,z),
        Color3.fromRGB(132,120,91),Enum.Material.Sandstone)
    for i=1,6 do
        local px=x-27+((i-1)%3)*27
        local pz=z-18+math.floor((i-1)/3)*36
        part(f,"ColumnaAntigua",Vector3.new(18,5,5),CFrame.new(px,10,pz)*CFrame.Angles(0,0,math.pi/2),
            Color3.fromRGB(143,131,99),Enum.Material.Sandstone,Enum.PartType.Cylinder)
        part(f,"Capitel",Vector3.new(7,2,7),CFrame.new(px,20,pz),
            Color3.fromRGB(163,147,109),Enum.Material.Sandstone)
    end
    local tablet=part(f,"EstelaConInscripciones",Vector3.new(7,10,2),
        CFrame.new(x-12,6,z+2)*CFrame.Angles(0,math.rad(12),0),
        Color3.fromRGB(79,101,88),Enum.Material.Slate)
    for i=1,4 do
        part(f,"Jeroglifico",Vector3.new(.45,1,.3),tablet.CFrame*CFrame.new(-1.7+i*.9,1.5-(i%2),-1),
            Color3.fromRGB(239,193,81),Enum.Material.Neon)
    end
    prompt(tablet,"FindAncientKey","Examinar y recoger la llave","Estela antigua",1.2)
    local chest=part(f,"CofreDelMillonario",Vector3.new(9,5,6),CFrame.new(x+11,4.5,z+5),
        Color3.fromRGB(90,56,31),Enum.Material.WoodPlanks)
    part(f,"BandaDorada",Vector3.new(9.2,.6,.6),chest.CFrame*CFrame.new(0,.5,-3.2),
        Color3.fromRGB(235,185,70),Enum.Material.Metal)
    part(f,"Cerradura",Vector3.new(1.5,1.7,.6),chest.CFrame*CFrame.new(0,0,-3.3),
        Color3.fromRGB(235,185,70),Enum.Material.Metal)
    prompt(chest,"OpenTreasureChest","Abrir cofre","Tesoro de la expedición",1.6)
end

local function makeExtraction(root: Instance)
    local f=Instance.new("Folder"); f.Name="PortalDeExtraccion"; f.Parent=root
    local base=part(f,"PlataformaDeExtraccion",Vector3.new(3,32,32),CFrame.new(-85,1.5,265)*CFrame.Angles(0,0,math.pi/2),
        Color3.fromRGB(46,62,67),Enum.Material.Metal,Enum.PartType.Cylinder)
    part(f,"ArcoIzquierdo",Vector3.new(3,22,3),CFrame.new(-96,13,265),
        Color3.fromRGB(65,215,218),Enum.Material.Neon)
    part(f,"ArcoDerecho",Vector3.new(3,22,3),CFrame.new(-74,13,265),
        Color3.fromRGB(65,215,218),Enum.Material.Neon)
    part(f,"ArcoSuperior",Vector3.new(25,3,3),CFrame.new(-85,24,265),
        Color3.fromRGB(65,215,218),Enum.Material.Neon)
    prompt(base,"ExtractTreasure","Asegurar el tesoro y escapar","Portal de extracción",1.5)
end

function Service.Build(): Folder
    local old=Workspace:FindFirstChild("ISLA_VIVA_JURASSIC")
    if old then old:Destroy() end
    local baseplate=Workspace:FindFirstChild("Baseplate")
    if baseplate and baseplate:IsA("BasePart") then baseplate:Destroy() end
    local root=Instance.new("Folder"); root.Name="ISLA_VIVA_JURASSIC"; root.Parent=Workspace

    local terrain=Workspace.Terrain
    terrain:FillBlock(CFrame.new(0,-14,0),Vector3.new(680,28,680),Enum.Material.Grass)
    terrain:FillBlock(CFrame.new(30,-3,0),Vector3.new(48,8,640),Enum.Material.Water)
    for _,v in {
        {Vector3.new(-270,28,-250),82},{Vector3.new(250,34,-260),96},
        {Vector3.new(-285,28,235),88},{Vector3.new(270,32,245),94},
        {Vector3.new(0,43,315),80},{Vector3.new(0,38,-315),76},
    } do
        terrain:FillBall(v[1],v[2],Enum.Material.Rock)
        terrain:FillBall(v[1]+Vector3.new(0,20,0),v[2]*.68,Enum.Material.Grass)
    end

    local bridge=Instance.new("Folder"); bridge.Name="PuenteDeExpedicion"; bridge.Parent=root
    part(bridge,"Tablero",Vector3.new(78,2.5,18),CFrame.new(30,5,-25),
        Color3.fromRGB(105,76,48),Enum.Material.WoodPlanks)
    for side=-1,1,2 do
        part(bridge,"Baranda",Vector3.new(78,3,1),CFrame.new(30,7.2,-25+side*8.5),
            Color3.fromRGB(87,64,43),Enum.Material.Wood)
    end

    makeStation(root); makeCamp(root); makeRuins(root); makeExtraction(root)

    local spring=part(root,"ManantialDeLaSelva",Vector3.new(2,13,13),CFrame.new(-205,1,90)*CFrame.Angles(0,0,math.pi/2),
        Color3.fromRGB(62,119,112),Enum.Material.Slate,Enum.PartType.Cylinder)
    local water=part(root,"AguaDelManantial",Vector3.new(.5,9,9),CFrame.new(-205,2.2,90)*CFrame.Angles(0,0,math.pi/2),
        Color3.fromRGB(69,178,190),Enum.Material.Glass,Enum.PartType.Cylinder)
    water.Transparency=.28; water.CanCollide=false
    prompt(spring,"CollectWater","Llenar una botella","Manantial",.8)

    local rng=Random.new(48261)
    local count,tries=0,0
    while count<38 and tries<240 do
        tries+=1
        local x,z=rng:NextNumber(-295,295),rng:NextNumber(-295,295)
        local p=Vector3.new(x,0,z)
        local nearStation=(p-Vector3.new(-155,0,-175)).Magnitude<68
        local nearCamp=(p-Vector3.new(165,0,65)).Magnitude<42
        local nearRuins=(p-Vector3.new(170,0,225)).Magnitude<48
        if not nearStation and not nearCamp and not nearRuins and math.abs(x-30)>31 then
            count+=1; tree(root,p,rng:NextNumber(25,42),count*37)
        end
    end
    for i=1,24 do
        local x,z=rng:NextNumber(-300,300),rng:NextNumber(-300,300)
        if math.abs(x-30)>45 then
            local s=rng:NextNumber(3,8)
            part(root,"RocaDeSelva",Vector3.new(s,s*.7,s*1.2),
                CFrame.new(x,s*.28,z)*CFrame.Angles(.1,rng:NextNumber(0,6),.2),
                Color3.fromRGB(86,91,76),Enum.Material.Slate,Enum.PartType.Ball)
        end
    end

    Lighting.Technology=Enum.Technology.Future
    Lighting.ClockTime=Config.Game.StartingGameHour; Lighting.Brightness=2; Lighting.GlobalShadows=true
    Lighting.OutdoorAmbient=Color3.fromRGB(110,124,111)
    local a=Lighting:FindFirstChild("IslaVivaAtmosphere") or Instance.new("Atmosphere")
    a.Name="IslaVivaAtmosphere"; a.Density=.28; a.Offset=.15
    a.Color=Color3.fromRGB(191,208,184); a.Decay=Color3.fromRGB(104,126,110)
    a.Glare=.18; a.Haze=1.4; a.Parent=Lighting
    local b=Lighting:FindFirstChild("IslaVivaBloom") or Instance.new("BloomEffect")
    b.Name="IslaVivaBloom"; b.Intensity=.22; b.Size=24; b.Threshold=1.1; b.Parent=Lighting
    local c=Lighting:FindFirstChild("IslaVivaColor") or Instance.new("ColorCorrectionEffect")
    c.Name="IslaVivaColor"; c.Brightness=.02; c.Contrast=.08; c.Saturation=.08
    c.TintColor=Color3.fromRGB(239,245,224); c.Parent=Lighting

    root:SetAttribute("WorldVersion","JurassicSlice-0.1")
    root:SetAttribute("Status","Escenario procedural inicial; assets finales pendientes")
    return root
end

function Service.IsSheltered(position:Vector3): boolean
    local world=Workspace:FindFirstChild("ISLA_VIVA_JURASSIC")
    local camp=world and world:FindFirstChild("CampamentoRival")
    if not camp then return false end
    for _,item in camp:GetChildren() do
        if item:IsA("BasePart") and item.Name=="ZonaRefugio" then
            local localPosition=item.CFrame:PointToObjectSpace(position)
            local half=item.Size*.5
            if math.abs(localPosition.X)<=half.X
                and math.abs(localPosition.Y)<=half.Y
                and math.abs(localPosition.Z)<=half.Z then
                return true
            end
        end
    end
    return false
end

function Service.GetGameHour(): number
    local elapsed=math.max(0,os.clock()-worldStartedAt)
    return (Config.Game.StartingGameHour + elapsed/Config.Game.RealSecondsPerGameHour)%24
end

function Service.UpdateLighting()
    Lighting.ClockTime=Service.GetGameHour()
end

function Service.StartClock()
    if clockStarted then return end
    clockStarted=true
    task.spawn(function()
        while clockStarted do
            Service.UpdateLighting()
            task.wait(5)
        end
    end)
end

function Service.GetTemperatureTarget(position:Vector3,gameHour:number): number
    local daylight=math.max(0,math.sin(((gameHour-6)/12)*math.pi))
    local target=44+daylight*28
    local altitudeCooling=math.clamp((position.Y-45)*.65,0,36)
    target-=altitudeCooling
    if math.abs(position.X-30)<=35 and math.abs(position.Z)<=300 then
        target-=5
    end
    if Service.IsSheltered(position) then
        target=50+(target-50)*.3
    end
    return math.clamp(target,0,100)
end

function Service.GetJungleSpawnCFrame(): CFrame
    return CFrame.new(-95,7,25)
end

function Service.GetStationSpawnCFrame(): CFrame
    return CFrame.new(-155,7,-190)
end

function Service.GetJoinConsolePosition(): Vector3
    return Vector3.new(-155,6,-215)
end

function Service.TeleportToJungle(player: Player, index: number?)
    local character=player.Character
    if not character then return false end
    character:PivotTo(Service.GetJungleSpawnCFrame()+Vector3.new(((index or 1)-1)*5,0,0))
    return true
end

function Service.TeleportToStation(player: Player)
    local character=player.Character
    if not character then return false end
    character:PivotTo(Service.GetStationSpawnCFrame())
    return true
end

return Service