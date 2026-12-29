-- Cafe Hub - Fruit M1 Only
-- Keeps only continuous Blox Fruit M1 attacks against nearby NPCs.
-- Does not teleport, tween, position-lock, or move the character.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local Env = (type(getgenv) == "function" and getgenv()) or _G
if type(Env.__CafeFruitM1Stop) == "function" then
    pcall(Env.__CafeFruitM1Stop)
end

local ATTACK_RANGE = 100
local ATTACK_DELAY = 0.12
local enabled = false
local generation = 0
local gui

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    local ok, result = pcall(function() return CoreGui end)
    if ok and result then return result end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function getCharacterParts()
    local character = LocalPlayer.Character
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or humanoid.Health <= 0 or not root then return nil end
    return character, humanoid, root
end

local function isFruitTool(item)
    if not item or not item:IsA("Tool") then return false end
    local weaponType = item:GetAttribute("WeaponType")
    return weaponType == "Demon Fruit"
        or item.ToolTip == "Blox Fruit"
        or item.ToolTip == "Demon Fruit"
end

local function findFruitTool(character)
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if character then
        for _, item in ipairs(character:GetChildren()) do
            if isFruitTool(item) then return item end
        end
    end
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if isFruitTool(item) then return item end
        end
    end
    return nil
end

local function equipFruit(character, humanoid)
    local tool = findFruitTool(character)
    if not tool then return nil end
    if tool.Parent ~= character then
        pcall(function() humanoid:EquipTool(tool) end)
        task.wait(0.08)
    end
    local currentCharacter = LocalPlayer.Character
    if currentCharacter then
        for _, item in ipairs(currentCharacter:GetChildren()) do
            if item:IsA("Tool") and item:GetAttribute("WeaponType") == "Demon Fruit" then
                return item
            end
        end
    end
    return nil
end

local function fruitM1(tool, character, playerRoot, targetRoot)
    if not tool or not character or not playerRoot or not targetRoot then
        return false
    end

    local direction = targetRoot.Position - playerRoot.Position
    if direction.Magnitude <= 1 then return false end

    -- Matches the original hub's FruitClick + ClickToward behavior:
    -- LeftClickRemote:FireServer(direction.Unit, 1)
    local remote = tool:FindFirstChild("LeftClickRemote")
    if remote then
        local ok = pcall(function()
            remote:FireServer(direction.Unit, 1)
        end)
        if ok then return true end
    end

    -- Original hub fallback for fruits without a LeftClickRemote.
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local tapRemote = humanoid and humanoid:FindFirstChildOfClass("RemoteFunction")
    if tapRemote then
        local ok = pcall(function()
            tapRemote:InvokeServer("TAP")
        end)
        if ok then return true end
    end

    -- Last fallback: let Roblox's Tool activation path handle the click.
    local activated = pcall(function() tool:Activate() end)
    return activated
end

local function getNearbyEnemies(playerRoot)
    local folder = workspace:FindFirstChild("Enemies")
    if not folder then return {} end

    local targets = {}
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
                local distance = (root.Position - playerRoot.Position).Magnitude
                if distance <= ATTACK_RANGE then
                    targets[#targets + 1] = {root = root, distance = distance}
                end
            end
        end
    end

    table.sort(targets, function(a, b) return a.distance < b.distance end)
    return targets
end

local function updateButton()
    if not gui then return end
    local button = gui:FindFirstChild("Main", true)
    if button then
        button.Text = enabled and "TẮT TỰ ĐÁNH TRÁI" or "BẬT TỰ ĐÁNH TRÁI"
        button.BackgroundColor3 = enabled and Color3.fromRGB(170, 58, 58) or Color3.fromRGB(35, 135, 90)
    end
    local status = gui:FindFirstChild("Status", true)
    if status then status.Text = enabled and "Fruit M1: ĐANG BẬT" or "Fruit M1: ĐANG TẮT" end
end

-- Small touch-friendly interface with one feature only.
gui = Instance.new("ScreenGui")
gui.Name = "CafeFruitM1Only"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local guiParent = getGuiParent()
local parented = pcall(function() gui.Parent = guiParent end)
if not parented then
    pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)
end

local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.Size = UDim2.fromOffset(220, 88)
frame.Position = UDim2.new(0, 18, 0.55, -44)
frame.BackgroundColor3 = Color3.fromRGB(24, 27, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 22)
title.Position = UDim2.fromOffset(8, 3)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "CAFE  •  FRUIT M1"
title.TextColor3 = Color3.fromRGB(240, 243, 248)
title.TextSize = 13
title.Parent = frame

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -16, 0, 18)
status.Position = UDim2.fromOffset(8, 25)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.Text = "Fruit M1: ĐANG TẮT"
status.TextColor3 = Color3.fromRGB(190, 198, 208)
status.TextSize = 11
status.Parent = frame

local button = Instance.new("TextButton")
button.Name = "Main"
button.Size = UDim2.new(1, -16, 0, 34)
button.Position = UDim2.fromOffset(8, 48)
button.BorderSizePixel = 0
button.AutoButtonColor = true
button.Font = Enum.Font.GothamBold
button.Text = "BẬT TỰ ĐÁNH TRÁI"
button.TextColor3 = Color3.new(1, 1, 1)
button.TextSize = 12
button.Parent = frame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = button

button.MouseButton1Click:Connect(function()
    enabled = not enabled
    generation = generation + 1
    local thisGeneration = generation
    updateButton()
    if not enabled then return end

    task.spawn(function()
        while enabled and generation == thisGeneration and gui and gui.Parent do
            local character, humanoid, playerRoot = getCharacterParts()
            if character and humanoid and playerRoot then
                local fruitTool = equipFruit(character, humanoid)
                if fruitTool then
                    local targets = getNearbyEnemies(playerRoot)
                    if #targets == 0 and status then
                        status.Text = "Chưa thấy quái trong phạm vi"
                    end
                    for _, target in ipairs(targets) do
                        if not enabled or generation ~= thisGeneration then break end
                        local currentCharacter, currentHumanoid, currentRoot = getCharacterParts()
                        if currentCharacter and currentHumanoid and currentRoot and target.root.Parent then
                            if (target.root.Position - currentRoot.Position).Magnitude <= ATTACK_RANGE then
                                local didAttack = fruitM1(fruitTool, currentCharacter, currentRoot, target.root)
                                if status then
                                    status.Text = didAttack and "Fruit M1: ĐANG ĐÁNH" or "Không kích hoạt được Fruit M1"
                                end
                                task.wait(ATTACK_DELAY)
                            end
                        end
                    end
                else
                    if status then status.Text = "Không tìm thấy trái Blox Fruit" end
                    task.wait(0.5)
                    if enabled and status then status.Text = "Fruit M1: ĐANG BẬT" end
                end
            end
            task.wait(0.05)
        end
    end)
end)

Env.__CafeFruitM1Stop = function()
    enabled = false
    generation = generation + 1
    pcall(function() if gui then gui:Destroy() end end)
end

updateButton()
