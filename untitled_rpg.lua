-- Untitled RPG Game | Mobile Friendly | Delta
-- World 1 & 2 | No Key | Lightweight UI

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

-- ===== SETTINGS =====
local Settings = {
    KillAura = false,
    AutoFarm = false,
    BossOnly = false,
    MultiHit = 1,
    DamageMultiplier = 1,
    Hitbox = false
}

-- ===== UI (Lightweight) =====
local gui = Instance.new("ScreenGui", LP.PlayerGui)
gui.Name = "UntitledRPG_UI"
gui.ResetOnSpawn = false

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromScale(0.35,0.45)
frame.Position = UDim2.fromScale(0.05,0.25)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
Instance.new("UICorner",frame).CornerRadius = UDim.new(0,12)

local function Button(text, y, callback)
    local b = Instance.new("TextButton", frame)
    b.Size = UDim2.fromScale(0.9,0.1)
    b.Position = UDim2.fromScale(0.05,y)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.BorderSizePixel = 0
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    b.MouseButton1Click:Connect(callback)
    return b
end

-- ===== BUTTONS =====
Button("Kill Aura : OFF",0.05,function(self)
    Settings.KillAura = not Settings.KillAura
    self.Text = "Kill Aura : "..(Settings.KillAura and "ON" or "OFF")
end)

Button("Auto Farm : OFF",0.17,function(self)
    Settings.AutoFarm = not Settings.AutoFarm
    self.Text = "Auto Farm : "..(Settings.AutoFarm and "ON" or "OFF")
end)

Button("Boss Only : OFF",0.29,function(self)
    Settings.BossOnly = not Settings.BossOnly
    self.Text = "Boss Only : "..(Settings.BossOnly and "ON" or "OFF")
end)

local dmgBtn = Button("Damage x1",0.41,function(self)
    local list = {1,2,4,8,10,15,20}
    for i,v in ipairs(list) do
        if v == Settings.DamageMultiplier then
            Settings.DamageMultiplier = list[i % #list + 1]
            break
        end
    end
    self.Text = "Damage x"..Settings.DamageMultiplier
end)

Button("Hitbox : OFF",0.53,function(self)
    Settings.Hitbox = not Settings.Hitbox
    self.Text = "Hitbox : "..(Settings.Hitbox and "ON" or "OFF")
end)

Button("Close UI",0.65,function()
    gui.Enabled = not gui.Enabled
end)

-- ===== CORE LOGIC =====
local function GetMobs()
    local mobs = {}
    for _,v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") then
            if not Players:GetPlayerFromCharacter(v) then
                if Settings.BossOnly then
                    if string.find(v.Name:lower(),"boss") then
                        table.insert(mobs,v)
                    end
                else
                    table.insert(mobs,v)
                end
            end
        end
    end
    return mobs
end

RunService.Heartbeat:Connect(function()
    if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = LP.Character.HumanoidRootPart

    for _,mob in pairs(GetMobs()) do
        if (mob.HumanoidRootPart.Position - hrp.Position).Magnitude <= 20 then
            if Settings.Hitbox then
                mob.HumanoidRootPart.Size = Vector3.new(10,10,10)
                mob.HumanoidRootPart.Transparency = 0.7
            end

            if Settings.KillAura then
                for i = 1, Settings.DamageMultiplier do
                    pcall(function()
                        mob.Humanoid:TakeDamage(1)
                    end)
                end
            end

            if Settings.AutoFarm then
                hrp.CFrame = mob.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
            end
        end
    end
end)
