--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local StateUpdate = ReplicatedStorage:WaitForChild("IslaVivaStateUpdate") :: RemoteEvent
local Notification = ReplicatedStorage:WaitForChild("IslaVivaNotification") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "IslaVivaHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Name = "SurvivalPanel"
frame.Size = UDim2.fromOffset(230, 166)
frame.Position = UDim2.new(0, 14, 0, 14)
frame.BackgroundColor3 = Color3.fromRGB(18, 45, 53)
frame.BackgroundTransparency = 0.12
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(142, 194, 168)
stroke.Transparency = 0.25
stroke.Parent = frame

local function makeLabel(name: string, text: string, y: number)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = UDim2.new(1, -20, 0, 24)
    label.Position = UDim2.fromOffset(10, y)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = Color3.fromRGB(246, 241, 220)
    label.Text = text
    label.Parent = frame
    return label
end

makeLabel("Title", "ISLA VIVA · SUPERVIVENCIA", 7)
local health = makeLabel("Health", "♥ Vida: --", 36)
local hydration = makeLabel("Hydration", "Agua: --", 61)
local food = makeLabel("Food", "Comida: --", 86)
local energy = makeLabel("Energy", "Energía: --", 111)
local temperature = makeLabel("Temperature", "Temperatura: --", 136)

local notice = Instance.new("TextLabel")
notice.Name = "Notification"
notice.Size = UDim2.new(0.8, 0, 0, 38)
notice.Position = UDim2.new(0.1, 0, 0.78, 0)
notice.BackgroundColor3 = Color3.fromRGB(20, 49, 55)
notice.BackgroundTransparency = 0.1
notice.TextColor3 = Color3.fromRGB(246, 241, 220)
notice.Font = Enum.Font.GothamSemibold
notice.TextSize = 14
notice.TextWrapped = true
notice.Visible = false
notice.Parent = gui

local noticeCorner = Instance.new("UICorner")
noticeCorner.CornerRadius = UDim.new(0, 10)
noticeCorner.Parent = notice

StateUpdate.OnClientEvent:Connect(function(state)
    health.Text = string.format("♥ Vida: %d", math.floor(state.Health or 0))
    hydration.Text = string.format("Agua: %d", math.floor(state.Hydration or 0))
    food.Text = string.format("Comida: %d", math.floor(state.Food or 0))
    energy.Text = string.format("Energía: %d", math.floor(state.Energy or 0))
    temperature.Text = string.format("Temperatura: %d", math.floor(state.Temperature or 0))
end)

Notification.OnClientEvent:Connect(function(message)
    notice.Text = tostring(message)
    notice.Visible = true
    task.delay(3, function()
        notice.Visible = false
    end)
end)