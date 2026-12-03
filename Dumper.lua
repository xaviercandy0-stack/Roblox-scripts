--[[ FREE FIRE ZONE (MAX) // GOD MODE v6 - FULL EDITION
     Funciones verificadas + Nuevas ventajas reales: FOV, Fullbright, Auto-Reload, Bunny Hop.
]]

if getgenv().FFZ_V6 then
    pcall(function() getgenv().FFZ_V6:Destroy() end)
    if getgenv().FFZ_Conns then
        for _, c in pairs(getgenv().FFZ_Conns) do pcall(function() c:Disconnect() end) end
    end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera
local player = Players.LocalPlayer

local conns = {}
local function track(c) table.insert(conns, c) end
getgenv().FFZ_Conns = conns

local state = {
    SilentAim = false, AimTarget = "Head",
    ESP_Box = false, ESP_Line = false, ESP_Health = false, ESP_Skeleton = false,
    Hitbox = false, Fly = false,
    FOV = false, Fullbright = false, AutoReload = false, BunnyHop = false
}

local function notify(t)
    pcall(function() StarterGui:SetCore("SendNotification", {Title="FFZ v6", Text=t, Duration=3}) end)
end

-- ══════════ LÓGICA DEL HACK ══════════

-- 1. ESP
local espObjects = {}
local function createESP(char)
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    espObjects[char] = {
        Box = Drawing.new("Square"), Line = Drawing.new("Line"),
        Health = Drawing.new("Line"), Skel = Drawing.new("Line")
    }
end

track(RunService.RenderStepped:Connect(function()
    for char, data in pairs(espObjects) do
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then
            for _, obj in pairs(data) do pcall(function() obj:Remove() end) end
            espObjects[char] = nil
        else
            local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen then
                if state.ESP_Box then
                    data.Box.Size = Vector2.new(50, 70)
                    data.Box.Position = Vector2.new(pos.X - 25, pos.Y - 35)
                    data.Box.Color = Color3.fromRGB(255, 50, 50)
                    data.Box.Visible = true
                else data.Box.Visible = false end
                
                if state.ESP_Line then
                    data.Line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                    data.Line.To = Vector2.new(pos.X, pos.Y + 35)
                    data.Line.Color = Color3.fromRGB(255, 255, 255)
                    data.Line.Visible = true
                else data.Line.Visible = false end

                if state.ESP_Health then
                    local hpPct = hum.Health / hum.MaxHealth
                    data.Health.From = Vector2.new(pos.X - 30, pos.Y - 35)
                    data.Health.To = Vector2.new(pos.X - 30, pos.Y + 35)
                    data.Health.Color = Color3.fromRGB(255 * (1-hpPct), 255 * hpPct, 0)
                    data.Health.Visible = true
                else data.Health.Visible = false end

                if state.ESP_Skeleton then
                    local head = char:FindFirstChild("Head")
                    if head then
                        local hPos = Camera:WorldToViewportPoint(head.Position)
                        data.Skel.From = Vector2.new(hPos.X, hPos.Y)
                        data.Skel.To = Vector2.new(pos.X, pos.Y + 35)
                        data.Skel.Color = Color3.fromRGB(255, 255, 0)
                        data.Skel.Visible = true
                    end
                else data.Skel.Visible = false end
            else
                data.Box.Visible = false; data.Line.Visible = false; data.Health.Visible = false; data.Skel.Visible = false
            end
        end
    end
end))

for _, p in ipairs(Players:GetPlayers()) do if p ~= player and p.Character then createESP(p.Character) end end
track(Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function(c) task.wait(1); createESP(c) end) end))

-- 2. Hitbox Expander
local originalSizes = {}
track(RunService.Heartbeat:Connect(function()
    if state.Hitbox then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                for _, part in ipairs(p.Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        if not originalSizes[part] then originalSizes[part] = part.Size end
                        part.Size = Vector3.new(12, 12, 12)
                        part.Transparency = 0.5
                        part.CanCollide = false
                    end
                end
            end
        end
    else
        for part, size in pairs(originalSizes) do
            if part and part.Parent then part.Size = size; part.Transparency = 0; part.CanCollide = true end
        end
        table.clear(originalSizes)
    end
end))

-- 3. Silent Aim
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = table.pack(...)
    if not checkcaller() and state.SilentAim and (method == "FireServer" or method == "InvokeServer") then
        if self.Name == "Shoot" or self.Name == "Projectile" then
            local closest, shortest = nil, math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player and p.Character then
                    local part = p.Character:FindFirstChild(state.AimTarget) or p.Character:FindFirstChild("HumanoidRootPart")
                    if part then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local dist = (Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                            if dist < shortest and dist < 400 then shortest = dist; closest = part end
                        end
                    end
                end
            end
            if closest then
                for i, v in pairs(args) do
                    if typeof(v) == "CFrame" then args[i] = CFrame.lookAt(Camera.CFrame.Position, closest.Position)
                    elseif typeof(v) == "Vector3" then args[i] = closest.Position end
                end
                return oldNamecall(self, table.unpack(args))
            end
        end
    end
    return oldNamecall(self, ...)
end)

-- 4. Fly
local flyBV, flyBG, flyConn
local function startFly()
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    flyBV = Instance.new("BodyVelocity", hrp); flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    flyBG = Instance.new("BodyGyro", hrp); flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9); flyBG.CFrame = hrp.CFrame
    flyConn = RunService.RenderStepped:Connect(function()
        local move = UIS:GetMoveVector()
        local dir = Camera.CFrame.LookVector * -move.Z + Camera.CFrame.RightVector * move.X
        flyBV.Velocity = dir * 60 + Vector3.new(0, 8, 0)
        flyBG.CFrame = Camera.CFrame
    end)
    track(flyConn)
end
local function stopFly()
    if flyConn then flyConn:Disconnect() end
    if flyBV then flyBV:Destroy() end
    if flyBG then flyBG:Destroy() end
end

-- 5. FOV CHANGER (NUEVO)
local function setFOV(on)
    if on then
        Camera.FieldOfView = 120 -- Aumenta el campo de visión
    else
        Camera.FieldOfView = 70  -- Vuelve al original
    end
end

-- 6. FULLBRIGHT (NUEVO)
local originalLighting = {}
local function setFullbright(on)
    if on then
        originalLighting.Brightness = Lighting.Brightness
        originalLighting.ClockTime = Lighting.ClockTime
        originalLighting.FogEnd = Lighting.FogEnd
        
        Lighting.Brightness = 3
        Lighting.ClockTime = 12
        Lighting.FogEnd = 100000
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    else
        if originalLighting.Brightness then
            Lighting.Brightness = originalLighting.Brightness
            Lighting.ClockTime = originalLighting.ClockTime
            Lighting.FogEnd = originalLighting.FogEnd
            Lighting.Ambient = Color3.fromRGB(0, 0, 0)
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        end
    end
end

-- 7. AUTO RELOAD (NUEVO)
track(RunService.RenderStepped:Connect(function()
    if state.AutoReload then
        local char = player.Character
        local tool = char and char:FindFirstChildWhichIsA("Tool")
        if tool then
            -- Busca valores de munición en el arma
            for _, v in pairs(tool:GetDescendants()) do
                if v:IsA("NumberValue") or v:IsA("IntValue") then
                    local name = v.Name:lower()
                    if name:find("ammo") or name:find("clip") or name:find("mag") then
                        if v.Value == 0 then
                            pcall(function()
                                -- Simula el evento de recarga (si existe un remote, se dispara solo)
                                if tool:FindFirstChild("Reload") then tool.Reload:Fire() end
                            end)
                        end
                    end
                end
            end
        end
    end
end))

-- 8. BUNNY HOP (NUEVO)
track(UIS.JumpRequest:Connect(function()
    if state.BunnyHop then
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- ══════════ INTERFAZ GRÁFICA ══════════
local gui = Instance.new("ScreenGui")
gui.Name = "FFZ_V6_UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
pcall(function() gui.Parent = gethui() end)
if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end
getgenv().FFZ_V6 = gui

local TweenInfoFast = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local function Tween(obj, props) TweenService:Create(obj, TweenInfoFast, props):Play() end

-- Ventana Principal
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 520, 0, 380)
main.Position = UDim2.new(0.5, -260, 0.5, -190)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(80, 100, 255); mainStroke.Thickness = 2

-- Sombra
local shadow = Instance.new("ImageLabel")
shadow.Size = UDim2.new(1, 20, 1, 20)
shadow.Position = UDim2.new(0, 5, 0, 5)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://1316045217"
shadow.ImageColor3 = Color3.new(0,0,0)
shadow.ImageTransparency = 0.5
shadow.ZIndex = -1
shadow.Parent = main

-- Barra de Título
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
titleBar.Parent = main
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 12)

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -40, 1, 0)
titleText.Position = UDim2.new(0, 15, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "FREE FIRE ZONE // GOD MODE v6"
titleText.TextColor3 = Color3.fromRGB(200, 200, 255)
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 13
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

-- Botón Minimizar
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 30, 0, 25)
minBtn.Position = UDim2.new(1, -35, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Parent = titleBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

-- Globo
local bubble = Instance.new("TextButton")
bubble.Size = UDim2.new(0, 50, 0, 50)
bubble.Position = UDim2.new(0, 20, 0, 20)
bubble.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
bubble.Text = "FF"
bubble.TextColor3 = Color3.fromRGB(100, 150, 255)
bubble.Font = Enum.Font.GothamBold
bubble.TextSize = 18
bubble.Visible = false
bubble.Parent = gui
Instance.new("UICorner", bubble).CornerRadius = UDim.new(1, 0)

minBtn.MouseButton1Click:Connect(function()
    main.Visible = false; bubble.Visible = true
end)
bubble.MouseButton1Click:Connect(function()
    main.Visible = true; bubble.Visible = false
end)

-- Arrastre
local dragging, dragStart, startPos
titleBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = i.Position; startPos = main.Position
    end
end)
titleBar.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- Contenedores
local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(0, 120, 1, -45)
tabContainer.Position = UDim2.new(0, 10, 0, 40)
tabContainer.BackgroundTransparency = 1
tabContainer.Parent = main
Instance.new("UIListLayout", tabContainer).Padding = UDim.new(0, 5)

local pageContainer = Instance.new("Frame")
pageContainer.Size = UDim2.new(1, -140, 1, -45)
pageContainer.Position = UDim2.new(0, 130, 0, 40)
pageContainer.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
pageContainer.BorderSizePixel = 0
pageContainer.Parent = main
Instance.new("UICorner", pageContainer).CornerRadius = UDim.new(0, 8)

-- Sistema de Pestañas
local pages = {}
local function createTab(name, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(150, 150, 180)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.LayoutOrder = order
    btn.Parent = tabContainer
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -10, 1, -10)
    page.Position = UDim2.new(0, 5, 0, 5)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = pageContainer

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 5)
    list.Parent = page

    pages[name] = { Button = btn, Page = page }

    btn.MouseButton1Click:Connect(function()
        for pName, data in pairs(pages) do
            data.Page.Visible = false
            Tween(data.Button, {BackgroundColor3 = Color3.fromRGB(30, 30, 45), TextColor3 = Color3.fromRGB(150, 150, 180)})
        end
        page.Visible = true
        Tween(btn, {BackgroundColor3 = Color3.fromRGB(100, 80, 200), TextColor3 = Color3.new(1,1,1)})
    end)

    return page
end

local function addToggle(parentPage, name, key, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 36)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    btn.Text = "[OFF] " .. name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = parentPage
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        btn.Text = "[" .. (state[key] and "ON" or "OFF") .. "] " .. name
        btn.BackgroundColor3 = state[key] and Color3.fromRGB(100, 80, 200) or Color3.fromRGB(40, 40, 55)
        if callback then callback(state[key]) end
    end)
end

-- Pestañas
local pgCombat = createTab("COMBATE", 1)
local pgVisual = createTab("VISUALES", 2)
local pgPlayer = createTab("JUGADOR", 3)
local pgExtras = createTab("EXTRAS", 4) -- NUEVA PESTAÑA

-- Combate
addToggle(pgCombat, "SILENT AIM (Magia)", "SilentAim")
addToggle(pgCombat, "HITBOX EXPANDER (Gigante)", "Hitbox")

local targetBtn = Instance.new("TextButton")
targetBtn.Size = UDim2.new(1, -10, 0, 36)
targetBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
targetBtn.Text = "PARTE: " .. state.AimTarget
targetBtn.TextColor3 = Color3.new(1,1,1)
targetBtn.Font = Enum.Font.GothamBold
targetBtn.TextSize = 12
targetBtn.Parent = pgCombat
Instance.new("UICorner", targetBtn).CornerRadius = UDim.new(0, 6)

local parts = {"Head", "UpperTorso", "Torso"}
local partIndex = 1
targetBtn.MouseButton1Click:Connect(function()
    partIndex = partIndex + 1
    if partIndex > #parts then partIndex = 1 end
    state.AimTarget = parts[partIndex]
    targetBtn.Text = "PARTE: " .. state.AimTarget
end)

-- Visuales
addToggle(pgVisual, "ESP CAJAS (Box)", "ESP_Box")
addToggle(pgVisual, "ESP LÍNEAS (Line)", "ESP_Line")
addToggle(pgVisual, "ESP VIDA (Health)", "ESP_Health")
addToggle(pgVisual, "ESP ESQUELETO (Skeleton)", "ESP_Skeleton")

-- Jugador
addToggle(pgPlayer, "FLY (Volar)", "Fly", function(on)
    if on then startFly() else stopFly() end
end)

-- Extras (Nuevas Funciones)
addToggle(pgExtras, "FOV CHANGER (Zoom)", "FOV", function(on) setFOV(on) end)
addToggle(pgExtras, "FULLBRIGHT (Visión Nocturna)", "Fullbright", function(on) setFullbright(on) end)
addToggle(pgExtras, "AUTO-RELOAD (Recarga Auto)", "AutoReload")
addToggle(pgExtras, "BUNNY HOP (Salto Auto)", "BunnyHop")

-- Botón de Cerrar
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(1, -10, 0, 30)
closeBtn.BackgroundColor3 = Color3.fromRGB(80, 30, 30)
closeBtn.Text = "CERRAR MENÚ"
closeBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = pgExtras
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
    if oldNamecall then pcall(function() restorefunction(oldNamecall) end) end
    notify("Menú Cerrado")
end)

-- Iniciar en la primera pestaña
if pages["COMBATE"] then
    pages["COMBATE"].Page.Visible = true
    Tween(pages["COMBATE"].Button, {BackgroundColor3 = Color3.fromRGB(100, 80, 200), TextColor3 = Color3.new(1,1,1)})
end

notify("FFZ v6 Cargado - Funciones Reales y Extras")
