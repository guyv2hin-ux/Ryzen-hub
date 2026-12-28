-- Auto Blox Fruit only - No Menu / No UI / No Skills
-- Bat len la tu danh, khong can bam gi het

if not game:IsLoaded() then game.Loaded:Wait() end
if getgenv().AutoBloxFruitOnly then return end
getgenv().AutoBloxFruitOnly = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Auto Blox Fruit",
        Text = "Da bat - tu danh bang Blox Fruit",
        Duration = 3
    })
end)

local function getChar()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil end
    return char, hum, root
end

local function getFruitTool(char)
    -- dang cam tren tay
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Tool") and (v.ToolTip == "Blox Fruit" or v:FindFirstChild("LeftClickRemote") or v.Name:lower():find("fruit")) then
            return v
        end
    end
    -- trong balo
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, v in ipairs(backpack:GetChildren()) do
            if v:IsA("Tool") and (v.ToolTip == "Blox Fruit" or v:FindFirstChild("LeftClickRemote") or v.Name:lower():find("fruit")) then
                return v
            end
        end
    end
    return nil
end

local function equipFruit()
    local char, hum = getChar()
    if not char then return nil end
    local tool = getFruitTool(char)
    if tool and tool.Parent ~= char then
        hum:EquipTool(tool)
        task.wait(0.1)
    end
    return tool
end

local function getNearestEnemy(root)
    local nearest, dist = nil, math.huge
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local hrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then
            local d = (hrp.Position - root.Position).Magnitude
            if d < dist then
                dist = d
                nearest = mob
            end
        end
    end
    return nearest
end

-- Khoa muc tieu: danh chet con nay moi qua con khac
local target = nil

-- Vong lap danh nhanh nhu vo: chi danh thuong M1, KHONG dung chieu
task.spawn(function()
    while getgenv().AutoBloxFruitOnly do
        local char, hum, root = getChar()
        if char then
            local tool = equipFruit()
            if tool and tool.Parent == char then
                pcall(function() tool:Activate() end)
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:Button1Down(Vector2.new(0,0))
                    VirtualUser:Button1Up(Vector2.new(0,0))
                end)
            end
        end
        task.wait() -- nhanh nhat co the
    end
end)

-- Vong lap bay dung thang tren dau quai
RunService.Heartbeat:Connect(function()
    if not getgenv().AutoBloxFruitOnly then return end
    local char, hum, root = getChar()
    if not char then target = nil return end

    if not target or not target.Parent
        or not target:FindFirstChildOfClass("Humanoid")
        or target:FindFirstChildOfClass("Humanoid").Health <= 0
        or not target:FindFirstChild("HumanoidRootPart") then
        target = getNearestEnemy(root)
    end
    if not target then return end

    local hrp = target.HumanoidRootPart
    -- Dung thang tren dau, khong nam xuong, mat huong ve quai
    local pos = hrp.Position + Vector3.new(0, 7, 0)
    root.CFrame = CFrame.new(pos, Vector3.new(hrp.Position.X, pos.Y, hrp.Position.Z))
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end)
