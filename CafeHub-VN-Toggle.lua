-- Cafe Hub - VN Toggle FIX (load SAU script goc)
-- Cach dung: chay script Cafe Hub truoc, roi chay file nay
-- Hoac chay loader o duoi cung

if getgenv()._CafeVN_Loaded then return end
getgenv()._CafeVN_Loaded = true

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

-- 1. NHUNG CHU KHONG DUOC DICH - Ten Tab giu nguyen Tieng Anh
local KEEP_TAB = {
    ["Main"]=true, ["Farm"]=true, ["Sea"]=true, ["Raid"]=true, ["Fruit"]=true,
    ["Shop"]=true, ["Teleport"]=true, ["Misc"]=true, ["Settings"]=true, ["Setting"]=true,
    ["Combat"]=true, ["Auto"]=true, ["ESP"]=true, ["Player"]=true, ["Server"]=true,
    ["Event"]=true, ["Quest"]=true, ["Boss"]=true, ["Material"]=true, ["Mastery"]=true,
    ["PvP"]=true, ["Visual"]=true, ["UI"]=true, ["Info"]=true, ["Credits"]=true,
    ["Cafe Hub"]=true, ["CafeHub"]=true, ["CAFE HUB"]=true,
}

-- 2. BANG DICH - CHI DICH CHU NOI DUNG, KHONG DICH TEN TAB
local VI = {
    ["Auto Farm"]= "Tu Dong Farm",
    ["Auto Farm Level"]= "Tu Dong Farm Level",
    ["Start Farm"]= "Bat Dau Farm",
    ["Stop Farm"]= "Dung Farm",
    ["Auto Quest"]= "Tu Dong Nhan Quest",
    ["Auto Boss"]= "Tu Dong Danh Boss",
    ["Auto Mastery"]= "Tu Dong Luyen Mastery",
    ["Auto Collect"]= "Tu Dong Nhat Do",
    ["Auto Raid"]= "Tu Dong Di Raid",
    ["Auto Sea"]= "Tu Dong Di Bien",
    ["Auto Fruit"]= "Tu Dong Tim Trai",
    ["Auto Store Fruit"]= "Tu Dong Cat Trai",
    ["Auto Teleport"]= "Tu Dong Dich Chuyen",
    ["Teleport to Player"]= "Dich Chuyen Toi Nguoi Choi",
    ["Speed"]= "Toc Do",
    ["Jump Power"]= "Luc Nhay",
    ["WalkSpeed"]= "Toc Do Chay",
    ["No Clip"]= "Xuyen Tuong",
    ["Fly"]= "Bay",
    ["ESP Player"]= "Hien Thi Nguoi Choi",
    ["ESP Fruit"]= "Hien Thi Trai",
    ["ESP Chest"]= "Hien Thi Ruong",
    ["ESP Boss"]= "Hien Thi Boss",
    ["ESP Island"]= "Hien Thi Dao",
    ["Fix Lag"]= "Giam Lag",
    ["FPS Boost"]= "Tang FPS",
    ["Settings"]= "Cai Dat", -- chi khi no la nut trong noi dung, Tab thi da bi KEEP chan o tren
    ["Select Weapon"]= "Chon Vu Khi",
    ["Select Boss"]= "Chon Boss",
    ["Select Material"]= "Chon Nguyen Lieu",
    ["Select Island"]= "Chon Dao",
    ["Select Fruit"]= "Chon Trai",
    ["Select Quest"]= "Chon Nhiem Vu",
    ["Kill Aura"]= "Danh Lan",
    ["Bring Mob"]= "Gom Quai",
    ["Auto Click"]= "Tu Dong Danh",
    ["Auto Haki"]= "Tu Dong Bat Haki",
    ["Auto Equip"]= "Tu Dong Cam Vu Khi",
    ["Hop Server"]= "Doi Server",
    ["Server Hop"]= "Doi Server",
    ["Rejoin"]= "Vao Lai",
    ["Redeem Code"]= "Nhap Code",
    ["Claim Reward"]= "Nhan Thuong",
    ["On"]= "Bat",
    ["Off"]= "Tat",
    ["Enable"]= "Bat",
    ["Disable"]= "Tat",
    ["Search"]= "Tim Kiem",
    ["Close"]= "Dong",
    ["Open"]= "Mo",
    ["Save"]= "Luu",
    ["Load"]= "Tai",
    ["Reset"]= "Dat Lai",
}

local EN = {} -- de tra ve tieng Anh
for k,v in pairs(VI) do EN[v]=k end

getgenv().CafeVN = getgenv().CafeVN == nil and true or getgenv().CafeVN

-- Luu text goc de doi qua lai khong bi dich chong dich
local function getOriginal(inst)
    if not inst:GetAttribute("CafeOrig") then
        inst:SetAttribute("CafeOrig", inst.Text)
    end
    return inst:GetAttribute("CafeOrig")
end

local function isTabLabel(inst)
    -- Neu nam trong Tab bar / la nut Tab thi KHONG dich
    local name = inst.Name:lower()
    if name:find("tab") then return true end
    local p = inst.Parent
    if p and p.Name:lower():find("tab") then return true end
    -- Neu text goc nam trong danh sach giu nguyen
    if KEEP_TAB[getOriginal(inst)] then return true end
    return false
end

local function applyOne(inst)
    if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
    if isTabLabel(inst) then return end
    local orig = getOriginal(inst)
    if getgenv().CafeVN then
        if VI[orig] then
            inst.Text = VI[orig]
            -- Font ho tro tieng Viet: Gotham / Code, tranh font bi mat dau
            pcall(function() inst.Font = Enum.Font.GothamBold end)
        end
    else
        inst.Text = orig
    end
end

local function applyAll()
    for _, gui in ipairs(PG:GetDescendants()) do
        pcall(applyOne, gui)
    end
    -- Ca CoreGui neu UI nam o do (mot so UI lib)
    pcall(function()
        for _, gui in ipairs(game:GetService("CoreGui"):GetDescendants()) do pcall(applyOne, gui) end
    end)
end

-- Theo doi UI moi xuat hien sau khi bat script
PG.DescendantAdded:Connect(function(inst)
    task.wait(0.05)
    pcall(applyOne, inst)
    -- Neu la Frame chua nhieu label thi duyet con
    if inst:IsA("GuiObject") then
        for _, d in ipairs(inst:GetDescendants()) do pcall(applyOne, d) end
    end
end)

-- 3. NUT BAT / TAT VI - EN - nam ngoai UI chinh nen khong bi anh huong
local gui = Instance.new("ScreenGui")
gui.Name = "CafeVN_Toggle"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PG

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 110, 0, 38)
btn.Position = UDim2.new(0, 12, 0, 12)
btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
btn.TextColor3 = Color3.fromRGB(255,255,255)
btn.TextSize = 15
btn.Font = Enum.Font.GothamBold
btn.Text = getgenv().CafeVN and "VI : BAT" or "VI : TAT"
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

-- Keo nut di chuyen
local dragging, dragStart, startPos
btn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = btn.Position
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
game:GetService("UserInputService").InputEnded:Connect(function(i) dragging = false end)

btn.MouseButton1Click:Connect(function()
    getgenv().CafeVN = not getgenv().CafeVN
    btn.Text = getgenv().CafeVN and "VI : BAT" or "VI : TAT"
    btn.BackgroundColor3 = getgenv().CafeVN and Color3.fromRGB(0,170,90) or Color3.fromRGB(30,30,30)
    applyAll()
end)


-- 4. TAB CAI DAT LUON O CUOI CUNG
local function reorderSettingsTab()
    local function isSettingsBtn(inst)
        if not (inst:IsA("TextButton") or inst:IsA("TextLabel")) then return false end
        local t = inst:GetAttribute("CafeOrig") or inst.Text
        return t == "Settings" or t == "Setting" or t == "Cai Dat" or t == "Cài Đặt"
    end
    local function scan(root)
        for _, inst in ipairs(root:GetDescendants()) do
            if isSettingsBtn(inst) then
                -- Cach 1: LayoutOrder cao nhat -> xuong cuoi neu dung UIListLayout / UIGridLayout
                pcall(function() inst.LayoutOrder = 9999 end)
                -- Cach 2: dua xuong cuoi danh sach con cua Parent -> hien thi cuoi cung
                -- (chi ap dung khi Parent la Frame chua cac nut Tab)
                local parent = inst.Parent
                if parent and parent:IsA("GuiObject") then
                    -- dem xem parent co nhieu nut Tab khong moi doi, tranh doi nham nut le
                    local count = 0
                    for _, c in ipairs(parent:GetChildren()) do
                        if c:IsA("TextButton") or c:IsA("TextLabel") then count += 1 end
                    end
                    if count >= 3 then
                        -- trick: doi Parent 2 lan de dua xuong cuoi
                        local oldParent = parent
                        inst.Parent = nil
                        inst.Parent = oldParent
                    end
                end
            end
        end
    end
    pcall(function() scan(PG) end)
    pcall(function() scan(game:GetService("CoreGui")) end)
end

-- Chay lai vai lan vi UI load cham / Tab tao sau
task.spawn(function()
    for i=1, 10 do
        task.wait(0.5)
        reorderSettingsTab()
    end
end)

applyAll()
reorderSettingsTab()
print("[Cafe VN] Da nap - Nut VI o goc trai tren, Tab giu Tieng Anh")
