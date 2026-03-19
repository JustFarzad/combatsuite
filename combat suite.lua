-- =============================================
-- UNIFIED COMBAT SUITE v8
-- INSERT = TOGGLE GUI | 
-- =============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

-- ==================== CONFIGURATION ====================
local Config = {
    MasterEnabled = true,
    AimbotEnabled = true,
    TriggerbotEnabled = false,
    ESPEnabled = true,
    ShowSnaplines = true,
    ShowHealth = true,
    TeamCheck = true,
    VisibleCheck = true,
    FOV = 180,
    Smoothness = 0.1, -- Snappier
    Prediction = 0.15,
    ESPColor = Color3.new(1, 0, 0)
}

local Colors = {Color3.new(1, 0, 0), Color3.new(0, 1, 0), Color3.new(0, 0, 1), Color3.new(1, 1, 1)}
local ColorIndex = 1
local espObjects = {}
local FOVCircle = nil
local GuiVisible = true

-- ==================== DRAWING ASSETS ====================
if Drawing then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 2
    FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    FOVCircle.Radius = Config.FOV
    FOVCircle.Visible = false
end

-- ==================== GUI SYSTEM ====================
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 200, 0, 400)
MainFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.Active = true
MainFrame.Draggable = true

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Text = "COMBAT SUITE v8"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 60)

local function CreateToggle(name, prop, yPos)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0.9, 0, 0, 30)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 13
    
    local function update()
        btn.Text = name .. ": " .. (Config[prop] and "ON" or "OFF")
        btn.BackgroundColor3 = Config[prop] and Color3.fromRGB(40, 120, 40) or Color3.fromRGB(120, 40, 40)
    end
    
    btn.MouseButton1Click:Connect(function()
        Config[prop] = not Config[prop]
        update()
    end)
    update()
end

local toggles = {"MasterEnabled", "AimbotEnabled", "TriggerbotEnabled", "ESPEnabled", "ShowSnaplines", "ShowHealth", "TeamCheck"}
local names = {"MASTER SWITCH", "AIMBOT", "TRIGGERBOT", "ESP BOXES", "SNAPLINES", "HEALTH", "TEAM CHECK"}

for i, prop in ipairs(toggles) do
    CreateToggle(names[i], prop, 45 + (i-1)*38)
end

-- COLOR PICKER BUTTON
local ColorBtn = Instance.new("TextButton", MainFrame)
ColorBtn.Size = UDim2.new(0.9, 0, 0, 30)
ColorBtn.Position = UDim2.new(0.05, 0, 0, 311)
ColorBtn.Text = "CYCLE ESP COLOR"
ColorBtn.BackgroundColor3 = Config.ESPColor
ColorBtn.MouseButton1Click:Connect(function()
    ColorIndex = ColorIndex >= #Colors and 1 or ColorIndex + 1
    Config.ESPColor = Colors[ColorIndex]
    ColorBtn.BackgroundColor3 = Config.ESPColor
    for _, obj in pairs(espObjects) do
        obj.Box.Color = Config.ESPColor
        obj.Line.Color = Config.ESPColor
    end
end)

-- INSERT TO TOGGLE
UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.Insert then
        GuiVisible = not GuiVisible
        MainFrame.Visible = GuiVisible
    end
end)

-- ==================== CORE LOGIC ====================
local function GetClosestTarget()
    local target, closest = nil, Config.FOV
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer or not p.Character then continue end
        if Config.TeamCheck and p.Team == LocalPlayer.Team then continue end
        
        local root = p.Character:FindFirstChild("HumanoidRootPart")
        local hum = p.Character:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then
            local pos, ons = Camera:WorldToViewportPoint(root.Position)
            if ons then
                local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if dist < closest then
                    closest = dist
                    target = root
                end
            end
        end
    end
    return target
end

-- ==================== MAIN LOOP ====================
RunService.RenderStepped:Connect(function()
    if not Config.MasterEnabled then
        if FOVCircle then FOVCircle.Visible = false end
        for _, obj in pairs(espObjects) do
            obj.Box.Visible = false; obj.Line.Visible = false; obj.Health.Visible = false
        end
        return
    end

    if FOVCircle then
        FOVCircle.Visible = Config.AimbotEnabled
        FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y + 36)
    end

    -- ESP
    for player, obj in pairs(espObjects) do
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if Config.ESPEnabled and root and hum and hum.Health > 0 then
            local pos, ons = Camera:WorldToViewportPoint(root.Position)
            obj.Box.Visible = ons
            if ons then
                obj.Box.Position = Vector2.new(pos.X - 15, pos.Y - 15)
                obj.Box.Size = Vector2.new(30, 30)
                obj.Box.Color = Config.ESPColor
                
                obj.Line.Visible = Config.ShowSnaplines
                obj.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                obj.Line.To = Vector2.new(pos.X, pos.Y + 15)
                obj.Line.Color = Config.ESPColor

                obj.Health.Visible = Config.ShowHealth
                obj.Health.Text = math.floor(hum.Health) .. " HP"
                obj.Health.Position = Vector2.new(pos.X, pos.Y - 35)
            else
                obj.Line.Visible = false; obj.Health.Visible = false
            end
        else
            obj.Box.Visible = false; obj.Line.Visible = false; obj.Health.Visible = false
        end
    end

    -- AIMBOT
    if Config.AimbotEnabled then
        local t = GetClosestTarget()
        if t then
            local goal = CFrame.lookAt(Camera.CFrame.Position, t.Position + (t.Velocity * Config.Prediction))
            Camera.CFrame = Camera.CFrame:Lerp(goal, Config.Smoothness)
        end
    end

    -- TRIGGER
    if Config.TriggerbotEnabled and Mouse.Target then
        local p = Players:GetPlayerFromCharacter(Mouse.Target.Parent)
        if p and p ~= LocalPlayer and (not Config.TeamCheck or p.Team ~= LocalPlayer.Team) then
            mouse1press(); task.wait(); mouse1release()
        end
    end
end)

-- Init ESP
local function setup(p)
    if p == LocalPlayer then return end
    espObjects[p] = {
        Box = Drawing.new("Square"),
        Line = Drawing.new("Line"),
        Health = Drawing.new("Text")
    }
    espObjects[p].Box.Thickness = 2
    espObjects[p].Line.Thickness = 1
    espObjects[p].Health.Size = 14
    espObjects[p].Health.Outline = true
    espObjects[p].Health.Center = true
    espObjects[p].Health.Color = Color3.new(1, 1, 1)
end

for _, p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerAdded:Connect(setup)