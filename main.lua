--[[
    ARMINHACK V17.0 - GAME-SPECIFIC + EXTENDED FEATURES
    Oyunlar: Blox Fruits, Brookhaven, Arsenal, Evade (Tuşunamiden Kaçma)
]]

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

-- LOCALS
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- DRAWING LIB
local Drawing = Drawing or nil
local FOVCircle = nil
pcall(function()
    if Drawing then
        FOVCircle = Drawing.new("Circle")
        FOVCircle.Visible = false
        FOVCircle.Thickness = 1.5
        FOVCircle.Color = Color3.fromRGB(255, 255, 255)
        FOVCircle.Filled = false
        FOVCircle.Transparency = 1
        FOVCircle.NumSides = 64
        FOVCircle.Radius = 150
    end
end)

-- CONFIG
local TargetPlayer = nil 
local GuiVisible = false
local AimbotFOV = 150
local MenuKeybind = Enum.KeyCode.RightShift
local SavedPositions = {}
local AimbotMode = "Legit"
local SpectateTarget = nil
local WaypointPosition = nil
local HighJumpPower = 100
local CurrentGame = "Universal"
local GameDetected = ""

local Features = {
    -- Movement
    Fly = false, FlySpeed = 50,
    CarFly = false, CarFlySpeed = 50,
    Speed = false, SpeedValue = 50,
    CarSpeed = false, CarSpeedValue = 100,
    Noclip = false,
    BunnyHop = false,
    HighJump = false, HighJumpValue = 100,
    DoubleJump = false,
    AirWalk = false,
    AutoSprint = false,
    NoFallDamage = false,
    
    -- Visuals
    ESP = false,
    Chams = false,
    Tracers = false,
    CarESP = false,
    ShowDistance = false,
    SkeletonESP = false,
    HealthBarESP = false,
    BoxESP = false,
    ItemESP = false,
    
    -- Combat
    Aimbot = false,
    TeamCheck = false,
    TriggerBot = false,
    ShowFOV = false,
    HitboxExpand = false, HitboxSize = 15,
    SilentAim = false,
    NoRecoil = false,
    RapidFire = false,
    InfiniteAmmo = false,
    NoRagdoll = false,
    
    -- Troll
    Fling = false,
    OrbitPlayer = false,
    RainbowChar = false,
    
    -- Player
    Spectate = false,
    
    -- Misc
    AutoFarm = false,
    AutoCollect = false,
    LoopTP = false,
}

local Connections = {}

-- GAME DETECTION
local function DetectGame()
    local placeId = game.PlaceId
    
    if placeId == 2753915549 or placeId == 4442272183 or placeId == 7449423635 then
        GameDetected = "Blox Fruits"
        return "Blox Fruits"
    elseif placeId == 4924922222 or placeId == 5530682601 then
        GameDetected = "Brookhaven"
        return "Brookhaven"
    elseif placeId == 286090429 or placeId == 377840158 then
        GameDetected = "Arsenal"
        return "Arsenal"
    elseif placeId == 9872472334 then
        GameDetected = "Evade"
        return "Evade"
    else
        GameDetected = "Universal"
        return "Universal"
    end
end

CurrentGame = DetectGame()

-- UTILS
local function ClearConnection(name)
    if Connections[name] then 
        pcall(function() Connections[name]:Disconnect() end)
        Connections[name] = nil 
    end
end

local function CreateNotification(title, text)
    pcall(function() 
        StarterGui:SetCore("SendNotification", {
            Title = title, 
            Text = text, 
            Duration = 3
        }) 
    end)
end

local function GetRootPart(player)
    player = player or LocalPlayer
    if not player or not player.Character then return nil end
    return player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Torso")
end

local function GetHumanoid(player)
    player = player or LocalPlayer
    if not player or not player.Character then return nil end
    return player.Character:FindFirstChildOfClass("Humanoid")
end

local function GetVehicleSeat()
    local hum = GetHumanoid()
    if not hum then return nil end
    return hum.SeatPart
end

local function IsTeammate(player)
    if not player then return false end
    if player.Team ~= nil and LocalPlayer.Team ~= nil then
        return player.Team == LocalPlayer.Team
    end
    return false
end

-- ==========================================
-- GUI CREATION
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ArminHack"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

local success = pcall(function() 
    ScreenGui.Parent = CoreGui 
end)

if not success then
    repeat task.wait() until LocalPlayer:FindFirstChild("PlayerGui")
    ScreenGui.Parent = LocalPlayer.PlayerGui
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 850, 0, 600)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BackgroundTransparency = 0.15
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

-- TOPBAR
local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 45)
TopBar.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
TopBar.BackgroundTransparency = 0.1
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(0, 400, 1, 0)
Title.Position = UDim2.new(0, 20, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "ArminHack V17.0 | Game: " .. GameDetected
Title.TextColor3 = Color3.fromRGB(255, 100, 100)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -45, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.TextSize = 18
CloseBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function() 
    MainFrame.Visible = false 
    GuiVisible = false 
end)

-- LAYOUT
local CatFrame = Instance.new("Frame", MainFrame)
CatFrame.Size = UDim2.new(0, 180, 1, -60)
CatFrame.Position = UDim2.new(0, 15, 0, 55)
CatFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
CatFrame.BackgroundTransparency = 0.2
Instance.new("UICorner", CatFrame).CornerRadius = UDim.new(0, 8)

local CatList = Instance.new("UIListLayout", CatFrame)
CatList.Padding = UDim.new(0, 8)

local ContFrame = Instance.new("ScrollingFrame", MainFrame)
ContFrame.Size = UDim2.new(0, 620, 1, -60)
ContFrame.Position = UDim2.new(0, 210, 0, 55)
ContFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
ContFrame.BackgroundTransparency = 0.2
ContFrame.ScrollBarThickness = 6
ContFrame.BorderSizePixel = 0
Instance.new("UICorner", ContFrame).CornerRadius = UDim.new(0, 8)
local ContList = Instance.new("UIListLayout", ContFrame)
ContList.Padding = UDim.new(0, 10)
ContList.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- GUI HELPERS
local function ClearContent()
    for _, c in pairs(ContFrame:GetChildren()) do 
        if not c:IsA("UIListLayout") then 
            c:Destroy() 
        end 
    end
end

local function CreateCatBtn(name, color, cb)
    local btn = Instance.new("TextButton", CatFrame)
    btn.Size = UDim2.new(1, -10, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    btn.BackgroundTransparency = 0.1
    btn.Text = name
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 16
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        for _,b in pairs(CatFrame:GetChildren()) do 
            if b:IsA("TextButton") then 
                b.BackgroundColor3 = Color3.fromRGB(40,40,45) 
            end 
        end
        btn.BackgroundColor3 = color
        pcall(cb)
    end)
end

local function CreateToggle(name, cb, default)
    local fr = Instance.new("Frame", ContFrame)
    fr.Size = UDim2.new(1, -20, 0, 50)
    fr.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    fr.BackgroundTransparency = 0.1
    Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 6)
    
    local lbl = Instance.new("TextLabel", fr)
    lbl.Size = UDim2.new(0, 450, 1, 0)
    lbl.Position = UDim2.new(0, 15, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 16
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local btn = Instance.new("TextButton", fr)
    btn.Size = UDim2.new(0, 60, 0, 30)
    btn.Position = UDim2.new(1, -75, 0.5, -15)
    btn.BackgroundColor3 = default and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    btn.Text = default and "ON" or "OFF"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    local state = default or false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
        btn.Text = state and "ON" or "OFF"
        pcall(function() cb(state) end)
    end)
end

local function CreateSlider(name, min, max, default, cb)
    local fr = Instance.new("Frame", ContFrame)
    fr.Size = UDim2.new(1, -20, 0, 60)
    fr.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    fr.BackgroundTransparency = 0.1
    Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 6)
    
    local lbl = Instance.new("TextLabel", fr)
    lbl.Size = UDim2.new(1, -20, 0, 25)
    lbl.Position = UDim2.new(0, 15, 0, 5)
    lbl.BackgroundTransparency = 1
    lbl.Text = name..": "..default
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 15
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local bar = Instance.new("Frame", fr)
    bar.Size = UDim2.new(1, -30, 0, 8)
    bar.Position = UDim2.new(0, 15, 0, 40)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 4)
    
    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)
    
    local dragging = false
    bar.InputBegan:Connect(function(i) 
        if i.UserInputType == Enum.UserInputType.MouseButton1 then 
            dragging = true 
        end 
    end)
    
    UserInputService.InputEnded:Connect(function(i) 
        if i.UserInputType == Enum.UserInputType.MouseButton1 then 
            dragging = false 
        end 
    end)
    
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local p = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local v = math.floor(min + (max - min) * p)
            fill.Size = UDim2.new(p, 0, 1, 0)
            lbl.Text = name..": "..v
            pcall(function() cb(v) end)
        end
    end)
end

local function CreateBtn(name, color, cb)
    local btn = Instance.new("TextButton", ContFrame)
    btn.Size = UDim2.new(1, -20, 0, 45)
    btn.BackgroundColor3 = color or Color3.fromRGB(60, 100, 200)
    btn.BackgroundTransparency = 0.1
    btn.Text = name
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() pcall(cb) end)
end

-- ==========================================
-- VISUALS
-- ==========================================

local function UpdateESP(enabled)
    Features.ESP = enabled
    
    if enabled then
        Connections["ESP_Loop"] = RunService.RenderStepped:Connect(function()
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local r = p.Character:FindFirstChild("HumanoidRootPart")
                    if r and r:FindFirstChild("ArminESP") then
                        local bb = r.ArminESP
                        
                        local fr = bb:FindFirstChild("Frame")
                        local color = Color3.fromRGB(255, 0, 0)
                        if IsTeammate(p) then color = Color3.fromRGB(0, 170, 255) end
                        if fr then fr.BackgroundColor3 = color end
                        
                        local h = p.Character:FindFirstChildOfClass("Humanoid")
                        local hpLbl = bb:FindFirstChild("HP", true)
                        if hpLbl and h then
                            hpLbl.Text = "HP: " .. math.floor(h.Health)
                        end
                        
                        -- DISTANCE
                        local distLbl = bb:FindFirstChild("Distance", true)
                        if distLbl and Features.ShowDistance then
                            local myRoot = GetRootPart()
                            if myRoot then
                                local dist = (myRoot.Position - r.Position).Magnitude
                                distLbl.Text = string.format("%.1f studs", dist)
                                distLbl.Visible = true
                            end
                        elseif distLbl then
                            distLbl.Visible = false
                        end
                        
                        local toolLbl = bb:FindFirstChild("Tool", true)
                        local ammoLbl = bb:FindFirstChild("Ammo", true)
                        local t = p.Character:FindFirstChildOfClass("Tool")
                        
                        if toolLbl then toolLbl.Text = "Tool: " .. (t and t.Name or "None") end
                        
                        if ammoLbl then
                            local ammoVal = "0"
                            if t then
                                local attAmmo = t:GetAttribute("Ammo") or t:GetAttribute("Mag") or t:GetAttribute("Clip")
                                if attAmmo then 
                                    ammoVal = tostring(attAmmo)
                                else
                                    local vAmmo = t:FindFirstChild("Ammo") or t:FindFirstChild("Clip") or t:FindFirstChild("Mag")
                                    if vAmmo then ammoVal = tostring(vAmmo.Value) end
                                end
                            end
                            ammoLbl.Text = "Ammo: " .. ammoVal
                        end
                    end
                end
            end
        end)
    else
        ClearConnection("ESP_Loop")
    end

    local function AddESP(p)
        if p == LocalPlayer then return end
        local function Upd()
            if not Features.ESP then return end
            if not p.Character then return end
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if not r then return end
            if r:FindFirstChild("ArminESP") then r.ArminESP:Destroy() end
            
            local bb = Instance.new("BillboardGui", r)
            bb.Name = "ArminESP"
            bb.AlwaysOnTop = true
            bb.Size = UDim2.new(4,0,6,0)
            
            local fr = Instance.new("Frame", bb)
            fr.Name = "Frame"
            fr.Size = UDim2.new(1,0,1,0)
            fr.BackgroundTransparency = 0.8
            fr.BackgroundColor3 = Color3.fromRGB(255,0,0)
            fr.BorderSizePixel = 1
            fr.BorderColor3 = Color3.new(1,1,1)
            
            local nm = Instance.new("TextLabel", bb)
            nm.Name = "Name"
            nm.Size = UDim2.new(1,0,0,15)
            nm.Position = UDim2.new(0,0,-0.2,0)
            nm.BackgroundTransparency = 1
            nm.Text = p.Name
            nm.TextColor3 = Color3.new(1,1,1)
            nm.TextSize = 12
            
            local hp = Instance.new("TextLabel", bb)
            hp.Name = "HP"
            hp.Size = UDim2.new(1,0,0,15)
            hp.Position = UDim2.new(0,0,1,0)
            hp.BackgroundTransparency = 1
            hp.Text = "HP: .."
            hp.TextColor3 = Color3.new(0,1,0)
            hp.TextSize = 12
            
            local dist = Instance.new("TextLabel", bb)
            dist.Name = "Distance"
            dist.Size = UDim2.new(1,0,0,15)
            dist.Position = UDim2.new(0,0,1.2,0)
            dist.BackgroundTransparency = 1
            dist.Text = "0 studs"
            dist.TextColor3 = Color3.fromRGB(255,255,100)
            dist.TextSize = 12
            dist.Visible = Features.ShowDistance
            
            local tl = Instance.new("TextLabel", bb)
            tl.Name = "Tool"
            tl.Size = UDim2.new(1,0,0,15)
            tl.Position = UDim2.new(0,0,1.4,0)
            tl.BackgroundTransparency = 1
            tl.Text = "Tool: .."
            tl.TextColor3 = Color3.new(1,1,0)
            tl.TextSize = 12
            
            local am = Instance.new("TextLabel", bb)
            am.Name = "Ammo"
            am.Size = UDim2.new(1,0,0,15)
            am.Position = UDim2.new(0,0,1.6,0)
            am.BackgroundTransparency = 1
            am.Text = "Ammo: .."
            am.TextColor3 = Color3.fromRGB(128,128,255)
            am.TextSize = 12
        end
        p.CharacterAdded:Connect(Upd)
        if p.Character then Upd() end
    end
    
    if enabled then
        for _, p in pairs(Players:GetPlayers()) do AddESP(p) end
        Connections["ESP"] = Players.PlayerAdded:Connect(AddESP)
    else
        ClearConnection("ESP")
        ClearConnection("ESP_Loop")
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local esp = p.Character.HumanoidRootPart:FindFirstChild("ArminESP")
                if esp then esp:Destroy() end
            end
        end
    end
end

local function UpdateCarESP(enabled)
    Features.CarESP = enabled
    ClearConnection("CarESP")
    
    local function DrawCar(v)
        if not v:IsA("Model") and not v:IsA("Part") then return end
        local name = v.Name:lower()
        if v:FindFirstChildOfClass("VehicleSeat") or name:find("car") or name:find("vehicle") then
            if v:FindFirstChild("CarESP") then return end
            local pp = v:FindFirstChild("PrimaryPart") or v:FindFirstChild("Body") or v:FindFirstChildOfClass("Part")
            if pp then
                local bb = Instance.new("BillboardGui", pp)
                bb.Name = "CarESP"
                bb.AlwaysOnTop = true
                bb.Size = UDim2.new(5,0,5,0)
                
                local f = Instance.new("Frame", bb)
                f.Size = UDim2.new(1,0,1,0)
                f.BackgroundTransparency = 0.8
                f.BackgroundColor3 = Color3.new(0,0,1)
                
                local l = Instance.new("TextLabel", bb)
                l.Size = UDim2.new(1,0,0,20)
                l.Position = UDim2.new(0,0,-0.3,0)
                l.Text = "Vehicle"
                l.BackgroundTransparency = 1
                l.TextColor3 = Color3.new(1,1,1)
            end
        end
    end
    
    if enabled then
        for _, v in pairs(workspace:GetDescendants()) do DrawCar(v) end
        Connections["CarESP"] = workspace.DescendantAdded:Connect(DrawCar)
    else
        for _, v in pairs(workspace:GetDescendants()) do
            if v:FindFirstChild("CarESP") then v.CarESP:Destroy() end
        end
    end
end

local function UpdateChams(enabled)
    Features.Chams = enabled
    if enabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                if not p.Character:FindFirstChild("ArminCham") then
                    local h = Instance.new("Highlight", p.Character)
                    h.Name = "ArminCham"
                    h.FillColor = Color3.fromRGB(255,0,0)
                    h.OutlineColor = Color3.new(1,1,1)
                end
            end
        end
    else
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character then
                for _, v in pairs(p.Character:GetChildren()) do
                    if v.Name == "ArminCham" then v:Destroy() end
                end
            end
        end
    end
end

local function UpdateTracers(enabled)
    Features.Tracers = enabled
    ClearConnection("Tracers")
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name == "ArminTrace" then v:Destroy() end
    end
    
    if enabled then
        Connections["Tracers"] = RunService.RenderStepped:Connect(function()
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local tRoot = p.Character:FindFirstChild("HumanoidRootPart")
                    local mRoot = GetRootPart()
                    if tRoot and mRoot then
                        local beam = tRoot:FindFirstChild("ArminTrace")
                        if not beam then
                            local a0 = Instance.new("Attachment", mRoot)
                            local a1 = Instance.new("Attachment", tRoot)
                            beam = Instance.new("Beam", tRoot)
                            beam.Name = "ArminTrace"
                            beam.Attachment0 = a0
                            beam.Attachment1 = a1
                            beam.Color = ColorSequence.new(Color3.fromRGB(255,0,0))
                            beam.FaceCamera = true
                            beam.Width0 = 0.1
                            beam.Width1 = 0.1
                        else
                            if beam.Attachment0.Parent ~= mRoot then
                                beam.Attachment0.Parent = mRoot
                            end
                        end
                    end
                end
            end
        end)
    end
end

-- ==========================================
-- MOVEMENT
-- ==========================================

local function ToggleSpeed(enabled)
    Features.Speed = enabled
    if enabled then
        Connections["Speed"] = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum then hum.WalkSpeed = Features.SpeedValue end
        end)
    else
        ClearConnection("Speed")
        local hum = GetHumanoid()
        if hum then hum.WalkSpeed = 16 end
    end
end

local function ToggleBhop(enabled)
    Features.BunnyHop = enabled
    if enabled then
        Connections["Bhop"] = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum and hum.FloorMaterial ~= Enum.Material.Air and hum.MoveDirection.Magnitude > 0 then
                hum.Jump = true
            end
        end)
    else
        ClearConnection("Bhop")
    end
end

local function ToggleInfiniteJump(enabled)
    ClearConnection("InfJump")
    if enabled then
        Connections["InfJump"] = UserInputService.JumpRequest:Connect(function()
            local hum = GetHumanoid()
            if hum then
                hum:ChangeState("Jumping")
            end
        end)
    end
end

local function ToggleWalkOnWater(enabled)
    ClearConnection("WalkWater")
    if enabled then
        Connections["WalkWater"] = RunService.Heartbeat:Connect(function()
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("Part") and (v.Name == "Water" or v.Material == Enum.Material.Water) then
                    v.CanCollide = true
                end
            end
        end)
    else
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Part") and (v.Name == "Water" or v.Material == Enum.Material.Water) then
                v.CanCollide = false
            end
        end
    end
end

local function ToggleLowGravity(enabled)
    ClearConnection("LowGrav")
    if enabled then
        workspace.Gravity = 50
        CreateNotification("Low Gravity", "Aktif!")
    else
        workspace.Gravity = 196.2
    end
end

local function ToggleHighJump(enabled)
    Features.HighJump = enabled
    ClearConnection("HighJump")
    
    if enabled then
        Connections["HighJump"] = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum then
                hum.JumpPower = Features.HighJumpValue
                pcall(function()
                    hum.JumpHeight = Features.HighJumpValue / 2
                end)
            end
        end)
        CreateNotification("High Jump", "Aktif! ("..Features.HighJumpValue..")")
    else
        local hum = GetHumanoid()
        if hum then
            hum.JumpPower = 50
            pcall(function() hum.JumpHeight = 7.2 end)
        end
    end
end

local function ToggleDoubleJump(enabled)
    Features.DoubleJump = enabled
    ClearConnection("DoubleJump")
    
    if enabled then
        local jumped = false
        Connections["DoubleJump"] = UserInputService.JumpRequest:Connect(function()
            local hum = GetHumanoid()
            if hum then
                if not jumped then
                    jumped = true
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    task.wait(0.2)
                else
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
        
        Connections["DoubleJumpReset"] = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum and hum.FloorMaterial ~= Enum.Material.Air then
                jumped = false
            end
        end)
    else
        ClearConnection("DoubleJumpReset")
    end
end

local function ToggleAirWalk(enabled)
    Features.AirWalk = enabled
    ClearConnection("AirWalk")
    
    if enabled then
        local platform = Instance.new("Part")
        platform.Name = "AirWalkPlatform"
        platform.Size = Vector3.new(8, 0.5, 8)
        platform.Transparency = 0.7
        platform.Anchored = true
        platform.CanCollide = true
        platform.Parent = workspace
        
        Connections["AirWalk"] = RunService.Heartbeat:Connect(function()
            local root = GetRootPart()
            if root and platform then
                platform.CFrame = root.CFrame * CFrame.new(0, -3.5, 0)
            end
        end)
    else
        if workspace:FindFirstChild("AirWalkPlatform") then
            workspace.AirWalkPlatform:Destroy()
        end
    end
end

local function ToggleNoFallDamage(enabled)
    Features.NoFallDamage = enabled
    ClearConnection("NoFall")
    
    if enabled then
        Connections["NoFall"] = RunService.Stepped:Connect(function()
            local hum = GetHumanoid()
            if hum then
                local state = hum:GetState()
                if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Flying then
                    hum:ChangeState(Enum.HumanoidStateType.Landed)
                end
            end
        end)
    end
end

-- ==========================================
-- COMBAT
-- ==========================================

local function ToggleLegitAimbot(enabled)
    Features.Aimbot = enabled
    if enabled then
        Connections["LegitAim"] = RunService.RenderStepped:Connect(function()
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
            
            local closest = nil
            local minDist = math.huge
            local mousePos = UserInputService:GetMouseLocation()
            
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                    if Features.TeamCheck and IsTeammate(p) then continue end
                    
                    local head = p.Character.Head
                    local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    
                    if onScreen then
                        local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
                        if dist > AimbotFOV then continue end
                        
                        local ray = Ray.new(Camera.CFrame.Position, (head.Position - Camera.CFrame.Position).Unit * 1000)
                        local hit, hitPos = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
                        
                        if hit and hit:IsDescendantOf(p.Character) then
                            if dist < minDist then
                                minDist = dist
                                closest = p
                            end
                        end
                    end
                end
            end
            
            if closest and closest.Character and closest.Character:FindFirstChild("Head") then
                local targetPos = closest.Character.Head.Position
                local currentCFrame = Camera.CFrame
                local targetCFrame = CFrame.new(currentCFrame.Position, targetPos)
                Camera.CFrame = currentCFrame:Lerp(targetCFrame, 0.3)
            end
        end)
        CreateNotification("Legit Aimbot", "Aktif! (FOV: "..AimbotFOV..")")
    else
        ClearConnection("LegitAim")
    end
end

local function ToggleRageAimbot(enabled)
    Features.Aimbot = enabled
    if enabled then
        Connections["RageAim"] = RunService.RenderStepped:Connect(function()
            local target = nil
            local maxHealth = 0
            
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                    if Features.TeamCheck and IsTeammate(p) then continue end
                    
                    local head = p.Character.Head
                    local hum = p.Character:FindFirstChildOfClass("Humanoid")
                    if not hum or hum.Health <= 0 then continue end
                    
                    local ray = Ray.new(Camera.CFrame.Position, (head.Position - Camera.CFrame.Position).Unit * 1000)
                    local hit, hitPos = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
                    
                    if hit and hit:IsDescendantOf(p.Character) then
                        if hum.Health > maxHealth then
                            maxHealth = hum.Health
                            target = p
                        end
                    end
                end
            end
            
            if target and target.Character and target.Character:FindFirstChild("Head") then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
                
                local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then
                    pcall(function()
                        tool:Activate()
                        mouse1press()
                        task.wait(0.05)
                        mouse1release()
                    end)
                end
            end
        end)
        CreateNotification("Rage Aimbot", "Aktif! (Oto Ateş)")
    else
        ClearConnection("RageAim")
        pcall(function() mouse1release() end)
    end
end

local function ToggleFOV(enabled)
    Features.ShowFOV = enabled
    if FOVCircle then
        FOVCircle.Visible = enabled
        FOVCircle.Radius = AimbotFOV
    end
    
    if enabled then
        Connections["FOVUpd"] = RunService.RenderStepped:Connect(function()
            if FOVCircle then 
                local m = UserInputService:GetMouseLocation()
                FOVCircle.Position = Vector2.new(m.X, m.Y)
                FOVCircle.Radius = AimbotFOV
            end
        end)
    else
        ClearConnection("FOVUpd")
    end
end

local function ToggleTrigger(enabled)
    Features.TriggerBot = enabled
    if enabled then
        local isClicking = false
        Connections["Trigger"] = RunService.RenderStepped:Connect(function()
            local t = Mouse.Target
            local validTarget = false
            
            if t and t.Parent then
                local p = Players:GetPlayerFromCharacter(t.Parent)
                if p and p ~= LocalPlayer then
                    if not (Features.TeamCheck and IsTeammate(p)) then
                        validTarget = true
                    end
                end
            end

            if validTarget then
                if not isClicking then
                    isClicking = true
                    pcall(function() mouse1press() end)
                end
            else
                if isClicking then
                    isClicking = false
                    pcall(function() mouse1release() end)
                end
            end
        end)
    else 
        ClearConnection("Trigger")
        pcall(function() mouse1release() end)
    end
end

local function ToggleHitbox(enabled)
    Features.HitboxExpand = enabled
    if enabled then
        Connections["Hitbox"] = RunService.RenderStepped:Connect(function()
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        if Features.TeamCheck and IsTeammate(p) then
                            hrp.Size = Vector3.new(2, 2, 1)
                            hrp.Transparency = 1
                            hrp.CanCollide = true
                        else
                            hrp.Size = Vector3.new(Features.HitboxSize, Features.HitboxSize, Features.HitboxSize)
                            hrp.Transparency = 0.7
                            hrp.CanCollide = false
                        end
                    end
                end
            end
        end)
    else
        ClearConnection("Hitbox")
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = true
                end
            end
        end
    end
end

local function ToggleKillAura(enabled)
    ClearConnection("KillAura")
    if enabled then
        Connections["KillAura"] = RunService.Heartbeat:Connect(function()
            local root = GetRootPart()
            if not root then return end
            
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    if Features.TeamCheck and IsTeammate(p) then continue end
                    
                    local targetRoot = p.Character:FindFirstChild("HumanoidRootPart")
                    local targetHum = p.Character:FindFirstChildOfClass("Humanoid")
                    
                    if targetRoot and targetHum and targetHum.Health > 0 then
                        local dist = (root.Position - targetRoot.Position).Magnitude
                        if dist < 20 then
                            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                            if tool and tool:FindFirstChild("Activate") then
                                pcall(function() tool:Activate() end)
                            end
                        end
                    end
                end
            end
        end)
        CreateNotification("Kill Aura", "Aktif! (20 stud)")
    end
end

local function ToggleInvisible(enabled)
    if enabled and LocalPlayer.Character then
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then
                v.Transparency = 1
            end
        end
        local head = LocalPlayer.Character:FindFirstChild("Head")
        if head and head:FindFirstChild("face") then
            head.face.Transparency = 1
        end
        CreateNotification("Invisible", "Aktif! (Client-Side)")
    else
        if LocalPlayer.Character then
            for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.Transparency = 0
                elseif v:IsA("Decal") then
                    v.Transparency = 0
                end
            end
            local head = LocalPlayer.Character:FindFirstChild("Head")
            if head and head:FindFirstChild("face") then
                head.face.Transparency = 0
            end
        end
    end
end

local function ToggleNoRagdoll(enabled)
    Features.NoRagdoll = enabled
    ClearConnection("NoRagdoll")
    
    if enabled then
        Connections["NoRagdoll"] = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum then
                if hum.PlatformStand then
                    hum.PlatformStand = false
                end
                
                if hum.Sit then
                    hum.Sit = false
                end
                
                pcall(function()
                    if hum:GetState() == Enum.HumanoidStateType.Ragdoll then
                        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end
                end)
            end
        end)
        CreateNotification("No Ragdoll", "Aktif!")
    end
end

local function ToggleNoRecoil(enabled)
    Features.NoRecoil = enabled
    ClearConnection("NoRecoil")
    
    if enabled then
        Connections["NoRecoil"] = RunService.RenderStepped:Connect(function()
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if tool then
                for _, v in pairs(tool:GetDescendants()) do
                    if v:IsA("Camera") or v.Name:lower():find("recoil") then
                        pcall(function() v:Destroy() end)
                    end
                end
            end
        end)
        CreateNotification("No Recoil", "Aktif!")
    end
end

local function ToggleRapidFire(enabled)
    Features.RapidFire = enabled
    ClearConnection("RapidFire")
    
    if enabled then
        Connections["RapidFire"] = RunService.Heartbeat:Connect(function()
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if tool then
                for _, v in pairs(tool:GetDescendants()) do
                    if v:IsA("NumberValue") or v:IsA("IntValue") then
                        if v.Name:lower():find("cooldown") or v.Name:lower():find("firerate") then
                            v.Value = 0
                        end
                    end
                end
            end
        end)
    end
end

-- ==========================================
-- PLAYER FEATURES
-- ==========================================

local function ToggleSpectate(enabled)
    Features.Spectate = enabled
    ClearConnection("Spectate")
    
    if enabled and SpectateTarget then
        CreateNotification("Spectate", SpectateTarget.Name.." izleniyor...")
        
        Connections["Spectate"] = RunService.RenderStepped:Connect(function()
            if SpectateTarget and SpectateTarget.Character then
                local targetRoot = SpectateTarget.Character:FindFirstChild("HumanoidRootPart")
                if targetRoot then
                    Camera.CameraSubject = SpectateTarget.Character:FindFirstChildOfClass("Humanoid") or targetRoot
                end
            else
                local hum = GetHumanoid()
                if hum then Camera.CameraSubject = hum end
                ClearConnection("Spectate")
                Features.Spectate = false
            end
        end)
    else
        local hum = GetHumanoid()
        if hum then Camera.CameraSubject = hum end
        CreateNotification("Spectate", "Kapatıldı")
    end
end

-- ==========================================
-- TELEPORT
-- ==========================================

local function SavePosition(name)
    local root = GetRootPart()
    if root then
        SavedPositions[name] = root.CFrame
        CreateNotification("Pozisyon Kaydedildi", name)
    end
end

local function LoadPosition(name)
    if SavedPositions[name] and GetRootPart() then
        GetRootPart().CFrame = SavedPositions[name]
        CreateNotification("Pozisyon Yüklendi", name)
    end
end

local function ClickTP(enabled)
    ClearConnection("ClickTP")
    if enabled then
        Connections["ClickTP"] = Mouse.Button1Down:Connect(function()
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                local root = GetRootPart()
                if root and Mouse.Target then
                    root.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0))
                end
            end
        end)
        CreateNotification("Click TP", "Ctrl + Sol Tık ile ışınlan")
    end
end

local function SetWaypoint()
    local root = GetRootPart()
    if root then
        WaypointPosition = root.CFrame
        CreateNotification("Waypoint", "Mevcut konum işaretlendi!")
    end
end

local function TeleportToWaypoint()
    if WaypointPosition and GetRootPart() then
        GetRootPart().CFrame = WaypointPosition
        CreateNotification("Waypoint TP", "İşaretli konuma ışınlandınız!")
    else
        CreateNotification("Hata", "Önce bir waypoint belirleyin!")
    end
end

-- ==========================================
-- MISC
-- ==========================================

local function ToggleAntiAFK(enabled)
    ClearConnection("AntiAFK")
    if enabled then
        local vu = game:GetService("VirtualUser")
        Connections["AntiAFK"] = LocalPlayer.Idled:Connect(function()
            vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            wait(1)
            vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        end)
        CreateNotification("Anti-AFK", "Aktif!")
    end
end

local function ToggleFullbright(enabled)
    if enabled then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        CreateNotification("Fullbright", "Aktif!")
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 12
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = true
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end

local function ToggleNoFog(enabled)
    if enabled then
        Lighting.FogEnd = 100000
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") then v.Density = 0 end
        end
    else
        Lighting.FogEnd = 1000
    end
end

local function ChatSpam(message, delay)
    ClearConnection("ChatSpam")
    if message and #message > 0 then
        Connections["ChatSpam"] = task.spawn(function()
            while Connections["ChatSpam"] do
                pcall(function()
                    game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(message, "All")
                end)
                task.wait(delay or 1)
            end
        end)
        CreateNotification("Chat Spam", "Başlatıldı!")
    end
end

local function Rejoin()
    local ts = game:GetService("TeleportService")
    local p = LocalPlayer
    ts:Teleport(game.PlaceId, p)
end

local function ServerHop()
    pcall(function()
        local Http = game:GetService("HttpService")
        local TPS = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/"
        
        local _place = game.PlaceId
        local _servers = Api.._place.."/servers/Public?sortOrder=Asc&limit=100"
        
        local function ListServers(cursor)
            local Raw = game:HttpGet(_servers .. ((cursor and "&cursor="..cursor) or ""))
            return Http:JSONDecode(Raw)
        end
        
        local Server, Next
        repeat
            local Servers = ListServers(Next)
            Server = Servers.data[1]
            Next = Servers.nextPageCursor
        until Server
        
        CreateNotification("Server Hop", "Yeni sunucuya katılınıyor...")
        TPS:TeleportToPlaceInstance(_place, Server.id, LocalPlayer)
    end)
end

-- ==========================================
-- TROLL
-- ==========================================

local function ToggleFling(enabled)
    Features.Fling = enabled
    ClearConnection("Fling")
    if enabled and TargetPlayer then
        Connections["Fling"] = RunService.Heartbeat:Connect(function()
            if TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") and GetRootPart() then
                local t = TargetPlayer.Character.HumanoidRootPart
                local m = GetRootPart()
                m.CFrame = t.CFrame
                m.Velocity = Vector3.new(9000,9000,9000)
                m.RotVelocity = Vector3.new(9000,9000,9000)
            end
        end)
    else
        local root = GetRootPart()
        if root then root.Velocity = Vector3.zero end
    end
end

local function ToggleOrbitPlayer(enabled)
    Features.OrbitPlayer = enabled
    ClearConnection("Orbit")
    
    if enabled and TargetPlayer then
        local angle = 0
        Connections["Orbit"] = RunService.Heartbeat:Connect(function()
            if TargetPlayer and TargetPlayer.Character and GetRootPart() then
                local tRoot = TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
                if tRoot then
                    angle = angle + 0.05
                    local x = math.cos(angle) * 5
                    local z = math.sin(angle) * 5
                    GetRootPart().CFrame = tRoot.CFrame * CFrame.new(x, 0, z)
                end
            end
        end)
        CreateNotification("Orbit", TargetPlayer.Name.." etrafında dönüyorsunuz!")
    end
end

local function ToggleRainbowChar(enabled)
    Features.RainbowChar = enabled
    ClearConnection("Rainbow")
    
    if enabled then
        local hue = 0
        Connections["Rainbow"] = RunService.Heartbeat:Connect(function()
            if LocalPlayer.Character then
                hue = hue + 0.01
                if hue > 1 then hue = 0 end
                
                for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.Color = Color3.fromHSV(hue, 1, 1)
                    end
                end
            end
        end)
    end
end

-- ==========================================
-- GAME-SPECIFIC FEATURES
-- ==========================================

-- BLOX FRUITS
local BloxFruitsScripts = {}

BloxFruitsScripts.AutoFarm = function(enabled)
    if enabled then
        CreateNotification("Blox Fruits", "Auto Farm Başlatıldı!")
        Connections["BF_AutoFarm"] = RunService.Heartbeat:Connect(function()
            pcall(function()
                for _, v in pairs(workspace.Enemies:GetChildren()) do
                    if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        local root = GetRootPart()
                        local enemyRoot = v:FindFirstChild("HumanoidRootPart")
                        
                        if root and enemyRoot then
                            root.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, 5)
                            
                            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                            if tool then
                                tool:Activate()
                            end
                        end
                        break
                    end
                end
            end)
        end)
    else
        ClearConnection("BF_AutoFarm")
    end
end

BloxFruitsScripts.FruitESP = function(enabled)
    if enabled then
        for _, v in pairs(workspace:GetDescendants()) do
            if v.Name == "Fruit" or v.Name:find("Fruit") then
                if not v:FindFirstChild("FruitESP") then
                    local bb = Instance.new("BillboardGui", v)
                    bb.Name = "FruitESP"
                    bb.AlwaysOnTop = true
                    bb.Size = UDim2.new(0, 100, 0, 50)
                    
                    local lbl = Instance.new("TextLabel", bb)
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Text = v.Name
                    lbl.TextColor3 = Color3.fromRGB(255, 0, 255)
                    lbl.TextStrokeTransparency = 0
                end
            end
        end
    else
        for _, v in pairs(workspace:GetDescendants()) do
            if v:FindFirstChild("FruitESP") then
                v.FruitESP:Destroy()
            end
        end
    end
end

BloxFruitsScripts.BringFruit = function()
    pcall(function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v.Name == "Fruit" or v.Name:find("Fruit") then
                local root = GetRootPart()
                if root then
                    v.CFrame = root.CFrame
                end
            end
        end
        CreateNotification("Blox Fruits", "Tüm meyveler yanınıza getirildi!")
    end)
end

BloxFruitsScripts.FastAttack = function(enabled)
    if enabled then
        Connections["BF_FastAttack"] = RunService.RenderStepped:Connect(function()
            pcall(function()
                local combat = ReplicatedStorage:FindFirstChild("Remotes")
                if combat then
                    local comm = combat:FindFirstChild("CommF_")
                    if comm then
                        comm:InvokeServer("Fast")
                    end
                end
            end)
        end)
    else
        ClearConnection("BF_FastAttack")
    end
end

BloxFruitsScripts.AutoBoss = function(enabled)
    if enabled then
        Connections["BF_AutoBoss"] = RunService.Heartbeat:Connect(function()
            pcall(function()
                for _, v in pairs(workspace:GetChildren()) do
                    if v:FindFirstChild("Humanoid") and v.Name:find("Boss") then
                        local root = GetRootPart()
                        local bossRoot = v:FindFirstChild("HumanoidRootPart")
                        
                        if root and bossRoot then
                            root.CFrame = bossRoot.CFrame * CFrame.new(0, 0, 10)
                            
                            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                            if tool then
                                tool:Activate()
                            end
                        end
                        break
                    end
                end
            end)
        end)
        CreateNotification("Blox Fruits", "Auto Boss Başlatıldı!")
    else
        ClearConnection("BF_AutoBoss")
    end
end

-- BROOKHAVEN
local BrookhavenScripts = {}

BrookhavenScripts.UnlockAll = function()
    pcall(function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Model") and (v.Name:find("House") or v.Name:find("Car") or v.Name:find("Door")) then
                for _, part in pairs(v:GetDescendants()) do
                    if part:IsA("Part") then
                        part.Locked = false
                        part.CanCollide = false
                    end
                end
            end
        end
        CreateNotification("Brookhaven", "Tüm kapılar ve arabalar açıldı!")
    end)
end

BrookhavenScripts.AntiKick = function(enabled)
    if enabled then
        Connections["BH_AntiKick"] = workspace.ChildRemoved:Connect(function(child)
            if child.Name == LocalPlayer.Name then
                CreateNotification("Brookhaven", "Kick engellendi!")
                return false
            end
        end)
    else
        ClearConnection("BH_AntiKick")
    end
end

BrookhavenScripts.CarFly = function(enabled)
    if enabled then
        Connections["BH_CarFly"] = RunService.Heartbeat:Connect(function()
            local vehicle = LocalPlayer.Character:FindFirstChildOfClass("VehicleSeat")
            if vehicle then
                local bv = vehicle:FindFirstChild("BHCarFly") or Instance.new("BodyVelocity", vehicle)
                bv.Name = "BHCarFly"
                bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                
                local vel = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + Camera.CFrame.LookVector * 50 end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - Camera.CFrame.LookVector * 50 end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, 50, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, 50, 0) end
                
                bv.Velocity = vel
            end
        end)
    else
        ClearConnection("BH_CarFly")
    end
end

BrookhavenScripts.TeleportLocations = function()
    local locations = {
        ["Spawn"] = CFrame.new(-119, 4, -166),
        ["School"] = CFrame.new(-389, 4, 224),
        ["Park"] = CFrame.new(-91, 4, 254),
        ["Hospital"] = CFrame.new(-255, 4, -490),
        ["Store"] = CFrame.new(-410, 4, -91)
    }
    return locations
end

-- ARSENAL
local ArsenalScripts = {}

ArsenalScripts.ESPWithDistance = function(enabled)
    if enabled then
        UpdateESP(true)
        Features.ShowDistance = true
        CreateNotification("Arsenal", "Mesafeli ESP Aktif!")
    else
        UpdateESP(false)
        Features.ShowDistance = false
    end
end

ArsenalScripts.SilentAim = function(enabled)
    if enabled then
        Connections["AR_SilentAim"] = RunService.RenderStepped:Connect(function()
            local target = nil
            local minDist = math.huge
            
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    if Features.TeamCheck and IsTeammate(p) then continue end
                    
                    local head = p.Character:FindFirstChild("Head")
                    if head then
                        local dist = (GetRootPart().Position - head.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            target = p
                        end
                    end
                end
            end
            
            if target and target.Character then
                local head = target.Character.Head
                Mouse.Hit = head.CFrame
            end
        end)
        CreateNotification("Arsenal", "Silent Aim Aktif!")
    else
        ClearConnection("AR_SilentAim")
    end
end

ArsenalScripts.GunMods = function(enabled)
    if enabled then
        Connections["AR_GunMods"] = RunService.Heartbeat:Connect(function()
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if tool then
                for _, v in pairs(tool:GetDescendants()) do
                    if v:IsA("NumberValue") then
                        if v.Name == "RecoilControl" then v.Value = 0 end
                        if v.Name == "MaxSpread" then v.Value = 0 end
                        if v.Name == "FireRate" then v.Value = 0.01 end
                    end
                end
            end
        end)
        CreateNotification("Arsenal", "Silah Modları Aktif!")
    else
        ClearConnection("AR_GunMods")
    end
end

ArsenalScripts.KillAll = function()
    CreateNotification("Arsenal", "Kill All - Server Exploit Gerekli!")
end

-- EVADE (Tuşunamiden Kaçma)
local EvadeScripts = {}

EvadeScripts.AutoEvade = function(enabled)
    if enabled then
        Connections["EV_AutoEvade"] = RunService.Heartbeat:Connect(function()
            pcall(function()
                for _, v in pairs(workspace:GetDescendants()) do
                    if v.Name == "Projectile" or v.Name:find("Ball") then
                        local root = GetRootPart()
                        if root and v:IsA("BasePart") then
                            local dist = (root.Position - v.Position).Magnitude
                            if dist < 30 then
                                local direction = (root.Position - v.Position).Unit
                                root.CFrame = root.CFrame + (direction * 5)
                            end
                        end
                    end
                end
            end)
        end)
        CreateNotification("Evade", "Auto Evade Aktif!")
    else
        ClearConnection("EV_AutoEvade")
    end
end

EvadeScripts.ProjectileESP = function(enabled)
    if enabled then
        Connections["EV_ProjectileESP"] = workspace.DescendantAdded:Connect(function(v)
            if v.Name == "Projectile" or v.Name:find("Ball") then
                task.wait(0.1)
                if not v:FindFirstChild("ProjectileESP") then
                    local bb = Instance.new("BillboardGui", v)
                    bb.Name = "ProjectileESP"
                    bb.AlwaysOnTop = true
                    bb.Size = UDim2.new(0, 100, 0, 50)
                    
                    local lbl = Instance.new("TextLabel", bb)
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Text = "DANGER!"
                    lbl.TextColor3 = Color3.fromRGB(255, 0, 0)
                    lbl.TextStrokeTransparency = 0
                    lbl.TextSize = 20
                end
            end
        end)
        CreateNotification("Evade", "Mermi ESP Aktif!")
    else
        ClearConnection("EV_ProjectileESP")
    end
end

EvadeScripts.InfiniteStamina = function(enabled)
    if enabled then
        Connections["EV_InfStamina"] = RunService.Heartbeat:Connect(function()
            pcall(function()
                local stamina = LocalPlayer:FindFirstChild("Stamina")
                if stamina then
                    stamina.Value = 100
                end
            end)
        end)
        CreateNotification("Evade", "Sonsuz Enerji Aktif!")
    else
        ClearConnection("EV_InfStamina")
    end
end

EvadeScripts.SpeedBoost = function(enabled)
    if enabled then
        Connections["EV_Speed"] = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum then
                hum.WalkSpeed = 30
            end
        end)
    else
        ClearConnection("EV_Speed")
        local hum = GetHumanoid()
        if hum then hum.WalkSpeed = 16 end
    end
end

-- ==========================================
-- MENU PAGES
-- ==========================================

local function LoadTroll()
    ClearContent()
    local box = Instance.new("Frame", ContFrame)
    box.Size = UDim2.new(1, -20, 0, 200)
    box.BackgroundColor3 = Color3.fromRGB(40,40,45)
    box.BackgroundTransparency = 0.1
    Instance.new("UICorner", box).CornerRadius = UDim.new(0,8)
    
    local tLbl = Instance.new("TextLabel", box)
    tLbl.Size = UDim2.new(1,0,0,30)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = TargetPlayer and "SEÇİLİ: "..TargetPlayer.Name or "OYUNCU SEÇİN"
    tLbl.TextColor3 = Color3.fromRGB(255,100,100)
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 16
    
    local scr = Instance.new("ScrollingFrame", box)
    scr.Size = UDim2.new(1,-10,1,-35)
    scr.Position = UDim2.new(0,5,0,30)
    scr.BackgroundTransparency = 1
    scr.ScrollBarThickness = 4
    scr.BorderSizePixel = 0
    Instance.new("UIListLayout", scr)
    
    local function Refresh()
        for _, v in pairs(scr:GetChildren()) do 
            if v:IsA("TextButton") then v:Destroy() end 
        end
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local b = Instance.new("TextButton", scr)
                b.Size = UDim2.new(1,0,0,25)
                b.BackgroundColor3 = Color3.fromRGB(50,50,55)
                b.BackgroundTransparency = 0.1
                b.Text = p.Name
                b.TextColor3 = Color3.new(1,1,1)
                b.Font = Enum.Font.Gotham
                b.TextSize = 14
                Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
                b.MouseButton1Click:Connect(function() 
                    TargetPlayer = p
                    SpectateTarget = p
                    tLbl.Text = "SEÇİLİ: "..p.Name 
                end)
            end
        end
        scr.CanvasSize = UDim2.new(0,0,0,#Players:GetPlayers()*25)
    end
    Refresh()
    
    CreateBtn("LİSTEYİ YENİLE", Color3.fromRGB(100,100,100), Refresh)
    CreateBtn("YANINA IŞINLAN (TP)", Color3.fromRGB(50,150,255), function()
        if TargetPlayer and TargetPlayer.Character and GetRootPart() then
            local tRoot = TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if tRoot then
                GetRootPart().CFrame = tRoot.CFrame * CFrame.new(0,0,3)
            end
        end
    end)
    CreateBtn("BRING (Yanına Çek)", Color3.fromRGB(100,200,50), function()
        if TargetPlayer and TargetPlayer.Character and GetRootPart() then
            local tRoot = TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if tRoot then
                tRoot.CFrame = GetRootPart().CFrame * CFrame.new(0,0,-3)
            end
        end
    end)
    CreateToggle("FLING (Sürekli Çarp)", ToggleFling, Features.Fling)
    CreateToggle("ORBIT (Etrafında Dön)", ToggleOrbitPlayer, Features.OrbitPlayer)
    CreateToggle("SPECTATE (İzle)", ToggleSpectate, Features.Spectate)
    CreateToggle("RAINBOW CHARACTER", ToggleRainbowChar, Features.RainbowChar)
end

CreateCatBtn("Troll Menu", Color3.fromRGB(200, 50, 50), LoadTroll)

CreateCatBtn("Movement", Color3.fromRGB(100, 150, 255), function()
    ClearContent()
    
    CreateToggle("BunnyHop (Oto Zıplama)", ToggleBhop, Features.BunnyHop)
    
    CreateToggle("Fly Mode", function(v) 
        Features.Fly = v 
        if v then 
            local root = GetRootPart()
            if not root then return end
            local bv = Instance.new("BodyVelocity", root)
            bv.Name = "FlyVel"
            bv.MaxForce = Vector3.new(1e5,1e5,1e5)
            Connections["Fly"] = RunService.Heartbeat:Connect(function()
                local c = Camera.CFrame
                local vel = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + c.LookVector * Features.FlySpeed end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - c.LookVector * Features.FlySpeed end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - c.RightVector * Features.FlySpeed end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + c.RightVector * Features.FlySpeed end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, Features.FlySpeed, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, Features.FlySpeed, 0) end
                bv.Velocity = vel
            end)
        else 
            ClearConnection("Fly")
            local root = GetRootPart()
            if root and root:FindFirstChild("FlyVel") then
                root.FlyVel:Destroy()
            end
        end
    end, Features.Fly)
    CreateSlider("Fly Speed", 10, 300, Features.FlySpeed, function(v) Features.FlySpeed = v end)
    
    CreateToggle("Speed Hack", ToggleSpeed, Features.Speed)
    CreateSlider("Walk Speed", 16, 300, Features.SpeedValue, function(v) Features.SpeedValue = v end)
    
    CreateToggle("Noclip", function(v) 
        Features.Noclip = v 
        if v then 
            Connections["NoClip"] = RunService.Stepped:Connect(function()
                if LocalPlayer.Character then
                    for _, x in pairs(LocalPlayer.Character:GetDescendants()) do
                        if x:IsA("BasePart") then x.CanCollide = false end
                    end
                end
            end)
        else 
            ClearConnection("NoClip")
        end
    end, Features.Noclip)
    
    CreateToggle("High Jump", ToggleHighJump, Features.HighJump)
    CreateSlider("Jump Power", 50, 500, Features.HighJumpValue, function(v) Features.HighJumpValue = v end)
    
    CreateToggle("Double Jump", ToggleDoubleJump, Features.DoubleJump)
    CreateToggle("Infinite Jump", ToggleInfiniteJump, false)
    CreateToggle("Air Walk", ToggleAirWalk, Features.AirWalk)
    CreateToggle("Walk on Water", ToggleWalkOnWater, false)
    CreateToggle("Low Gravity", ToggleLowGravity, false)
    CreateToggle("No Fall Damage", ToggleNoFallDamage, Features.NoFallDamage)
end)

CreateCatBtn("Visuals", Color3.fromRGB(255, 150, 100), function()
    ClearContent()
    CreateToggle("Player ESP (HP/Tool/Ammo)", UpdateESP, Features.ESP)
    CreateToggle("Show Distance (Mesafe)", function(v) Features.ShowDistance = v end, Features.ShowDistance)
    CreateToggle("Car ESP (Vehicle)", UpdateCarESP, Features.CarESP)
    CreateToggle("Chams (Parlayan)", UpdateChams, Features.Chams)
    CreateToggle("Tracers (Çizgiler)", UpdateTracers, Features.Tracers)
end)

CreateCatBtn("Combat", Color3.fromRGB(255, 100, 100), function()
    ClearContent()
    
    CreateToggle("Takım Kontrolü (Team Check)", function(v) Features.TeamCheck = v end, Features.TeamCheck)
    
    local modeFrame = Instance.new("Frame", ContFrame)
    modeFrame.Size = UDim2.new(1, -20, 0, 100)
    modeFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    modeFrame.BackgroundTransparency = 0.1
    Instance.new("UICorner", modeFrame).CornerRadius = UDim.new(0, 6)
    
    local modeLbl = Instance.new("TextLabel", modeFrame)
    modeLbl.Size = UDim2.new(1, 0, 0, 30)
    modeLbl.BackgroundTransparency = 1
    modeLbl.Text = "AIMBOT MODU: " .. AimbotMode
    modeLbl.TextColor3 = Color3.fromRGB(255, 200, 100)
    modeLbl.Font = Enum.Font.GothamBold
    modeLbl.TextSize = 16
    
    local legitBtn = Instance.new("TextButton", modeFrame)
    legitBtn.Size = UDim2.new(0.48, 0, 0, 40)
    legitBtn.Position = UDim2.new(0, 10, 0, 40)
    legitBtn.BackgroundColor3 = AimbotMode == "Legit" and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(60, 60, 70)
    legitBtn.Text = "LEGIT\n(FOV + Smooth)"
    legitBtn.TextColor3 = Color3.new(1,1,1)
    legitBtn.Font = Enum.Font.GothamBold
    legitBtn.TextSize = 14
    Instance.new("UICorner", legitBtn).CornerRadius = UDim.new(0, 6)
    
    local rageBtn = Instance.new("TextButton", modeFrame)
    rageBtn.Size = UDim2.new(0.48, 0, 0, 40)
    rageBtn.Position = UDim2.new(0.52, 0, 0, 40)
    rageBtn.BackgroundColor3 = AimbotMode == "Rage" and Color3.fromRGB(200, 50, 50) or Color3.fromRGB(60, 60, 70)
    rageBtn.Text = "RAGE\n(Oto Ateş)"
    rageBtn.TextColor3 = Color3.new(1,1,1)
    rageBtn.Font = Enum.Font.GothamBold
    rageBtn.TextSize = 14
    Instance.new("UICorner", rageBtn).CornerRadius = UDim.new(0, 6)
    
    legitBtn.MouseButton1Click:Connect(function()
        AimbotMode = "Legit"
        modeLbl.Text = "AIMBOT MODU: Legit"
        legitBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        rageBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        
        ClearConnection("RageAim")
        Features.Aimbot = false
        CreateNotification("Aimbot", "Legit moda geçildi")
    end)
    
    rageBtn.MouseButton1Click:Connect(function()
        AimbotMode = "Rage"
        modeLbl.Text = "AIMBOT MODU: Rage"
        rageBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        legitBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        
        ClearConnection("LegitAim")
        Features.Aimbot = false
        CreateNotification("Aimbot", "Rage moda geçildi")
    end)
    
    CreateToggle("Aimbot Aktif (Sağ Tık/Oto)", function(v)
        if AimbotMode == "Legit" then
            ToggleLegitAimbot(v)
        else
            ToggleRageAimbot(v)
        end
    end, Features.Aimbot)
    
    CreateToggle("TriggerBot (Oto Ateş)", ToggleTrigger, Features.TriggerBot)
    CreateToggle("Hitbox Expander", ToggleHitbox, Features.HitboxExpand)
    CreateSlider("Hitbox Boyutu", 2, 30, Features.HitboxSize, function(v) Features.HitboxSize = v end)
    
    CreateToggle("FOV Dairesi (Legit)", function(v)
        if AimbotMode == "Legit" then
            ToggleFOV(v)
        else
            CreateNotification("FOV", "Sadece Legit modda!")
        end
    end, Features.ShowFOV)
    CreateSlider("FOV Büyüklüğü", 50, 500, AimbotFOV, function(v) AimbotFOV = v end)
    
    CreateToggle("Kill Aura (20 Stud)", ToggleKillAura, false)
    CreateToggle("No Ragdoll", ToggleNoRagdoll, Features.NoRagdoll)
    CreateToggle("No Recoil", ToggleNoRecoil, Features.NoRecoil)
    CreateToggle("Rapid Fire", ToggleRapidFire, Features.RapidFire)
    CreateToggle("Invisible (Client)", ToggleInvisible, false)
end)

CreateCatBtn("Player", Color3.fromRGB(150, 255, 150), function()
    ClearContent()
    CreateBtn("Respawn (Yeniden Doğ)", Color3.fromRGB(50, 200, 50), function()
        local hum = GetHumanoid()
        if hum then hum.Health = 0 end
    end)
    CreateBtn("Anti-Lag (FPS Boost)", Color3.fromRGB(50, 150, 200), function()
        for _, v in pairs(game:GetDescendants()) do
            pcall(function()
                if v:IsA("Part") or v:IsA("UnionOperation") or v:IsA("MeshPart") then
                    v.Material = Enum.Material.SmoothPlastic
                    v.Reflectance = 0
                elseif v:IsA("Decal") or v:IsA("Texture") then
                    v:Destroy()
                elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                    v.Enabled = false
                end
            end)
        end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        CreateNotification("Anti-Lag", "FPS artırıldı!")
    end)
    CreateBtn("God Mode (HP Manip)", Color3.fromRGB(255, 50, 50), function()
        local hum = GetHumanoid()
        if hum then
            hum.MaxHealth = math.huge
            hum.Health = math.huge
            hum:GetPropertyChangedSignal("Health"):Connect(function()
                if hum.Health < math.huge then hum.Health = math.huge end
            end)
            CreateNotification("God Mode", "Aktif!")
        end
    end)
end)

CreateCatBtn("Teleport", Color3.fromRGB(150, 100, 255), function()
    ClearContent()
    
    CreateToggle("Click TP (Ctrl + Tık)", ClickTP, false)
    
    CreateBtn("Set Waypoint (İşaretle)", Color3.fromRGB(100, 150, 255), SetWaypoint)
    CreateBtn("TP to Waypoint (Işınlan)", Color3.fromRGB(150, 100, 255), TeleportToWaypoint)
    
    CreateBtn("Random TP", Color3.fromRGB(200, 100, 255), function()
        if GetRootPart() then
            local x = math.random(-500, 500)
            local z = math.random(-500, 500)
            GetRootPart().CFrame = CFrame.new(x, 50, z)
            CreateNotification("Random TP", "Rastgele konuma ışınlandınız!")
        end
    end)
    
    local fr = Instance.new("Frame", ContFrame)
    fr.Size = UDim2.new(1, -20, 0, 150)
    fr.BackgroundColor3 = Color3.fromRGB(40,40,45)
    fr.BackgroundTransparency = 0.1
    Instance.new("UICorner", fr).CornerRadius = UDim.new(0,8)
    
    local lbl = Instance.new("TextLabel", fr)
    lbl.Size = UDim2.new(1, 0, 0, 30)
    lbl.BackgroundTransparency = 1
    lbl.Text = "POZİSYON KAYDET/YÜKLE"
    lbl.TextColor3 = Color3.fromRGB(255, 200, 100)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    
    local input = Instance.new("TextBox", fr)
    input.Size = UDim2.new(1, -20, 0, 35)
    input.Position = UDim2.new(0, 10, 0, 35)
    input.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    input.PlaceholderText = "İsim girin (örn: Spawn)"
    input.Text = ""
    input.TextColor3 = Color3.new(1,1,1)
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 6)
    
    local saveBtn = Instance.new("TextButton", fr)
    saveBtn.Size = UDim2.new(0.48, 0, 0, 35)
    saveBtn.Position = UDim2.new(0, 10, 0, 80)
    saveBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    saveBtn.Text = "KAYDET"
    saveBtn.TextColor3 = Color3.new(1,1,1)
    saveBtn.Font = Enum.Font.GothamBold
    saveBtn.TextSize = 14
    Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)
    saveBtn.MouseButton1Click:Connect(function()
        if #input.Text > 0 then
            SavePosition(input.Text)
        end
    end)
    
    local loadBtn = Instance.new("TextButton", fr)
    loadBtn.Size = UDim2.new(0.48, 0, 0, 35)
    loadBtn.Position = UDim2.new(0.52, 0, 0, 80)
    loadBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    loadBtn.Text = "YÜKLE"
    loadBtn.TextColor3 = Color3.new(1,1,1)
    loadBtn.Font = Enum.Font.GothamBold
    loadBtn.TextSize = 14
    Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 6)
    loadBtn.MouseButton1Click:Connect(function()
        if #input.Text > 0 then
            LoadPosition(input.Text)
        end
    end)
end)

CreateCatBtn("Misc", Color3.fromRGB(200, 200, 50), function()
    ClearContent()
    
    CreateToggle("Anti-AFK", ToggleAntiAFK, false)
    CreateToggle("Fullbright", ToggleFullbright, false)
    CreateToggle("No Fog", ToggleNoFog, false)
    
    local fr = Instance.new("Frame", ContFrame)
    fr.Size = UDim2.new(1, -20, 0, 120)
    fr.BackgroundColor3 = Color3.fromRGB(40,40,45)
    fr.BackgroundTransparency = 0.1
    Instance.new("UICorner", fr).CornerRadius = UDim.new(0,8)
    
    local lbl = Instance.new("TextLabel", fr)
    lbl.Size = UDim2.new(1, 0, 0, 25)
    lbl.BackgroundTransparency = 1
    lbl.Text = "CHAT SPAM"
    lbl.TextColor3 = Color3.fromRGB(255, 200, 100)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    
    local msgInput = Instance.new("TextBox", fr)
    msgInput.Size = UDim2.new(1, -20, 0, 35)
    msgInput.Position = UDim2.new(0, 10, 0, 30)
    msgInput.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    msgInput.PlaceholderText = "Spam mesajını girin"
    msgInput.Text = ""
    msgInput.TextColor3 = Color3.new(1,1,1)
    msgInput.Font = Enum.Font.Gotham
    msgInput.TextSize = 14
    Instance.new("UICorner", msgInput).CornerRadius = UDim.new(0, 6)
    
    local startBtn = Instance.new("TextButton", fr)
    startBtn.Size = UDim2.new(0.48, 0, 0, 35)
    startBtn.Position = UDim2.new(0, 10, 0, 75)
    startBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    startBtn.Text = "BAŞLAT"
    startBtn.TextColor3 = Color3.new(1,1,1)
    startBtn.Font = Enum.Font.GothamBold
    startBtn.TextSize = 14
    Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 6)
    startBtn.MouseButton1Click:Connect(function()
        if #msgInput.Text > 0 then
            ChatSpam(msgInput.Text, 1)
        end
    end)
    
    local stopBtn = Instance.new("TextButton", fr)
    stopBtn.Size = UDim2.new(0.48, 0, 0, 35)
    stopBtn.Position = UDim2.new(0.52, 0, 0, 75)
    stopBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    stopBtn.Text = "DURDUR"
    stopBtn.TextColor3 = Color3.new(1,1,1)
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.TextSize = 14
    Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 6)
    stopBtn.MouseButton1Click:Connect(function()
        ClearConnection("ChatSpam")
        CreateNotification("Chat Spam", "Durduruldu!")
    end)
    
    CreateBtn("Rejoin", Color3.fromRGB(100, 150, 255), Rejoin)
    CreateBtn("Server Hop", Color3.fromRGB(150, 100, 255), ServerHop)
end)

-- ==========================================
-- GAME-SPECIFIC MENUS
-- ==========================================

CreateCatBtn("🎮 Blox Fruits", Color3.fromRGB(255, 100, 255), function()
    ClearContent()
    
    if GameDetected ~= "Blox Fruits" then
        local warn = Instance.new("TextLabel", ContFrame)
        warn.Size = UDim2.new(1, -20, 0, 60)
        warn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
        warn.Text = "⚠️ BU OYUN BLOX FRUITS DEĞİL!\nBu özellikler çalışmayabilir."
        warn.TextColor3 = Color3.new(1,1,1)
        warn.Font = Enum.Font.GothamBold
        warn.TextSize = 16
        warn.TextWrapped = true
        Instance.new("UICorner", warn).CornerRadius = UDim.new(0, 8)
    end
    
    CreateToggle("Auto Farm (Boss/Düşman)", BloxFruitsScripts.AutoFarm, false)
    CreateToggle("Fruit ESP (Meyve Göster)", BloxFruitsScripts.FruitESP, false)
    CreateBtn("Bring All Fruits (Meyveleri Çek)", Color3.fromRGB(255, 100, 255), BloxFruitsScripts.BringFruit)
    CreateToggle("Fast Attack (Hızlı Saldırı)", BloxFruitsScripts.FastAttack, false)
    CreateToggle("Auto Boss (Boss Farm)", BloxFruitsScripts.AutoBoss, false)
    
    CreateBtn("TP to Sea 1", Color3.fromRGB(100, 150, 255), function()
        if GetRootPart() then
            GetRootPart().CFrame = CFrame.new(-7894, 5547, -380)
            CreateNotification("Blox Fruits", "Sea 1'e ışınlandınız!")
        end
    end)
    
    CreateBtn("TP to Sea 2", Color3.fromRGB(100, 200, 255), function()
        if GetRootPart() then
            GetRootPart().CFrame = CFrame.new(-11, 332, 1455)
            CreateNotification("Blox Fruits", "Sea 2'ye ışınlandınız!")
        end
    end)
    
    CreateBtn("TP to Sea 3", Color3.fromRGB(150, 200, 255), function()
        if GetRootPart() then
            GetRootPart().CFrame = CFrame.new(-5411, 314, -2823)
            CreateNotification("Blox Fruits", "Sea 3'e ışınlandınız!")
        end
    end)
end)

CreateCatBtn("🏘️ Brookhaven", Color3.fromRGB(100, 255, 150), function()
    ClearContent()
    
    if GameDetected ~= "Brookhaven" then
        local warn = Instance.new("TextLabel", ContFrame)
        warn.Size = UDim2.new(1, -20, 0, 60)
        warn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
        warn.Text = "⚠️ BU OYUN BROOKHAVEN DEĞİL!\nBu özellikler çalışmayabilir."
        warn.TextColor3 = Color3.new(1,1,1)
        warn.Font = Enum.Font.GothamBold
        warn.TextSize = 16
        warn.TextWrapped = true
        Instance.new("UICorner", warn).CornerRadius = UDim.new(0, 8)
    end
    
    CreateBtn("Unlock All (Tüm Kapıları Aç)", Color3.fromRGB(50, 255, 100), BrookhavenScripts.UnlockAll)
    CreateToggle("Anti Kick (Atılma Engel)", BrookhavenScripts.AntiKick, false)
    CreateToggle("Car Fly (Araba Uçur)", BrookhavenScripts.CarFly, false)
    
    local locations = BrookhavenScripts.TeleportLocations()
    
    for name, cframe in pairs(locations) do
        CreateBtn("TP to " .. name, Color3.fromRGB(100, 200, 255), function()
            if GetRootPart() then
                GetRootPart().CFrame = cframe
                CreateNotification("Brookhaven", name .. "'e ışınlandınız!")
            end
        end)
    end
end)

CreateCatBtn("🔫 Arsenal", Color3.fromRGB(255, 150, 50), function()
    ClearContent()
    
    if GameDetected ~= "Arsenal" then
        local warn = Instance.new("TextLabel", ContFrame)
        warn.Size = UDim2.new(1, -20, 0, 60)
        warn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
        warn.Text = "⚠️ BU OYUN ARSENAL DEĞİL!\nBu özellikler çalışmayabilir."
        warn.TextColor3 = Color3.new(1,1,1)
        warn.Font = Enum.Font.GothamBold
        warn.TextSize = 16
        warn.TextWrapped = true
        Instance.new("UICorner", warn).CornerRadius = UDim.new(0, 8)
    end
    
    CreateToggle("ESP + Distance (Mesafeli)", ArsenalScripts.ESPWithDistance, false)
    CreateToggle("Silent Aim (Gizli Nişan)", ArsenalScripts.SilentAim, false)
    CreateToggle("Gun Mods (Silah Modları)", ArsenalScripts.GunMods, false)
    
    CreateBtn("Kill All (Server Exploit)", Color3.fromRGB(255, 50, 50), ArsenalScripts.KillAll)
    
    CreateBtn("TP to Mid", Color3.fromRGB(100, 150, 255), function()
        if GetRootPart() then
            GetRootPart().CFrame = CFrame.new(0, 50, 0)
            CreateNotification("Arsenal", "Orta nokta!")
        end
    end)
end)

CreateCatBtn("🏃 Evade", Color3.fromRGB(255, 255, 100), function()
    ClearContent()
    
    if GameDetected ~= "Evade" then
        local warn = Instance.new("TextLabel", ContFrame)
        warn.Size = UDim2.new(1, -20, 0, 60)
        warn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
        warn.Text = "⚠️ BU OYUN EVADE DEĞİL!\nBu özellikler çalışmayabilir."
        warn.TextColor3 = Color3.new(1,1,1)
        warn.Font = Enum.Font.GothamBold
        warn.TextSize = 16
        warn.TextWrapped = true
        Instance.new("UICorner", warn).CornerRadius = UDim.new(0, 8)
    end
    
    CreateToggle("Auto Evade (Oto Kaç)", EvadeScripts.AutoEvade, false)
    CreateToggle("Projectile ESP (Mermi Göster)", EvadeScripts.ProjectileESP, false)
    CreateToggle("Infinite Stamina (Sonsuz Enerji)", EvadeScripts.InfiniteStamina, false)
    CreateToggle("Speed Boost (Hız Artır)", EvadeScripts.SpeedBoost, false)
    
    CreateBtn("TP to Safe Zone", Color3.fromRGB(100, 255, 100), function()
        if GetRootPart() then
            GetRootPart().CFrame = CFrame.new(0, 100, 0)
            CreateNotification("Evade", "Güvenli bölge!")
        end
    end)
end)

CreateCatBtn("Settings", Color3.fromRGB(100, 100, 100), function()
    ClearContent()
    local btn = Instance.new("TextButton", ContFrame)
    btn.Size = UDim2.new(1, -20, 0, 45)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    btn.BackgroundTransparency = 0.1
    btn.Text = "Menü Tuşu: " .. MenuKeybind.Name
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function()
        btn.Text = "Bir tuşa bas..."
        local inputConnection
        inputConnection = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                MenuKeybind = input.KeyCode
                btn.Text = "Menü Tuşu: " .. MenuKeybind.Name
                inputConnection:Disconnect()
                CreateNotification("Ayarlar", "Menü tuşu: " .. MenuKeybind.Name)
            end
        end)
    end)
    
    CreateBtn("GUI'yi Sıfırla", Color3.fromRGB(200, 50, 50), function()
        ScreenGui:Destroy()
        CreateNotification("Reset", "GUI kapatıldı!")
    end)
    
    CreateBtn("Tüm Özellikleri Kapat", Color3.fromRGB(255, 100, 50), function()
        for k, v in pairs(Connections) do
            ClearConnection(k)
        end
        CreateNotification("Reset", "Tüm özellikler kapatıldı!")
    end)
end)

UserInputService.InputBegan:Connect(function(i, g) 
    if not g and i.KeyCode == MenuKeybind then 
        GuiVisible = not GuiVisible 
        MainFrame.Visible = GuiVisible 
    end 
end)

CreateNotification("ArminHack V17", "Yüklendi! Oyun: " .. GameDetected .. " | Tuş: " .. MenuKeybind.Name)
print("ArminHack V17 LOADED | Game:", GameDetected, "| Keybind:", MenuKeybind.Name)
