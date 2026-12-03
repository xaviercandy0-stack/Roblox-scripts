--[[ VISUAL DUMPER // FREE FIRE ZONE MAX
     Escanea Remotes, Módulos y Prompts. Muestra el texto en pantalla para copiar.
]]

if getgenv().FFZ_Dumper then getgenv().FFZ_Dumper:Destroy() end

local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "FFZ_Dumper"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
pcall(function() gui.Parent = gethui() end)
if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end
getgenv().FFZ_Dumper = gui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 350, 0, 500)
main.Position = UDim2.new(0.5, -175, 0.5, -250)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
title.Text = "DUMPER: COPIA Y PEGA EN EL CHAT"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = main
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

-- Caja de texto para leer y copiar
local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(1, -20, 1, -100)
textBox.Position = UDim2.new(0, 10, 0, 50)
textBox.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
textBox.TextColor3 = Color3.fromRGB(0, 255, 100)
textBox.Font = Enum.Font.Code
textBox.TextSize = 10
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.TextYAlignment = Enum.TextYAlignment.Top
textBox.TextWrapped = true
textBox.MultiLine = true
textBox.TextEditable = true -- Para que puedas seleccionar el texto
textBox.ClearTextOnFocus = false
textBox.Text = "Escaneando... espera."
textBox.Parent = main
Instance.new("UICorner", textBox).CornerRadius = UDim.new(0, 6)

-- Botón de Copiar (Usa setclipboard de Delta)
local copyBtn = Instance.new("TextButton")
copyBtn.Size = UDim2.new(0.5, -15, 0, 35)
copyBtn.Position = UDim2.new(0, 10, 1, -45)
copyBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
copyBtn.Text = "COPIAR TEXTO"
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 12
copyBtn.Parent = main
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 6)

copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(textBox.Text)
        copyBtn.Text = "¡COPIADO!"
        task.wait(2)
        copyBtn.Text = "COPIAR TEXTO"
    else
        copyBtn.Text = "Copia manual"
    end
end)

-- Botón de Cerrar
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.5, -15, 0, 35)
closeBtn.Position = UDim2.new(0.5, 5, 1, -45)
closeBtn.BackgroundColor3 = Color3.fromRGB(80, 30, 30)
closeBtn.Text = "CERRAR"
closeBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Función de escaneo
local function scanGame()
    local output = "════ [ 1. REMOTES EN REPLICATEDSTORAGE ] ════\n"
    local count = 0
    
    -- Buscar Remotes
    for _, v in ipairs(RS:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            count = count + 1
            output = output .. v.ClassName .. " | " .. v.Name .. " | " .. v.Parent.Name .. "\n"
        end
    end
    
    if count == 0 then
        output = output .. "(No se encontraron Remotes directos en ReplicatedStorage)\n"
    end

    -- Buscar Módulos (Para ver los sistemas del juego)
    output = output .. "\n════ [ 2. MODULE SCRIPTS ] ════\n"
    for _, v in ipairs(RS:GetDescendants()) do
        if v:IsA("ModuleScript") then
            output = output .. "Modulo: " .. v.Name .. "\n"
        end
    end

    -- Buscar Prompts (Por si las armas o cofres usan botones)
    output = output .. "\n════ [ 3. PROXIMITY PROMPTS ] ════\n"
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            output = output .. "Accion: [" .. v.ActionText .. "] | Objeto: [" .. v.ObjectText .. "]\n"
        end
    end

    -- Buscar Herramientas (Armas)
    output = output .. "\n════ [ 4. HERRAMIENTAS EN BACKPACK ] ════\n"
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, v in ipairs(bp:GetChildren()) do
            output = output .. "Arma/Herramienta: " .. v.Name .. " | " .. v.ClassName .. "\n"
        end
    end

    textBox.Text = output
end

-- Ejecutar escaneo al iniciar
task.spawn(function()
    task.wait(1)
    pcall(scanGame)
end)
