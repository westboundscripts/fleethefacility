-- Coconut Hub for Flee The Facility (CORRIGIDO)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua"))()

local Window = Library:CreateWindow({
    Title = "Coconut Hub",
    Footer = "Flee The Facility | v1.1 (Fixed)",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Center = true,
    AutoShow = true,
    Resizable = true,
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- HELPER
-- ============================================================
local function IsThereChar()
    return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
end

local function GetHRP()
    if IsThereChar() then
        return LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    end
    return nil
end

local function CreateHighlight(adornee, color, transparency)
    local hl = Instance.new("Highlight")
    hl.Adornee = adornee
    hl.FillColor = color
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = transparency or 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = Workspace
    return hl
end

-- ============================================================
-- TAB: ESP (CORRIGIDO)
-- ============================================================
local ESPTab = Window:AddTab("ESP", "eye")

local ESPLeft = ESPTab:AddLeftGroupbox("Player & Beast ESP")
local PlayerESP = ESPLeft:AddToggle("PlayerESP", { Text = "Player ESP", Default = false })
local BeastESP = ESPLeft:AddToggle("BeastESP", { Text = "Beast ESP", Default = false })

local ESPRight = ESPTab:AddRightGroupbox("Object ESP")
local ComputerESP = ESPRight:AddToggle("ComputerESP", { Text = "Computer ESP", Default = false })
local PodESP = ESPRight:AddToggle("PodESP", { Text = "Freeze Pod ESP", Default = false })
local ExitESP = ESPRight:AddToggle("ExitESP", { Text = "Exit Door ESP", Default = false })

-- Armazena highlights por chave para evitar recriação infinita
local ActiveESP = {}

local function UpdateESP(key, adornee, color)
    if not adornee or not adornee.Parent then
        if ActiveESP[key] then
            ActiveESP[key]:Destroy()
            ActiveESP[key] = nil
        end
        return
    end
    if not ActiveESP[key] then
        ActiveESP[key] = CreateHighlight(adornee, color, 0.5)
    else
        ActiveESP[key].Adornee = adornee
        ActiveESP[key].FillColor = color
    end
end

local function ClearESP(key)
    if ActiveESP[key] then
        ActiveESP[key]:Destroy()
        ActiveESP[key] = nil
    end
end

RunService.Heartbeat:Connect(function()
    -- Player ESP
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local key = plr.Name .. "_P"
            if PlayerESP:GetValue() then
                UpdateESP(key, plr.Character, Color3.fromRGB(0, 255, 0))
            else
                ClearESP(key)
            end
        end
    end

    -- Beast ESP
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character then
            local isBeast = plr.Character:FindFirstChild("BeastPowers") or plr.Character:FindFirstChild("Hammer")
            local key = plr.Name .. "_B"
            if BeastESP:GetValue() and isBeast then
                UpdateESP(key, plr.Character, Color3.fromRGB(255, 0, 0))
            else
                ClearESP(key)
            end
        end
    end

    -- Computer ESP (nome correto: ComputerTable)
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "ComputerTable" and (obj:IsA("Model") or obj:IsA("BasePart")) then
            local key = tostring(obj) .. "_C"
            if ComputerESP:GetValue() then
                UpdateESP(key, obj, Color3.fromRGB(0, 255, 0))
            else
                ClearESP(key)
            end
        end
    end

    -- Freeze Pod ESP (nome correto: FreezePod)
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "FreezePod" then
            local key = tostring(obj) .. "_POD"
            if PodESP:GetValue() then
                UpdateESP(key, obj, Color3.fromRGB(255, 165, 0))
            else
                ClearESP(key)
            end
        end
    end

    -- Exit Door ESP (nome correto: ExitDoor)
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "ExitDoor" then
            local key = tostring(obj) .. "_EXIT"
            if ExitESP:GetValue() then
                UpdateESP(key, obj, Color3.fromRGB(0, 255, 255))
            else
                ClearESP(key)
            end
        end
    end
end)

-- ============================================================
-- TAB: TELEPORT (CORRIGIDO + Teleport to Map)
-- ============================================================
local TeleportTab = Window:AddTab("Teleport", "map-pin")

local TeleportLeft = TeleportTab:AddLeftGroupbox("Player Teleports")

TeleportLeft:AddButton({
    Text = "Teleport to Spawn",
    Func = function()
        if IsThereChar() and Workspace:FindFirstChild("LobbySpawnPad") then
            LocalPlayer.Character:PivotTo(Workspace.LobbySpawnPad.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

TeleportLeft:AddButton({
    Text = "Teleport to Nearest Computer",
    Func = function()
        if not IsThereChar() then return end
        local closest, dist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "ComputerTable" and obj:FindFirstChild("Hackable") then
                local d = (obj.Position - GetHRP().Position).Magnitude
                if d < dist then closest, dist = obj, d end
            end
        end
        if closest then
            LocalPlayer.Character:PivotTo(closest.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

TeleportLeft:AddButton({
    Text = "Teleport to Nearest Exit",
    Func = function()
        if not IsThereChar() then return end
        local closest, dist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "ExitDoor" then
                local d = (obj.Position - GetHRP().Position).Magnitude
                if d < dist then closest, dist = obj, d end
            end
        end
        if closest then
            LocalPlayer.Character:PivotTo(closest.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

local TeleportRight = TeleportTab:AddRightGroupbox("Objective & Map Teleports")

TeleportRight:AddButton({
    Text = "Teleport to Nearest Freeze Pod",
    Func = function()
        if not IsThereChar() then return end
        local closest, dist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "FreezePod" then
                local d = (obj.Position - GetHRP().Position).Magnitude
                if d < dist then closest, dist = obj, d end
            end
        end
        if closest then
            LocalPlayer.Character:PivotTo(closest.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

TeleportRight:AddButton({
    Text = "Teleport to Beast",
    Func = function()
        if not IsThereChar() then return end
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character and (plr.Character:FindFirstChild("BeastPowers") or plr.Character:FindFirstChild("Hammer")) then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    LocalPlayer.Character:PivotTo(hrp.CFrame * CFrame.new(0, 3, 0))
                    break
                end
            end
        end
    end,
})

-- NOVO: Teleport to Map (tenta ir para o mapa atual)
TeleportRight:AddButton({
    Text = "Teleport to Map",
    Func = function()
        if not IsThereChar() then return end
        local map = game.ReplicatedStorage:FindFirstChild("CurrentMap")
        if map and map.Value then
            -- Tenta encontrar um SpawnLocation dentro do mapa atual
            local spawn = map.Value:FindFirstChildWhichIsA("SpawnLocation", true)
            if spawn then
                LocalPlayer.Character:PivotTo(spawn.CFrame * CFrame.new(0, 3, 0))
                return
            end
            -- Se não houver spawn, teleporta para o primeiro ComputerTable do mapa
            for _, obj in pairs(map.Value:GetDescendants()) do
                if obj.Name == "ComputerTable" then
                    LocalPlayer.Character:PivotTo(obj.CFrame * CFrame.new(0, 3, 0))
                    return
                end
            end
        end
    end,
})

-- ============================================================
-- NOTIFICAÇÃO
-- ============================================================
Library:Notify("Coconut Hub v1.1 carregado! ESPs e Teleportes corrigidos.", 5)
