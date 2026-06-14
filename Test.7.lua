-- === Lumin Cheat | Минимальная стабильная версия ===

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Settings = {
    Aimbot = {Enabled = false, Mode = "Silent", FOV = 120, Smooth = 8, TeamCheck = true},
    ESP = {Enabled = true, Boxes = true, Names = true, Health = true, Tracers = true, Color = Color3.fromRGB(0, 255, 120)},
    FOVCircle = {Enabled = true, Color = Color3.fromRGB(255, 70, 70), Thickness = 2}
}

local ESPObjects = {}
local FOVCircle = Drawing.new("Circle")

-- FOV Circle
RunService.RenderStepped:Connect(function()
    FOVCircle.Visible = Settings.FOVCircle.Enabled and Settings.Aimbot.Enabled
    if FOVCircle.Visible then
        FOVCircle.Position = Camera.ViewportSize / 2
        FOVCircle.Radius = Settings.Aimbot.FOV
        FOVCircle.Color = Settings.FOVCircle.Color
        FOVCircle.Thickness = Settings.FOVCircle.Thickness
        FOVCircle.Transparency = 0.7
        FOVCircle.NumSides = 64
    end
end)

-- ESP
RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not plr.Character then continue end

        local char = plr.Character
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChild("Humanoid")

        if not root or not head then continue end

        if not ESPObjects[plr] then
            local box = Drawing.new("Square")
            box.Thickness = 2
            box.Filled = false
            box.Color = Settings.ESP.Color

            local name = Drawing.new("Text")
            name.Size = 14
            name.Center = true
            name.Outline = true
            name.Color = Color3.new(1,1,1)

            local health = Drawing.new("Text")
            health.Size = 13
            health.Center = true
            health.Outline = true
            health.Color = Color3.new(0,1,0)

            local tracer = Drawing.new("Line")
            tracer.Thickness = 1.5
            tracer.Color = Settings.ESP.Color

            ESPObjects[plr] = {Box=box, Name=name, Health=health, Tracer=tracer}
        end

        local esp = ESPObjects[plr]
        local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)
        local headPos = Camera:WorldToViewportPoint(head.Position)

        if onScreen then
            local r = Vector2.new(rootPos.X, rootPos.Y)
            local h = Vector2.new(headPos.X, headPos.Y)

            local height = (r.Y - h.Y) * 1.8
            local width = height * 0.55

            esp.Box.Size = Vector2.new(width, height)
            esp.Box.Position = Vector2.new(r.X - width/2, h.Y)
            esp.Box.Visible = Settings.ESP.Boxes

            esp.Name.Text = plr.Name
            esp.Name.Position = Vector2.new(r.X, h.Y - 20)
            esp.Name.Visible = Settings.ESP.Names

            if hum then
                esp.Health.Text = math.floor(hum.Health) .. "%"
                esp.Health.Position = Vector2.new(r.X + width/2 + 10, r.Y)
                esp.Health.Visible = Settings.ESP.Health
            end

            esp.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
            esp.Tracer.To = r
            esp.Tracer.Visible = Settings.ESP.Tracers
        else
            for _, obj in pairs(esp) do obj.Visible = false end
        end
    end
end)

-- Aimbot
local function GetClosest()
    local mouse = UserInputService:GetMouseLocation()
    local closest, dist = nil, Settings.Aimbot.FOV

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not plr.Character then continue end
        if Settings.Aimbot.TeamCheck and plr.Team == LocalPlayer.Team then continue end

        local head = plr.Character:FindFirstChild("Head")
        if not head then continue end

        local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
        if not onScreen then continue end

        local d = (mouse - Vector2.new(pos.X, pos.Y)).Magnitude
        if d < dist then
            dist = d
            closest = plr
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if not Settings.Aimbot.Enabled or Settings.Aimbot.Mode \~= "Mouse" then return end
    local target = GetClosest()
    if target and target.Character and target.Character.Head then
        local headPos = Camera:WorldToViewportPoint(target.Character.Head.Position)
        local delta = (Vector2.new(headPos.X, headPos.Y) - UserInputService:GetMouseLocation()) / Settings.Aimbot.Smooth
        mousemoverel(delta.X, delta.Y)
    end
end)

-- Silent (если не сработает — попробуй Mouse режим)
local mt = getrawmetatable(game)
local old = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local args = {...}
    if Settings.Aimbot.Enabled and Settings.Aimbot.Mode == "Silent" and getnamecallmethod() == "FireServer" then
        local n = self.Name:lower()
        if n:find("bullet") or n:find("shoot") or n:find("fire") or n:find("hit") then
            local t = GetClosest()
            if t and t.Character and t.Character.Head and args[1] and typeof(args[1]) == "Vector3" then
                args[1] = t.Character.Head.Position
            end
        end
    end
    return old(self, unpack(args))
end)
setreadonly(mt, true)

-- Меню
local sg = Instance.new("ScreenGui")
sg.ResetOnSpawn = false
sg.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 480)
frame.Position = UDim2.new(0.5, -180, 0.5, -240)
frame.BackgroundColor3 = Color3.fromRGB(20,20,22)
frame.Draggable = true
frame.Active = true
frame.Parent = sg

local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,40)
top.BackgroundColor3 = Color3.fromRGB(10,10,12)
top.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,1,0)
title.BackgroundTransparency = 1
title.Text = "   Lumin Cheat"
title.TextColor3 = Color3.fromRGB(120,255,140)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.new(0,30,0,30)
close.Position = UDim2.new(1,-35,0,5)
close.Text = "✕"
close.BackgroundColor3 = Color3.fromRGB(200,50,50)
close.TextColor3 = Color3.new(1,1,1)
close.Parent = top

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1,-20,1,-50)
scroll.Position = UDim2.new(0,10,0,45)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0,8)
list.Parent = scroll

local function addToggle(parent, text, tbl, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-20,0,40)
    b.Position = UDim2.new(0,10,0,0)
    b.BackgroundColor3 = Color3.fromRGB(35,35,40)
    b.Text = "   "..text..": "..(tbl[key] and "ON" or "OFF")
    b.TextColor3 = Color3.new(1,1,1)
    b.Parent = parent
    b.MouseButton1Click:Connect(function()
        tbl[key] = not tbl[key]
        b.Text = "   "..text..": "..(tbl[key] and "ON" or "OFF")
    end)
end

local aimSec = Instance.new("Frame")
aimSec.Size = UDim2.new(1,0,0,0)
aimSec.AutomaticSize = Enum.AutomaticSize.Y
aimSec.BackgroundColor3 = Color3.fromRGB(28,28,32)
aimSec.Parent = scroll
addToggle(aimSec, "Aimbot", Settings.Aimbot, "Enabled")
addToggle(aimSec, "FOV Circle", Settings.FOVCircle, "Enabled")

local espSec = Instance.new("Frame")
espSec.Size = UDim2.new(1,0,0,0)
espSec.AutomaticSize = Enum.AutomaticSize.Y
espSec.BackgroundColor3 = Color3.fromRGB(28,28,32)
espSec.Parent = scroll
addToggle(espSec, "ESP", Settings.ESP, "Enabled")
addToggle(espSec, "Boxes", Settings.ESP, "Boxes")
addToggle(espSec, "Names", Settings.ESP, "Names")
addToggle(espSec, "Health", Settings.ESP, "Health")
addToggle(espSec, "Tracers", Settings.ESP, "Tracers")

close.MouseButton1Click:Connect(function() frame.Visible = false end)

UserInputService.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Insert then
        frame.Visible = not frame.Visible
    end
end)

print("✅ Скрипт загружен! Нажми INSERT")
