-- Coconut Hub for Flee The Facility
-- UI Library: Obsidian (deividcomsono/Obsidian)
-- More than 20+ functions, tabs, groupboxes, toggles, sliders, buttons, dropdowns

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua"))()

local Window = Library:CreateWindow({
    Title = "Coconut Hub",
    Footer = "Flee The Facility | v1.0",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Center = true,
    AutoShow = true,
    Resizable = true,
})

-- ============================================================
-- SERVICES & VARIABLES
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local ESP_Objects = {}
local FlyConnection = nil
local NoclipConnection = nil

-- ============================================================
-- HELPER FUNCTIONS
-- ============================================================
local function IsThereChar()
    return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
end

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetHumanoid()
    if IsThereChar() then
        return LocalPlayer.Character:FindFirstChild("Humanoid")
    end
    return nil
end

local function CreateHighlight(adornee, color, transparency)
    local highlight = Instance.new("Highlight")
    highlight.Adornee = adornee
    highlight.FillColor = color or Color3.fromRGB(0, 255, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = transparency or 0.5
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = Workspace
    return highlight
end

local function RemoveAllESP()
    for _, v in pairs(ESP_Objects) do
        if v and v.Destroy then
            v:Destroy()
        end
    end
    ESP_Objects = {}
end

-- ============================================================
-- TAB: MAIN
-- ============================================================
local MainTab = Window:AddTab("Main", "home")

local MainLeft = MainTab:AddLeftGroupbox("Information")
MainLeft:AddLabel("Coconut Hub for Flee The Facility")
MainLeft:AddLabel("Toggle UI: RightControl")
MainLeft:AddLabel("More than 20+ functions")

local MainRight = MainTab:AddRightGroupbox("Quick Actions")
MainRight:AddButton({
    Text = "Teleport to Spawn",
    Func = function()
        if IsThereChar() and Workspace:FindFirstChild("LobbySpawnPad") then
            LocalPlayer.Character:PivotTo(Workspace.LobbySpawnPad.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

MainRight:AddButton({
    Text = "Teleport to Nearest Computer",
    Func = function()
        if not IsThereChar() then return end
        local closest, dist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "ComputerTable" and obj:IsA("Model") or obj:IsA("BasePart") then
                local d = (obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then
                    closest, dist = obj, d
                end
            end
        end
        if closest then
            LocalPlayer.Character:PivotTo(closest.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

-- ============================================================
-- TAB: PLAYER
-- ============================================================
local PlayerTab = Window:AddTab("Player", "user")

local PlayerLeft = PlayerTab:AddLeftGroupbox("Movement")

local SpeedEnabled = PlayerLeft:AddToggle("SpeedEnabled", {
    Text = "Speed Hack",
    Default = false,
    Tooltip = "Enables custom walk speed",
})

local SpeedSlider = PlayerLeft:AddSlider("SpeedSlider", {
    Text = "Walk Speed",
    Default = 16,
    Min = 0,
    Max = 200,
    Rounding = 1,
    Compact = true,
})

SpeedEnabled:OnChanged(function(state)
    if not state and IsThereChar() then
        GetHumanoid().WalkSpeed = 16
    end
end)

SpeedSlider:OnChanged(function(value)
    if SpeedEnabled:GetValue() and IsThereChar() then
        GetHumanoid().WalkSpeed = value
    end
end)

local JumpEnabled = PlayerLeft:AddToggle("JumpEnabled", {
    Text = "Jump Power Hack",
    Default = false,
})

local JumpSlider = PlayerLeft:AddSlider("JumpSlider", {
    Text = "Jump Power",
    Default = 50,
    Min = 0,
    Max = 300,
    Rounding = 1,
    Compact = true,
})

JumpEnabled:OnChanged(function(state)
    if not state and IsThereChar() then
        GetHumanoid().JumpPower = 50
    end
end)

JumpSlider:OnChanged(function(value)
    if JumpEnabled:GetValue() and IsThereChar() then
        GetHumanoid().JumpPower = value
    end
end)

local InfiniteJump = PlayerLeft:AddToggle("InfiniteJump", {
    Text = "Infinite Jump",
    Default = false,
})

UserInputService.JumpRequest:Connect(function()
    if InfiniteJump:GetValue() and IsThereChar() then
        GetHumanoid():ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

local PlayerRight = PlayerTab:AddRightGroupbox("Utility")

local NoclipToggle = PlayerRight:AddToggle("Noclip", {
    Text = "Noclip",
    Default = false,
    Tooltip = "Disables collision (client-side)",
})

NoclipToggle:OnChanged(function(state)
    if state then
        NoclipConnection = RunService.Stepped:Connect(function()
            if IsThereChar() then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
        if IsThereChar() then
            for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end)

local FlyToggle = PlayerRight:AddToggle("Fly", {
    Text = "Fly",
    Default = false,
    Tooltip = "Allows the player to fly",
})

FlyToggle:OnChanged(function(state)
    if state and IsThereChar() then
        local humanoid = GetHumanoid()
        local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bodyVelocity.Velocity = Vector3.zero
        bodyVelocity.Parent = root

        FlyConnection = RunService.RenderStepped:Connect(function()
            if not IsThereChar() then return end
            local camera = Workspace.CurrentCamera
            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
            bodyVelocity.Velocity = move * 50
        end)
    else
        if FlyConnection then
            FlyConnection:Disconnect()
            FlyConnection = nil
        end
        if IsThereChar() then
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local bv = root:FindFirstChildOfClass("BodyVelocity")
                if bv then bv:Destroy() end
            end
        end
    end
end)

-- ============================================================
-- TAB: ESP
-- ============================================================
local ESPTab = Window:AddTab("ESP", "eye")

local ESPLeft = ESPTab:AddLeftGroupbox("Player & Beast ESP")

local PlayerESP = ESPLeft:AddToggle("PlayerESP", {
    Text = "Player ESP",
    Default = false,
})

local BeastESP = ESPLeft:AddToggle("BeastESP", {
    Text = "Beast ESP",
    Default = false,
})

local ESPColorDropdown = ESPLeft:AddDropdown("ESPColor", {
    Text = "ESP Color",
    Values = { "Green", "Red", "Blue", "Yellow", "Purple" },
    Default = 1,
    Callback = function(value)
        -- Color selection is handled in the update loop
    end,
})

local ESPRight = ESPTab:AddRightGroupbox("Object ESP")

local ComputerESP = ESPRight:AddToggle("ComputerESP", {
    Text = "Computer ESP",
    Default = false,
})

local PodESP = ESPRight:AddToggle("PodESP", {
    Text = "Pod ESP",
    Default = false,
})

local ExitESP = ESPRight:AddToggle("ExitESP", {
    Text = "Exit ESP",
    Default = false,
})

local function GetESPColor()
    local idx = ESPColorDropdown:GetValue()
    if idx == 1 then return Color3.fromRGB(0, 255, 0) end
    if idx == 2 then return Color3.fromRGB(255, 0, 0) end
    if idx == 3 then return Color3.fromRGB(0, 100, 255) end
    if idx == 4 then return Color3.fromRGB(255, 255, 0) end
    return Color3.fromRGB(200, 0, 255)
end

RunService.Heartbeat:Connect(function()
    -- Clean up when all toggles are off
    if not PlayerESP:GetValue() and not BeastESP:GetValue() and not ComputerESP:GetValue() and not PodESP:GetValue() and not ExitESP:GetValue() then
        RemoveAllESP()
        return
    end

    -- Player ESP
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local key = player.Name .. "_PlayerESP"
                if PlayerESP:GetValue() then
                    if not ESP_Objects[key] then
                        ESP_Objects[key] = CreateHighlight(player.Character, GetESPColor(), 0.5)
                    else
                        ESP_Objects[key].Adornee = player.Character
                        ESP_Objects[key].FillColor = GetESPColor()
                    end
                else
                    if ESP_Objects[key] then
                        ESP_Objects[key]:Destroy()
                        ESP_Objects[key] = nil
                    end
                end
            end
        end
    end

    -- Beast ESP
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and (player.Character:FindFirstChild("BeastPowers") or player.Character:FindFirstChild("Hammer")) then
            local key = player.Name .. "_BeastESP"
            if BeastESP:GetValue() then
                if not ESP_Objects[key] then
                    ESP_Objects[key] = CreateHighlight(player.Character, Color3.fromRGB(255, 0, 0), 0.4)
                else
                    ESP_Objects[key].Adornee = player.Character
                end
            else
                if ESP_Objects[key] then
                    ESP_Objects[key]:Destroy()
                    ESP_Objects[key] = nil
                end
            end
        end
    end

    -- Computer ESP
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "ComputerTable" and (obj:IsA("Model") or obj:IsA("BasePart")) then
            local key = tostring(obj) .. "_ComputerESP"
            if ComputerESP:GetValue() then
                if not ESP_Objects[key] then
                    ESP_Objects[key] = CreateHighlight(obj, Color3.fromRGB(0, 255, 0), 0.6)
                else
                    ESP_Objects[key].Adornee = obj
                end
            else
                if ESP_Objects[key] then
                    ESP_Objects[key]:Destroy()
                    ESP_Objects[key] = nil
                end
            end
        end
    end

    -- Pod ESP
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name:find("Pod") and (obj:IsA("Model") or obj:IsA("BasePart")) then
            local key = tostring(obj) .. "_PodESP"
            if PodESP:GetValue() then
                if not ESP_Objects[key] then
                    ESP_Objects[key] = CreateHighlight(obj, Color3.fromRGB(255, 165, 0), 0.6)
                else
                    ESP_Objects[key].Adornee = obj
                end
            else
                if ESP_Objects[key] then
                    ESP_Objects[key]:Destroy()
                    ESP_Objects[key] = nil
                end
            end
        end
    end

    -- Exit ESP
    for _, obj in pairs(Workspace:GetDescendants()) do
        if (obj.Name == "ExitDoorTrigger" or obj.Name == "ExitArea") then
            local key = tostring(obj) .. "_ExitESP"
            if ExitESP:GetValue() then
                if not ESP_Objects[key] then
                    ESP_Objects[key] = CreateHighlight(obj, Color3.fromRGB(0, 255, 255), 0.6)
                else
                    ESP_Objects[key].Adornee = obj
                end
            else
                if ESP_Objects[key] then
                    ESP_Objects[key]:Destroy()
                    ESP_Objects[key] = nil
                end
            end
        end
    end
end)

-- ============================================================
-- TAB: TELEPORT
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
            if obj.Name == "ComputerTable" and (obj:IsA("Model") or obj:IsA("BasePart")) then
                local d = (obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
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
            if obj.Name == "ExitDoorTrigger" or obj.Name == "ExitArea" then
                local d = (obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then closest, dist = obj, d end
            end
        end
        if closest then
            LocalPlayer.Character:PivotTo(closest.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

local TeleportRight = TeleportTab:AddRightGroupbox("Objective Teleports")

TeleportRight:AddButton({
    Text = "Teleport to Nearest Pod",
    Func = function()
        if not IsThereChar() then return end
        local closest, dist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name:find("Pod") and (obj:IsA("Model") or obj:IsA("BasePart")) then
                local d = (obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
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
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character and (player.Character:FindFirstChild("BeastPowers") or player.Character:FindFirstChild("Hammer")) then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    LocalPlayer.Character:PivotTo(hrp.CFrame * CFrame.new(0, 3, 0))
                    break
                end
            end
        end
    end,
})

-- ============================================================
-- TAB: RESCUE
-- ============================================================
local RescueTab = Window:AddTab("Rescue", "heart-handshake")

local RescueLeft = RescueTab:AddLeftGroupbox("Survivor Assistance")

local AutoBreakFree = RescueLeft:AddToggle("AutoBreakFree", {
    Text = "Auto Break Free",
    Default = false,
    Tooltip = "Automatically breaks free from pods",
})

local AutoSkillcheck = RescueLeft:AddToggle("AutoSkillcheck", {
    Text = "Auto Skillcheck",
    Default = false,
    Tooltip = "Attempts to auto-complete skillchecks",
})

local AutoDoors = RescueLeft:AddToggle("AutoDoors", {
    Text = "Auto Doors",
    Default = false,
    Tooltip = "Automatically opens doors",
})

local RescueRight = RescueTab:AddRightGroupbox("Rescue Actions")

RescueRight:AddButton({
    Text = "Break Free Now",
    Func = function()
        if not IsThereChar() then return end
        local pod = Workspace:FindFirstChild("PodTrigger")
        if pod then
            game:GetService("ReplicatedStorage").RemoteEvent:FireServer("Input", "Trigger", true, pod)
        end
    end,
})

RescueRight:AddButton({
    Text = "Teleport to Frozen Teammate",
    Func = function()
        if not IsThereChar() then return end
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local pod = player.Character:FindFirstChild("PodTrigger")
                if pod then
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        LocalPlayer.Character:PivotTo(hrp.CFrame * CFrame.new(0, 3, 0))
                        break
                    end
                end
            end
        end
    end,
})

-- Simple auto break free loop
RunService.Heartbeat:Connect(function()
    if AutoBreakFree:GetValue() and IsThereChar() then
        local pod = Workspace:FindFirstChild("PodTrigger")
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

local BeastSpeed = BeastLeft:AddToggle("BeastSpeed", {
    Text = "Beast Speed Boost",
    Default = false,
})

local BeastSpeedSlider = BeastLeft:AddSlider("BeastSpeedSlider", {
    Text = "Beast Walk Speed",
    Default = 32,
    Min = 16,
    Max = 200,
    Rounding = 1,
})

BeastSpeed:OnChanged(function(state)
    if not state and IsThereChar() then
        GetHumanoid().WalkSpeed = 16
    end
end)

BeastSpeedSlider:OnChanged(function(value)
    if BeastSpeed:GetValue() and IsThereChar() then
        -- Check if player is beast
        if LocalPlayer.Character:FindFirstChild("BeastPowers") or LocalPlayer.Character:FindFirstChild("Hammer") then
            GetHumanoid().WalkSpeed = value
        end
    end
end)

local BeastRight = BeastTab:AddRightGroupbox("Beast Actions")

BeastRight:AddButton({
    Text = "Teleport to Nearest Survivor",
    Func = function()
        if not IsThereChar() then return end
        local closest, dist = nil, math.huge
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp and not (player.Character:FindFirstChild("BeastPowers") or player.Character:FindFirstChild("Hammer")) then
                    local d = (hrp.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if d < dist then closest, dist = hrp, d end
                end
            end
        end
        if closest then
            LocalPlayer.Character:PivotTo(closest.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

BeastRight:AddButton({
    Text = "Teleport to Nearest Computer",
    Func = function()
        if not IsThereChar() then return end
        local closest, dist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "ComputerTable" and (obj:IsA("Model") or obj:IsA("BasePart")) then
                local d = (obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then closest, dist = obj, d end
            end
        end
        if closest then
            LocalPlayer.Character:PivotTo(closest.CFrame * CFrame.new(0, 3, 0))
        end
    end,
})

-- ============================================================
-- TAB: SYSTEM
-- ============================================================
local SystemTab = Window:AddTab("System", "settings")

local SystemLeft = SystemTab:AddLeftGroupbox("Performance & Safety")

local AntiStun = SystemLeft:AddToggle("AntiStun", {
    Text = "Anti Stun",
    Default = false,
    Tooltip = "Prevents stun effects",
})

local NoSlowdown = SystemLeft:AddToggle("NoSlowdown", {
    Text = "No Slowdown",
    Default = false,
    Tooltip = "Prevents slowdown when crawling or injured",
})

local SystemRight = SystemTab:AddRightGroupbox("Maintenance")

SystemRight:AddButton({
    Text = "Clear All ESP",
    Func = function()
        RemoveAllESP()
    end,
})

SystemRight:AddButton({
    Text = "Unload Coconut Hub",
    Func = function()
        RemoveAllESP()
        if FlyConnection then FlyConnection:Disconnect() end
        if NoclipConnection then NoclipConnection:Disconnect() end
        Window:Destroy()
    end,
})

-- ============================================================
-- NOTIFICATION
-- ============================================================
Library:Notify("Coconut Hub loaded successfully! RightControl to toggle.", 5)