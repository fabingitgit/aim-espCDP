-- CDP FPS - ESP + AimLock by ChatGPT
-- Feito para testes e uso autorizado no Roblox
-- Otimizado para executores como KRNL, Fluxus, Synapse, entre outros

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- CONFIGURAÇÕES
local aimKey = Enum.KeyCode.Q -- Tecla de ativação do AimLock
local fov = 120                -- Campo de visão para detectar inimigos
local aimPart = "Head"        -- Parte do corpo a mirar

-- UI minimalista
local espFolder = Instance.new("Folder", game.CoreGui)
espFolder.Name = "CDP_ESP"

-- Função de ESP
function createESP(player)
    if player == LocalPlayer then return end
    local box = Drawing.new("Text")
    box.Visible = false
    box.Center = true
    box.Outline = true
    box.Font = 2
    box.Size = 14
    box.Color = Color3.fromRGB(255, 0, 0)

    RunService.RenderStepped:Connect(function()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player:FindFirstChild("Team") then
            local pos, onscreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
            box.Visible = onscreen
            if onscreen then
                box.Position = Vector2.new(pos.X, pos.Y)
                box.Text = player.Name
            end
        else
            box.Visible = false
        end
    end)
end

-- Adiciona ESP para todos os jogadores
for _, p in pairs(Players:GetPlayers()) do
    createESP(p)
end
Players.PlayerAdded:Connect(createESP)

-- Função para buscar o inimigo mais próximo dentro do FOV
function getClosestTarget()
    local closestPlayer = nil
    local shortestDistance = math.huge

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(aimPart) then
            local screenPoint, visible = Camera:WorldToViewportPoint(player.Character[aimPart].Position)
            if visible then
                local dist = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(screenPoint.X, screenPoint.Y)).magnitude
                if dist < shortestDistance and dist <= fov then
                    closestPlayer = player
                    shortestDistance = dist
                end
            end
        end
    end
    return closestPlayer
end

-- Aimlock toggle
local aimEnabled = false
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == aimKey then
        aimEnabled = not aimEnabled
    end
end)

-- Loop para travar o mouse no inimigo
RunService.RenderStepped:Connect(function()
    if aimEnabled then
        local target = getClosestTarget()
        if target and target.Character and target.Character:FindFirstChild(aimPart) then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character[aimPart].Position)
        end
    end
end)
