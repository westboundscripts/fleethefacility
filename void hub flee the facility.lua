-- Coconut Hub for Flee The Facility v1.2 (Full + Fixed)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua"))()

local Window = Library:CreateWindow({
    Title = "Coconut Hub",
    Footer = "Flee The Facility | v1.2",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Center = true,
    AutoShow = true,
    Resizable = true,
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local ActiveESP = {}
local FlyConnection, NoclipConnection

-- ============================================================
-- HELPERS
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

-- Retorna CFrame de um Model ou BasePart (evita erro de .Position em Model)
local function GetCFrame(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then
        return obj.CFrame
    elseif obj:IsA("Model") then
        if obj.PrimaryPart then
            return obj.PrimaryPart.CFrame
        else
            local part = obj:FindFirstChildWhichIsA("BasePart", true)
            if part then return part.CFrame end
        end
    end
    return nil
end

-- Teleporta o personagem de forma segura
local function TeleportTo(cframe)
    if not cframe then return end
    local hrp = GetHRP()
    if hrp then
        hrp.CFrame = cframe * CFrame.new(0, 3, 0)
        hrp.Velocity = Vector3.zero
    end
end

-- Busca o objeto mais próximo por palavra-chave no nome
local function FindNearestByKeyword(keyword)
    local hrp = GetHRP()
    if not hrp then return nil end
    local closest, dist = nil, math.huge
    for _, obj in pairs(Workspace:GetDescendants()) do
        if (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(obj.Name:lower(), keyword:lower()) then
            local cf = GetCFrame(obj)
            if cf then
                local d = (cf.Position - hrp.Position).Magnitude
                if d < dist then
                    closest, dist = cf, d
                end
            end
        end
    end
    return closest
end

local function CreateHighlight(adornee, color)
    local hl = Instance.new("Highlight")
    hl.Adornee = adornee
    hl.FillColor = color
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = Workspace
    return hl
end

local function UpdateESP(key, adornee, color)
    if not adornee or not adornee.Parent then
        if ActiveESP[key] then ActiveESP[key]:Destroy() ActiveESP[key] = nil end
        return
    end
    if not ActiveESP[key] then
        ActiveESP[key] = CreateHighlight(adornee, color)
    else
        ActiveESP[key].Adornee = adornee
        ActiveESP[key].FillColor = color
    end
end

local function ClearESP(key)
    if ActiveESP[key] then ActiveESP[key]:Destroy() ActiveESP[key] = nil end
end

local function ClearAllESP()
    for k, v in pairs(ActiveESP) do
        if v then v:Destroy() end
    end
    ActiveESP = {}
end

-- ============================================================
-- TAB: MAIN
-- ============================================================
local MainTab = Window:AddTab("Main", "home")
local MainLeft = MainTab:AddLeftGroupbox("Information")
MainLeft:AddLabel("Coconut Hub v1.2")
MainLeft:AddLabel("Toggle UI: RightControl")
MainLeft:AddLabel("25+ Functions")

local MainRight = MainTab:AddRightGroupbox("Quick Actions")
MainRight:AddButton({
    Text = "Teleport to Spawn",
    Func = function()
        local spawnPad = Workspace:FindFirstChild("LobbySpawnPad") or Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
        if spawnPad then TeleportTo(GetCFrame(spawnPad)) end
    end,
})
MainRight:AddButton({
    Text = "Teleport to Nearest Computer",
    Func = function() TeleportTo(FindNearestByKeyword("Computer")) end,
})

-- ============================================================
-- TAB: PLAYER
-- ============================================================
local PlayerTab = Window:AddTab("Player", "user")
local PlayerLeft = PlayerTab:AddLeftGroupbox("Movement")

local SpeedEnabled = PlayerLeft:AddToggle("SpeedEnabled", { Text = "Speed Hack", Default = false })
local SpeedSlider = PlayerLeft:AddSlider("SpeedSlider", { Text = "Walk Speed", Default = 16, Min = 0, Max = 200, Rounding = 1, Compact = true })

SpeedEnabled:OnChanged(function(s)
    if not s and IsThereChar() then LocalPlayer.Character.Humanoid.WalkSpeed = 16 end
end)
SpeedSlider:OnChanged(function(v)
    if SpeedEnabled:GetValue() and IsThereChar() then LocalPlayer.Character.Humanoid.WalkSpeed = v end
end)

local JumpEnabled = PlayerLeft:AddToggle("JumpEnabled", { Text = "Jump Power Hack", Default = false })
local JumpSlider = PlayerLeft:AddSlider("JumpSlider", { Text = "Jump Power", Default = 50, Min = 0, Max = 300, Rounding = 1, Compact = true })

JumpEnabled:OnChanged(function(s)
    if not s and IsThereChar() then LocalPlayer.Character.Humanoid.JumpPower = 50 end
end)
JumpSlider:OnChanged(function(v)
    if JumpEnabled:GetValue() and IsThereChar() then LocalPlayer.Character.Humanoid.JumpPower = v end
end)

local InfiniteJump = PlayerLeft:AddToggle("InfiniteJump", { Text = "Infinite Jump", Default = false })
UserInputService.JumpRequest:Connect(function()
    if InfiniteJump:GetValue() and IsThereChar() then
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

local PlayerRight = PlayerTab:AddRightGroupbox("Utility")
local NoclipToggle = PlayerRight:AddToggle("Noclip", { Text = "Noclip", Default = false })
NoclipToggle:OnChanged(function(s)
    if s then
        NoclipConnection = RunService.Stepped:Connect(function()
            if IsThereChar() then
                for _, p in pairs(LocalPlayer.Character:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
    else
        if NoclipConnection then NoclipConnection:Disconnect() NoclipConnection = nil end
        if IsThereChar() then
            for _, p in pairs(LocalPlayer.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end)

local FlyToggle = PlayerRight:AddToggle("Fly", { Text = "Fly", Default = false })
FlyToggle:OnChanged(function(s)
    if s and IsThereChar() then
        local hrp = GetHRP()
        if not hrp then return end
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        FlyConnection = RunService.RenderStepped:Connect(function()
            if not IsThereChar() then return end
            local cam = Workspace.CurrentCamera
            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
            bv.Velocity = move * 50
        end)
    else
        if FlyConnection then FlyConnection:Disconnect() FlyConnection = nil end
        local hrp = GetHRP()
        if hrp then
            local bv = hrp:FindFirstChildOfClass("BodyVelocity")
            if bv then bv:Destroy() end
        end
    end
end)

-- ============================================================
-- TAB: ESP
-- ============================================================
local ESPTab = Window:AddTab("ESP", "eye")
local ESPLeft = ESPTab:AddLeftGroupbox("Player & Beast ESP")
local PlayerESP = ESPLeft:AddToggle("PlayerESP", { Text = "Player ESP", Default = false })
local BeastESP = ESPLeft:AddToggle("BeastESP", { Text = "Beast ESP", Default = false })

local ESPRight = ESPTab:AddRightGroupbox("Object ESP")
local ComputerESP = ESPRight:AddToggle("ComputerESP", { Text = "Computer ESP", Default = false })
local PodESP = ESPRight:AddToggle("PodESP", { Text = "Freeze Pod ESP", Default = false })
local ExitESP = ESPRight:AddToggle("ExitESP", { Text = "Exit ESP", Default = false })

RunService.Heartbeat:Connect(function()
    pcall(function()
        -- Players
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local key = plr.Name .. "_P"
                if PlayerESP:GetValue() then
                    UpdateESP(key, plr.Character, Color3.fromRGB(0, 255, 0))
                else ClearESP(key) end
            end
        end
        -- Beast
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character then
                local isBeast = plr.Character:FindFirstChild("BeastPowers") or plr.Character:FindFirstChild("Hammer")
                local key = plr.Name .. "_B"
                if BeastESP:GetValue() and isBeast then
                    UpdateESP(key, plr.Character, Color3.fromRGB(255, 0, 0))
                else ClearESP(key) end
            end
        end
        -- Objects
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                local n = obj.Name:lower()
                if string.find(n, "computer") then
                    if ComputerESP:GetValue() then UpdateESP(tostring(obj).."_C", obj, Color3.fromRGB(0, 255, 0))
                    else ClearESP(tostring(obj).."_C") end
                elseif string.find(n, "pod") then
                    if PodESP:GetValue() then UpdateESP(tostring(obj).."_POD", obj, Color3.fromRGB(255, 165, 0))
                    else ClearESP(tostring(obj).."_POD") end
                elseif string.find(n, "exit") then
                    if ExitESP:GetValue() then UpdateESP(tostring(obj).."_EXIT", obj, Color3.fromRGB(0, 255, 255))
                    else ClearESP(tostring(obj).."_EXIT") end
                end
            end
        end
    end)
end)

-- ============================================================
-- TAB: TELEPORT
-- ============================================================
local TeleportTab = Window:AddTab("Teleport", "map-pin")
local TeleportLeft = TeleportTab:AddLeftGroupbox("Player Teleports")

TeleportLeft:AddButton({
    Text = "Teleport to Spawn",
    Func = function()
        local sp = Workspace:FindFirstChild("LobbySpawnPad") or Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
        if sp then TeleportTo(GetCFrame(sp)) end
    end,
})
TeleportLeft:AddButton({
    Text = "Teleport to Nearest Computer",
    Func = function() TeleportTo(FindNearestByKeyword("Computer")) end,
})
TeleportLeft:AddButton({
    Text = "Teleport to Nearest Exit",
    Func = function() TeleportTo(FindNearestByKeyword("Exit")) end,
})

local TeleportRight = TeleportTab:AddRightGroupbox("Objective & Map Teleports")
TeleportRight:AddButton({
    Text = "Teleport to Nearest Pod",
    Func = function() TeleportTo(FindNearestByKeyword("Pod")) end,
})
TeleportRight:AddButton({
    Text = "Teleport to Beast",
    Func = function()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character and (plr.Character:FindFirstChild("BeastPowers") or plr.Character:FindFirstChild("Hammer")) then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then TeleportTo(hrp.CFrame) break end
            end
        end
    end,
})
TeleportRight:AddButton({
    Text = "Teleport to Map",
    Func = function()
        -- Tenta achar spawn dentro do mapa ou primeiro computador
        local target = FindNearestByKeyword("Computer")
        if not target then
            local sp = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
            if sp then target = GetCFrame(sp) end
        end
        TeleportTo(target)
    end,
})

-- ============================================================
-- TAB: RESCUE
-- ============================================================
local RescueTab = Window:AddTab("Rescue", "heart-handshake")
local RescueLeft = RescueTab:AddLeftGroupbox("Survivor Assistance")

local AutoBreakFree = RescueLeft:AddToggle("AutoBreakFree", { Text = "Auto Break Free", Default = false })
local AutoSkillcheck = RescueLeft:AddToggle("AutoSkillcheck", { Text = "Auto Skillcheck", Default = false })
local AutoDoors = RescueLeft:AddToggle("AutoDoors", { Text = "Auto Doors", Default = false })

local RescueRight = RescueTab:AddRightGroupbox("Rescue Actions")
RescueRight:AddButton({
    Text = "Break Free Now",
    Func = function()
        if not IsThereChar() then return end
        local pod = Workspace:FindFirstChild("PodTrigger") or Workspace:FindFirstChild("FreezePod")
        if pod then
            pcall(function()
                game:GetService("ReplicatedStorage").RemoteEvent:FireServer("Input", "Trigger", true, pod)
            end)
        end
    end,
})
RescueRight:AddButton({
    Text = "Teleport to Frozen Teammate",
    Func = function()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if plr.Character:FindFirstChild("FreezePod") or plr.Character:FindFirstChild("PodTrigger") then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then TeleportTo(hrp.CFrame) break end
                end
            end
        end
    end,
})

RunService.Heartbeat:Connect(function()
    if AutoBreakFree:GetValue() and IsThereChar() then
        local pod = Workspace:FindFirstChild("PodTrigger") or Workspace:FindFirstChild("FreezePod")
        if pod then
            pcall(function()
                game:GetService("ReplicatedStorage").RemoteEvent:FireServer("Input", "Trigger", true, pod)
            end)
        end
    end
end)

-- ============================================================
-- TAB: BEAST
-- ============================================================
local BeastTab = Window:AddTab("Beast", "skull")
local BeastLeft = BeastTab:AddLeftGroupbox("Beast Utilities")
local BeastSpeed = BeastLeft:AddToggle("BeastSpeed", { Text = "Beast Speed Boost", Default = false })
local BeastSpeedSlider = BeastLeft:AddSlider("BeastSpeedSlider", { Text = "Beast Walk Speed", Default = 32, Min = 16, Max = 200, Rounding = 1 })

BeastSpeed:OnChanged(function(s)
    if not s and IsThereChar() then LocalPlayer.Character.Humanoid.WalkSpeed = 16 end
end)
BeastSpeedSlider:OnChanged(function(v)
    if BeastSpeed:GetValue() and IsThereChar() then
        if LocalPlayer.Character:FindFirstChild("BeastPowers") or LocalPlayer.Character:FindFirstChild("Hammer") then
            LocalPlayer.Character.Humanoid.WalkSpeed = v
        end
    end
end)

local BeastRight = BeastTab:AddRightGroupbox("Beast Actions")
BeastRight:AddButton({
    Text = "Teleport to Nearest Survivor",
    Func = function()
        local hrp = GetHRP()
        if not hrp then return end
        local closest, dist = nil, math.huge
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local phrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if phrp and not (plr.Character:FindFirstChild("BeastPowers") or plr.Character:FindFirstChild("Hammer")) then
                    local d = (phrp.Position - hrp.Position).Magnitude
                    if d < dist then closest, dist = phrp.CFrame, d end
                end
            end
        end
        TeleportTo(closest)
    end,
})
BeastRight:AddButton({
    Text = "Teleport to Nearest Computer",
    Func = function() TeleportTo(FindNearestByKeyword("Computer")) end,
})

-- ============================================================
-- TAB: SYSTEM
-- ============================================================
local SystemTab = Window:AddTab("System", "settings")
local SystemLeft = SystemTab:AddLeftGroupbox("Performance & Safety")
local AntiStun = SystemLeft:AddToggle("AntiStun", { Text = "Anti Stun", Default = false })
local NoSlowdown = SystemLeft:AddToggle("NoSlowdown", { Text = "No Slowdown", Default = false })

local SystemRight = SystemTab:AddRightGroupbox("Maintenance")
SystemRight:AddButton({
    Text = "Clear All ESP",
    Func = function() ClearAllESP() end,
})
SystemRight:AddButton({
    Text = "Unload Coconut Hub",
    Func = function()
        ClearAllESP()
        if FlyConnection then FlyConnection:Disconnect() end
        if NoclipConnection then NoclipConnection:Disconnect() end
        Window:Destroy()
    end,
})

Library:Notify("Coconut Hub v1.2 carregado! Todas as abas restauradas.", 5)
