-- Auto Farm Blox Fruit only - No Menu - FIX v2
if not game:IsLoaded() then game.Loaded:Wait() end
getgenv().AutoBloxFruitOnly = false
task.wait(0.2)
getgenv().AutoBloxFruitOnly = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

local function notify(t)
    pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title="Auto Fruit",Text=t,Duration=4}) end)
end

local function getChar()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return end
    return char, hum, root
end

-- Trai ten kieu "Magma-Magma", "Light-Light", "Buddha-Buddha"...
local function isFruit(tool)
    if not tool:IsA("Tool") then return false end
    if tool.ToolTip == "Blox Fruit" then return true end
    local a,b = tool.Name:match("^(.+)%-(.+)$")
    if a and b and a == b then return true end
    if tool:FindFirstChild("LeftClickRemote") then return true end
    return false
end

local function equipFruit()
    local char, hum = getChar()
    if not char then return nil end
    for _,v in ipairs(char:GetChildren()) do
        if isFruit(v) then return v end
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _,v in ipairs(bp:GetChildren()) do
            if isFruit(v) then
                hum:EquipTool(v)
                task.wait(0.15)
                return v
            end
        end
    end
    return nil
end

local function getNearestEnemy(root)
    local nearest, dist = nil, math.huge
    local function scan(folder)
        if not folder then return end
        for _,mob in ipairs(folder:GetChildren()) do
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 and mob ~= LocalPlayer.Character then
                local d = (hrp.Position - root.Position).Magnitude
                if d < dist then dist, nearest = d, mob end
            end
        end
    end
    scan(workspace:FindFirstChild("Enemies"))
    if not nearest then scan(workspace) end
    return nearest, dist
end

-- Khong co quai gan thi bay toi diem spawn quai gan nhat
local function getNearestSpawn(root)
    local origin = workspace:FindFirstChild("_WorldOrigin")
    local spawns = origin and origin:FindFirstChild("EnemySpawns")
    if not spawns then return nil end
    local nearest, dist = nil, math.huge
    for _,s in ipairs(spawns:GetDescendants()) do
        if s:IsA("BasePart") then
            local d = (s.Position - root.Position).Magnitude
            if d < dist then dist, nearest = d, s end
        end
    end
    return nearest
end

local target = nil
local SPEED = 320 -- toc do bay fram

-- Bay muot toi muc tieu (teleport xa bi game keo ve nen phai bay)
local function flyTo(root, destPos)
    local pos = destPos + Vector3.new(0,7,0)
    local diff = pos - root.Position
    local dist = diff.Magnitude
    if dist < 8 then
        root.CFrame = CFrame.new(pos, Vector3.new(destPos.X, pos.Y, destPos.Z))
    else
        local step = math.min(dist, SPEED/60)
        local newPos = root.Position + diff.Unit * step
        root.CFrame = CFrame.new(newPos, Vector3.new(destPos.X, newPos.Y, destPos.Z))
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

task.spawn(function()
    local tool = equipFruit()
    notify(tool and ("Dang fram bang: "..tool.Name) or "Khong tim thay trai trong balo!")
    while getgenv().AutoBloxFruitOnly do
        local char = getChar()
        if char then
            local t = equipFruit()
            if t and t.Parent == char then
                pcall(function() t:Activate() end)
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:Button1Down(Vector2.new(0,0))
                    VirtualUser:Button1Up(Vector2.new(0,0))
                end)
            end
        end
        task.wait()
    end
end)

RunService.Heartbeat:Connect(function()
    if not getgenv().AutoBloxFruitOnly then return end
    local char, hum, root = getChar()
    if not char then target = nil return end

    local th = target and target:FindFirstChildOfClass("Humanoid")
    if not target or not target.Parent or not th or th.Health <= 0 or not target:FindFirstChild("HumanoidRootPart") then
        target = getNearestEnemy(root)
    end

    if target then
        flyTo(root, target.HumanoidRootPart.Position)
    else
        local spawnPart = getNearestSpawn(root)
        if spawnPart then flyTo(root, spawnPart.Position) end
    end
end)
