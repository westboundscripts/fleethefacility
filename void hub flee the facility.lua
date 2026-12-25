print("[CoconutHub] v1.4 FILE LOADED")
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua"))()

local Window = Library:CreateWindow({
    Title = "Coconut Hub v1.4",
    Footer = "Flee The Facility",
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
local FlyConn, NoclipConn

local function GetChar() return LocalPlayer.Character end
local function GetHRP() local c = GetChar() return c and c:FindFirstChild("HumanoidRootPart") end

local function GetCFrame(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj.CFrame end
    if obj:IsA("Model") then
        if obj.PrimaryPart then return obj.PrimaryPart.CFrame end
        local p = obj:FindFirstChildWhichIsA("BasePart", true)
        if p then return p.CFrame end
    end
    return nil
end

local function TeleportTo(cframe)
    if not cframe then return false end
    local char = GetChar()
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    pcall(function() char:PivotTo(cframe * CFrame.new(0, 3, 0)) end)
    pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
    return true
end

local function FindNearest(keyword)
    local hrp = GetHRP()
    if not hrp then return nil end
    local closest, dist = nil, math.huge
    for _, obj in pairs(Workspace:GetDescendants()) do
        if (obj:IsA("Model") or obj:IsA("BasePart"))
           and string.find(obj.Name:lower(), keyword:lower(), 1, true) then
            local cf = GetCFrame(obj)
            if cf then
                local d = (cf.Position - hrp.Position).Magnitude
                if d < dist then closest, dist = cf, d end
            end
        end
    end
    return closest
end

local function MakeHighlight(adornee, color)
    local h = Instance.new("Highlight")
    h.Adornee = adornee
    h.FillColor = color
    h.OutlineColor = Color3.fromRGB(255,255,255)
    h.FillTransparency = 0.5
    h.OutlineTransparency = 0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = Workspace
    return h
end

local function UpdateESP(key, adornee, color)
    if not adornee or not adornee.Parent then
        if ActiveESP[key] then ActiveESP[key]:Destroy() ActiveESP[key] = nil end
        return
    end
    if not ActiveESP[key] then
        ActiveESP[key] = MakeHighlight(adornee, color)
    else
        ActiveESP[key].Adornee = adornee
        ActiveESP[key].FillColor = color
    end
end

local function ClearESP(key)
    if ActiveESP[key] then ActiveESP[key]:Destroy() ActiveESP[key] = nil end
end

local function ClearAllESP()
    for _, v in pairs(ActiveESP) do if v then v:Destroy() end end
    ActiveESP = {}
end

-- TAB 1: MAIN
local MainTab = Window:AddTab("Main", "home")
local ML = MainTab:AddLeftGroupbox("Information")
ML:AddLabel("Coconut Hub v1.4")
ML:AddLabel("Toggle: RightControl")
ML:AddLabel("33+ Functions")
local MR = MainTab:AddRightGroupbox("Quick Actions")
MR:AddButton({ Text = "Teleport to Spawn", Func = function()
    local sp = Workspace:FindFirstChild("LobbySpawnPad") or Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
    if sp then TeleportTo(GetCFrame(sp)) end
end })
MR:AddButton({ Text = "Teleport to Nearest Computer", Func = function() TeleportTo(FindNearest("Computer")) end })

-- TAB 2: PLAYER
local PlayerTab = Window:AddTab("Player", "user")
local PL = PlayerTab:AddLeftGroupbox("Movement")
local SpeedT = PL:AddToggle("SpeedEnabled", { Text = "Speed Hack", Default = false })
local SpeedS = PL:AddSlider("SpeedSlider", { Text = "Walk Speed", Default = 16, Min = 0, Max = 200, Rounding = 1 })
SpeedT:OnChanged(function(s) if not s then local c = GetChar() if c and c:FindFirstChild("Humanoid") then c.Humanoid.WalkSpeed = 16 end end end)
SpeedS:OnChanged(function(v) if SpeedT:GetValue() then local c = GetChar() if c and c:FindFirstChild("Humanoid") then c.Humanoid.WalkSpeed = v end end end)

local JumpT = PL:AddToggle("JumpEnabled", { Text = "Jump Power", Default = false })
local JumpS = PL:AddSlider("JumpSlider", { Text = "Jump Power", Default = 50, Min = 0, Max = 300, Rounding = 1 })
JumpT:OnChanged(function(s) if not s then local c = GetChar() if c and c:FindFirstChild("Humanoid") then c.Humanoid.JumpPower = 50 end end end)
JumpS:OnChanged(function(v) if JumpT:GetValue() then local c = GetChar() if c and c:FindFirstChild("Humanoid") then c.Humanoid.JumpPower = v end end end)

local InfJump = PL:AddToggle("InfJump", { Text = "Infinite Jump", Default = false })
UserInputService.JumpRequest:Connect(function()
    if InfJump:GetValue() then local c = GetChar() if c and c:FindFirstChild("Humanoid") then c.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end end end
end)

local PR = PlayerTab:AddRightGroupbox("Utility")
local NoclipT = PR:AddToggle("Noclip", { Text = "Noclip", Default = false })
NoclipT:OnChanged(function(s)
    if s then
        NoclipConn = RunService.Stepped:Connect(function()
            local c = GetChar()
            if c then for _, p in pairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
        end)
    else
        if NoclipConn then NoclipConn:Disconnect() NoclipConn = nil end
        local c = GetChar()
        if c then for _, p in pairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end
end)

local FlyT = PR:AddToggle("Fly", { Text = "Fly", Default = false })
FlyT:OnChanged(function(s)
    if s then
        local hrp = GetHRP()
        if not hrp then return end
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5,1e5,1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        FlyConn = RunService.RenderStepped:Connect(function()
            local cam = Workspace.CurrentCamera
            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
            bv.Velocity = move * 50
        end)
    else
        if FlyConn then FlyConn:Disconnect() FlyConn = nil end
        local hrp = GetHRP()
        if hrp then local bv = hrp:FindFirstChildOfClass("BodyVelocity") if bv then bv:Destroy() end end
    end
end)

-- TAB 3: ESP
local ESPTab = Window:AddTab("ESP", "eye")
local EL = ESPTab:AddLeftGroupbox("Player & Beast")
local PlayerESP = EL:AddToggle("PlayerESP", { Text = "Player ESP", Default = false })
local BeastESP = EL:AddToggle("BeastESP", { Text = "Beast ESP", Default = false })
local ER = ESPTab:AddRightGroupbox("Objects")
local CompESP = ER:AddToggle("ComputerESP", { Text = "Computer ESP", Default = false })
local PodESP = ER:AddToggle("PodESP", { Text = "Freeze Pod ESP", Default = false })
local ExitESP = ER:AddToggle("ExitESP", { Text = "Exit ESP", Default = false })

RunService.Heartbeat:Connect(function()
    pcall(function()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if PlayerESP:GetValue() then UpdateESP(plr.Name.."_P", plr.Character, Color3.fromRGB(0,255,0)) else ClearESP(plr.Name.."_P") end
            end
            if plr.Character then
                local isB = plr.Character:FindFirstChild("BeastPowers") or plr.Character:FindFirstChild("Hammer")
                if BeastESP:GetValue() and isB then UpdateESP(plr.Name.."_B", plr.Character, Color3.fromRGB(255,0,0)) else ClearESP(plr.Name.."_B") end
            end
        end
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                local n = obj.Name:lower()
                if string.find(n, "computer", 1, true) then
                    if CompESP:GetValue() then UpdateESP(tostring(obj).."_C", obj, Color3.fromRGB(0,255,0)) else ClearESP(tostring(obj).."_C") end
                elseif string.find(n, "pod", 1, true) then
                    if PodESP:GetValue() then UpdateESP(tostring(obj).."_PD", obj, Color3.fromRGB(255,165,0)) else ClearESP(tostring(obj).."_PD") end
                elseif string.find(n, "exit", 1, true) then
                    if ExitESP:GetValue() then UpdateESP(tostring(obj).."_E", obj, Color3.fromRGB(0,255,255)) else ClearESP(tostring(obj).."_E") end
                end
            end
        end
    end)
end)

-- TAB 4: TELEPORT
local TpTab = Window:AddTab("Teleport", "map-pin")
local TL = TpTab:AddLeftGroupbox("Player Teleports")
TL:AddButton({ Text = "Teleport to Spawn", Func = function()
    local sp = Workspace:FindFirstChild("LobbySpawnPad") or Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
    if sp then TeleportTo(GetCFrame(sp)) end
end })
TL:AddButton({ Text = "Teleport to Nearest Computer", Func = function() TeleportTo(FindNearest("Computer")) end })
TL:AddButton({ Text = "Teleport to Nearest Exit", Func = function() TeleportTo(FindNearest("Exit")) end })

local TR = TpTab:AddRightGroupbox("Objectives & Map")
TR:AddButton({ Text = "Teleport to Nearest Pod", Func = function() TeleportTo(FindNearest("Pod")) end })
TR:AddButton({ Text = "Teleport to Beast", Func = function()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character and (plr.Character:FindFirstChild("BeastPowers") or plr.Character:FindFirstChild("Hammer")) then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then TeleportTo(hrp.CFrame) break end
        end
    end
end })
TR:AddButton({ Text = "Teleport to Map", Func = function()
    local t = FindNearest("Computer")
    if not t then local sp = Workspace:FindFirstChildWhichIsA("SpawnLocation", true) if sp then t = GetCFrame(sp) end end
    TeleportTo(t)
end })

-- TAB 5: RESCUE
local RTab = Window:AddTab("Rescue", "heart-handshake")
local RL = RTab:AddLeftGroupbox("Survivor Assistance")
local AutoBreak = RL:AddToggle("AutoBreakFree", { Text = "Auto Break Free", Default = false })
local AutoSkill = RL:AddToggle("AutoSkillcheck", { Text = "Auto Skillcheck", Default = false })
local AutoDoors = RL:AddToggle("AutoDoors", { Text = "Auto Doors", Default = false })
local RR = RTab:AddRightGroupbox("Rescue Actions")
RR:AddButton({ Text = "Break Free Now", Func = function()
    local pod = Workspace:FindFirstChild("PodTrigger") or Workspace:FindFirstChild("FreezePod")
    if pod then pcall(function() game:GetService("ReplicatedStorage").RemoteEvent:FireServer("Input", "Trigger", true, pod) end) end
end })
RR:AddButton({ Text = "Teleport to Frozen Teammate", Func = function()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            if plr.Character:FindFirstChild("FreezePod") or plr.Character:FindFirstChild("PodTrigger") then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then TeleportTo(hrp.CFrame) break end
            end
        end
    end
end })
RunService.Heartbeat:Connect(function()
    if AutoBreak:GetValue() then
        local pod = Workspace:FindFirstChild("PodTrigger") or Workspace:FindFirstChild("FreezePod")
        if pod then pcall(function() game:GetService("ReplicatedStorage").RemoteEvent:FireServer("Input", "Trigger", true, pod) end) end
    end
end)

-- TAB 6: BEAST
local BTab = Window:AddTab("Beast", "skull")
local BL = BTab:AddLeftGroupbox("Beast Utilities")
local BeastSpd = BL:AddToggle("BeastSpeed", { Text = "Beast Speed Boost", Default = false })
local BeastSpdS = BL:AddSlider("BeastSpdS", { Text = "Beast Walk Speed", Default = 32, Min = 16, Max = 200, Rounding = 1 })
BeastSpd:OnChanged(function(s) if not s then local c = GetChar() if c and c:FindFirstChild("Humanoid") then c.Humanoid.WalkSpeed = 16 end end end)
BeastSpdS:OnChanged(function(v)
    if BeastSpd:GetValue() then
        local c = GetChar()
        if c and c:FindFirstChild("Humanoid") and (c:FindFirstChild("BeastPowers") or c:FindFirstChild("Hammer")) then
            c.Humanoid.WalkSpeed = v
        end
    end
end)
local BR = BTab:AddRightGroupbox("Beast Actions")
BR:AddButton({ Text = "Teleport to Nearest Survivor", Func = function()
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
end })
BR:AddButton({ Text = "Teleport to Nearest Computer", Func = function() TeleportTo(FindNearest("Computer")) end })

-- TAB 7: SYSTEM
local STab = Window:AddTab("System", "settings")
local SL = STab:AddLeftGroupbox("Performance & Safety")
local AntiStun = SL:AddToggle("AntiStun", { Text = "Anti Stun", Default = false })
local NoSlow = SL:AddToggle("NoSlowdown", { Text = "No Slowdown", Default = false })
local SR = STab:AddRightGroupbox("Maintenance")
SR:AddButton({ Text = "Clear All ESP", Func = function() ClearAllESP() end })
SR:AddButton({ Text = "Unload Hub", Func = function()
    ClearAllESP()
    if FlyConn then FlyConn:Disconnect() end
    if NoclipConn then NoclipConn:Disconnect() end
    Window:Destroy()
end })

print("[CoconutHub] v1.4 initialized with 7 tabs")
Library:Notify("Coconut Hub v1.4 carregado (7 abas)", 5)
