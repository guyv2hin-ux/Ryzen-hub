if getgenv().__BF_LOADED then
	return getgenv().__BF_RESULT
end

repeat
	wait()
until game:IsLoaded() and game.Players.LocalPlayer
-- Luraph macro stubs (LPH_ATTRIBUTES(VM(NONE)) duoc goi o 4 cho, truoc do khong duoc dinh nghia)
LPH_ATTRIBUTES = LPH_ATTRIBUTES or function(...)
	return ...
end
VM = VM or function(...)
	return ...
end

-- Nang identity thread (loi "lacking capability Plugin") + guard UI de 1 element loi khong lam dung ca script
function ElevateIdentity()
	pcall(function()
		local f = setthreadidentity or setidentity or set_thread_identity or (syn and syn.set_thread_identity) or setthreadcontext
		if f then
			f(8)
		end
	end)
end
ElevateIdentity()

-- Mo rong ban kinh Streaming: neu khong, cac Part spawn quai (EnemySpawns) va
-- chinh con quai trong Workspace.Enemies se KHONG ton tai phia client cho toi
-- khi nhan vat thuc su di toi gan (Roblox StreamingEnabled). Luc do DetectMob
-- va DetectPartSpawnMob deu tra ve nil -> farm dung im cho den khi minh tu chay
-- lai gan. Tat/no rong Streaming ngay tu dau de mob spawn xa cung duoc client
-- nhan biet va script tu di toi duoc.
pcall(function()
	workspace.StreamingEnabled = false
end)
pcall(function()
	workspace.StreamingMinRadius = 1e8
	workspace.StreamingTargetRadius = 1e8
end)

task.spawn(function()
	local env = getgenv()
	local need = {
		"getconnections", "fireclickdetector", "fireproximityprompt", "firetouchinterest", "newcclosure",
		"getrawmetatable", "getnamecallmethod", "setclipboard", "isfolder", "makefolder", "writefile",
		"readfile", "delfile", "sethiddenproperty", "getupvalues", "getupvalue", "setupvalue",
		"queue_on_teleport", "getnilinstances", "Drawing", "hookmetamethod", "request",
	}
	local miss = {}
	for _, n in ipairs(need) do
		if env[n] == nil then
			table.insert(miss, n)
		end
	end
	if not (env.setthreadidentity or env.setidentity or env.set_thread_identity) then
		table.insert(miss, "setthreadidentity")
	end
	local ok, name = pcall(function()
		return identifyexecutor and identifyexecutor() or "unknown"
	end)
	print("[BananaFix] executor:", ok and name or "unknown", "| thieu ham:", #miss > 0 and table.concat(miss, ", ") or "khong")
end)
local function uiStub()
	return setmetatable({}, {
		__index = function()
			return function() end
		end,
		__call = function() end,
	})
end
local function guardUI(obj, label)
	if type(obj) ~= "table" then
		return obj
	end
	return setmetatable({}, {
		__index = function(_, k)
			local v = obj[k]
			if type(v) ~= "function" then
				return v
			end
			return function(...)
				local res = table.pack(pcall(v, ...))
				if not res[1] then
					ElevateIdentity()
					res = table.pack(pcall(v, ...))
				end
				if not res[1] then
					warn(("[BananaFix] %s.%s failed: %s"):format(label, tostring(k), tostring(res[2])))
					return uiStub()
				end
				return guardUI(res[2], label .. "." .. tostring(k)), unpack(res, 3, res.n)
			end
		end,
		__newindex = function(_, k, v)
			obj[k] = v
		end,
	})
end

-- Quest UI check: V1 (PlayerGui.Main.Quest) + V2 (PlayerGui.TrackedQuestFrame)
-- V3 (StarterGui.Main.Quest) khong dung: day la ban mau, khong phan anh quest dang co.
local function readText(inst)
	if not inst then
		return nil
	end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
		return inst.Text ~= "" and inst.Text or nil
	end
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text ~= "" then
			return d.Text
		end
	end
	return nil
end
-- shown = the element and every ancestor GUI is visible / enabled
local function isShown(inst)
	local cur = inst
	while cur and cur ~= game do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		if cur:IsA("ScreenGui") and not cur.Enabled then
			return false
		end
		cur = cur.Parent
	end
	return true
end
-- Fallback when the known quest-UI paths read nothing (other HUD variant, other client language):
-- any shown TextLabel under a GUI whose path contains "quest" and whose text carries a "(n/m)" progress counter.
-- Inference from the screenshot, not verified in-game. Cached and throttled: GetDescendants is expensive.
local _scanLabel, _scanAt, _scanWarned = nil, 0, false
local function scanQuestTitle()
	if _scanLabel and _scanLabel.Parent and _scanLabel.Text ~= "" and isShown(_scanLabel) then
		return _scanLabel.Text
	end
	_scanLabel = nil
	if tick() - _scanAt < 0.5 then
		return nil
	end
	_scanAt = tick()
	local lp = game:GetService("Players").LocalPlayer
	local pg = lp and lp:FindFirstChild("PlayerGui")
	if not pg then
		return nil
	end
	local candidate
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text ~= "" and string.find(d.Text, "%(%d+%s*/%s*%d+%)") and isShown(d) then
			if string.find(string.lower(d:GetFullName()), "quest", 1, true) then
				_scanLabel = d
				return d.Text
			end
			candidate = candidate or d
		end
	end
	if candidate and not _scanWarned then
		_scanWarned = true
		warn("[win] quest counter label found outside a 'quest' path, not used: " .. candidate:GetFullName())
	end
	return nil
end
function GetQuestTitle()
	local lp = game:GetService("Players").LocalPlayer
	local pg = lp and lp:FindFirstChild("PlayerGui")
	if not pg then
		return nil
	end
	-- V1: both HUD variants can exist at once; the live quest may sit under either
	for _, hudName in ipairs({ "Main", "Main (minimal)" }) do
		local main = pg:FindFirstChild(hudName)
		local q = main and main:FindFirstChild("Quest")
		if q and q.Visible then
			local c = q:FindFirstChild("Container")
			local qt = c and c:FindFirstChild("QuestTitle")
			local txt = readText(qt and qt:FindFirstChild("Title"))
			if txt then
				return txt
			end
		end
	end
	-- V2
	local tr = pg:FindFirstChild("TrackedQuestFrame")
	if tr then
		local on = (tr:IsA("ScreenGui") and tr.Enabled) or (tr:IsA("GuiObject") and tr.Visible)
		local fr = tr:FindFirstChild("Frame")
		if on and fr and fr.Visible then
			local txt = readText(fr:FindFirstChild("header"))
			if txt then
				return txt
			end
		end
	end
	return scanQuestTitle()
end
local _rawHasQuest = function()
	return GetQuestTitle() ~= nil
end
local _questSeenUntil = 0
function HasQuest()
	-- Giu trang thai "co quest" trong 1s sau lan cuoi thay UI hien quest,
	-- de tranh doc UI ngay luc dang animation/lag -> tuong nham la mat quest
	-- roi goi lai TakeQuestLevel giua chung, gay farm level chap chon.
	if _rawHasQuest() then
		_questSeenUntil = tick() + 1
		return true
	end
	return tick() < _questSeenUntil
end

-- Lay TOAN BO text cua UI quest (V1 + V2), khong chi moi title.
-- Dung cho cac che do can so ten boss/mob (Elite Hunter, Rainbow Haki, CDK...)
local function collectText(root)
	local out = {}
	if not root then
		return out
	end
	local function add(i)
		if (i:IsA("TextLabel") or i:IsA("TextButton") or i:IsA("TextBox")) and i.Text ~= "" then
			out[#out + 1] = i.Text
		end
	end
	add(root)
	for _, d in ipairs(root:GetDescendants()) do
		add(d)
	end
	return out
end
function GetQuestText()
	local lp = game:GetService("Players").LocalPlayer
	local pg = lp and lp:FindFirstChild("PlayerGui")
	if not pg then
		return ""
	end
	local parts = {}
	local main = pg:FindFirstChild("Main") or pg:FindFirstChild("Main (minimal)")
	local q = main and main:FindFirstChild("Quest")
	if q and q.Visible then
		for _, t in ipairs(collectText(q)) do
			parts[#parts + 1] = t
		end
	end
	local tr = pg:FindFirstChild("TrackedQuestFrame")
	if tr then
		local on = (tr:IsA("ScreenGui") and tr.Enabled) or (tr:IsA("GuiObject") and tr.Visible)
		if on then
			for _, t in ipairs(collectText(tr)) do
				parts[#parts + 1] = t
			end
		end
	end
	if #parts == 0 then
		local fb = scanQuestTitle()
		if fb then
			parts[1] = fb
		end
	end
	return table.concat(parts, " | ")
end
-- Quest hien tai co nhac toi `name` khong (khong phan biet hoa thuong, plain find)
function QuestHas(name)
	if not name then
		return false
	end
	name = tostring(name):lower()
	if GetQuestText():lower():find(name, 1, true) then
		return true
	end
	if GetQuestTitle() and GetQuestTitle():lower():find(name, 1, true) then
		return true
	end
	return false
end
-- Dung cho Elite Hunter: dam bao dang giu quest cua boss `name`.
-- Tra ve true = co the danh boss ngay. Co cooldown de khong abandon/nhan lien tuc khi UI cap nhat cham.
local _lastEliteTake = 0
function EnsureEliteQuest(name)
	if QuestHas(name) then
		return true
	end
	if tick() - _lastEliteTake < 6 then
		return true
	end
	_lastEliteTake = tick()
	local CF = game:GetService("ReplicatedStorage").Remotes.CommF_
	pcall(function()
		if HasQuest() then
			CF:InvokeServer("AbandonQuest")
		end
		CF:InvokeServer("EliteHunter")
	end)
	task.wait(1)
	return QuestHas(name)
end

Settings = {}
HttpService = game:GetService("HttpService")
FolderName = "W"
SaveFileNameGame = "-BloxFruitW.json"
SaveFileName = game.Players.LocalPlayer.Name .. SaveFileNameGame
-- One-time copy of the old save data ("Banana Cat Hub" folder) into the new "W" folder, so saved settings survive the rename.
-- The old folder is left untouched; delete it by hand once you are happy with the new one.
pcall(function()
	local OLD_FOLDER = "Banana Cat Hub"
	if not (isfolder and isfile and readfile and writefile and makefolder) then
		return
	end
	if not isfolder(OLD_FOLDER) then
		return
	end
	if not isfolder(FolderName) then
		makefolder(FolderName)
	end
	local copies = {
		{ OLD_FOLDER .. "/" .. game.Players.LocalPlayer.Name .. "-BloxFruitBNNC.json", FolderName .. "/" .. SaveFileName },
		{ OLD_FOLDER .. "/Jobid.json", FolderName .. "/Jobid.json" },
		{ OLD_FOLDER .. "/NotSameServers.json", FolderName .. "/NotSameServers.json" },
	}
	for _, c in ipairs(copies) do
		if isfile(c[1]) and not isfile(c[2]) then
			writefile(c[2], readfile(c[1]))
		end
	end
end)
function SaveSettings(b, t, A)
	if A ~= nil then
		Settings[b] = Settings[b] or {}
		Settings[b][t] = A
	elseif b ~= nil then
		Settings[b] = t
	end
	if not isfolder(FolderName) then
		makefolder(FolderName)
	end
	writefile(FolderName .. "/" .. SaveFileName, HttpService:JSONEncode(Settings))
end
if getgenv().Config then
	Settings = getgenv().Config
	SaveSettings()
end
function ReadSetting(tries)
	tries = tries or 0
	local b, t = pcall(function()
		if not isfolder(FolderName) then
			makefolder(FolderName)
		end
		return HttpService:JSONDecode(readfile(FolderName .. "/" .. SaveFileName))
	end)
	if b and type(t) == "table" then
		return t
	else
		if tries >= 3 then
			return {}
		end
		SaveSettings()
		return ReadSetting(tries + 1)
	end
end
Settings = ReadSetting()

-- [Cafe hub FIX] KHONG TU CHAY khi vua bat script: tat het toggle tu dong (Auto/ESP/Start Farm/...)
-- Nguoi dung bat tay cai nao thi cai do moi chay. Chi tat gia tri boolean true, khong xoa cau hinh chon (Select/Level/Slider...).
do
    local _prefix = { "Auto", "ESP", "Start Farm", "Farm ", "Farm Mastery", "Kill ", "Kill Boss", "Kill Mob",
        "Teleport", "Spam", "Boost", "Fix Lag", "Noclip", "Follow Player", "Hop ", "Collect", "Attack", "Summon",
        "Auto Level Pipeline", "Show win Status UI" }
    for _k, _v in pairs(Settings) do
        if _v == true and type(_k) == "string" then
            for _, _p in ipairs(_prefix) do
                if _k:sub(1, #_p) == _p then Settings[_k] = false break end
            end
        end
    end
    pcall(SaveSettings)
end
getgenv().Settings = Settings
-- ===================== getgenv().Configs: ban ngoai de nguoi dung tu chinh ma khong dong vao source =====================
-- Dat getgenv().Configs TRUOC dong loadstring chay win (ngoai file public), vi du:
--   getgenv().Configs = {
--       Quest = { ["Dojo Trainer"] = true, ["Dragon Hunter"] = true, ["Katakuri/Bone/Tyrant"] = true, ["Elite Hunter"] = true },
--       AutoLevelPipeline = true,
--       SelectWeapon = "Melee", -- "Melee" | "Sword" | "Blox Fruit"
--       AutoLoad = true,
--       Webhook = { URL = "", Ping = "" }, -- Ping = "everyone" hoac mot UserId dang so
--   }
--   loadstring(game:HttpGet("..."))()
-- Chi anh xa vao cac Settings co that/da chay duoc trong script nay. Chua lam FPS Limit / Hop Fruits / Hop Near
-- vi khong co san trong script goc, can xac nhan truoc khi them (xem tin nhan kem theo).
pcall(function()
	local C = getgenv().Configs
	if type(C) ~= "table" then
		return
	end
	-- Configs.Settings: ghi THANG vao Settings theo ten tinh nang trong menu (toggle bool, slider so,
	-- dropdown chuoi, multi-select bang). Ap dung truoc cac key ten gon ben duoi nen key ten gon se ghi de.
	if type(C.Settings) == "table" then
		for key, value in pairs(C.Settings) do
			local tv = type(value)
			if type(key) == "string" and (tv == "boolean" or tv == "number" or tv == "string") then
				SaveSettings(key, value)
			elseif type(key) == "string" and tv == "table" then
				-- multi-select: { Defense = true, Melee = true } -> thay the toan bo lua chon
				Settings[key] = {}
				for sub, on in pairs(value) do
					if type(sub) == "string" then
						SaveSettings(key, sub, on == true)
					end
				end
			end
		end
	end
	if type(C.Quest) == "table" then
		local QUEST_KEY = {
			["Dojo Trainer"] = "Auto Quest Dojo Trainer",
			["Dragon Hunter"] = "Auto Quest Dragon Hunter",
			["Katakuri/Bone/Tyrant"] = "Auto Quest [Katakuri/Bone/Tyrant]",
			["Elite Hunter"] = "Auto Elite Hunter",
		}
		for niceName, realKey in pairs(QUEST_KEY) do
			if C.Quest[niceName] ~= nil then
				SaveSettings(realKey, C.Quest[niceName] == true)
			end
		end
	end
	if getgenv().AutoExecute == true then
		-- AutoExecute = true: tu nap lai script (kem Configs) sau moi lan hop/teleport -> can Auto Load Script
		SaveSettings("Auto Load Script", true)
	end
	-- PVP = { Enabled = true, Weapon = "Auto"|"Melee"|"Sword"|"Gun", Dragonstorm = true }
	if type(C.PVP) == "table" then
		if C.PVP.Enabled ~= nil then
			SaveSettings("Auto PVP", C.PVP.Enabled == true)
		end
		if type(C.PVP.Weapon) == "string" then
			SaveSettings("PVP Weapon", C.PVP.Weapon)
		end
		if C.PVP.RandomTarget ~= nil then
			SaveSettings("PVP Random Target", C.PVP.RandomTarget == true)
		end
		if C.PVP.AvoidSafeZone ~= nil then
			SaveSettings("PVP Avoid Safe Zone", C.PVP.AvoidSafeZone == true)
		end
		if C.PVP.Dragonstorm ~= nil then
			SaveSettings("PVP Prefer Dragonstorm", C.PVP.Dragonstorm == true)
		end
	end
	if C.Kaitun == true then
		-- Che do Kaitun: tu bat pipeline + tu nap lai script, menu bi an (xem khoi Kaitun phia sau)
		SaveSettings("Auto Level Pipeline", true)
		SaveSettings("Auto Load Script", true)
	end
	if C.AutoLevelPipeline ~= nil then
		SaveSettings("Auto Level Pipeline", C.AutoLevelPipeline == true)
	end
	if type(C.PVP) == "table" and C.PVP.Enabled == true then
		SaveSettings("Auto Level Pipeline", false) -- PVP va farm level tranh nhau di chuyen
	end
	if type(C.SelectWeapon) == "string" and C.SelectWeapon ~= "" then
		SaveSettings("Select Weapon", C.SelectWeapon)
	end
	if C.AutoLoad ~= nil then
		SaveSettings("Auto Load Script", C.AutoLoad == true)
	end
	-- Cac muc kieu "Duck Hub" co that trong script nay (muc nao khong co thi bo qua, khong lam gi)
	if type(C.Team) == "string" and (C.Team == "Pirate" or C.Team == "Pirates" or C.Team == "Marine" or C.Team == "Marines") then
		SaveSettings("Select Team", (C.Team:sub(1, 1) == "P") and "Pirate" or "Marine")
	end
	if C.FpsBoost ~= nil and C.BoostFps == nil then
		SaveSettings("Boost Fps", C.FpsBoost == true)
	end
	if C.BlackScreen ~= nil then
		SaveSettings("Black Screen", C.BlackScreen == true)
	end
	if C.CursedDualKatana ~= nil then
		SaveSettings("Auto CDK", C.CursedDualKatana == true)
	end
	if C.SoulGuitar ~= nil then
		SaveSettings("Auto Soul Guitar", C.SoulGuitar == true)
	end
	if C.BuyHakiColor ~= nil then
		SaveSettings("Auto Buy Haki Color", C.BuyHakiColor == true)
	end
	if tonumber(C.SpeedTween) then
		SaveSettings("Speed Tween ", math.clamp(tonumber(C.SpeedTween), 0, 1000))
	end
	if tonumber(C.FixLag) then
		local names = { [0] = "Off", [1] = "1 - Light", [2] = "2 - Medium", [3] = "3 - Extreme (3D off)" }
		SaveSettings("Fix Lag Level", names[math.clamp(math.floor(tonumber(C.FixLag)), 0, 3)])
	end
	if tonumber(C.AttackInterval) then
		SaveSettings("Attack Interval", math.clamp(tonumber(C.AttackInterval), 0, 2))
	end
	if tonumber(C.AttackBurst) then
		SaveSettings("Attack Burst", math.clamp(math.floor(tonumber(C.AttackBurst)), 1, 20))
	end
	if C.BoostFps ~= nil then
		-- Toggle nay chay 1 lan luc load (xoa texture/particle/hieu ung, ha Quality, goi Optimize goc cua game).
		-- Default=true o day duoc cac toggle trong WrenchMenu tu dong "fire" sau khi UI dung xong (queueDefault),
		-- nen chi can luu Settings la du, khong can goi SetValue rieng.
		SaveSettings("Boost Fps", C.BoostFps == true)
	end
	-- Alias kieu hub khac: WebhookUrl = "..." (tuong duong Webhook.URL)
	if type(C.WebhookUrl) == "string" and C.WebhookUrl ~= "" and not (type(C.Webhook) == "table" and C.Webhook.URL) then
		SaveSettings("Input Url Webhook", C.WebhookUrl)
	end
	-- Buy Haki = { Skyjump = true, Buso = true, Soru = true, Observation = true }
	-- Goi dung cac remote cua 4 nut trong tab Shop (Skyjump/Buso/Soru/Observation), chi chay 1 lan sau khi load.
	-- Khong du Beli thi server tu tu choi. Tat ca nam trong pcall, loi cung khong lam hong script.
	if type(C["Buy Haki"]) == "table" then
		task.spawn(function()
			task.wait(8)
			local CommF = game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 30)
			CommF = CommF and CommF:WaitForChild("CommF_", 30)
			if not CommF then
				return
			end
			local list = {
				{ "Skyjump", "BuyHaki", "Geppo" },
				{ "Buso", "BuyHaki", "Buso" },
				{ "Soru", "BuyHaki", "Soru" },
				{ "Observation", "KenTalk", "Buy" },
			}
			for _, it in ipairs(list) do
				if C["Buy Haki"][it[1]] == true then
					pcall(function()
						CommF:InvokeServer(it[2], it[3])
					end)
					task.wait(1)
				end
			end
		end)
	end
	-- Hop toi uu: Auto Hop API = { DoughKing, Darkbeard, CakePrince } -> bat cac toggle "Hop Find ..." co that
	-- (RipIndra da duoc Pipeline.HopForChalice lo; FullMoon / SoulReaper / PirateRaid chua co toggle hop rieng nen bo qua)
	if type(C["Auto Hop API"]) == "table" then
		local HOPMAP = {
			DoughKing = "Hop Find Dough King",
			Darkbeard = "Hop Find Darkbeard",
			CakePrince = "Hop Find Katakuri",
		}
		for nice, realKey in pairs(HOPMAP) do
			if C["Auto Hop API"][nice] ~= nil then
				SaveSettings(realKey, C["Auto Hop API"][nice] == true)
			end
		end
	end
	-- TimeHopServer: giay cho truoc moi lan hop (0 - 60); ChestHop: so ruong nhat truoc khi hop (0 - 100)
	if tonumber(C.TimeHopServer) then
		SaveSettings("Time Hop Server", math.clamp(tonumber(C.TimeHopServer), 0, 60))
	end
	if tonumber(C.ChestHop) then
		SaveSettings("Value Collect Chest to Hop", math.clamp(tonumber(C.ChestHop), 0, 100))
	end
	if type(C.Webhook) == "table" then
		if type(C.Webhook.URL) == "string" then
			SaveSettings("Input Url Webhook", C.Webhook.URL)
		end
		if type(C.Webhook.Ping) == "string" and C.Webhook.Ping ~= "" then
			SaveSettings("Ping Discord", true)
			SaveSettings("Input Discord Ping", C.Webhook.Ping)
		end
	end
	-- Tuy chon chay ngay luc load (khong luu vao Settings, doc lai tu Configs moi lan chay)
	-- FpsCap = so (vd 60) | RemoveSFX = true (tat toan bo am thanh) | BlockAcc = true (xoa phu kien/accessory tren nhan vat)
	task.spawn(function()
		if tonumber(C.FpsCap) and setfpscap then
			pcall(setfpscap, math.clamp(math.floor(tonumber(C.FpsCap)), 1, 1000))
		end
		if C.RemoveSFX == true then
			pcall(function()
				UserSettings():GetService("UserGameSettings").MasterVolume = 0
			end)
			local function mute(o)
				if o:IsA("Sound") then
					o.Volume = 0
					pcall(function()
						o:Stop()
					end)
				end
			end
			local n = 0
			for _, o in ipairs(game:GetDescendants()) do
				mute(o)
				n = n + 1
				if n % 400 == 0 then
					task.wait()
				end
			end
			game.DescendantAdded:Connect(mute)
		end
		if C.BlockAcc == true then
			local function strip(o)
				if o:IsA("Accessory") then
					pcall(function()
						o:Destroy()
					end)
				end
			end
			local n = 0
			for _, o in ipairs(workspace:GetDescendants()) do
				strip(o)
				n = n + 1
				if n % 400 == 0 then
					task.wait()
				end
			end
			workspace.DescendantAdded:Connect(strip)
		end
	end)
end)
-- ===================== end getgenv().Configs =====================
function PrepareMultiSelectList(b, t, A)
	local a = {}
	for s in pairs(b) do
		local b = t and t[s]
		if b == nil then
			a[s] = A and true or false
		else
			a[s] = b
		end
	end
	return a
end
function EnsureAllTrueDefaults(b, t)
	if type(Settings[b]) ~= "table" then
		Settings[b] = {}
	end
	local A = false
	for a, a in ipairs(t) do
		if Settings[b][a] == nil then
			Settings[b][a] = true
			A = true
		end
	end
	if A then
		for t, A in pairs(Settings[b]) do
			SaveSettings(b, t, A)
		end
	end
end
repeat
	wait()
until game:FindFirstChild("CoreGui")
repeat
	wait()
until not game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("LoadingScreen")
repeat
	wait()
until game:IsLoaded() and (game.Players.LocalPlayer:FindFirstChild("DataLoaded"))
function FireButton(b)
	b.Selectable = true
	game:GetService("GuiService").SelectedObject = b
	game:GetService("VirtualInputManager"):SendKeyEvent(true, "Return", false, b)
	game:GetService("VirtualInputManager"):SendKeyEvent(false, "Return", false, b)
	b.Activated:Connect(function()
		game:GetService("GuiService").SelectedObject = nil
	end)
end
repeat
	wait()
until game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)")
	or (game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main"))
local b = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)")
	or (game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main"))
repeat
	wait()
until b:FindFirstChild("ChooseTeam")
repeat
	task.wait()
	pcall(function()
		local choose = b:FindFirstChild("ChooseTeam")
		if choose then
			local isPirate = Settings["Select Team"] == "Pirate"
			FireButton(choose.Container[isPirate and "Pirates" or "Marines"].Frame.TextButton)
			wait(1)
		end
	end)
until not b.Parent or not b:FindFirstChild("ChooseTeam") or not b.ChooseTeam.Visible
game:GetService("GuiService").SelectedObject = nil
repeat
	wait()
until game:IsLoaded() and game.Players.LocalPlayer
repeat
	wait()
until game:FindFirstChild("CoreGui")
getgenv().ExploitReq = (syn and syn.request)
	or (identifyexecutor and identifyexecutor() == "Fluxus" and request)
	or http_request
	or (http and http.request)
	or request
	or requests
getgenv().request = getgenv().request or getgenv().ExploitReq
if getgenv().LoadScript then
	return print("Double UI")
end
getgenv().CheckPlaceId = game.PlaceId == 100117331123089 and 100117331123089 or 7449423635
getgenv().CheckPlaceId2 = game.PlaceId == 4442272183 and 4442272183 or 79091703265657
getgenv().CheckPlaceId3 = game.PlaceId == 2753915549 and 2753915549 or 85211729168715
getgenv().LoadScript = true
local t = game.Players.LocalPlayer
getgenv().getupvalue = debug.getupvalue
getgenv().getupvalues = debug.getupvalues
wOrigin = game:GetService("Workspace"):WaitForChild("_WorldOrigin")
CommF = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_")
vu = game:GetService("VirtualUser")
game:GetService("Players").LocalPlayer.Idled:connect(function()
	vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	wait(1)
	vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)
local A = (function()
-- WrenchMenu.lua
-- Self-contained replacement for the obfuscated UI library that banana.lua used to load from
-- raw.githubusercontent.com/obiiyeuem/vthangsitink/.../zzzz.lua.
-- The API below was derived from banana.lua's own call sites (CreateMain, CreatePage, CreateSection,
-- CreateToggle/Button/Label/Slider/Dropdown/Box/Bind, CreateNoti, Options, SetStage, GetNewList, ...),
-- not from the old library's source (it is Luraph-obfuscated and cannot be read).
-- Returns the library table. Not run in-game by the author of this file.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

-- banana.lua's "Toggle GUI" bind looks this exact name up in CoreGui, so it is kept.
local GUI_NAME = "Cafe hub - blox fruit GUI"
local AUX_NAME = "Wrench Menu Aux"
-- Saved toggles are re-fired once the script calls Lib.FlushDefaults(); this is the safety net if it never does.
local FLUSH_FALLBACK_SECONDS = 20

local Theme = {
	Bg = Color3.fromRGB(13, 13, 22),
	Panel = Color3.fromRGB(19, 19, 32),
	Row = Color3.fromRGB(27, 27, 44),
	RowHover = Color3.fromRGB(36, 36, 58),
	Accent = Color3.fromRGB(124, 92, 255),
	Text = Color3.fromRGB(235, 235, 245),
	SubText = Color3.fromRGB(140, 140, 165),
	Off = Color3.fromRGB(46, 46, 66),
	Stroke = Color3.fromRGB(48, 44, 84),
}

local Lib = { Options = {} }
local VI = {
-- pages
["ESP"]="ESP",
["Farming Other"]="Farm Khác",
["Farming"]="Farm",
["Fruit and Raid, Dungeon"]="Trái, Raid, Dungeon",
["Get and Upgrade Items"]="Lấy & Nâng Cấp Đồ",
["Hold and Select Skill"]="Giữ & Chọn Skill",
["LocalPlayer"]="Người Chơi",
["PVP"]="PVP",
["Sea Event"]="Sự Kiện Biển",
["Setting Farm"]="Cài Đặt Farm",
["Setting"]="Cài Đặt",
["Shop"]="Cửa Hàng",
["Stack Farming"]="Farm Chồng",
["Status And Server"]="Trạng Thái & Server",
["Tab Webhook"]="Webhook",
["Upgrade Race"]="Nâng Cấp Tộc",
["Volcano Event"]="Sự Kiện Núi Lửa",
-- sections
["Abilities Shop"]="Cửa Hàng Kỹ Năng",
["Attack All Mobs"]="Đánh Mọi Quái",
["Auto Boss"]="Tự Đánh Boss",
["Auto Kill Mob"]="Tự Giết Quái",
["Auto World"]="Tự Chuyển Thế Giới",
["Berry"]="Berry",
["Boat Setting"]="Cài Đặt Thuyền",
["Boss Darkbeard"]="Boss Darkbeard",
["Boss Dough King"]="Boss Dough King",
["Boss Rip Indra"]="Boss Rip Indra",
["Boss Soul Reaper"]="Boss Soul Reaper",
["Devil Fruit"]="Trái Ác Quỷ",
["Dungeon"]="Dungeon",
["Event Easter"]="Sự Kiện Phục Sinh",
["Event Game"]="Sự Kiện Game",
["Farm Chest"]="Farm Rương",
["Farm Observation"]="Farm Ken",
["Farming Material"]="Farm Nguyên Liệu",
["Farming Volcano"]="Farm Núi Lửa",
["Fighting Shop"]="Cửa Hàng Võ",
["Fishing"]="Câu Cá",
["Fully Volcano"]="Núi Lửa Trọn Gói",
["Get Items"]="Lấy Vật Phẩm",
["Hold Skills"]="Giữ Skill",
["Join Dungeon"]="Vào Dungeon",
["Kill Trial"]="Giết Trial",
["Kitsune Event"]="Sự Kiện Kitsune",
["Leviathan Event"]="Sự Kiện Leviathan",
["Local Player"]="Người Chơi",
["MISC PVP"]="PVP Khác",
["Mastery Farm"]="Farm Mastery",
["Mastery Weapon"]="Mastery Vũ Khí",
["Misc Shop"]="Cửa Hàng Khác",
["Multi Raid"]="Raid Nhiều Người",
["Quest Dragon"]="Nhiệm Vụ Dragon",
["Race Draco"]="Tộc Draco",
["Race Normal"]="Tộc Thường",
["Race V4"]="Tộc V4",
["Raid Law"]="Raid Law",
["Raids"]="Raid",
["Select Skills"]="Chọn Skill",
["Server"]="Server",
["Settings"]="Cài Đặt",
["Settings Volcano"]="Cài Đặt Núi Lửa",
["Status"]="Trạng Thái",
["Upgrade Weapon"]="Nâng Cấp Vũ Khí",
["win Status UI"]="Thanh Trạng Thái win",
["Webhook"]="Webhook",
-- titles
["% Health Player"]="% Máu Người Chơi",
["Account Buy Chip"]="Tài Khoản Mua Chip",
["Account Pick Slot Raid"]="Tài Khoản Chọn Slot Raid",
["Account Start Dungeon"]="Tài Khoản Bắt Đầu Dungeon",
["Acient One Draco Status"]="Trạng Thái Acient One Draco",
["Acient One Status"]="Trạng Thái Acient One",
["Attack Burst"]="Số Đòn Mỗi Nhịp",
["Attack Darkbeard"]="Đánh Darkbeard",
["Attack Dough King"]="Đánh Dough King",
["Attack Multi Segments Leviathan"]="Đánh Nhiều Đoạn Leviathan",
["Attack No Animation "]="Đánh Không Hoạt Ảnh ",
["Attack Rip Indra"]="Đánh Rip Indra",
["Attack Soul Reaper"]="Đánh Soul Reaper",
["Auto Accept Quest Fishing"]="Tự Nhận Nhiệm Vụ Câu Cá",
["Auto Aimbot"]="Tự Ngắm",
["Auto Aimbot Gun"]="Tự Ngắm Súng",
["Auto Attack All Mob and Boss"]="Tự Đánh Mọi Quái và Boss",
["Auto Attack Dungeon"]="Tự Đánh Dungeon",
["Auto Attack Leviathan"]="Tự Đánh Leviathan",
["Auto Awake Fruit"]="Tự Thức Tỉnh Trái",
["Auto Buy Boat Beast Hunter"]="Tự Mua Thuyền Beast Hunter",
["Auto Buy Chip and Attack Law"]="Tự Mua Chip và Đánh Law",
["Auto Buy Gear"]="Tự Mua Gear",
["Auto Buy Gear Draco"]="Tự Mua Gear Draco",
["Auto Buy Haki Color"]="Tự Mua Màu Haki",
["Auto Buy Legendary Sword"]="Tự Mua Kiếm Huyền Thoại",
["Auto Buy Spy"]="Tự Mua Spy",
["Auto CDK"]="Tự Làm CDK",
["Auto Change Dragonstorm When Kill Boat"]="Tự Đổi Dragonstorm Khi Giết Thuyền",
["Auto Change Dragonstorm With Skull Guitar"]="Tự Đổi Dragonstorm Với Skull Guitar",
["Auto Chest"]="Tự Nhặt Rương",
["Auto Chest Hop"]="Tự Nhặt Rương Và Đổi Server",
["Auto Choose Gears"]="Tự Chọn Gear",
["Auto Click"]="Tự Click",
["Auto Collect Berry"]="Tự Nhặt Berry",
["Auto Collect Bone"]="Tự Nhặt Xương",
["Auto Collect Egg"]="Tự Nhặt Trứng",
["Auto Collect Egg Easter"]="Tự Nhặt Trứng Phục Sinh",
["Auto Collect Soul Ember"]="Tự Nhặt Soul Ember",
["Auto Craft Item Shark Anchor"]="Tự Chế Shark Anchor",
["Auto Crafting Volcanic Magnet"]="Tự Chế Volcanic Magnet",
["Auto Destroy IDK"]="Tự Phá IDK",
["Auto Dodge Skill Mobs"]="Tự Né Skill Quái",
["Auto Dodge Skill Seabeast"]="Tự Né Skill Seabeast",
["Auto Dodge Skill Terrorshark"]="Tự Né Skill Terrorshark",
["Auto Elite Hunter"]="Tự Săn Elite",
["Auto Event Prehistoric Island"]="Tự Làm Sự Kiện Đảo Tiền Sử",
["Auto Factory"]="Tự Đánh Nhà Máy",
["Auto Farm Mastery 600 Melees"]="Tự Farm Mastery 600 Võ",
["Auto Farm Mastery 600 Sword In Inventory"]="Tự Farm Mastery 600 Kiếm Trong Kho",
["Auto Find Leviathan"]="Tự Tìm Leviathan",
["Auto Find Mirage"]="Tự Tìm Mirage",
["Auto Find Prehistoric Island"]="Tự Tìm Đảo Tiền Sử",
["Auto Finish Train Draco Quest"]="Tự Hoàn Thành Nhiệm Vụ Luyện Draco",
["Auto Finish Train Quest"]="Tự Hoàn Thành Nhiệm Vụ Luyện",
["Auto Fire Shoot Heart Leviathan"]="Tự Bắn Tim Leviathan",
["Auto Fishing"]="Tự Câu Cá",
["Auto Get Cyborg"]="Tự Lấy Cyborg",
["Auto Get Cyborg Hop Collect Chest"]="Tự Lấy Cyborg, Đổi Server Nhặt Rương",
["Auto Get Fully Cyborg"]="Tự Lấy Cyborg Trọn Gói",
["Auto Get Ghoul"]="Tự Lấy Ghoul",
["Auto Get Rainbow Haki"]="Tự Lấy Haki Cầu Vồng",
["Auto Join Dungeon"]="Tự Vào Dungeon",
["Auto Load Script"]="Tự Tải Lại Script",
["Auto Multi Raid"]="Tự Raid Nhiều Người",
["Auto New World"]="Tự Qua Thế Giới 2",
["Auto Open Chest"]="Tự Mở Rương",
["Auto Pick Card Dungeon"]="Tự Chọn Thẻ Dungeon",
["Auto Pirate Raid"]="Tự Đánh Raid Hải Tặc",
["Auto Pull Lever"]="Tự Kéo Cần Gạt",
["Auto Quest Dojo Trainer"]="Tự Nhận Nhiệm Vụ Dojo",
["Auto Quest Dragon Hunter"]="Tự Nhận Nhiệm Vụ Dragon Hunter",
["Auto Quest [Katakuri/Bone/Tyrant]"]="Tự Nhận Nhiệm Vụ [Katakuri/Xương/Tyrant]",
["Auto Raid"]="Tự Raid",
["Auto Repair Ur Ship"]="Tự Sửa Thuyền",
["Auto Reset Character"]="Tự Reset Nhân Vật",
["Auto Saber"]="Tự Lấy Saber",
["Auto Sea Event"]="Tự Làm Sự Kiện Biển",
["Auto Sea Event With Friend"]="Tự Làm Sự Kiện Biển Cùng Bạn",
["Auto Sell Fishing"]="Tự Bán Đồ Câu Cá",
["Auto Slap Battle"]="Tự Slap Battle",
["Auto Soul Guitar"]="Tự Lấy Soul Guitar",
["Auto Spawn Kitsune Island"]="Tự Gọi Đảo Kitsune",
["Auto Start Leviathan"]="Tự Bắt Đầu Leviathan",
["Auto Stats"]="Tự Cộng Điểm",
["Auto Store Fruit"]="Tự Cất Trái",
["Auto Summon Rip Indra"]="Tự Triệu Hồi Rip Indra",
["Auto Summon Soul Ember"]="Tự Triệu Hồi Soul Ember",
["Auto TTK"]="Tự Lấy TTK",
["Auto Third World"]="Tự Qua Thế Giới 3",
["Auto Touch Pad Haki"]="Tự Chạm Bệ Haki",
["Auto Trade Azure Ember"]="Tự Đổi Azure Ember",
["Auto Trade Bone"]="Tự Đổi Xương",
["Auto Translate"]="Tự Dịch",
["Auto Trial"]="Tự Làm Trial",
["Auto Trial Draco"]="Tự Làm Trial Draco",
["Auto Turn On Buso"]="Tự Bật Buso",
["Auto Turn On Observation"]="Tự Bật Ken",
["Auto Turn On V3"]="Tự Bật V3",
["Auto Turn On V3 Near Door"]="Tự Bật V3 Gần Cửa",
["Auto Turn On V4"]="Tự Bật V4",
["Auto Tushita"]="Tự Lấy Tushita",
["Auto Tween To Event Fishing Spot"]="Tự Bay Tới Điểm Câu Sự Kiện",
["Auto UP Observation V2"]="Tự Nâng Ken V2",
["Auto Upgrade Gun Inventory"]="Tự Nâng Cấp Súng Trong Kho",
["Auto Upgrade Race V2-V3"]="Tự Nâng Tộc V2-V3",
["Auto Upgrade Race V2-V3 Draco"]="Tự Nâng Tộc V2-V3 Draco",
["Auto Upgrade Sword Inventory"]="Tự Nâng Cấp Kiếm Trong Kho",
["Auto Yama"]="Tự Lấy Yama",
["Auto Yoru Mini"]="Tự Lấy Yoru Mini",
["Auto Yoru Mini (Hop Server)"]="Tự Lấy Yoru Mini (Đổi Server)",
["Auto rejoin Disconnect"]="Tự Vào Lại Khi Mất Kết Nối",
["Banana Hub Notification"]="Thông Báo",
["Black Leg"]="Black Leg",
["Black Screen"]="Màn Hình Đen",
["Blox Fruit"]="Blox Fruit",
["Blox Fruit Sniper Shop"]="Cửa Hàng Sniper Trái",
["Boost Fps"]="Tăng FPS",
["Bring All Mobs"]="Gom Toàn Bộ Quái",
["Bring Mob"]="Gom Quái",
["Bring Mob Count"]="Số Lượng Quái Gom",
["Buso Haki [ $25,000 Beli ]"]="Buso Haki [ $25,000 Beli ]",
["Buy Blox Fruit Sniper Shop"]="Mua Ở Cửa Hàng Sniper Trái",
["Buy Dual Flintlock"]="Mua Dual Flintlock",
["Buy Race Cyborg"]="Mua Tộc Cyborg",
["Buy Race Ghoul"]="Mua Tộc Ghoul",
["Buy Spy"]="Mua Spy",
["Change JumpPower"]="Đổi Sức Nhảy",
["Change Size Reel"]="Đổi Kích Thước Cuộn",
["Change Speed Boat"]="Đổi Tốc Độ Thuyền",
["Change Team"]="Đổi Phe",
["Change WalkSpeed"]="Đổi Tốc Độ Chạy",
["Collect Chest When Server Spawn\10God's Chalice or Fist of Darkness"]="Nhặt Rương Khi Server Có\10God's Chalice hoặc Fist of Darkness",
["Copy Config"]="Sao Chép Cấu Hình",
["Copy JobId"]="Sao Chép JobId",
["Death Step"]="Death Step",
["Distance Farm Aura"]="Khoảng Cách Aura Farm",
["Distance Teleport Y"]="Khoảng Cách Dịch Chuyển Y",
["Dragon Breath"]="Dragon Breath",
["Dragon Talon"]="Dragon Talon",
["Drive Boat To Hydra"]="Lái Thuyền Tới Hydra",
["Drive Boat To Tiki"]="Lái Thuyền Tới Tiki",
["ESP Berry"]="ESP Berry",
["ESP Fruit"]="ESP Trái",
["ESP Island"]="ESP Đảo",
["ESP Player"]="ESP Người Chơi",
["ESP Tab"]="Tab ESP",
["Electric Claw"]="Electric Claw",
["Electro"]="Electro",
["Elite"]="Elite",
["Eyes Summon Tyrant"]="Mắt Triệu Hồi Tyrant",
["Farm Mastery"]="Farm Mastery",
["Farm Material"]="Farm Nguyên Liệu",
["Farm Observation"]="Farm Ken",
["Farm Observation [ Hop Server ]"]="Farm Ken [ Đổi Server ]",
["Farming"]="Farm",
["Farming Other"]="Farm Khác",
["Fishman Karate"]="Fishman Karate",
["Fix UI Button Game"]="Sửa Nút UI Game",
["Fly Boat"]="Thuyền Bay",
["Frozen Dimension"]="Frozen Dimension",
["Fruit and Raid and Dungeon Tab"]="Tab Trái, Raid và Dungeon",
["Fully Event Prehistoric Island"]="Sự Kiện Đảo Tiền Sử Trọn Gói",
["Fully Trial Draco"]="Trial Draco Trọn Gói",
["Get Fruit In Inventory Low Beli"]="Lấy Trái Trong Kho Khi Ít Beli",
["Get and Upgrade Items Tab"]="Tab Lấy & Nâng Cấp Đồ",
["God Human"]="God Human",
["Health %"]="Máu %",
["Hop Find Berry"]="Đổi Server Tìm Berry",
["Hop Find Darkbeard"]="Đổi Server Tìm Darkbeard",
["Hop Find Dough King"]="Đổi Server Tìm Dough King",
["Hop Find Katakuri"]="Đổi Server Tìm Katakuri",
["Hop Server"]="Đổi Server",
["Hop Server Find Boss"]="Đổi Server Tìm Boss",
["Hop Server Find Boss Cursed Captain"]="Đổi Server Tìm Boss Cursed Captain",
["Hop Server Less People"]="Đổi Server Ít Người",
["Hop Server [ Haki color or Legendary Sword]"]="Đổi Server [ Màu Haki hoặc Kiếm Huyền Thoại ]",
["Hop Server [ Next Night or Near Full Moon > 2m ]"]="Đổi Server [ Đêm Sau hoặc Gần Trăng Tròn > 2p ]",
["Hop Server [Trial Or Pull Lever]"]="Đổi Server [Trial hoặc Kéo Cần Gạt]",
["Hop Sever Raid"]="Đổi Server Raid",
["Ignore Attack Katakuri"]="Bỏ Qua Đánh Katakuri",
["Ignore Collect Bone [ Fully ]"]="Bỏ Qua Nhặt Xương [ Trọn Gói ]",
["Ignore Craft Volcanic Magnet [ Fully Draco ]"]="Bỏ Qua Chế Volcanic Magnet [ Draco Trọn Gói ]",
["Ignore Craft Volcanic Magnet [ Fully ]"]="Bỏ Qua Chế Volcanic Magnet [ Trọn Gói ]",
["Input Discord Ping (Everyone/ID)"]="Nhập Ping Discord (Everyone/ID)",
["Input JobId Normal And JobId win"]="Nhập JobId Thường Và JobId win",
["Input JumpPower"]="Nhập Sức Nhảy",
["Input Url Webhook"]="Nhập URL Webhook",
["Input WalkSpeed"]="Nhập Tốc Độ Chạy",
["Join JobId"]="Vào JobId",
["Just Use Skill when Player Active Ken"]="Chỉ Dùng Skill Khi Người Chơi Bật Ken",
["Kill All Boss"]="Giết Mọi Boss",
["Kill Aura Only Raid And Volcano"]="Kill Aura Chỉ Raid Và Núi Lửa",
["Kill Aura With DragonStorm"]="Kill Aura Với DragonStorm",
["Kill Boss"]="Giết Boss",
["Kill Mob"]="Giết Quái",
["Kill players When complete Trial"]="Giết Người Chơi Khi Xong Trial",
["Load config in Web"]="Tải Cấu Hình Từ Web",
["LocalPlayer"]="Người Chơi",
["Min Player Join Dungeon"]="Số Người Tối Thiểu Vào Dungeon",
["Mirage"]="Mirage",
["Moon"]="Trăng",
["Multi Find Leviathan"]="Tìm Leviathan Nhiều Người",
["Multi Trial"]="Trial Nhiều Người",
["Next Time Spawn Fist of Darkness or God's Chalice"]="Lần Sau Xuất Hiện Fist of Darkness hoặc God's Chalice",
["No Frog"]="Không Ếch",
["Noclip"]="Xuyên Tường",
["Noti Profile"]="Thông Báo Hồ Sơ",
["Observation haki [ $750,000 Beli ]"]="Ken Haki [ $750,000 Beli ]",
["Open Color"]="Mở Màu",
["Open Devil Fruit Shop"]="Mở Cửa Hàng Trái Ác Quỷ",
["Open Devil Fruit Shop Mirage"]="Mở Cửa Hàng Trái Ác Quỷ Mirage",
["Open Easter Shop"]="Mở Cửa Hàng Phục Sinh",
["Open Gui Server Browser (Low Player and Ping)"]="Mở Danh Sách Server (Ít Người, Ping Thấp)",
["Open Title"]="Mở Danh Hiệu",
["PVP Tab"]="Tab PVP",
["Ping Everyone/Id Discord"]="Ping Everyone/ID Discord",
["PlaceId: "]="PlaceId: ",
["Prehistoric Island"]="Đảo Tiền Sử",
["Push Data To Web ( just push when join game,if push again plz rejoin )"]="Đẩy Dữ Liệu Lên Web ( chỉ đẩy khi vào game, muốn đẩy lại hãy vào lại game )",
["Random Devil Fruit"]="Trái Ác Quỷ Ngẫu Nhiên",
["Redeem Code"]="Nhập Code",
["Refresh Boss"]="Làm Mới Boss",
["Refresh Player"]="Làm Mới Người Chơi",
["Remove Notifications"]="Xoá Thông Báo",
["Reroll Race"]="Đổi Tộc",
["Reset Character Buy Boat"]="Reset Nhân Vật Khi Mua Thuyền",
["Reset Stats"]="Reset Điểm",
["Reset Teleport [ Beta ]"]="Reset Dịch Chuyển [ Beta ]",
["Sanguine Art"]="Sanguine Art",
["Save Position Fishing"]="Lưu Vị Trí Câu Cá",
["Sea Event Tab"]="Tab Sự Kiện Biển",
["Select Account Join"]="Chọn Tài Khoản Vào",
["Select Bait"]="Chọn Mồi",
["Select Boat"]="Chọn Thuyền",
["Select Boss"]="Chọn Boss",
["Select Card Priority"]="Chọn Thẻ Ưu Tiên",
["Select Difficulty"]="Chọn Độ Khó",
["Select Friend"]="Chọn Bạn",
["Select Gear V4"]="Chọn Gear V4",
["Select Island"]="Chọn Đảo",
["Select Material"]="Chọn Nguyên Liệu",
["Select Method Aimbot"]="Chọn Kiểu Ngắm",
["Select Method Farm"]="Chọn Kiểu Farm",
["Select Method Farm Mastery"]="Chọn Kiểu Farm Mastery",
["Select Method Hop CDK"]="Chọn Kiểu Đổi Server CDK",
["Select Method Kill Golem"]="Chọn Kiểu Giết Golem",
["Select Mob"]="Chọn Quái",
["Select Npc"]="Chọn NPC",
["Select Owner Boat Beast Hunter Shoot Heart"]="Chọn Chủ Thuyền Beast Hunter Bắn Tim",
["Select Owner Boat Find Leviathan"]="Chọn Chủ Thuyền Tìm Leviathan",
["Select Player Multi Raid"]="Chọn Người Chơi Raid Nhiều Người",
["Select Player PVP"]="Chọn Người Chơi PVP",
["Select Players Multi"]="Chọn Nhiều Người Chơi",
["Select Quest Fishing"]="Chọn Nhiệm Vụ Câu Cá",
["Select Raid"]="Chọn Raid",
["Select Rarity Fruit"]="Chọn Độ Hiếm Trái",
["Select Sea Events"]="Chọn Sự Kiện Biển",
["Select Stats"]="Chọn Điểm Cộng",
["Select Team"]="Chọn Phe",
["Select Weapon"]="Chọn Vũ Khí",
["Select Weapon Attack Trial"]="Chọn Vũ Khí Đánh Trial",
["Select Weapon Dungeon"]="Chọn Vũ Khí Dungeon",
["Select Weapon Kill Golem"]="Chọn Vũ Khí Giết Golem",
["Select Weapons Fix Lava"]="Chọn Vũ Khí Sửa Dung Nham",
["Select Weapons Use Skill"]="Chọn Vũ Khí Dùng Skill",
["Select Zone"]="Chọn Khu Vực",
["Set Delay "]="Đặt Độ Trễ ",
["Setting Farm"]="Cài Đặt Farm",
["Setting Hold and Select Skill"]="Cài Đặt Giữ Và Chọn Skill",
["Setting Tab"]="Tab Cài Đặt",
["Sharkman Karate"]="Sharkman Karate",
["Shop"]="Cửa Hàng",
["Show Item"]="Hiện Vật Phẩm",
["Show win Status UI"]="Hiện Thanh Trạng Thái win",
["Skyjump [ $10,000 Beli ]"]="Skyjump [ $10,000 Beli ]",
["Soru [ $100,000 Beli ]"]="Soru [ $100,000 Beli ]",
["Spam Join"]="Spam Vào",
["Speed Boat Auto Drive"]="Tốc Độ Thuyền Tự Lái",
["Speed Tween "]="Tốc Độ Bay ",
["Stack Farming"]="Farm Chồng",
["Stack Train With Trial Race"]="Luyện Chồng Cùng Trial Tộc",
["Start Farm"]="Bắt Đầu Farm",
["Status And Server"]="Trạng Thái & Server",
["Status Fishing :"]="Trạng Thái Câu Cá :",
["Status SPY"]="Trạng Thái SPY",
["Stop Tween"]="Dừng Bay",
["Summon Darkbeard"]="Triệu Hồi Darkbeard",
["Summon Dough King"]="Triệu Hồi Dough King",
["Summon Katakuri"]="Triệu Hồi Katakuri",
["Summon Soul Reaper"]="Triệu Hồi Soul Reaper",
["SuperHuman"]="SuperHuman",
["Tab Webhook"]="Webhook",
["Teleport Acient Clock"]="Dịch Chuyển Acient Clock",
["Teleport Boat Other CFrame if Rough Sea"]="Dịch Chuyển Thuyền Sang CFrame Khác Nếu Biển Động",
["Teleport Frozen Dimension"]="Dịch Chuyển Frozen Dimension",
["Teleport Mirage"]="Dịch Chuyển Mirage",
["Teleport New World"]="Dịch Chuyển Thế Giới 2",
["Teleport Old World"]="Dịch Chuyển Thế Giới 1",
["Teleport Player"]="Dịch Chuyển Tới Người Chơi",
["Teleport Prehistoric Island"]="Dịch Chuyển Đảo Tiền Sử",
["Teleport Thid Sea"]="Dịch Chuyển Thế Giới 3",
["Teleport To Fruit"]="Dịch Chuyển Tới Trái",
["Teleport To Fruit [ Hop Server ]"]="Dịch Chuyển Tới Trái [ Đổi Server ]",
["Teleport To Island"]="Dịch Chuyển Tới Đảo",
["Teleport To Kitsune Island"]="Dịch Chuyển Tới Đảo Kitsune",
["Teleport To Npc"]="Dịch Chuyển Tới NPC",
["Teleport Y if low health"]="Dịch Chuyển Y Khi Ít Máu",
["Teleport your boat to current Position"]="Dịch Chuyển Thuyền Tới Vị Trí Hiện Tại",
["Time Delay Kill"]="Thời Gian Trễ Khi Giết",
["Time Hop Server"]="Thời Gian Đổi Server",
["Timer"]="Bộ Đếm",
["Timer Server"]="Bộ Đếm Server",
["Toggle GUI"]="Bật/Tắt Menu",
["Tween Boat To Frozen Dimension"]="Bay Thuyền Tới Frozen Dimension",
["Tween Safe if have Items"]="Bay An Toàn Nếu Có Vật Phẩm",
["Tween Until Have Sea Event"]="Bay Cho Tới Khi Có Sự Kiện Biển",
["Upgrade Race Tab"]="Tab Nâng Cấp Tộc",
["Use Click M1 Fruit For Sea Event"]="Dùng Click M1 Trái Cho Sự Kiện Biển",
["Use Click M1 Fruit Leviathan"]="Dùng Click M1 Trái Cho Leviathan",
["Use Click M1 Skull Guitar For Sea Event"]="Dùng Click M1 Skull Guitar Cho Sự Kiện Biển",
["Use Click M1 Skull Guitar Leviathan"]="Dùng Click M1 Skull Guitar Cho Leviathan",
["Use Dragonstorm For Sea Event"]="Dùng Dragonstorm Cho Sự Kiện Biển",
["Use Method Teleport [ Risk ]"]="Dùng Dịch Chuyển [ Rủi Ro ]",
["Use Portal Teleport"]="Dùng Cổng Dịch Chuyển",
["Use Skill when Kill Player"]="Dùng Skill Khi Giết Người Chơi",
["Use Submarine Teleport"]="Dùng Tàu Ngầm Dịch Chuyển",
["Use Your Boat Beast Hunter"]="Dùng Thuyền Của Bạn Cho Beast Hunter",
["Use skill fast dont hold"]="Dùng Skill Nhanh Không Giữ",
["Value Collect Chest to Hop"]="Số Rương Nhặt Để Đổi Server",
["Value Damage Multi Segments"]="Giá Trị Sát Thương Nhiều Đoạn",
["Value Speed Boat"]="Giá Trị Tốc Độ Thuyền",
["Value Speed Fly Boat"]="Giá Trị Tốc Độ Thuyền Bay",
["Value Speed Tween Boat"]="Giá Trị Tốc Độ Bay Thuyền",
["Values Azure Ember"]="Số Lượng Azure Ember",
["Volcano Event Tab"]="Tab Sự Kiện Núi Lửa",
["Walk On Water"]="Đi Trên Nước",
["Webhook Destroy IDK"]="Webhook Phá IDK",
["Webhook Find Leviathan"]="Webhook Tìm Leviathan",
["Webhook Find Mirage"]="Webhook Tìm Mirage",
["Webhook Find Prehistoric Island"]="Webhook Tìm Đảo Tiền Sử",
["Webhook Store Fruit"]="Webhook Cất Trái",
["White Screen"]="Màn Hình Trắng",
["Will Back When over 10km"]="Tự Quay Về Khi Xa Hơn 10km",
["Language"]="Ngôn Ngữ",
-- descriptions / notifications
["Account Start Dungeon"]="Tài Khoản Bắt Đầu Dungeon",
["Auto Attack Mob and go next Floor"]="Tự đánh quái và qua tầng kế tiếp",
["Auto Craft and Auto Find and Auto Attack and Fix\10 Auto Trial and auto Train Race and Buy Gear and Choose Gear"]="Tự chế, tự tìm, tự đánh và sửa\10Tự làm Trial, tự luyện tộc, mua và chọn Gear",
["Beli >= 2m"]="Beli >= 2m",
["Beli >= 500k"]="Beli >= 500k",
["Change Race Draco plz"]="Hãy đổi tộc Draco",
["Dodge Only Skill Kameha and waterbeam"]="Chỉ né skill Kameha và waterbeam",
["Done Craft Volcanic Magnet"]="Đã chế xong Volcanic Magnet",
["Done Get Rainbow Haki"]="Đã lấy xong Haki Cầu Vồng",
["Done Pull Lever"]="Đã kéo xong cần gạt",
["Done Shark Anchor"]="Đã xong Shark Anchor",
["Done Trial"]="Đã xong Trial",
["Done V3"]="Đã xong V3",
["Done V3 Draco"]="Đã xong V3 Draco",
["Frag >= 5k"]="Frag >= 5k",
["Frozen Dimension Spawned"]="Frozen Dimension đã xuất hiện",
["Full Sword Legendary"]="Đủ Kiếm Huyền Thoại",
["Gather every same-name mob in range (up to 40) instead of Bring Mob Count"]="Gom mọi quái cùng tên trong tầm (tối đa 40) thay vì theo Số Lượng Quái Gom",
["Get Tushita and Yama"]="Lấy Tushita và Yama",
["Hop Full Moon"]="Đổi Server Tìm Trăng Tròn",
["Hop if u have God chalice and teleport in safezone"]="Đổi server nếu có God's Chalice và dịch chuyển vào vùng an toàn",
["It may take a bit longer to translate the first time."]="Lần dịch đầu tiên có thể hơi lâu.",
["Mastery >= 350"]="Mastery >= 350",
["Mirage Island Spawned"]="Đảo Mirage đã xuất hiện",
["Not Support Material"]="Không hỗ trợ nguyên liệu",
["Not Valkyrie Helm or not Mirror Fractal"]="Không có Valkyrie Helm hoặc Mirror Fractal",
["Not have Prehistoric Island"]="Chưa có Đảo Tiền Sử",
["Only Farm Boat and Fish and TerrorShark"]="Chỉ farm Thuyền, Cá và TerrorShark",
["Only Farm Boat and Seabeast"]="Chỉ farm Thuyền và Seabeast",
["Please enable the damage counter so I can calculate the damage dealt to that segment.\10plz Turn on multi Segments first."]="Hãy bật bộ đếm sát thương để tính sát thương lên đoạn đó.\10Hãy bật nhiều đoạn trước.",
["Plz Turn Off"]="Hãy tắt",
["Prehistoric Island Spawned"]="Đảo Tiền Sử đã xuất hiện",
["Rip Indra Dont Spawn"]="Rip Indra chưa xuất hiện",
["Show what the script is doing at the top of the screen"]="Hiện script đang làm gì ở đầu màn hình",
["Successfully Copy Config"]="Đã sao chép cấu hình",
["Successfully Fire Shoot Heart Leviathan"]="Đã bắn tim Leviathan",
["Turn On Attack Darkbeard Plz"]="Hãy bật Đánh Darkbeard",
["Turn On Attack Dough King Plz"]="Hãy bật Đánh Dough King",
["Turn On Attack Soul Reaper Plz"]="Hãy bật Đánh Soul Reaper",
["Turn On Auto Attack Leviathan, plz"]="Hãy bật Tự Đánh Leviathan",
["Turn On Auto Get Cyborg plz"]="Hãy bật Tự Lấy Cyborg",
["Turn On Auto Raid Plz"]="Hãy bật Tự Raid",
["Turn On Farm Observation plz"]="Hãy bật Farm Ken",
["Turn On Kill Boss plz"]="Hãy bật Giết Boss",
["Turn On Start Farm Plz"]="Hãy bật Bắt Đầu Farm",
["Turn on before Start Attack and Turn on Auto Trial"]="Bật trước khi bắt đầu đánh và bật Tự Làm Trial",
["Waint Raid Castle"]="Đang chờ Raid Castle",
["Waiting 20s for check raid castle if dont have will Server"]="Chờ 20s kiểm tra Raid Castle, nếu không có sẽ đổi server",
["Waiting Berry spawn"]="Đang chờ Berry xuất hiện",
["Waiting Boss Captain Elephant"]="Đang chờ Boss Captain Elephant",
["Waiting Boss Spawn"]="Đang chờ Boss xuất hiện",
["Wating Boss Spawn"]="Đang chờ Boss xuất hiện",
["Waiting Elite Hunter"]="Đang chờ Elite Hunter",
["Wating Fruit"]="Đang chờ Trái",
["When Kill Boat and Fish and TerrorShark use Dragonstorm\10Kill Seabeast use Seabeast"]="Khi giết Thuyền, Cá và TerrorShark dùng Dragonstorm\10Giết Seabeast dùng Seabeast",
["When there's a sea event, it will stop to fight, and after finishing the fight, it will continue tweening"]="Khi có sự kiện biển sẽ dừng lại đánh, đánh xong sẽ tiếp tục bay",
["[You already own this item.]"]="[Bạn đã sở hữu vật phẩm này.]",
["auto Start Event and Auto kill golem, Auto Fix Volcano"]="Tự bắt đầu sự kiện, tự giết golem, tự sửa núi lửa",
["if u spawn in tiki it will reset for buy boat"]="Nếu xuất hiện ở Tiki sẽ reset để mua thuyền",
["u can change value hop chest in Tab Farming Other"]="Có thể đổi số rương để đổi server ở tab Farm Khác",
["u haved Yoru Mini"]="Bạn đã có Yoru Mini",
["u need have 3 haki legendary,\10it will auto chest, kill Elite Hunter Find Chalice,\10Summon And Kill Rip Indra"]="Cần có 3 haki huyền thoại,\10sẽ tự nhặt rương, giết Elite Hunter tìm Chalice,\10Triệu hồi và giết Rip Indra",
["will auto turn on race \10if have players near door"]="Tự bật tộc \10nếu có người chơi gần cửa",
["Recommended: 350. If you\226\128\153re farming spots close to each other, use a higher speed"]="Khuyến nghị: 350. Nếu các điểm farm gần nhau, hãy dùng tốc độ cao hơn",
["There\226\128\153s still a chance of a misclick"]="Vẫn có khả năng bấm nhầm",
["That's enough training for today... Come back tomorrow and we can continue.\10 or dont support Belt Currently"]="Hôm nay luyện đủ rồi... Mai quay lại luyện tiếp nhé.\10 hoặc hiện chưa hỗ trợ Belt",
["Turn On after Status Full Moon|( Will Full Moon In >= 0 Minutes )"]="Bật sau khi trạng thái là Trăng Tròn|( Trăng Tròn sau >= 0 phút )",
}

Lib.Lang = "en"
local refreshers = {}

local function tr(s)
	if Lib.Lang == "vi" and type(s) == "string" then
		return VI[s] or s
	end
	return s
end
Lib.tr = tr

local function bind(fn)
	pcall(fn)
	refreshers[#refreshers + 1] = fn
end

function Lib.SetLanguage(code)
	Lib.Lang = (code == "vi" or code == "Tiếng Việt") and "vi" or "en"
	for _, fn in ipairs(refreshers) do
		pcall(fn)
	end
end
local conns = {}
local pending = {}
local flushed = false
local fallbackArmed = false

-- ---------------------------------------------------------------- helpers

local function track(c)
	conns[#conns + 1] = c
	return c
end

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(inst, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
end

local function stroke(inst, color, thickness)
	return new("UIStroke", { Color = color, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inst)
end

local function tween(inst, props, t)
	TS:Create(inst, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- banana.lua wraps every returned object in a proxy and calls some methods with ":" and some with ".".
-- Every object carries __wrench = true (proxies forward non-function fields), so a leading self can be detected.
local function isSelf(a)
	return type(a) == "table" and a.__wrench == true
end

-- (cfg, callback) from either call style
local function norm(a, b, c)
	if isSelf(a) then
		return b, c
	end
	return a, b
end

-- single value from either call style
local function val(a, b)
	if isSelf(a) then
		return b
	end
	return a
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function mount(gui)
	pcall(function()
		if syn and syn.protect_gui then
			syn.protect_gui(gui)
		end
	end)
	local ok = pcall(function()
		gui.Parent = CoreGui
	end)
	if not ok or gui.Parent == nil then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
end

local function purge()
	pcall(function()
		for _, c in ipairs(CoreGui:GetChildren()) do
			if c.Name == GUI_NAME or c.Name == AUX_NAME then
				c:Destroy()
			end
		end
	end)
end

local function makeDraggable(handle, target, onTap)
	local dragging = false
	local startInput, startPos, moved = nil, nil, 0
	handle.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		dragging = true
		moved = 0
		startInput = input.Position
		startPos = target.Position
		local c
		c = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				c:Disconnect()
				if onTap and moved < 6 then
					onTap()
				end
			end
		end)
	end)
	track(UIS.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			local d = input.Position - startInput
			moved = math.max(moved, d.Magnitude)
			target.Position =
				UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
end

-- Callbacks of controls created with a saved "on" state are queued and fired once, after the script finished
-- building its UI, so they never run against functions that are defined later in the file.
local function queueDefault(fn, ...)
	if flushed then
		task.spawn(fn, ...)
		return
	end
	pending[#pending + 1] = table.pack(fn, ...)
	if not fallbackArmed then
		fallbackArmed = true
		task.delay(FLUSH_FALLBACK_SECONDS, function()
			Lib.FlushDefaults()
		end)
	end
end

function Lib.FlushDefaults()
	if flushed then
		return
	end
	flushed = true
	local list = pending
	pending = {}
	task.spawn(function()
		for _, p in ipairs(list) do
			task.spawn(p[1], table.unpack(p, 2, p.n))
			task.wait()
		end
	end)
end

-- ---------------------------------------------------------------- notifications / floating button

local function ensureAux()
	if Lib._aux and Lib._aux.Parent then
		return Lib._aux
	end
	local aux = new("ScreenGui", {
		Name = AUX_NAME,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
		IgnoreGuiInset = true,
	})
	mount(aux)
	Lib._aux = aux
	Lib._notiHolder = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.new(0, 280, 1, -24),
	}, aux)
	new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 6),
	}, Lib._notiHolder)
	return aux
end

function Lib.CreateNoti(a, b)
	local cfg = a
	if isSelf(a) then
		cfg = b
	end
	if type(cfg) ~= "table" then
		cfg = {}
	end
	ensureAux()
	Lib._notiN = (Lib._notiN or 0) + 1
	local card = new("CanvasGroup", {
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
		LayoutOrder = Lib._notiN,
	}, Lib._notiHolder)
	corner(card, 8)
	stroke(card, Theme.Accent, 1)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	}, card)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, card)
	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tr(tostring(cfg.Title or "Notice")),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
	}, card)
	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tr(tostring(cfg.Desc or "")),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
	}, card)
	tween(card, { GroupTransparency = 0 }, 0.2)
	task.delay(tonumber(cfg.ShowTime) or 5, function()
		if card.Parent then
			tween(card, { GroupTransparency = 1 }, 0.25)
			task.wait(0.3)
			card:Destroy()
		end
	end)
end

-- ---------------------------------------------------------------- window

function Lib.SetVisible(v)
	if Lib._gui then
		Lib._gui.Enabled = v and true or false
	end
	getgenv().UIToggled = v and true or false
end

function Lib.Destroy()
	for _, c in ipairs(conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	conns = {}
	refreshers = {}
	purge()
	Lib._gui, Lib._aux = nil, nil
end

function Lib.CreateMain(a, b)
	local cfg = a
	if isSelf(a) then
		cfg = b
	end
	cfg = type(cfg) == "table" and cfg or {}

	purge()
	local gui = new("ScreenGui", {
		Name = GUI_NAME,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
		IgnoreGuiInset = true,
	})
	mount(gui)
	Lib._gui = gui
	getgenv().UIToggled = true
	ensureAux()

	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local w = math.clamp(vp.X - 40, 320, 700)
	local h = math.clamp(vp.Y - 60, 240, 450)
	local twoCols = w >= 520
	local CW = twoCols and 112 or 150 -- width of the control on the right of dropdown / text box rows
	local colW = (w - 32 - (twoCols and 8 or 0)) / (twoCols and 2 or 1)

	local frame = new("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = Theme.Bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	corner(frame, 12)
	local frameStroke = stroke(frame, Theme.Accent, 1.5)
	frameStroke.Transparency = 0.35
	-- subtle diagonal tint + slow breathing glow on the border, for a less flat look
	new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.Bg),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(
				math.clamp(Theme.Bg.R * 255 + 6, 0, 255),
				math.clamp(Theme.Bg.G * 255 + 4, 0, 255),
				math.clamp(Theme.Bg.B * 255 + 14, 0, 255)
			)),
			ColorSequenceKeypoint.new(1, Theme.Bg),
		}),
		Rotation = 60,
	}, frame)
	task.spawn(function()
		while frameStroke.Parent do
			tween(frameStroke, { Transparency = 0.15 }, 1.6)
			task.wait(1.6)
			if not frameStroke.Parent then
				break
			end
			tween(frameStroke, { Transparency = 0.55 }, 1.6)
			task.wait(1.6)
		end
	end)

	-- header: name + subtitle on the left, collapse / hide on the right; also the drag handle
	local titleBar = new("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
	}, frame)
	local sub = tostring(cfg.Desc or ""):gsub("^%s*%-%s*", "")
	sub = (sub ~= "" and (sub .. "  -  ") or "") .. os.date("%A")
	-- win icon badge: upload win_icon_512.png as a Decal on create.roblox.com,
	-- then replace WIN_ICON_ID below with "rbxassetid://<the id>". Falls back to the
	-- plain text wordmark (nothing to configure) until an id is set.
	local WIN_ICON_ID = "rbxassetid://101403558327154"
	-- Neu co file win_icon.png trong thu muc workspace cua executor thi dung file do (khong phu thuoc
	-- viec Roblox duyet asset). Khong co thi dung rbxassetid o tren.
	local WIN_ICON_SRC = WIN_ICON_ID
	-- Anh nhung san (base64): neu workspace chua co file thi tu ghi ra bang writefile, roi dung getcustomasset.
	local function WinWriteB64(fname, parts)
		pcall(function()
			if isfile and writefile and not isfile(fname) then
				local b64 = table.concat(parts)
				local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
				local lut = {}
				for k = 1, #chars do
					lut[string.byte(chars, k)] = k - 1
				end
				local out = {}
				local acc, bits = 0, 0
				for k = 1, #b64 do
					local v = lut[string.byte(b64, k)]
					if v then
						acc = acc * 64 + v
						bits = bits + 6
						if bits >= 8 then
							bits = bits - 8
							local div = 2 ^ bits
							local byte = math.floor(acc / div)
							acc = acc - byte * div
							out[#out + 1] = string.char(byte)
						end
					end
				end
				writefile(fname, table.concat(out))
			end
		end)
	end
	WinWriteB64("win_icon.png", {
			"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",
		})
	pcall(function()
		if isfile and getcustomasset and isfile("win_icon.png") then
			WIN_ICON_SRC = getcustomasset("win_icon.png")
		end
	end)
	-- Banner dau menu (nhung san, 1024x256): chi hien khi getcustomasset dung duoc.
	WinWriteB64("win_banner.png", {
			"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",
		})
	local WIN_BANNER_SRC = nil
	pcall(function()
		if isfile and getcustomasset and isfile("win_banner.png") then
			WIN_BANNER_SRC = getcustomasset("win_banner.png")
		end
	end)
	local BH = WIN_BANNER_SRC and 48 or 0
	local titleTextX = 14
	if WIN_ICON_ID ~= "" then
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 14, 0, 4),
			Size = UDim2.fromOffset(18, 18),
			Image = WIN_ICON_SRC,
		}, titleBar)
		titleTextX = 38
	end
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, titleTextX, 0, 4),
		Size = UDim2.new(1, -90 - (titleTextX - 14), 0, 18),
		RichText = true,
		Text = WIN_ICON_ID ~= "" and ("<b>" .. esc(cfg.Title or "Menu") .. "</b>")
			or ('<font color="#7C5CFF"><b>Cafe</b></font>  <b>' .. esc(cfg.Title or "Menu") .. "</b>"),
		Font = Enum.Font.Gotham,
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, titleBar)
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, titleTextX, 0, 22),
		Size = UDim2.new(1, -90 - (titleTextX - 14), 0, 14),
		Text = sub,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, titleBar)
	local closeBtn = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(24, 22),
		BackgroundColor3 = Theme.Row,
		BorderSizePixel = 0,
		Text = "x",
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Theme.Text,
		AutoButtonColor = true,
	}, titleBar)
	corner(closeBtn, 6)
	local minBtn = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -38, 0.5, 0),
		Size = UDim2.fromOffset(24, 22),
		BackgroundColor3 = Theme.Row,
		BorderSizePixel = 0,
		Text = "-",
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = Theme.Text,
		AutoButtonColor = true,
	}, titleBar)
	corner(minBtn, 6)
	makeDraggable(titleBar, frame)

	-- banner win (dai 1024x256) ngay duoi thanh tieu de; Crop = cat giua, khong meo hinh
	if WIN_BANNER_SRC and BH > 0 then
		local bn = new("ImageLabel", {
			Name = "Banner",
			Position = UDim2.new(0, 10, 0, 44),
			Size = UDim2.new(1, -20, 0, BH - 4),
			BackgroundColor3 = Theme.Panel,
			BorderSizePixel = 0,
			Image = WIN_BANNER_SRC,
			ScaleType = Enum.ScaleType.Crop,
		}, frame)
		corner(bn, 8)
	end

	-- search box + horizontally scrolling tab strip
	local tabBar = new("Frame", {
		Name = "TabBar",
		Position = UDim2.new(0, 0, 0, 42 + BH),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
	}, frame)
	local searchW = twoCols and 130 or 90
	local search
	search = new("TextBox", {
		Name = "Search",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(searchW, 24),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = "Search...",
		PlaceholderColor3 = Theme.SubText,
		TextColor3 = Theme.Text,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, tabBar)
	corner(search, 6)
	stroke(search, Theme.Stroke, 1)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, search)
	local tabs = new("ScrollingFrame", {
		Name = "Tabs",
		Position = UDim2.new(0, searchW + 18, 0, 0),
		Size = UDim2.new(1, -(searchW + 24), 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, tabBar)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	}, tabs)
	local divider = new("Frame", {
		Position = UDim2.new(0, 10, 0, 76 + BH),
		Size = UDim2.new(1, -20, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BorderSizePixel = 0,
	}, frame)
	local pagesHolder = new("Frame", {
		Name = "Pages",
		Position = UDim2.new(0, 0, 0, 78 + BH),
		Size = UDim2.new(1, 0, 1, -(78 + BH)),
		BackgroundTransparency = 1,
	}, frame)

	-- dropdown popup layer; sits above everything else in the window
	local overlay = new("TextButton", {
		Name = "Overlay",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 100,
	}, frame)
	local win = { Overlay = overlay, Pages = {}, Active = nil }
	local function closePopup()
		for _, c in ipairs(overlay:GetChildren()) do
			if c.Name == "Popup" then
				c:Destroy()
			end
		end
		overlay.Visible = false
	end
	overlay.MouseButton1Click:Connect(closePopup)
	local collapsed = false
	minBtn.MouseButton1Click:Connect(function()
		closePopup()
		collapsed = not collapsed
		tabBar.Visible = not collapsed
		divider.Visible = not collapsed
		pagesHolder.Visible = not collapsed
		tween(frame, { Size = collapsed and UDim2.fromOffset(w, 42) or UDim2.fromOffset(w, h) }, 0.15)
	end)
	closeBtn.MouseButton1Click:Connect(function()
		Lib.SetVisible(false)
	end)

	-- floating toggle button (touch devices have no LeftControl); lives in the always-enabled aux gui
	local fab = new("TextButton", {
		Name = "Fab",
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Theme.Accent,
		Text = "win",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.Bg,
		AutoButtonColor = false,
	}, Lib._aux)
	corner(fab, 20)
	-- Nut nho mo menu: dung anh win icon (cung asset voi WIN_ICON_ID) lam nen thay cho chu "win".
	if WIN_ICON_ID ~= "" then
		fab.Text = ""
		fab.BackgroundTransparency = 1
		fab.Size = UDim2.fromOffset(46, 46)
		fab.ClipsDescendants = true
		local fabImg = new("ImageLabel", {
			Name = "FabIcon",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = WIN_ICON_SRC,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = fab.ZIndex + 1,
		}, fab)
		corner(fab, 10)
		-- Neu anh khong tai duoc sau 5 giay (id sai/chua duyet) thi tra lai nut chu "win" de khong bi vo hinh.
		task.delay(5, function()
			local okLoaded = true
			pcall(function()
				okLoaded = fabImg.IsLoaded
			end)
			if not okLoaded then
				fabImg.Visible = false
				fab.Text = "win"
				fab.BackgroundTransparency = 0
				fab.Size = UDim2.fromOffset(40, 40)
				warn("[win] Anh icon khong tai duoc: " .. tostring(WIN_ICON_SRC))
			end
		end)
	end
	makeDraggable(fab, fab, function()
		Lib.SetVisible(not gui.Enabled)
	end)

	bind(function()
		search.PlaceholderText = Lib.Lang == "vi" and "Tìm kiếm..." or "Search..."
	end)

	local function applyFilter(page)
		local q = string.lower(search.Text or "")
		for _, sec in ipairs(page.sections) do
			local shown = 0
			local secMatch = q == "" or string.find(string.lower(sec.name), q, 1, true) ~= nil
				or string.find(string.lower(tr(sec.name)), q, 1, true) ~= nil
			for _, r in ipairs(sec.rows) do
				local ok = secMatch or string.find(r.key, q, 1, true) ~= nil
					or string.find(string.lower(tr(r.title or "")), q, 1, true) ~= nil
				r.frame.Visible = ok
				if ok then
					shown = shown + 1
				end
			end
			sec.card.Visible = q == "" or shown > 0
		end
	end

	local function selectPage(page)
		closePopup()
		for _, p in ipairs(win.Pages) do
			local on = p == page
			p.frame.Visible = on
			p.button.TextColor3 = on and Theme.Text or Theme.SubText
			p.underline.Visible = on
		end
		win.Active = page
		applyFilter(page)
	end
	track(search:GetPropertyChangedSignal("Text"):Connect(function()
		if win.Active then
			applyFilter(win.Active)
		end
	end))

	local main = { __wrench = true }

	function main.CreatePage(pa, pb)
		local pcfg = val(pa, pb)
		pcfg = type(pcfg) == "table" and pcfg or {}
		local pageName = tostring(pcfg.Page_Name or pcfg.Page_Title or "Page")
		local page = { sections = {}, name = pageName }

		page.button = new("TextButton", {
			Size = UDim2.new(0, 0, 0, 26),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = pageName,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextColor3 = Theme.SubText,
			AutoButtonColor = false,
			LayoutOrder = #win.Pages + 1,
		}, tabs)
		bind(function()
			page.button.Text = tr(pageName)
		end)
		new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, page.button)
		page.underline = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = Theme.Accent,
			BorderSizePixel = 0,
			Visible = false,
		}, page.button)
		corner(page.underline, 1)

		page.frame = new("ScrollingFrame", {
			Name = pageName,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = Theme.Accent,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, pagesHolder)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 10),
		}, page.frame)
		local colsHolder = new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, page.frame)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}, colsHolder)
		page.cols = {}
		for i = 1, (twoCols and 2 or 1) do
			local col = new("Frame", {
				BackgroundTransparency = 1,
				Size = twoCols and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = i,
			}, colsHolder)
			new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, col)
			page.cols[i] = col
		end

		win.Pages[#win.Pages + 1] = page
		page.button.MouseButton1Click:Connect(function()
			selectPage(page)
		end)
		if #win.Pages == 1 then
			selectPage(page)
		end

		local pageObj = { __wrench = true }

		function pageObj.CreateSection(sa, sb)
			local name = tostring(val(sa, sb) or "Section")
			local sec = { name = name, rows = {}, _n = 0 }
			page.sections[#page.sections + 1] = sec

			-- put the section in the column that currently holds fewer rows
			local colIdx = 1
			if #page.cols > 1 then
				local weight = { 0, 0 }
				for _, other in ipairs(page.sections) do
					if other ~= sec and other.colIdx then
						weight[other.colIdx] = weight[other.colIdx] + 2 + #other.rows
					end
				end
				colIdx = (weight[2] < weight[1]) and 2 or 1
			end
			sec.colIdx = colIdx

			local card = new("Frame", {
				Name = "Section",
				BackgroundColor3 = Theme.Panel,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = #page.sections,
			}, page.cols[colIdx])
			corner(card, 8)
			stroke(card, Theme.Stroke, 1)
			new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)
			sec.card = card

			local header = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = 0,
			}, card)
			new("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}, header)
			local barL = new("Frame", {
				Size = UDim2.fromOffset(24, 4),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				LayoutOrder = 1,
			}, header)
			corner(barL, 2)
			local titleLbl = new("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = name,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 2,
			}, header)
			bind(function()
				titleLbl.Text = tr(name)
			end)
			new("UISizeConstraint", { MaxSize = Vector2.new(math.max(60, colW - 80), math.huge) }, titleLbl)
			local barR = new("Frame", {
				Size = UDim2.fromOffset(24, 4),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				LayoutOrder = 3,
			}, header)
			corner(barR, 2)

			local body = new("Frame", {
				Name = "Body",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
			}, card)
			new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, body)
			new("UIPadding", {
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}, body)
			header.MouseButton1Click:Connect(function()
				body.Visible = not body.Visible
				local t = body.Visible and 0 or 0.6
				barL.BackgroundTransparency = t
				barR.BackgroundTransparency = t
			end)

			-- one row container + search registration
			local function newRow(class, title, height)
				sec._n = sec._n + 1
				local row = new(class, {
					BackgroundColor3 = Theme.Row,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, height or 36),
					LayoutOrder = sec._n,
				}, body)
				corner(row, 6)
				sec.rows[#sec.rows + 1] = { frame = row, key = string.lower(title), title = title }
				return row
			end

			-- wrapped title (+ optional dim description) with room reserved for the control on the right
			local function addTitle(row, title, desc, rightW)
				local lbl = new("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 0),
					Size = UDim2.new(1, -(rightW + 24), 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					RichText = true,
					Text = "",
					TextWrapped = true,
					Font = Enum.Font.GothamMedium,
					TextSize = 13,
					TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, row)
				bind(function()
					local text = esc(tr(title))
					if desc ~= nil and tostring(desc) ~= "" then
						text = text .. "\n<font size=\"11\" color=\"#9C94B0\">" .. esc(tr(tostring(desc))) .. "</font>"
					end
					lbl.Text = text
				end)
				new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, lbl)
				new("UISizeConstraint", { MinSize = Vector2.new(0, 34) }, lbl)
				row.AutomaticSize = Enum.AutomaticSize.Y
				return lbl
			end

			local function hover(row)
				row.MouseEnter:Connect(function()
					row.BackgroundColor3 = Theme.RowHover
				end)
				row.MouseLeave:Connect(function()
					row.BackgroundColor3 = Theme.Row
				end)
			end

			local function register(title, kind, value, obj)
				local rec = { type = kind, value = value, Page_Name = pageName, Section_Name = name, FunctionCreate = obj }
				Lib.Options[title] = rec
				return rec
			end

			local secObj = { __wrench = true }

			-- ------------------------------------------------ toggle
			function secObj.CreateToggle(ta, tb, tc)
				local tcfg, cb = norm(ta, tb, tc)
				tcfg = type(tcfg) == "table" and tcfg or {}
				local title = tostring(tcfg.Title or "Toggle")
				local row = newRow("TextButton", title, 36)
				row.Text = ""
				row.AutoButtonColor = false
				addTitle(row, title, tcfg.Desc, 40)
				hover(row)
				local pill = new("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(36, 18),
					BackgroundColor3 = Theme.Off,
					BorderSizePixel = 0,
				}, row)
				corner(pill, 9)
				local knob = new("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 3, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
				}, pill)
				corner(knob, 6)

				local state = tcfg.Default == true
				local obj = { __wrench = true }
				local rec = register(title, "toggle", state, obj)
				local function paint(animate)
					local pos = state and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
					local col = state and Theme.Accent or Theme.Off
					if animate then
						tween(knob, { Position = pos }, 0.12)
						tween(pill, { BackgroundColor3 = col }, 0.12)
					else
						knob.Position = pos
						pill.BackgroundColor3 = col
					end
				end
				-- SetStage/SetValue fire the callback (banana.lua relies on this to stop its own loops)
				local function set(v, fire)
					state = v and true or false
					rec.value = state
					paint(true)
					if fire and cb then
						task.spawn(cb, state)
					end
				end
				row.MouseButton1Click:Connect(function()
					set(not state, true)
				end)
				paint(false)
				-- [Cafe hub FIX] Khong tu fire toggle khi load: chi chay khi nguoi dung bam tay.
				-- (Truoc day queueDefault o day lam script vua bat da tu chay ESP/Farm/...) 
				obj.SetStage = function(x, y)
					set(val(x, y), true)
				end
				obj.SetValue = obj.SetStage
				obj.GetValue = function()
					return state
				end
				return obj
			end

			-- ------------------------------------------------ button
			function secObj.CreateButton(ba, bb, bc)
				local bcfg, cb = norm(ba, bb, bc)
				bcfg = type(bcfg) == "table" and bcfg or {}
				local title = tostring(bcfg.Title or "Button")
				local row = newRow("TextButton", title, 36)
				row.Text = ""
				row.AutoButtonColor = false
				addTitle(row, title, bcfg.Desc, 24)
				hover(row)
				new("TextLabel", {
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(16, 16),
					Text = ">",
					Font = Enum.Font.GothamBold,
					TextSize = 14,
					TextColor3 = Theme.Accent,
				}, row)
				local obj = { __wrench = true }
				register(title, "button", title, obj)
				obj.Click = function()
					if cb then
						task.spawn(cb)
					end
				end
				row.MouseButton1Click:Connect(function()
					tween(row, { BackgroundColor3 = Theme.Accent }, 0.06)
					task.delay(0.1, function()
						tween(row, { BackgroundColor3 = Theme.Row }, 0.15)
					end)
					obj.Click()
				end)
				return obj
			end

			-- ------------------------------------------------ label
			function secObj.CreateLabel(la, lb)
				local lcfg = val(la, lb)
				lcfg = type(lcfg) == "table" and lcfg or {}
				local title = tostring(lcfg.Title or "")
				local row = newRow("Frame", title, 30)
				local lbl = new("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 0),
					Size = UDim2.new(1, -20, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Text = tr(title),
					TextWrapped = true,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextColor3 = Theme.SubText,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, row)
				new("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7) }, lbl)
				new("UISizeConstraint", { MinSize = Vector2.new(0, 30) }, lbl)
				row.AutomaticSize = Enum.AutomaticSize.Y
				local obj = { __wrench = true }
				local rec = register(title, "textlabel", title, obj)
				obj.SetText = function(x, y)
					local t = tostring(val(x, y))
					lbl.Text = t
					rec.value = t
				end
				obj.GetText = function()
					return lbl.Text
				end
				return obj
			end

			-- ------------------------------------------------ slider
			function secObj.CreateSlider(sa2, sb2, sc2)
				local scfg, cb = norm(sa2, sb2, sc2)
				scfg = type(scfg) == "table" and scfg or {}
				local title = tostring(scfg.Title or "Slider")
				local min, max = tonumber(scfg.Min) or 0, tonumber(scfg.Max) or 100
				if max <= min then
					max = min + 1
				end
				-- "Precise" semantics of the old library are unknown: decimals only on short ranges, integers otherwise.
				local step = (scfg.Precise and (max - min) <= 20) and 0.01 or 1
				local function snap(v)
					v = math.clamp(v, min, max)
					v = math.floor(v / step + 0.5) * step
					v = math.clamp(v, min, max)
					return tonumber(string.format("%.2f", v))
				end
				local value = snap(tonumber(scfg.Default) or min)

				local row = newRow("Frame", title, 54)
				local sTitle = new("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 4),
					Size = UDim2.new(1, -92, 0, 24),
					Text = tr(title),
					Font = Enum.Font.GothamMedium,
					TextSize = 13,
					TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, row)
				bind(function()
					sTitle.Text = tr(title)
				end)
				local box = new("TextBox", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, 6),
					Size = UDim2.fromOffset(66, 20),
					BackgroundColor3 = Theme.Bg,
					BorderSizePixel = 0,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextColor3 = Theme.Text,
					ClearTextOnFocus = false,
					Text = tostring(value),
				}, row)
				corner(box, 5)
				local hit = new("Frame", {
					Position = UDim2.new(0, 10, 0, 32),
					Size = UDim2.new(1, -20, 0, 16),
					BackgroundTransparency = 1,
				}, row)
				local barBg = new("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, 0, 0, 6),
					BackgroundColor3 = Theme.Off,
					BorderSizePixel = 0,
				}, hit)
				corner(barBg, 3)
				local fill = new("Frame", {
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundColor3 = Theme.Accent,
					BorderSizePixel = 0,
				}, barBg)
				corner(fill, 3)

				local obj = { __wrench = true }
				local rec = register(title, "slider", value, obj)
				local function paint()
					fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
					box.Text = tostring(value)
					rec.value = value
				end
				local function fire()
					if cb then
						task.spawn(cb, value)
					end
				end
				local function set(v, doFire)
					value = snap(v)
					paint()
					if doFire then
						fire()
					end
				end
				local function fromInput(input)
					local rel = (input.Position.X - barBg.AbsolutePosition.X) / math.max(barBg.AbsoluteSize.X, 1)
					set(min + rel * (max - min), false)
				end
				hit.InputBegan:Connect(function(input)
					if not isPress(input) then
						return
					end
					page.frame.ScrollingEnabled = false
					fromInput(input)
					local mv, en
					mv = UIS.InputChanged:Connect(function(i)
						if isMove(i) then
							fromInput(i)
						end
					end)
					en = UIS.InputEnded:Connect(function(i)
						if isPress(i) then
							mv:Disconnect()
							en:Disconnect()
							page.frame.ScrollingEnabled = true
							fire()
						end
					end)
				end)
				box.FocusLost:Connect(function()
					local n = tonumber(box.Text)
					if n then
						set(n, true)
					else
						paint()
					end
				end)
				paint()
				if cb then
					queueDefault(cb, value)
				end
				obj.SetValue = function(x, y)
					local n = tonumber(val(x, y))
					if n then
						set(n, true)
					end
				end
				obj.GetValue = function()
					return value
				end
				return obj
			end

			-- ------------------------------------------------ text box
			function secObj.CreateBox(xa, xb, xc)
				local xcfg, cb = norm(xa, xb, xc)
				xcfg = type(xcfg) == "table" and xcfg or {}
				local title = tostring(xcfg.Title or "Input")
				local row = newRow("Frame", title, 36)
				addTitle(row, title, xcfg.Desc, CW)
				local initial = xcfg.Default ~= nil and tostring(xcfg.Default) or ""
				local tb2 = new("TextBox", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(CW, 24),
					BackgroundColor3 = Theme.Bg,
					BorderSizePixel = 0,
					Text = initial,
					PlaceholderText = tostring(xcfg.Placeholder or ""),
					PlaceholderColor3 = Theme.SubText,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextColor3 = Theme.Text,
					ClearTextOnFocus = false,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, row)
				corner(tb2, 5)
				new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, tb2)
				local obj = { __wrench = true }
				local rec = register(title, "box", initial, obj)
				local function commit()
					local t = tb2.Text
					local out = t
					if xcfg.Number then
						out = tonumber(t)
						if out == nil then
							tb2.Text = tostring(rec.value or "")
							return
						end
					end
					rec.value = t
					if cb then
						task.spawn(cb, out)
					end
				end
				tb2.FocusLost:Connect(commit)
				obj.SetValue = function(x, y)
					tb2.Text = tostring(val(x, y) or "")
					commit()
				end
				obj.GetValue = function()
					return tb2.Text
				end
				return obj
			end

			-- ------------------------------------------------ keybind
			function secObj.CreateBind(ka, kb, kc)
				local kcfg, cb = norm(ka, kb, kc)
				kcfg = type(kcfg) == "table" and kcfg or {}
				local title = tostring(kcfg.Title or "Bind")
				local key = kcfg.Key or Enum.KeyCode.Unknown
				local row = newRow("Frame", title, 36)
				addTitle(row, title, kcfg.Desc, 84)
				local btn = new("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(84, 24),
					BackgroundColor3 = Theme.Bg,
					BorderSizePixel = 0,
					Text = key.Name,
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextColor3 = Theme.Accent,
					AutoButtonColor = false,
				}, row)
				corner(btn, 5)
				local listening = false
				btn.MouseButton1Click:Connect(function()
					listening = true
					btn.Text = "press a key..."
				end)
				track(UIS.InputBegan:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.Keyboard then
						return
					end
					if listening then
						listening = false
						if input.KeyCode ~= Enum.KeyCode.Escape then
							key = input.KeyCode
						end
						btn.Text = key.Name
						return
					end
					if UIS:GetFocusedTextBox() then
						return
					end
					if input.KeyCode == key and cb then
						task.spawn(cb)
					end
				end))
				local obj = { __wrench = true }
				register(title, "bind", key, obj)
				return obj
			end

			-- ------------------------------------------------ dropdown (single or multi select)
			function secObj.CreateDropdown(da, db, dc)
				local dcfg, cb = norm(da, db, dc)
				dcfg = type(dcfg) == "table" and dcfg or {}
				local title = tostring(dcfg.Title or "Dropdown")
				local multi = dcfg.Selected == true
				local row = newRow("Frame", title, 36)
				addTitle(row, title, dcfg.Desc, CW)
				local btn = new("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(CW, 24),
					BackgroundColor3 = Theme.Bg,
					BorderSizePixel = 0,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextColor3 = Theme.Text,
					TextTruncate = Enum.TextTruncate.AtEnd,
					AutoButtonColor = false,
					Text = "",
				}, row)
				corner(btn, 5)
				new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, btn)

				local names, states = {}, {}
				local value = nil
				local obj = { __wrench = true }
				local rec = register(title, "dropdown", nil, obj)

				-- list may be an array of names (single select) or a { name = bool } dictionary (multi select)
				local function loadList(list, keep)
					local newNames, newStates = {}, {}
					if type(list) == "table" then
						if #list > 0 then
							for _, n0 in ipairs(list) do
								local n = tostring(n0)
								newNames[#newNames + 1] = n
								newStates[n] = (keep ~= nil and keep[n] == true) or false
							end
						else
							for n0, s in pairs(list) do
								local n = tostring(n0)
								newNames[#newNames + 1] = n
								local k = keep ~= nil and keep[n] or nil
								if k ~= nil then
									newStates[n] = k
								else
									newStates[n] = (s == true)
								end
							end
							table.sort(newNames)
						end
					end
					names, states = newNames, newStates
				end

				local function refreshLabel()
					if multi then
						local n = 0
						for _, s in pairs(states) do
							if s then
								n = n + 1
							end
						end
						btn.Text = n .. " selected"
						rec.value = states
					else
						btn.Text = value ~= nil and tostring(value) or "None"
						rec.value = value
					end
				end

				loadList(dcfg.List, nil)
				if multi then
					if type(dcfg.Default) == "table" then
						for n, v in pairs(dcfg.Default) do
							if states[n] ~= nil and type(v) == "boolean" then
								states[n] = v
							end
						end
					end
				else
					value = dcfg.Default
				end
				refreshLabel()

				local function openList()
					closePopup()
					overlay.Visible = true
					local popup = new("Frame", {
						Name = "Popup",
						BackgroundColor3 = Theme.Panel,
						BorderSizePixel = 0,
					}, overlay)
					corner(popup, 8)
					stroke(popup, Theme.Accent, 1)

					local hasSearch = dcfg.Search ~= false
					local top = hasSearch and 36 or 6
					local listH = math.min(#names * 28, 200)
					local ph = top + listH + 6
					local width = math.max(btn.AbsoluteSize.X, 190)
					local ap = btn.AbsolutePosition - overlay.AbsolutePosition
					local x = math.clamp(ap.X + btn.AbsoluteSize.X - width, 4, math.max(4, overlay.AbsoluteSize.X - width - 4))
					local y = ap.Y + btn.AbsoluteSize.Y + 4
					if y + ph > overlay.AbsoluteSize.Y - 4 then
						y = math.max(4, ap.Y - ph - 4)
					end
					popup.Position = UDim2.fromOffset(x, y)
					popup.Size = UDim2.fromOffset(width, ph)

					local q = new("TextBox", {
						Position = UDim2.new(0, 6, 0, 6),
						Size = UDim2.new(1, -12, 0, 24),
						BackgroundColor3 = Theme.Bg,
						BorderSizePixel = 0,
						Text = "",
						PlaceholderText = "search...",
						PlaceholderColor3 = Theme.SubText,
						Font = Enum.Font.Gotham,
						TextSize = 12,
						TextColor3 = Theme.Text,
						ClearTextOnFocus = false,
						Visible = hasSearch,
					}, popup)
					corner(q, 5)
					new("UIPadding", { PaddingLeft = UDim.new(0, 6) }, q)

					local list = new("ScrollingFrame", {
						Position = UDim2.new(0, 4, 0, top),
						Size = UDim2.new(1, -8, 0, listH),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ScrollBarThickness = 3,
						ScrollBarImageColor3 = Theme.Accent,
						CanvasSize = UDim2.new(0, 0, 0, 0),
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
					}, popup)
					new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)

					local items = {}
					local function paintItem(it)
						local on
						if multi then
							on = states[it.name] == true
						else
							on = tostring(value) == it.name
						end
						it.btn.TextColor3 = on and Theme.Accent or Theme.Text
						it.mark.Text = on and "x" or ""
					end
					for i, n in ipairs(names) do
						local ib = new("TextButton", {
							Size = UDim2.new(1, 0, 0, 28),
							BackgroundTransparency = 1,
							Text = n,
							Font = Enum.Font.Gotham,
							TextSize = 12,
							TextColor3 = Theme.Text,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							AutoButtonColor = false,
							LayoutOrder = i,
						}, list)
						new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 24) }, ib)
						local mark = new("TextLabel", {
							BackgroundTransparency = 1,
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, 18, 0.5, 0),
							Size = UDim2.fromOffset(14, 14),
							Text = "",
							Font = Enum.Font.GothamBold,
							TextSize = 12,
							TextColor3 = Theme.Accent,
						}, ib)
						local it = { name = n, btn = ib, mark = mark }
						items[#items + 1] = it
						paintItem(it)
						ib.MouseEnter:Connect(function()
							ib.BackgroundTransparency = 0.85
							ib.BackgroundColor3 = Theme.Accent
						end)
						ib.MouseLeave:Connect(function()
							ib.BackgroundTransparency = 1
						end)
						ib.MouseButton1Click:Connect(function()
							if multi then
								states[n] = not states[n]
								paintItem(it)
								refreshLabel()
								if cb then
									task.spawn(cb, n, states[n])
								end
							else
								value = n
								refreshLabel()
								closePopup()
								if cb then
									task.spawn(cb, n)
								end
							end
						end)
					end
					q:GetPropertyChangedSignal("Text"):Connect(function()
						local s = string.lower(q.Text)
						for _, it in ipairs(items) do
							it.btn.Visible = s == "" or string.find(string.lower(it.name), s, 1, true) ~= nil
						end
					end)
				end
				btn.MouseButton1Click:Connect(openList)

				-- banana.lua calls dd:GetNewList(list) to refresh player / boss lists
				obj.GetNewList = function(x, y)
					local list = val(x, y)
					closePopup()
					loadList(list, multi and states or nil)
					refreshLabel()
				end
				obj.SetValue = function(x, y)
					local v = val(x, y)
					if multi then
						if type(v) == "table" then
							for n, s in pairs(v) do
								if states[n] ~= nil and type(s) == "boolean" then
									states[n] = s
									if cb then
										task.spawn(cb, n, s)
									end
								end
							end
							refreshLabel()
						end
					else
						value = v
						refreshLabel()
						if cb and v ~= nil then
							task.spawn(cb, v)
						end
					end
				end
				obj.GetValue = function()
					return multi and states or value
				end
				return obj
			end

			return secObj
		end

		return pageObj
	end

	main.SetVisible = function(x, y)
		Lib.SetVisible(val(x, y))
	end
	return main
end

return Lib
end)()
pcall(A.SetLanguage, Settings["Language"] or "vi")
Main = guardUI(A.CreateMain({ Title = "Cafe hub - blox fruit", Desc = " - Cafe hub - blox fruit" }), "Main")
PageShop = Main.CreatePage({ Page_Name = "Shop", Page_Title = "Shop" })
getgenv().Options = A.Options
SectionShopMisc = PageShop.CreateSection("Misc Shop")
function Remote(a, s, X)
	if not a and X then
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer(s, true)
	else
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer(a, s, X)
	end
end
getgenv().tablefruitausea3 = {}
whitelistedfruit = {}
TableDevilFruit = {}
local a, s, X = next, game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits", false)
for g, g in a, s, X do
	if g.Price >= 1000000 then
		table.insert(whitelistedfruit, string.split(g.Name, "-")[1] .. " Fruit")
		getgenv().tablefruitausea3[g.Name] = g.Price
	end
	TableDevilFruit[g.Name] = false
end
getgenv().tablefruitausea3["Dragon (East)-Dragon (East)"] = 15000000
getgenv().tablefruitausea3["Dragon (West)-Dragon (West)"] = 15000000
ItemId = require(game.ReplicatedStorage.Economy.ItemId)
function CheckFruitReal(g)
	local G, f, K = next, game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits", false)
	for R, R in G, f, K do
		if R.Name == g then
			return R
		end
	end
end
SkinFruit = {}
-- spawn(function()
--     for g, g in next, require(game:GetService("ReplicatedStorage").Modules.SkinUtil.FruitSkins).Grouped do
--         for G, G in next, g do
--             getgenv().tablefruitausea3[g.StorageName] = CheckFruitReal(G.Item).Price
--             table.insert(whitelistedfruit, G.StorageName .. " Fruit")
--             SkinFruit[G.StorageName .. " Fruit"] = true
--         end
--     end
-- end)
NameWorldMaterials = {
	Ectoplasm = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Magma Ore"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	Leather = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Scrap Metal"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Angel Wings"] = { [getgenv().CheckPlaceId3] = "TravelMain" },
	["Fish Tail"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Radioactive Material"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Vampire Fang"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Mystic Droplet"] = { [getgenv().CheckPlaceId2] = "TravelDressrosa" },
	["Mini Tusk"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	Gunpowder = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Demonic Wisp"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Dragon Scale"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	["Conjured Cocoa"] = { [getgenv().CheckPlaceId] = "TravelZou" },
	Bones = { [getgenv().CheckPlaceId] = "TravelZou" },
}
NameMaterials = {
	Ectoplasm = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer", "Cursed Captain" },
	["Magma Ore"] = { "Lava Pirate", "Magma Ninja" },
	Leather = { "Jungle Pirate", "Musketeer Pirate" },
	["Scrap Metal"] = { "Jungle Pirate" },
	["Angel Wings"] = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier" },
	["Fish Tail"] = { "Fishman Raider", "Fishman Captain" },
	["Radioactive Material"] = { "Factory Staff" },
	["Vampire Fang"] = { "Vampire" },
	["Mystic Droplet"] = { "Sea Soldier", "Water Fighter" },
	["Mini Tusk"] = { "Mythological Pirate" },
	Gunpowder = { "Pistol Billionaire" },
	["Demonic Wisp"] = { "Demonic Soul" },
	["Dragon Scale"] = { "Dragon Crew Archer", "Dragon Crew Warrior" },
	["Conjured Cocoa"] = { "Cocoa Warrior", "Chocolate Bar Battler" },
	Bones = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" },
}
TableMaterials = {}
for g, G in next, NameMaterials, nil do
	table.insert(TableMaterials, g)
end
REDEEM_CODES = {
	"EASTEREXP",
	"BANEXPLOIT",
	"NOMOREHACKS",
	"WildDares",
	"BossBuild",
	"GetPranked",
	"EARN_FRUITS",
	"Sub2UncleKizaru",
	"FIGHT4FRUIT",
	"kittgaming",
	"TRIPLEABUSE",
	"Sub2CaptainMaui",
	"Sub2Fer999",
	"Enyu_is_Pro",
	"Magicbus",
	"JCWK",
	"Starcodeheo",
	"Bluxxy",
	"SUB2GAMERROBOT_EXP1",
	"Sub2NoobMaster123",
	"Sub2Daigrock",
	"Axiore",
	"TantaiGaming",
	"StrawHatMaine",
	"Sub2OfficialNoobie",
	"TheGreatAce",
	"SEATROLLIN",
	"24NOADMIN",
	"ADMIN_TROLL",
	"NEWTROLL",
	"SECRET_ADMIN",
	"staffbattle",
	"NOEXPLOIT",
	"NOOB2ADMIN",
	"CODESLIDE",
	"fruitconcepts",
}
SectionShopMisc.CreateButton({ Title = "Redeem Code" }, function()
	LPH_ATTRIBUTES(VM(NONE))
	for _, v in REDEEM_CODES do
		game.ReplicatedStorage.Remotes.Redeem:InvokeServer(v)
	end
end)

SectionShopMisc.CreateButton({ Title = "Teleport Old World" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ [1] = "TravelMain" }))
end)

SectionShopMisc.CreateButton({ Title = "Teleport New World" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ [1] = "TravelDressrosa" }))
end)

SectionShopMisc.CreateButton({ Title = "Teleport Thid Sea" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ [1] = "TravelZou" }))
end)

SectionShopMisc.CreateButton({ Title = "Buy Dual Flintlock" }, function()
	game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Dual Flintlock")
end)

SectionShopMisc.CreateButton({ Title = "Reroll Race" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BlackbeardReward", "Reroll", "2")
end)

SectionShopMisc.CreateButton({ Title = "Reset Stats" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "1")
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "2")
end)

SectionShopMisc.CreateButton({ Title = "Buy Race Cyborg" }, function()
	game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CyborgTrainer", "Buy")
end)

SectionShopMisc.CreateButton({ Title = "Buy Race Ghoul" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Ectoplasm", "BuyCheck", 4)
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Ectoplasm", "Change", 4)
end)

SectionShopFighting = PageShop.CreateSection("Fighting Shop")
local g = {}
getgenv().notsave = g
local G = {
	BuyBlackLeg = "Dark Step Teacher",
	BuySuperhuman = "Martial Arts Master",
	BuySharkmanKarate = "Sharkman Teacher",
	DragonClaw = "Sabi",
	BuyDragonTalon = "Uzoth",
	BuyElectro = "Mad Scientist",
	BuyFishmanKarate = "Water Kung-fu Teacher",
	BuyDeathStep = "Phoeyu, the Reformed",
	BuyGodhuman = "Ancient Monk",
	BuyElectricClaw = "Previous Hero",
	BuySanguineArt = "Shafi",
}
NPCManager = require(game:GetService("ReplicatedStorage").NPCManager)
function DetectNpc(f)
	local K = t.Character and (t.Character:FindFirstChild("HumanoidRootPart"))
	if not K then
		return
	end
	local R, m, E, l = next, { workspace.NPCs, game:GetService("ReplicatedStorage").NPCs }, 1 / 0
	for Q, Q in R, m, nil do
		local R, m, S = next, Q:GetChildren()
		for _, L in R, m, S do
			if
				L:GetAttribute("NPCLoaded")
				and (L:GetAttribute("NPCReady"))
				and L.Name == f
				and (L:FindFirstChild("HumanoidRootPart"))
			then
				local dist = (K.Position - L.HumanoidRootPart.Position).Magnitude
				if dist < E then
					E, l = dist, L
				end
			end
		end
	end
	if not l then
		return NPCManager.getNPCsByName(f)[1]._modelState._instance
	end
	return l, E
end

SectionShopFighting.CreateToggle({ Title = "Black Leg", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["Black Leg"] and (task.wait()) do
				local K, K = pcall(function()
					local R = DetectNpc(G.BuyBlackLeg)
					if t:DistanceFromCharacter(R.HumanoidRootPart.Position) < 8 then
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyBlackLeg")
					end
					getgenv().BackupTween(R.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
				if K then
					print(K)
				end
			end
		end)
	end
	g["Black Leg"] = f
end)

SectionShopFighting.CreateToggle({ Title = "Fishman Karate", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["Fishman Karate"] and (task.wait()) do
				local K, K = pcall(function()
					local R = DetectNpc(G.BuyFishmanKarate)
					if t:DistanceFromCharacter(R.HumanoidRootPart.Position) < 8 then
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyFishmanKarate")
					end
					getgenv().BackupTween(R.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
				if K then
					print(K)
				end
			end
		end)
	end
	g["Fishman Karate"] = f
end)

SectionShopFighting.CreateToggle({ Title = "Electro", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g.Electro and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuyElectro)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyElectro")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g.Electro = f
end)

SectionShopFighting.CreateToggle({ Title = "Dragon Breath", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g.DragonClaw and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.DragonClaw)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "1")
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "2")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g.DragonClaw = f
end)

SectionShopFighting.CreateToggle({ Title = "SuperHuman", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g.SuperHuman and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuySuperhuman)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						Remote("BuySuperhuman")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g.SuperHuman = f
end)

SectionShopFighting.CreateToggle({ Title = "Death Step", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["Death Step"] and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuyDeathStep)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						Remote("BuyDeathStep")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g["Death Step"] = f
end)

SectionShopFighting.CreateToggle({ Title = "Sharkman Karate", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["Sharkman Karate"] and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuySharkmanKarate)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						Remote("BuySharkmanKarate")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g["Sharkman Karate"] = f
end)

SectionShopFighting.CreateToggle({ Title = "Electric Claw", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["Electric Claw"] and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuyElectricClaw)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						Remote("BuyElectricClaw")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g["Electric Claw"] = f
end)

SectionShopFighting.CreateToggle({ Title = "Dragon Talon", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["Dragon Talon"] and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuyDragonTalon)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						Remote("BuyDragonTalon")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g["Dragon Talon"] = f
end)
SectionShopFighting.CreateToggle({ Title = "God Human", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["God Human"] and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuyGodhuman)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						Remote("BuyGodhuman")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g["God Human"] = f
end)
SectionShopFighting.CreateToggle({ Title = "Sanguine Art", Desc = nil, Default = false }, function(f)
	if f then
		spawn(function()
			while g["Sanguine Art"] and (task.wait()) do
				pcall(function()
					local K = DetectNpc(G.BuySanguineArt)
					if t:DistanceFromCharacter(K.HumanoidRootPart.Position) < 8 then
						Remote("BuySanguineArt")
					end
					getgenv().BackupTween(K.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				end)
			end
		end)
	end
	g["Sanguine Art"] = f
end)
SectionShopAbilities = PageShop.CreateSection("Abilities Shop")
SectionShopAbilities.CreateButton({ Title = "Skyjump [ $10,000 Beli ]" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyHaki", "Geppo")
end)
SectionShopAbilities.CreateButton({ Title = "Buso Haki [ $25,000 Beli ]" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyHaki", "Buso")
end)
SectionShopAbilities.CreateButton({ Title = "Observation haki [ $750,000 Beli ]" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("KenTalk", "Buy")
end)
SectionShopAbilities.CreateButton({ Title = "Soru [ $100,000 Beli ]" }, function()
	game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyHaki", "Soru")
end)
PageStatusAndServer = Main.CreatePage({ Page_Name = "Status And Server", Page_Title = "Status And Server" })
-- ===================== win Status UI (v4) =====================
do
	local Players = game:GetService("Players")
	local lp = Players.LocalPlayer
	local env = getgenv()

	local UI_KEY = "Show win Status UI"
	local BLUE = Color3.fromRGB(70, 140, 255)
	local BG = Color3.fromRGB(10, 14, 26)

	-- 1) Chuỗi ưu tiên (mỗi lúc chỉ 1 cái chạy, chiếm StackFarm = false)
	local CHAIN = {
		"Auto New World",
		"Collect Chest When Server Spawn God's Chalice or Fist of Darkness",
		"Auto Third World", "Attack Darkbeard", "Summon Darkbeard",
		"Attack Rip Indra", "Auto Touch Pad Haki", "Auto Summon Rip Indra",
		"Attack Soul Reaper", "Summon Soul Reaper", "Attack Dough King", "Summon Dough King",
		"Auto Elite Hunter", "Auto Factory", "Auto Pirate Raid", "Teleport To Fruit",
		"Auto Quest Dojo Trainer",
	}
	-- 2) Nhóm bị chặn bởi StackFarmOther (bị tạm dừng khi chuỗi ưu tiên đang chạy)
	local GATED_OTHER = {
		"Auto Collect Egg Easter", "Auto Fishing", "Auto Accept Quest Fishing",
		"Auto Attack All Mob and Boss", "Auto Chest", "Kill Mob",
	}
	-- 3) Nhóm farm chạy vòng lặp riêng (bật = đang chạy)
	local INDEPENDENT = {
		"Auto Quest Dragon Hunter", "Auto Collect Berry", "Auto Chest Hop",
		"Auto Buy Chip and Attack Law", "Auto UP Observation V2", "Farm Observation",
		"Farm Observation [ Hop Server ]", "Kill Boss", "Kill All Boss",
		"Auto Raid", "Auto Multi Raid", "Auto Awake Fruit", "Auto Join Dungeon", "Auto Attack Dungeon",
		"Auto Sea Event", "Auto Sea Event With Friend", "Auto Find Mirage", "Auto Spawn Kitsune Island",
		"Auto Summon Soul Ember", "Auto Collect Soul Ember", "Auto Trade Azure Ember",
		"Auto Find Leviathan", "Multi Find Leviathan", "Auto Start Leviathan", "Auto Attack Leviathan",
		"Auto Destroy IDK", "Auto Upgrade Race V2-V3", "Auto Upgrade Race V2-V3 Draco",
		"Auto Trial", "Auto Trial Draco", "Multi Trial", "Auto Pull Lever",
		"Auto Get Fully Cyborg", "Auto Get Cyborg", "Auto Get Ghoul",
		"Auto Finish Train Quest", "Auto Finish Train Draco Quest",
		"Auto Trade Bone", "Auto Get Rainbow Haki", "Auto Soul Guitar", "Auto CDK", "Auto Yama",
		"Auto Tushita", "Auto TTK", "Auto Saber", "Auto Craft Item Shark Anchor", "Auto Yoru Mini",
		"Auto Farm Mastery 600 Melees", "Auto Farm Mastery 600 Sword In Inventory",
		"Auto Upgrade Sword Inventory", "Auto Upgrade Gun Inventory",
		"Auto Crafting Volcanic Magnet", "Auto Find Prehistoric Island", "Auto Event Prehistoric Island",
		"Auto Collect Bone", "Auto Collect Egg",
	}

	-- ---------- Owner của chuỗi ưu tiên ----------
	-- Gọi ngay sau dòng `StackFarm = false` của từng nhánh: BananaOwner("Tên toggle")
	local owner
	function env.BananaOwner(name)
		owner = name
	end
	BananaOwner = env.BananaOwner

	local override, overrideUntil = nil, 0
	function env.SetBananaStatus(text, ttl)
		override = text and tostring(text) or nil
		overrideUntil = tick() + (ttl or 4)
	end

	local hopDepth, teleportUntil = 0, 0
	pcall(function()
		lp.OnTeleport:Connect(function()
			teleportUntil = tick() + 8
		end)
	end)
	local wrapped = {}
	local function hookHop()
		for _, name in ipairs({ "HopServer", "HopLessAll" }) do
			local cur = env[name]
			if type(cur) == "function" and wrapped[name] ~= cur then
				local orig = cur
				local new = function(...)
					hopDepth = hopDepth + 1
					local r = table.pack(pcall(orig, ...))
					hopDepth = math.max(0, hopDepth - 1)
					if not r[1] then
						error(r[2], 0)
					end
					return table.unpack(r, 2, r.n)
				end
				wrapped[name] = new
				env[name] = new
			end
		end
	end

	-- ---------- Theo dõi di chuyển (fly) / đánh mob ----------
	local lastMoveCF, lastMoveT = nil, 0
	local lastBoatCF, lastBoatT = nil, 0
	local lastMob, lastMobT = nil, 0
	local lastFind, lastFindT = nil, 0

	local function mobName(E)
		if typeof(E) ~= "Instance" then
			return nil
		end
		if E:IsA("Model") then
			return E.Name
		end
		local p = E.Parent
		if p and p:IsA("Model") then
			return p.Name
		end
		return E.Name
	end
	local function onAttack(E)
		local n = mobName(E)
		if n then
			lastMob, lastMobT = n, tick()
		end
	end
	local function onMove(P)
		if typeof(P) == "CFrame" then
			lastMoveCF, lastMoveT = P, tick()
		end
	end
	local function onBoat(_, F)
		if typeof(F) == "CFrame" then
			lastBoatCF, lastBoatT = F, tick()
		end
	end
	local function onFind(Q)
		local txt
		if type(Q) == "string" then
			txt = Q
		elseif type(Q) == "table" then
			local names = {}
			for i = 1, math.min(#Q, 2) do
				if type(Q[i]) == "string" then
					names[#names + 1] = Q[i]
				end
			end
			if #names > 0 then
				txt = table.concat(names, "/")
			end
		end
		if txt then
			lastFind, lastFindT = txt, tick()
		end
	end

	local function wrap(orig, pre)
		return function(...)
			pcall(pre, ...)
			return orig(...)
		end
	end

	-- Các hàm được định nghĩa muộn nên bọc dần trong vòng lặp (chỉ bọc 1 lần cho mỗi hàm)
	local wTo, wBackup, wSize, wClick, wShoot, wDetect, wBoat
	local function hookMovement()
		if type(toTarget) == "function" and toTarget ~= wTo then
			wTo = wrap(toTarget, onMove)
			toTarget = wTo
		end
		if type(env.BackupTween) == "function" and env.BackupTween ~= wBackup then
			wBackup = wrap(env.BackupTween, onMove)
			env.BackupTween = wBackup
		end
		if type(sizepart) == "function" and sizepart ~= wSize then
			wSize = wrap(sizepart, onAttack)
			sizepart = wSize
		end
		if type(env.ClickM1) == "function" and env.ClickM1 ~= wClick then
			wClick = wrap(env.ClickM1, onAttack)
			env.ClickM1 = wClick
		end
		if type(ShootM1) == "function" and ShootM1 ~= wShoot then
			wShoot = wrap(ShootM1, onAttack)
			ShootM1 = wShoot
		end
		if type(DetectMob) == "function" and DetectMob ~= wDetect then
			wDetect = wrap(DetectMob, onFind)
			DetectMob = wDetect
		end
		if type(manageTween) == "function" and manageTween ~= wBoat then
			wBoat = wrap(manageTween, onBoat)
			manageTween = wBoat
		end
	end

	-- Tên đảo gần điểm đến nhất
	local locCache, locT = {}, 0
	local function placeName(cf)
		if typeof(cf) ~= "CFrame" then
			return "?"
		end
		if tick() - locT > 5 then
			locT = tick()
			locCache = {}
			pcall(function()
				for _, p in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
					if p:IsA("BasePart") then
						locCache[#locCache + 1] = { p.Name, p.Position }
					end
				end
			end)
		end
		local pos = cf.Position
		local best, bd = nil, math.huge
		for _, e in ipairs(locCache) do
			local dx, dz = e[2].X - pos.X, e[2].Z - pos.Z
			local d = math.sqrt(dx * dx + dz * dz)
			if d < bd then
				best, bd = e[1], d
			end
		end
		if best and bd < 1500 then
			return best
		end
		return string.format("%d, %d, %d", math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z))
	end

	-- ---------- Tính toggle farm đang HOẠT ĐỘNG ----------
	local function on(k)
		return Settings[k] == true
	end

	local function computeActive()
		local out = {}
		local stackFarm = StackFarm ~= false
		local stackOther = StackFarmOther ~= false

		-- Chuỗi ưu tiên đang chiếm quyền: chỉ hiện đúng nhánh đang chạy
		if not stackFarm or not stackOther then
			local name = owner
			if not (name and on(name)) then
				name = nil
				for _, k in ipairs(CHAIN) do
					if on(k) then
						name = k
						break
					end
				end
			end
			if name then
				out[#out + 1] = name
			end
		end

		-- Level farm: chỉ chạy khi StackFarm đang mở
		if stackFarm and on("Start Farm") then
			if on("Farm Material") then
				out[#out + 1] = "Farm Material : " .. tostring(Settings["Select Material"] or "?")
			else
				out[#out + 1] = "Start Farm : " .. tostring(Settings["Select Method Farm"] or "Level Farm")
			end
			if on("Farm Mastery") then
				out[#out + 1] = "Farm Mastery"
			end
		end

		-- Nhóm bị tạm dừng khi chuỗi ưu tiên chạy
		if stackOther then
			for _, k in ipairs(GATED_OTHER) do
				if on(k) then
					out[#out + 1] = k
				end
			end
		end

		-- Nhóm chạy vòng lặp riêng
		for _, k in ipairs(INDEPENDENT) do
			if on(k) then
				out[#out + 1] = k
			end
		end
		return out
	end

	local function autoStatus(active)
		if hopDepth > 0 then
			return "Hopping server..."
		end
		if tick() < teleportUntil then
			return "Teleporting..."
		end
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			return "Waiting for respawn..."
		end

		local now = tick()
		local act = active[1]
		local suffix = act and (" | " .. act) or ""

		-- Đang đánh mob / boss (mọi chế độ farm): ghi rõ tên
		if lastMob and now - lastMobT < 1.5 then
			return "Fighting " .. lastMob .. suffix
		end
		-- Đang lái thuyền
		if lastBoatCF and now - lastBoatT < 1.5 then
			return "Sailing boat to " .. placeName(lastBoatCF) .. suffix
		end
		-- Đang bay/tween tới điểm đến
		if lastMoveCF and now - lastMoveT < 1.0 then
			local find = (lastFind and now - lastFindT < 2) and (" (find " .. lastFind .. ")") or ""
			return "Traveling to " .. placeName(lastMoveCF) .. find .. suffix
		end

		-- Không di chuyển / không đánh: mô tả việc đang làm
		if not act then
			return "Idle"
		end
		if string.sub(act, 1, 10) == "Start Farm" then
			local okQ, quest = pcall(GetQuestTitle)
			if okQ and quest then
				return act .. " | waiting mob : " .. string.sub(tostring(quest), 1, 50)
			end
			return act .. " | taking quest..."
		end
		return "Running : " .. act
	end

	-- ---------- UI ----------
	local function getParent()
		if gethui then
			local ok, ui = pcall(gethui)
			if ok and ui then
				return ui
			end
		end
		local ok, core = pcall(function()
			return game:GetService("CoreGui")
		end)
		if ok and core then
			return core
		end
		return lp:WaitForChild("PlayerGui")
	end

	local parent = getParent()
	local old = parent:FindFirstChild("WStatusUI")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "WStatusUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = Settings[UI_KEY] ~= false
	gui.Parent = parent

	-- W status pill: pulse dot + small title + live status text
	local ACCENT = Color3.fromRGB(255, 143, 190)
	local VIOLET = Color3.fromRGB(150, 120, 255)
	local PILL_BG = Color3.fromRGB(22, 19, 32)
	local IDLE = Color3.fromRGB(110, 104, 130)

	local frame = Instance.new("Frame")
	frame.Name = "Pill"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 10)
	frame.Size = UDim2.new(0, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.XY
	frame.BackgroundColor3 = PILL_BG
	frame.BackgroundTransparency = 0.08
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local sizeLimit = Instance.new("UISizeConstraint")
	sizeLimit.MaxSize = Vector2.new(520, math.huge)
	sizeLimit.Parent = frame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = frame
	local strokeGrad = Instance.new("UIGradient")
	strokeGrad.Color = ColorSequence.new(ACCENT, VIOLET)
	strokeGrad.Rotation = 20
	strokeGrad.Parent = stroke
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 14)
	padding.PaddingRight = UDim.new(0, 18)
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.Parent = frame
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 10)
	list.Parent = frame

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.Size = UDim2.fromOffset(10, 10)
	dot.BackgroundColor3 = IDLE
	dot.BorderSizePixel = 0
	dot.LayoutOrder = 1
	dot.Parent = frame
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = dot
	pcall(function()
		game:GetService("TweenService")
			:Create(dot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				BackgroundTransparency = 0.6,
			})
			:Play()
	end)

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.BackgroundTransparency = 1
	column.Size = UDim2.new(0, 0, 0, 0)
	column.AutomaticSize = Enum.AutomaticSize.XY
	column.LayoutOrder = 2
	column.Parent = frame
	local colList = Instance.new("UIListLayout")
	colList.SortOrder = Enum.SortOrder.LayoutOrder
	colList.Padding = UDim.new(0, 1)
	colList.Parent = column

	local function makeLabel(text, color, size, font, order)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(0, 0, 0, 0)
		l.AutomaticSize = Enum.AutomaticSize.XY
		l.Font = font
		l.Text = text
		l.TextColor3 = color
		l.TextSize = size
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.LayoutOrder = order
		l.Parent = column
		local lim = Instance.new("UISizeConstraint")
		lim.MaxSize = Vector2.new(400, math.huge)
		lim.Parent = l
		return l
	end

	makeLabel("win  STATUS", ACCENT, 11, Enum.Font.GothamBold, 1)
	local statusLabel = makeLabel("...", Color3.fromRGB(245, 241, 250), 15, Enum.Font.GothamMedium, 2)

	local lastStatus
	local function refresh()
		local active = computeActive()
		local text = (override and tick() < overrideUntil) and override or autoStatus(active)
		text = tostring(text)
		if text ~= lastStatus then
			lastStatus = text
			statusLabel.Text = text
			dot.BackgroundColor3 = (text == "Idle") and IDLE or ACCENT
		end
	end

	task.spawn(function()
		while gui.Parent do
			pcall(hookHop)
			pcall(hookMovement)
			pcall(refresh)
			task.wait(0.3)
		end
	end)

	-- ---------- Toggle ở đầu tab Status And Server ----------
	local SectionStatusUI = PageStatusAndServer.CreateSection("win Status UI")
	SectionStatusUI.CreateToggle({
		Title = "Show win Status UI",
		Desc = "Show what the script is doing at the top of the screen",
		Default = Settings[UI_KEY] ~= false,
	}, function(v)
		SaveSettings(UI_KEY, v)
		gui.Enabled = v
	end)
end
-- ===================== end win Status UI =====================
SectionStatus = PageStatusAndServer.CreateSection("Status")
TimerLabel = SectionStatus.CreateLabel({ Title = "Timer" })
TimerServerLabel = SectionStatus.CreateLabel({ Title = "Timer Server" })
NextTimerServerLabel = SectionStatus.CreateLabel({ Title = "Next Time Spawn Fist of Darkness or God's Chalice" })
StatusEliteHunter = SectionStatus.CreateLabel({ Title = "Elite" })
StatusTyrant = SectionStatus.CreateLabel({ Title = "Eyes Summon Tyrant" })
StatusKatakuri = SectionStatus.CreateLabel({ Title = "Summon Katakuri" })
Statusspy = SectionStatus.CreateLabel({ Title = "Status SPY" })
StatusMirage = SectionStatus.CreateLabel({ Title = "Mirage" })
StatusPrehistoricIsland = SectionStatus.CreateLabel({ Title = "Prehistoric Island" })
StatusFrozenDimension = SectionStatus.CreateLabel({ Title = "Frozen Dimension" })
StatusMoon = SectionStatus.CreateLabel({ Title = "Moon" })
StatusGear = SectionStatus.CreateLabel({ Title = "Acient One Status" })
-- ===================== Auto Level Pipeline (Defense -> Yama/Tushita -> CDK -> Elite Hunter -> Rip Indra -> fallback Level Farm) =====================
-- UNTESTED IN-GAME: chi ghep lai cac toggle da co san (Auto Stats, Auto Yama, Auto Tushita, Auto CDK,
-- Auto Elite Hunter, Auto Summon Rip Indra, Attack Rip Indra, Start Farm) theo thu tu uu tien, khong tu viet remote moi.
-- "Taka v2" khong co trong script nay nen chi hien trang thai "chua ho tro", khong lam gi.
PipelineStatusLabel = SectionStatus.CreateLabel({ Title = "Auto Level Pipeline" })
do
	-- Luu lai dong trang thai moi nhat de man hinh Kaitun doc duoc (khong doi hanh vi cu)
	local origSetText = PipelineStatusLabel.SetText
	PipelineStatusLabel.SetText = function(x, y)
		local t = type(x) == "table" and y or x
		getgenv().WPipelineText = tostring(t)
		return origSetText(x, y)
	end
end
local PIPELINE_EXCLUSIVE = {
	"Auto Yama",
	"Auto Tushita",
	"Start Farm",
	"Auto CDK",
	"Auto Elite Hunter",
	"Auto Summon Rip Indra",
	"Attack Rip Indra",
	"Auto New World",
	"Auto Third World",
}
local function PipelineWant(key, on)
	-- [Cafe hub FIX] Pipeline chi duoc tat/bat toggle khac khi chinh Pipeline dang BAT.
	-- Truoc day PipelineOnlyRun({}) o nhanh tat Pipeline van goi SetValue(false) -> Start Farm vua bat len tu tat.
	if not Settings["Auto Level Pipeline"] then return end
	local rec = Options and Options[key]
	if rec and rec.FunctionCreate and rec.FunctionCreate.SetValue and rec.value ~= on then
		rec.FunctionCreate.SetValue(on)
	end
end
local function PipelineOnlyRun(keys)
	if not Settings["Auto Level Pipeline"] then return end
	local allow = {}
	for _, k in ipairs(keys) do
		allow[k] = true
	end
	for _, k in ipairs(PIPELINE_EXCLUSIVE) do
		PipelineWant(k, allow[k] == true)
	end
end
PipelineToggleObj = SectionStatus.CreateToggle(
	{
		Title = "Auto Level Pipeline",
		Desc = "Auto: Defense -> Yama/Tushita -> song kiem CDK -> Elite Hunter -> Rip Indra -> farm level",
		Default = Settings["Auto Level Pipeline"] or false,
	},
	function(pOn)
		SaveSettings("Auto Level Pipeline", pOn)
		if pOn then
			spawn(function()
				while Settings["Auto Level Pipeline"] and task.wait(2) do
					pcall(function()
						-- Defense point luon chay song song, khong tranh chap di chuyen voi cac buoc khac
						-- Doc Configs.Pipeline MOI LAN CHAY nen sua giua chung duoc (xem kaitun_loader.lua)
						local PC = type(getgenv().Configs) == "table" and type(getgenv().Configs.Pipeline) == "table"
								and getgenv().Configs.Pipeline
							or {}
						local function pflag(k)
							return PC[k] ~= false -- khong khai bao = bat
						end
						local want = {}
						local statList = type(PC.Stats) == "table" and PC.Stats or { "Defense" }
						for _, nm in ipairs(statList) do
							if nm == "Melee" or nm == "Defense" or nm == "Sword" or nm == "Gun" or nm == "Demon Fruit" then
								want[nm] = true
							end
						end
						local statsRec = Options["Select Stats"]
						local differs = not (statsRec and statsRec.value)
						if not differs then
							for _, nm in ipairs({ "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }) do
								if (statsRec.value[nm] == true) ~= (want[nm] == true) then
									differs = true
								end
							end
						end
						if differs and next(want) ~= nil then
							Options["Select Stats"].FunctionCreate.SetValue(want)
						end
						PipelineWant("Auto Stats", next(want) ~= nil)
						local masteryTarget = math.clamp(math.floor(tonumber(PC.MasteryTarget) or 350), 1, 600)
						-- mac dinh tat hop, chi bat lai o nhanh Elite Hunter ben duoi
						PipelineWant('Hop Server Elite Hunter"', false)

						-- Yama / Tushita / Elite Hunter / Rip Indra chi lam duoc o SEA 3.
						-- Dang o Sea 1 / Sea 2 thi phai farm level va qua world truoc (Sea1 -> lv 700, Sea2 -> lv 1500),
						-- neu khong script se co lay Yama o sai sea, bay qua lai giua cac sea va dung hinh.
						local pid = game.PlaceId
						local sea = ((pid == 2753915549 or pid == 85211729168715) and 1)
							or ((pid == 4442272183 or pid == 79091703265657) and 2)
							or 3
						if sea ~= 3 then
							local lvObj = game.Players.LocalPlayer:FindFirstChild("Data")
								and game.Players.LocalPlayer.Data:FindFirstChild("Level")
							local lvNow = lvObj and lvObj.Value or 0
							local need = sea == 1 and 700 or 1500
							if lvNow < need then
								PipelineStatusLabel.SetText(
									"Auto Level: Sea " .. sea .. ", farm level " .. lvNow .. "/" .. need
								)
								if pflag("FarmLevel") then
									local mrec = Options["Select Method Farm"]
									if mrec and mrec.FunctionCreate and mrec.value ~= "Level Farm" then
										mrec.FunctionCreate.SetValue("Level Farm")
									end
									PipelineOnlyRun({ "Start Farm" })
								else
									PipelineOnlyRun({})
								end
							else
								PipelineStatusLabel.SetText(
									"Auto Level: Sea " .. sea .. ", du level " .. need .. ", dang qua " .. (sea == 1 and "Sea 2" or "Sea 3")
								)
								PipelineOnlyRun({ sea == 1 and "Auto New World" or "Auto Third World" })
							end
							return
						end
						-- Buoc nao tat (false) thi coi nhu DA XONG, bo qua
						local hasYama = (not pflag("Yama")) or CheckItemInventory("Yama")
						local hasTushita = (not pflag("Tushita")) or CheckItemInventory("Tushita")
						local masteryOk = (not (pflag("Yama") and pflag("Tushita")))
							or (
								hasYama
								and hasTushita
								and CheckMasterSword("Yama", masteryTarget)
								and CheckMasterSword("Tushita", masteryTarget)
							)
						local hasChalice = (not pflag("EliteHunter")) or DetectItemPlr("God's Chalice")
						local hopChalice = pflag("HopForChalice")
						local wantRip = pflag("RipIndra")

						if not hasYama then
							PipelineStatusLabel.SetText("Auto Level: dang lay Yama")
							PipelineOnlyRun({ "Auto Yama" })
						elseif not hasTushita then
							PipelineStatusLabel.SetText("Auto Level: dang lay Tushita")
							PipelineOnlyRun({ "Auto Tushita" })
						elseif not masteryOk then
							PipelineStatusLabel.SetText("Auto Level: da co Yama+Tushita, dang farm level/mastery (>=350)")
							if pflag("FarmLevel") then
								PipelineOnlyRun({ "Start Farm" })
							else
								PipelineStatusLabel.SetText("Auto Level: Farm Level dang tat (Pipeline.FarmLevel = false), cho")
								PipelineOnlyRun({})
							end
						elseif not hasChalice then
							PipelineStatusLabel.SetText("Auto Level: dang ghep song kiem (CDK) + san Elite Hunter lay Chalice (tu hop server)")
							PipelineOnlyRun({ "Auto CDK", "Auto Elite Hunter" })
							-- Luu y: title cua toggle nay trong script goc bi du 1 dau " o cuoi (loi co san),
							-- nen key dang ky trong Options cung phai keo theo dau " do thi moi tim dung toggle.
							PipelineWant('Hop Server Elite Hunter"', hopChalice)
						elseif not wantRip then
							PipelineStatusLabel.SetText("Auto Level: hoan tat chuoi, Rip Indra dang tat (Pipeline.RipIndra = false)")
							PipelineOnlyRun({ "Auto CDK" })
						else
							PipelineStatusLabel.SetText("Auto Level: dang trieu hoi + danh Rip Indra (Taka v2: chua ho tro, bo qua)")
							PipelineOnlyRun({ "Auto CDK", "Auto Summon Rip Indra", "Attack Rip Indra" })
							PipelineWant('Hop Server Elite Hunter"', false)
						end
					end)
				end
				if not Settings["Auto Level Pipeline"] then
					PipelineOnlyRun({})
					PipelineWant("Auto Stats", false)
					PipelineStatusLabel.SetText("Auto Level: da tat")
				end
			end)
		else
			PipelineOnlyRun({})
			PipelineWant("Auto Stats", false)
			PipelineStatusLabel.SetText("Auto Level: da tat")
		end
	end
)
-- ===================== end Auto Level Pipeline =====================
-- ===================== Kaitun mode: tu chay, an menu, chi con 1 thanh trang thai =====================
-- Bat bang getgenv().Configs.Kaitun = true (ben ngoai loader). Khong bat thi khong lam gi.
-- Giao dien: mot "vien thuoc" o giua phia tren (cham xanh + ten + dong trang thai + mui ten).
-- Bam mui ten de xo/thu bang chi tiet (level, thoi gian chay, Yama/Tushita/Mastery/Chalice).
-- Chi doc, khong co nut chinh. Menu va nut mo menu bi an.
task.spawn(function()
	local C = getgenv().Configs
	if not (type(C) == "table" and C.Kaitun == true) then
		return
	end
	local Players = game:GetService("Players")
	local lp = Players.LocalPlayer
	local startT = os.time()

	-- cho menu dung xong (aux gui + nut Fab) roi an di
	local t0 = os.clock()
	repeat
		task.wait(0.5)
	until (A._aux and A._aux.Parent) or os.clock() - t0 > 60
	local aux = A._aux
	if not aux then
		return
	end
	pcall(A.SetVisible, false)
	local fab = aux:FindFirstChild("Fab")
	if fab then
		fab.Visible = false
	end

	local SC = type(C.StatusScreen) == "table" and C.StatusScreen or {}
	if SC.Show == false then
		return -- chi an thanh trang thai, menu van bi an o tren
	end
	local offY = math.clamp(tonumber(SC.OffsetY) or 24, 0, 2000)
	local transp = math.clamp(tonumber(SC.Transparency) or 0.1, 0, 1)
	local PURPLE = Color3.fromRGB(124, 92, 255)
	local TEXT = Color3.fromRGB(235, 235, 245)
	local SUB = Color3.fromRGB(150, 150, 170)
	local BG = Color3.fromRGB(16, 15, 28)
	local OK, WAIT = Color3.fromRGB(110, 230, 140), Color3.fromRGB(150, 150, 170)
	local PILL_W, PILL_H = 380, 34

	local root = Instance.new("Frame")
	root.Name = "KaitunStatus"
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.Position = UDim2.new(0.5, 0, 0, offY)
	root.Size = UDim2.fromOffset(PILL_W, PILL_H)
	root.BackgroundColor3 = BG
	root.BackgroundTransparency = transp
	root.BorderSizePixel = 0
	root.Parent = aux
	Instance.new("UICorner", root).CornerRadius = UDim.new(1, 0)
	local stroke = Instance.new("UIStroke", root)
	stroke.Color = PURPLE
	stroke.Thickness = 1.2
	stroke.Transparency = 0.35

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.Position = UDim2.new(0, 14, 0.5, 0)
	dot.Size = UDim2.fromOffset(9, 9)
	dot.BackgroundColor3 = OK
	dot.BorderSizePixel = 0
	dot.Parent = root
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local function label(parent, x, w, bold, size, color)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.AnchorPoint = Vector2.new(0, 0.5)
		l.Position = UDim2.new(0, x, 0.5, 0)
		l.Size = UDim2.new(0, w, 1, 0)
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
		l.TextSize = size
		l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.Text = ""
		l.Parent = parent
		return l
	end
	local brand = label(root, 30, 38, true, 13, TEXT)
	brand.Text = "Cafe"
	local divider = Instance.new("Frame")
	divider.AnchorPoint = Vector2.new(0, 0.5)
	divider.Position = UDim2.new(0, 70, 0.5, 0)
	divider.Size = UDim2.fromOffset(1, 16)
	divider.BackgroundColor3 = SUB
	divider.BackgroundTransparency = 0.5
	divider.BorderSizePixel = 0
	divider.Parent = root
	local status = label(root, 82, PILL_W - 82 - 38, false, 12, TEXT)

	local chevron = Instance.new("TextButton")
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -10, 0.5, 0)
	chevron.Size = UDim2.fromOffset(24, 24)
	chevron.BackgroundTransparency = 1
	chevron.Text = "v"
	chevron.Font = Enum.Font.GothamBold
	chevron.TextSize = 13
	chevron.TextColor3 = SUB
	chevron.AutoButtonColor = false
	chevron.Parent = root

	-- bang chi tiet (xo ra khi bam mui ten)
	local panel = Instance.new("Frame")
	panel.Name = "Detail"
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, offY + PILL_H + 6)
	panel.Size = UDim2.fromOffset(PILL_W - 40, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = BG
	panel.BackgroundTransparency = transp
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.Parent = aux
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
	local pstroke = Instance.new("UIStroke", panel)
	pstroke.Color = PURPLE
	pstroke.Thickness = 1
	pstroke.Transparency = 0.5
	local ppad = Instance.new("UIPadding", panel)
	ppad.PaddingLeft, ppad.PaddingRight, ppad.PaddingTop, ppad.PaddingBottom =
		UDim.new(0, 14), UDim.new(0, 14), UDim.new(0, 10), UDim.new(0, 10)
	local play = Instance.new("UIListLayout", panel)
	play.Padding = UDim.new(0, 4)
	play.SortOrder = Enum.SortOrder.LayoutOrder

	local function row(order, bold, color)
		local l = Instance.new("TextLabel")
		l.LayoutOrder = order
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 0, 17)
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
		l.TextSize = 12
		l.TextColor3 = color or TEXT
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.Text = ""
		l.Parent = panel
		return l
	end
	local rLvl = row(1, true)
	local rStep = row(2, false, SUB)
	rStep.TextWrapped = true
	rStep.TextTruncate = Enum.TextTruncate.None
	rStep.Size = UDim2.new(1, 0, 0, 32)
	rStep.TextYAlignment = Enum.TextYAlignment.Top
	local cYama, cTush, cMast, cChal = row(3), row(4), row(5), row(6)

	chevron.MouseButton1Click:Connect(function()
		panel.Visible = not panel.Visible
		chevron.Text = panel.Visible and "^" or "v"
	end)

	local function mark(lbl, name, done)
		lbl.Text = (done and "[x] " or "[ ] ") .. name
		lbl.TextColor3 = done and OK or WAIT
	end
	local function safe(fn, ...)
		local ok, r = pcall(fn, ...)
		return ok and r or false
	end

	while root.Parent do
		pcall(function()
			local lv = lp and lp:FindFirstChild("Data") and lp.Data:FindFirstChild("Level")
			local lvText = lv and tostring(lv.Value) or "?"
			local up = os.time() - startT
			local full = getgenv().WPipelineText or "Dang khoi dong..."
			local short = tostring(full):gsub("^Auto Level:%s*", "")
			status.Text = short .. "  |  Lv " .. lvText
			dot.BackgroundColor3 = (Settings["Auto Level Pipeline"] or Settings["Auto PVP"]) and OK or WAIT

			rLvl.Text = string.format(
				"Level %s    Chay %02d:%02d:%02d",
				lvText,
				math.floor(up / 3600),
				math.floor((up % 3600) / 60),
				up % 60
			)
			rStep.Text = short
			local yama = safe(CheckItemInventory, "Yama")
			local tush = safe(CheckItemInventory, "Tushita")
			mark(cYama, "Yama", yama)
			mark(cTush, "Tushita", tush)
			local PC2 = type(C.Pipeline) == "table" and C.Pipeline or {}
			local mt = math.clamp(math.floor(tonumber(PC2.MasteryTarget) or 350), 1, 600)
			mark(
				cMast,
				"Mastery Yama + Tushita >= " .. mt,
				yama and tush and safe(CheckMasterSword, "Yama", mt) and safe(CheckMasterSword, "Tushita", mt)
			)
			mark(cChal, "God's Chalice (Elite Hunter)", safe(DetectItemPlr, "God's Chalice"))
		end)
		task.wait(2)
	end
end)
-- ===================== end Kaitun mode =====================
SectionServer = PageStatusAndServer.CreateSection("Server")
SectionServer.CreateButton({ Title = "Open Gui Server Browser (Low Player and Ping)" }, function()
	local G = game:GetService("HttpService")
	game:GetService("TeleportService")
	local f, K = game:GetService("Players"), game:GetService("TweenService")
	local R, R, m = f.LocalPlayer, game.PlaceId, syn and syn.request or http_request or request
	if not m then
		warn("[ServerBrowser] Executor does not support http_request")
		return
	end
	if game.CoreGui:FindFirstChild("SB_UI") then
		game.CoreGui.SB_UI:Destroy()
	end
	local E, l, Q =
		{ servers = {}, cursor = nil, finished = false, lastUpdate = 0, pages = 0 },
		{
			CACHE_TIME = 60,
			MAX_SHOW = 50,
			PAGE_DELAY = 5,
			RETRY_MAX = 4,
			RETRY_BASE = 2,
			RETRY_JITTER = 5,
			RATE_COOLDOWN = 30,
		},
		{
			BG = Color3.fromRGB(10, 11, 16),
			SURFACE = Color3.fromRGB(13, 14, 20),
			ROW = Color3.fromRGB(16, 17, 26),
			ROW_HOVER = Color3.fromRGB(20, 22, 35),
			ROW_TOP = Color3.fromRGB(10, 22, 34),
			BORDER = Color3.fromRGB(28, 31, 48),
			BORDER_HOV = Color3.fromRGB(0, 80, 120),
			CYAN = Color3.fromRGB(0, 212, 255),
			CYAN_DIM = Color3.fromRGB(0, 80, 120),
			GREEN = Color3.fromRGB(0, 204, 102),
			GREEN_GLOW = Color3.fromRGB(0, 255, 136),
			AMBER = Color3.fromRGB(255, 170, 0),
			RED = Color3.fromRGB(255, 68, 85),
			TEXT_PRI = Color3.fromRGB(232, 234, 240),
			TEXT_SEC = Color3.fromRGB(80, 90, 120),
			TEXT_DIM = Color3.fromRGB(45, 52, 82),
		}
	local function S(L, d, I)
		local _ = Instance.new(L)
		for L, o in pairs(d or {}) do
			_[L] = o
		end
		if I then
			_.Parent = I
		end
		return _
	end
	local function L(d, I)
		return S("UICorner", { CornerRadius = UDim.new(0, d) }, I)
	end
	local function d(I, _, o, V)
		return S("UIStroke", { Thickness = I, Color = _, Transparency = o or 0 }, V)
	end
	local function I(_, o, V, N, y)
		K:Create(_, TweenInfo.new(V or 0.15, N or Enum.EasingStyle.Quad, y or Enum.EasingDirection.Out), o):Play()
	end
	local function K(_, o, V)
		_.MouseEnter:Connect(function()
			I(_, { BackgroundColor3 = V })
		end)
		_.MouseLeave:Connect(function()
			I(_, { BackgroundColor3 = o })
		end)
	end
	local function _()
		return math.random() * l.RETRY_JITTER
	end
	local o = S(
		"ScreenGui",
		{ Name = "SB_UI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true },
		game.CoreGui
	)
	local V = S(
		"Frame",
		{
			Name = "Window",
			Size = UDim2.new(0, 580, 0, 500),
			Position = UDim2.new(0.5, -290, 0.5, -250),
			BackgroundColor3 = Q.SURFACE,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		},
		o
	)
	L(4, V)
	d(1, Q.BORDER, 0, V)
	do
		local N, y, x
		V.InputBegan:Connect(function(k)
			if k.UserInputType == Enum.UserInputType.MouseButton1 then
				N = true
				y = k.Position
				x = V.Position
			end
		end)
		V.InputEnded:Connect(function(k)
			local P, e = k.UserInputType, Enum.UserInputType.MouseButton1
			if P == e then
				N = false
			end
		end)
		game:GetService("UserInputService").InputChanged:Connect(function(k)
			if N and k.UserInputType == Enum.UserInputType.MouseMovement then
				local N = k.Position - y
				V.Position = UDim2.new(x.X.Scale, x.X.Offset + N.X, x.Y.Scale, x.Y.Offset + N.Y)
			end
		end)
	end
	f = S("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Q.BG, BorderSizePixel = 0 }, V)
	S(
		"TextLabel",
		{
			Size = UDim2.new(0, 300, 0, 18),
			Position = UDim2.new(0, 18, 0, 9),
			BackgroundTransparency = 1,
			Text = "SERVER BROWSER",
			TextColor3 = Q.TEXT_PRI,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
		},
		f
	)
	S(
		"TextLabel",
		{
			Size = UDim2.new(0, 360, 0, 14),
			Position = UDim2.new(0, 18, 0, 30),
			BackgroundTransparency = 1,
			Text = "CACHE PAGE \194\183 LOAD MORE \194\183 LOWEST PLAYER / PING",
			TextColor3 = Q.TEXT_DIM,
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
		},
		f
	)
	local N = S(
		"TextButton",
		{
			Size = UDim2.new(0, 28, 0, 28),
			Position = UDim2.new(1, -42, 0, 12),
			BackgroundColor3 = Color3.fromRGB(26, 13, 13),
			BorderSizePixel = 0,
			Text = "X",
			TextColor3 = Q.RED,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
		},
		f
	)
	L(3, N)
	K(N, Color3.fromRGB(26, 13, 13), Color3.fromRGB(60, 20, 20))
	N.MouseButton1Click:Connect(function()
		o:Destroy()
	end)
	f = S(
		"Frame",
		{
			Size = UDim2.new(1, 0, 0, 42),
			Position = UDim2.new(0, 0, 0, 52),
			BackgroundColor3 = Color3.fromRGB(11, 12, 17),
			BorderSizePixel = 0,
		},
		V
	)
	local o = S(
		"Frame",
		{
			Size = UDim2.new(0, 6, 0, 6),
			Position = UDim2.new(0, 14, 0.5, -3),
			BackgroundColor3 = Q.TEXT_DIM,
			BorderSizePixel = 0,
		},
		f
	)
	L(99, o)
	local N, y =
		S(
			"TextLabel",
			{
				Size = UDim2.new(1, -300, 1, 0),
				Position = UDim2.new(0, 26, 0, 0),
				BackgroundTransparency = 1,
				Text = "READY",
				TextColor3 = Q.TEXT_SEC,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			f
		),
		S(
			"TextButton",
			{
				Size = UDim2.new(0, 82, 0, 26),
				Position = UDim2.new(1, -270, 0.5, -13),
				BackgroundColor3 = Color3.fromRGB(14, 22, 40),
				BorderSizePixel = 0,
				Text = "REFRESH",
				TextColor3 = Color3.fromRGB(100, 140, 200),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
			},
			f
		)
	L(3, y)
	K(y, Color3.fromRGB(14, 22, 40), Color3.fromRGB(10, 30, 55))
	local x = S(
		"TextButton",
		{
			Size = UDim2.new(0, 82, 0, 26),
			Position = UDim2.new(1, -182, 0.5, -13),
			BackgroundColor3 = Color3.fromRGB(16, 32, 24),
			BorderSizePixel = 0,
			Text = "LOAD MORE",
			TextColor3 = Q.GREEN,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
		},
		f
	)
	L(3, x)
	K(x, Color3.fromRGB(16, 32, 24), Color3.fromRGB(10, 48, 28))
	local k = S(
		"TextButton",
		{
			Size = UDim2.new(0, 82, 0, 26),
			Position = UDim2.new(1, -94, 0.5, -13),
			BackgroundColor3 = Color3.fromRGB(38, 18, 18),
			BorderSizePixel = 0,
			Text = "RESET",
			TextColor3 = Q.RED,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
		},
		f
	)
	L(3, k)
	K(k, Color3.fromRGB(38, 18, 18), Color3.fromRGB(60, 20, 20))
	local P = S(
		"Frame",
		{
			Size = UDim2.new(1, 0, 0, 24),
			Position = UDim2.new(0, 0, 0, 94),
			BackgroundColor3 = Color3.fromRGB(11, 12, 17),
			BorderSizePixel = 0,
		},
		V
	)
	local function e(Y, H, B)
		S(
			"TextLabel",
			{
				Size = UDim2.new(0, B, 1, 0),
				Position = UDim2.new(0, H, 0, 0),
				BackgroundTransparency = 1,
				Text = Y,
				TextColor3 = Q.TEXT_DIM,
				Font = Enum.Font.GothamBold,
				TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			P
		)
	end
	e("#", 14, 28)
	e("JOB ID", 42, 170)
	e("PLAYERS", 220, 80)
	e("PING", 310, 60)
	local P = S(
		"ScrollingFrame",
		{
			Size = UDim2.new(1, -8, 1, -172),
			Position = UDim2.new(0, 4, 0, 118),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Q.CYAN_DIM,
			CanvasSize = UDim2.new(0, 0, 0, 0),
		},
		V
	)
	local e = S("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, P)
	S(
		"UIPadding",
		{
			PaddingTop = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 6),
		},
		P
	)
	f = S(
		"Frame",
		{
			Size = UDim2.new(1, 0, 0, 30),
			Position = UDim2.new(0, 0, 1, -30),
			BackgroundColor3 = Color3.fromRGB(10, 11, 15),
			BorderSizePixel = 0,
		},
		V
	)
	local Y, H, B =
		S(
			"TextLabel",
			{
				Size = UDim2.new(0.5, 0, 1, 0),
				Position = UDim2.new(0, 14, 0, 0),
				BackgroundTransparency = 1,
				Text = "PLACE \194\183 " .. tostring(R),
				TextColor3 = Q.TEXT_DIM,
				Font = Enum.Font.Gotham,
				TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			f
		),
		S(
			"TextLabel",
			{
				Size = UDim2.new(0.5, -14, 1, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = "SHOWING 0 / 0",
				TextColor3 = Q.TEXT_DIM,
				Font = Enum.Font.Gotham,
				TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Right,
			},
			f
		),
		S(
			"Frame",
			{
				Size = UDim2.new(1, 0, 1, -52),
				Position = UDim2.new(0, 0, 0, 52),
				BackgroundColor3 = Q.SURFACE,
				BackgroundTransparency = 0.05,
				ZIndex = 20,
				Visible = false,
			},
			V
		)
	local f, Z =
		S(
			"TextLabel",
			{
				Size = UDim2.new(1, -20, 0, 36),
				Position = UDim2.new(0, 10, 0.5, 10),
				BackgroundTransparency = 1,
				Text = "SCANNING SERVERS...",
				TextColor3 = Q.CYAN,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextWrapped = true,
				ZIndex = 21,
			},
			B
		),
		S(
			"Frame",
			{
				Size = UDim2.new(1, -8, 0, 28),
				Position = UDim2.new(0, 4, 0, 118),
				BackgroundColor3 = Color3.fromRGB(38, 24, 6),
				BorderSizePixel = 0,
				ZIndex = 15,
				Visible = false,
			},
			V
		)
	L(3, Z)
	d(1, Q.AMBER, 0.4, Z)
	local C = S(
		"TextLabel",
		{
			Size = UDim2.new(1, -12, 1, 0),
			Position = UDim2.new(0, 6, 0, 0),
			BackgroundTransparency = 1,
			Text = "\226\143\179 429 RATE LIMITED \226\128\148 WAITING...",
			TextColor3 = Q.AMBER,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 16,
		},
		Z
	)
	local function J(F)
		C.Text = F
		Z.Visible = true
		P.Position = UDim2.new(0, 4, 0, 150)
		P.Size = UDim2.new(1, -8, 1, -204)
	end
	local function F()
		Z.Visible = false
		P.Position = UDim2.new(0, 4, 0, 118)
		P.Size = UDim2.new(1, -8, 1, -172)
	end
	local q = S(
		"Frame",
		{
			Size = UDim2.new(0, 360, 0, 36),
			Position = UDim2.new(0.5, -180, 1, -50),
			BackgroundColor3 = Color3.fromRGB(10, 26, 40),
			BorderSizePixel = 0,
			ZIndex = 30,
			Visible = false,
		},
		V
	)
	L(3, q)
	local V = S(
		"TextLabel",
		{
			Size = UDim2.new(1, -12, 1, 0),
			Position = UDim2.new(0, 6, 0, 0),
			BackgroundTransparency = 1,
			Text = "READY",
			TextColor3 = Q.CYAN,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextWrapped = true,
			ZIndex = 31,
		},
		q
	)
	local c
	local function D(r, n)
		if c then
			task.cancel(c)
		end
		V.Text = r
		V.TextColor3 = n or Q.CYAN
		q.Visible = true
		c = task.delay(3.5, function()
			q.Visible = false
		end)
	end
	local function V(q, c)
		N.Text = q
		o.BackgroundColor3 = c or Q.TEXT_DIM
	end
	local function o(N)
		return ({
			RATE_LIMIT = "429 RATE LIMITED \226\128\148 TOO MANY REQUESTS",
			FORBIDDEN = "403 FORBIDDEN \226\128\148 ACCESS BLOCKED",
			UNAUTHORIZED = "401 UNAUTHORIZED",
			SERVER_ERROR = "5xx ROBLOX SERVER ERROR",
			NETWORK_ERROR = "NETWORK / EXECUTOR ERROR",
			INVALID_JSON = "INVALID JSON RESPONSE",
			EMPTY_BODY = "EMPTY RESPONSE BODY",
		})[N] or "REQUEST FAILED: " .. tostring(N)
	end
	local function N(q, c)
		local r = 0
		for n = 0, l.RETRY_MAX, 1 do
			local u, W = pcall(function()
				return m({
					Url = q,
					Method = "GET",
					Headers = { ["User-Agent"] = "Mozilla/5.0", Accept = "application/json" },
				})
			end)
			if not u or not W then
				return nil, "NETWORK_ERROR"
			end
			u = W.StatusCode or W.Status or 0
			if u == 429 then
				r = r + ( 1)
				if n >= l.RETRY_MAX then
					return nil, "RATE_LIMIT"
				end
				local m = (function() if r >= 2 then return l.RATE_COOLDOWN + _() else return math.pow(l.RETRY_BASE, n + 1) + _() end end)()
				local _ = string.format(
					"\226\143\179 429 RATE LIMITED \226\128\148 WAITING %.0fs THEN RETRYING (%d/%d)",
					m,
					n + 1,
					l.RETRY_MAX
				)
				if c then
					J(_)
					B.Visible = false
				else
					B.Visible = true
					f.Text = _
				end
				V("RATE LIMITED \226\128\148 WAITING " .. math.floor(m) .. "s", Q.AMBER)
				D(string.format("\226\143\179 429 \226\128\148 RETRYING IN %.0fs", m), Q.AMBER)
				warn(
					string.format(
						"[ServerBrowser] 429 \226\128\148 waiting %.1fs (attempt %d/%d)",
						m,
						n + 1,
						l.RETRY_MAX
					)
				)
				local _ = math.floor(m)
				task.spawn(function()
					while _ > 0 do
						task.wait(1)
						_ = _ - ( 1)
						local q = string.format(
							"\226\143\179 429 RATE LIMITED \226\128\148 %.0fs REMAINING (%d/%d)",
							_,
							n + 1,
							l.RETRY_MAX
						)
						if c then
							if Z.Visible then
								C.Text = q
							end
						elseif B.Visible then
							f.Text = q
						end
					end
				end)
				task.wait(m)
				if c then
					F()
				end
			end
			if u ~= 429 then
			if u == 403 then
				return nil, "FORBIDDEN"
			end
			if u == 401 then
				return nil, "UNAUTHORIZED"
			end
			if u >= 500 then
				return nil, "SERVER_ERROR"
			end
			if u ~= 200 and u ~= 0 then
				return nil, "HTTP_" .. tostring(u)
			end
			if not W.Body or W.Body == "" then
				return nil, "EMPTY_BODY"
			end
			local m, _ = pcall(G.JSONDecode, G, W.Body)
			if not m or not _ then
				return nil, "INVALID_JSON"
			end
			return _, nil
			end
		end
		return nil, "RATE_LIMIT"
	end
	local function m()
		for _, _ in ipairs(P:GetChildren()) do
			if _:IsA("Frame") then
				_:Destroy()
			end
		end
	end
	local function _()
		table.sort(E.servers, function(Z, C)
			local q, c = Z.playing or 999, C.playing or 999
			if q ~= c then
				return q < c
			end
			return (Z.ping or 999) < (C.ping or 999)
		end)
	end
	local function Z(C)
		if C < 100 then
			return Q.GREEN_GLOW
		elseif C < 200 then
			return Q.AMBER
		else
			return Q.RED
		end
	end
	local function C(q)
		if q > 0.8 then
			return Q.RED
		elseif q > 0.5 then
			return Q.AMBER
		else
			return Q.CYAN
		end
	end
	local function q(c, r)
		local n = r == 1
		local u = n and Q.ROW_TOP or Q.ROW
		local W =
			S("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = u, BorderSizePixel = 0, LayoutOrder = r }, P)
		L(3, W)
		local O = d(1, n and Q.CYAN_DIM or Q.BORDER, 0, W)
		W.MouseEnter:Connect(function()
			I(W, { BackgroundColor3 = Q.ROW_HOVER })
			I(O, { Color = Q.BORDER_HOV })
		end)
		W.MouseLeave:Connect(function()
			I(W, { BackgroundColor3 = u })
			I(O, { Color = n and Q.CYAN_DIM or Q.BORDER })
		end)
		S(
			"TextLabel",
			{
				Size = UDim2.new(0, 28, 1, 0),
				Position = UDim2.new(0, 10, 0, 0),
				BackgroundTransparency = 1,
				Text = string.format("%02d", r),
				TextColor3 = n and Q.CYAN or Q.TEXT_DIM,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			W
		)
		S(
			"TextLabel",
			{
				Size = UDim2.new(0, 160, 0, 14),
				Position = UDim2.new(0, 44, 0, 8),
				BackgroundTransparency = 1,
				Text = tostring(c.id):sub(1, 18) .. "...",
				TextColor3 = Color3.fromRGB(60, 75, 110),
				Font = Enum.Font.Code,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			W
		)
		local d, I = c.playing or 0, c.maxPlayers or 20
		r = d / math.max(I, 1)
		S(
			"TextLabel",
			{
				Size = UDim2.new(0, 80, 0, 14),
				Position = UDim2.new(0, 44, 0, 26),
				BackgroundTransparency = 1,
				Text = d .. "/" .. I .. " players",
				TextColor3 = Q.TEXT_DIM,
				Font = Enum.Font.Gotham,
				TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			W
		)
		S(
			"TextLabel",
			{
				Size = UDim2.new(0, 50, 0, 20),
				Position = UDim2.new(0, 210, 0, 4),
				BackgroundTransparency = 1,
				Text = tostring(d),
				TextColor3 = Q.TEXT_PRI,
				Font = Enum.Font.GothamBold,
				TextSize = 15,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			W
		)
		d = S(
			"Frame",
			{
				Size = UDim2.new(0, 50, 0, 2),
				Position = UDim2.new(0, 210, 0, 28),
				BackgroundColor3 = Color3.fromRGB(22, 24, 36),
				BorderSizePixel = 0,
			},
			W
		)
		L(1, d)
		L(
			1,
			S(
				"Frame",
				{ Size = UDim2.new(math.clamp(r, 0, 1), 0, 1, 0), BackgroundColor3 = C(r), BorderSizePixel = 0 },
				d
			)
		)
		d = c.ping or 999
		S(
			"TextLabel",
			{
				Size = UDim2.new(0, 55, 1, 0),
				Position = UDim2.new(0, 278, 0, 0),
				BackgroundTransparency = 1,
				Text = d .. "ms",
				TextColor3 = Z(d),
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			W
		)
		d = S(
			"TextButton",
			{
				Size = UDim2.new(0, 72, 0, 28),
				Position = UDim2.new(1, -82, 0.5, -14),
				BackgroundColor3 = Color3.fromRGB(10, 30, 18),
				BorderSizePixel = 0,
				Text = "JOIN",
				TextColor3 = Q.GREEN,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
			},
			W
		)
		L(3, d)
		K(d, Color3.fromRGB(10, 30, 18), Color3.fromRGB(8, 44, 24))
		d.MouseButton1Click:Connect(function()
			D("TELEPORTING TO " .. tostring(c.id):sub(1, 16) .. "...", Q.CYAN)
			local K, S = pcall(function()
				game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", c.id)
			end)
			if not K then
				D("TELEPORT FAILED: " .. tostring(S), Q.RED)
				V("TELEPORT FAILED", Q.RED)
			end
		end)
	end
	local function K()
		m()
		_()
		local S = #E.servers
		local L = math.min(S, l.MAX_SHOW)
		for d = 1, L, 1 do
			q(E.servers[d], d)
		end
		P.CanvasSize = UDim2.new(0, 0, 0, e.AbsoluteContentSize.Y + 16)
		H.Text = "SHOWING " .. L .. " / " .. S
		Y.Text = "PLACE \194\183 " .. tostring(R) .. " \194\183 PAGE " .. tostring(E.pages)
		if E.finished then
			V("CACHE DONE \226\128\148 " .. S .. " SERVERS", Q.GREEN_GLOW)
		else
			V("CACHE SAVED \226\128\148 " .. S .. " SERVERS \226\128\148 PAGE " .. E.pages, Q.CYAN)
		end
	end
	local function S()
		E.servers = {}
		E.cursor = nil
		E.finished = false
		E.lastUpdate = 0
		E.pages = 0
		F()
		m()
		H.Text = "SHOWING 0 / 0"
		Y.Text = "PLACE \194\183 " .. tostring(R)
		V("CACHE RESET", Q.RED)
		D("CACHE RESET", Q.RED)
	end
	local m = false
	local function L(d, I)
		if m then
			return
		end
		m = true
		if I then
			S()
		end
		y.Active = false
		x.Active = false
		k.Active = false
		y.Text = "LOADING"
		x.Text = "WAIT"
		local _, P = 0
		repeat
			if E.finished then
				break
			end
			_ = _ + ( 1)
			E.pages = E.pages + 1
			I = #E.servers > 0
			if I then
				B.Visible = false
			else
				B.Visible = true
				f.Text = "SCANNING PAGE " .. E.pages .. "\226\128\166"
			end
			V("PAGE " .. E.pages .. " \226\128\148 " .. #E.servers .. " FOUND", Q.AMBER)
			local e = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(R)
			local R, Y = N((function() if E.cursor then return e .. "&cursor=" .. G:UrlEncode(E.cursor) else return e end end)(), I)
			if not R then
				e = o(Y)
				if not I then
					f.Text = e
				end
				V(e, Q.RED)
				D(e, Q.RED)
				warn("[ServerBrowser] " .. e .. " | Page: " .. E.pages)
				P = Y
				break
			end
			for G, G in ipairs(R.data or {}) do
				if G.id and G.id ~= game.JobId then
					e, Y = G.playing or 0, G.maxPlayers or 0
					if Y == 0 or e < Y then
						table.insert(E.servers, G)
					end
				end
			end
			E.cursor = R.nextPageCursor
			E.lastUpdate = tick()
			if not E.cursor or E.cursor == "" then
				E.finished = true
				E.cursor = nil
			end
			if not E.finished and _ < d then
				R = string.format("PAGE %d DONE \226\128\148 WAITING %.1fs\226\128\166", E.pages, l.PAGE_DELAY)
				if #E.servers > 0 then
					K()
					J(R)
				else
					f.Text = R
				end
				V(R, Q.CYAN)
				task.wait(l.PAGE_DELAY)
				F()
			end
		until _ >= d
		B.Visible = false
		F()
		K()
		if P then
			if #E.servers > 0 then
				D(o(P) .. " \226\128\148 SHOWING " .. #E.servers .. " CACHED", Q.AMBER)
				V(o(P) .. " | PARTIAL " .. #E.servers, Q.AMBER)
			else
				V(o(P), Q.RED)
			end
		elseif E.finished then
			V("FULL SCAN DONE \226\128\148 " .. #E.servers .. " SERVERS", Q.GREEN_GLOW)
			D("SCAN COMPLETE \226\128\148 " .. #E.servers .. " SERVERS", Q.GREEN_GLOW)
		else
			V("PAGE SAVED \226\128\148 CLICK LOAD MORE TO CONTINUE", Q.CYAN)
		end
		y.Active = true
		x.Active = true
		k.Active = true
		y.Text = "REFRESH"
		x.Text = "LOAD MORE"
		m = false
	end
	y.MouseButton1Click:Connect(function()
		task.spawn(function()
			local G = tick() - E.lastUpdate
			if #E.servers > 0 and G <= l.CACHE_TIME then
				K()
				D("CACHE STILL FRESH (" .. math.floor(l.CACHE_TIME - G) .. "s) \226\128\148 RESET TO RELOAD", Q.CYAN)
				return
			end
			L(2, true)
		end)
	end)
	x.MouseButton1Click:Connect(function()
		task.spawn(function()
			if E.finished then
				D("ALL PAGES LOADED \226\128\148 NO MORE SERVERS", Q.AMBER)
				V("NO MORE PAGES", Q.AMBER)
				return
			end
			L(2, false)
		end)
	end)
	k.MouseButton1Click:Connect(function()
		if not m then
			S()
		end
	end)
	task.spawn(function()
		L(2, true)
	end)
end)
StatusPlaceId = SectionServer.CreateLabel({ Title = "PlaceId: " .. game.PlaceId })
local G = ""
SectionServer.CreateBox(
	{ Title = "Input JobId Normal And JobId win", Placeholder = "Type here", Number = false, Default = nil },
	function(f)
		G = f
	end
)
SectionServer.CreateToggle({ Title = "Spam Join", Desc = nil, Default = Settings["Spam Join"] or false }, function(f)
	SaveSettings("Spam Join", f)
end)
if not (bit32 or bit) then
	({}).bxor = function(f, K)
		local R, m = 0, 1
		while f > 0 or K > 0 do
			local E, l = f % 2, K % 2
			f, K, R, m = (f - E) / 2, (K - l) / 2, (function() if E ~= l then return R + m else return R end end)(), m * 2
		end
		return R
	end
end
local f = loadstring(
	'local function EQ(a, r)\10 local b, c = nil, nil\10 local success = pcall(function()\10 b, c = a, r\10 end)\10\10 if not success or b == nil or c == nil then\10 return false\10 end\10\10 if type(b) ~= type(c) then\10 return false\10 end\10\10 local d = { c, b, c, b }\10 if d[1] ~= d[1] then\10 return false\10 end\10 if d[1] ~= d[2] then\10 return false\10 end\10 if d[2] ~= d[1] then\10 return false\10 end\10\10 local e, f, g = 1 and 2, 2 and nil, true == not not true\10\10 if type(b) == "number" and type(c) == "number" then\10 if e and g and not f then\10 return b == c\10 end\10 elseif type(b) == "string" and type(c) == "string" then\10 if e and g then\10 return b == c\10 end\10 else\10 return b == c\10 end\10\10 return false\10end\10\10local function _vrf()\10 local x = os.time and os.time() or 12345\10 if tostring(print):find("function") == nil then\10 while true do\10 end\10 end\10 if tostring(type):find("function") == nil then\10 while true do\10 end\10 end\10 if (x * x + x) % 2 ~= 0 then\10 while true do\10 end\10 end\10 if not EQ(x, x) then\10 while true do\10 end\10 end\10end\10\10local function _gct()\10 _vrf()\10 local s, p1, p2, p3 = 17, {}, {}, {}\10 local _m = { [17] = 23, [23] = 41, [41] = 999 }\10\10 while true do\10 if s == 17 then\10 for i = 0, 255 do\10 local c = ("%c"):format(i)\10 p1[i] = c\10 p2[c] = i\10 end\10 s = _m[17]\10 elseif s == 23 then\10 for i = 0, 255 do\10 p3[i] = p1[i]\10 end\10 s = _m[23]\10 elseif s == 41 then\10 if EQ(s, 41) then\10 return p3, p2\10 else\10 while true do\10 end\10 end\10 else\10 while true do\10 end\10 end\10 end\10end\10\10local _CT, _BT = _gct()\10\10local _sp = (function()\10 local _xk = { 0x61, 0x9A, 0x43, 0xF1, 0x27, 0xBC, 0x58, 0x0D, 0xE7, 0x33 }\10\10 local _enc = {\10 { 0x9A, 0x71, 0x24, 0xEF, 0x38, 0x4C },\10 { 0x7D, 0xA1, 0x55, 0x92, 0xB7, 0x44, 0x18 },\10 { 0x2F, 0xC3, 0x89, 0x11, 0xD4, 0x67 },\10 { 0xA8, 0x3E, 0xD1, 0x5B },\10 { 0x44, 0xE2, 0x71, 0x9C, 0x0A, 0xD8, 0x61, 0xF4 },\10 { 0x1E, 0x7B, 0xC0, 0x35, 0x92, 0xAF, 0x4D, 0x28 },\10 { 0xF3, 0x60, 0x1A, 0x87, 0xCE, 0x39, 0x54 },\10 { 0x88, 0x2D, 0xB6, 0x41, 0xFA, 0x73, 0x19, 0xCC, 0x05 },\10 }\10\10 local function _dec(data, seed)\10 local result = ""\10 local state = seed or 0x53\10\10 for i = 1, #data do\10 local byte = data[i]\10 local keyIdx = ((i - 1) % #_xk) + 1\10 local key = _xk[keyIdx]\10\10 byte = bit32.bxor(byte, key)\10 byte = (byte - state + 256) % 256\10 byte = bit32.bxor(byte, (i * 23) % 256)\10 state = (state + i + key + 17) % 256\10\10 result = result .. _CT[byte]\10 end\10\10 return result\10 end\10\10 local _d = {}\10 for i = 1, #_enc do\10 _d[i] = _dec(_enc[i], (i * 0x29) % 256)\10 end\10\10 return _d\10end)()\10\10local function _gb(str, pos)\10 _vrf()\10 local c, s = 0, 5\10 local _states = { [5] = 7, [7] = 11, [11] = 999 }\10\10 while true do\10 if s == 5 then\10 for ch in str:gmatch(".") do\10 c = c + 1\10 if c == pos then\10 s = _states[5]\10 break\10 end\10 end\10 if s ~= 7 then\10 s = _states[11]\10 end\10 elseif s == 7 then\10 local ch = ""\10 local cnt = 0\10 for c2 in str:gmatch(".") do\10 cnt = cnt + 1\10 if cnt == pos then\10 ch = c2\10 break\10 end\10 end\10 if EQ(_BT[ch] or 0, _BT[ch] or 0) then\10 return _BT[ch] or 0\10 end\10 elseif s == 11 then\10 return 0\10 end\10 end\10end\10\10local function _tc(num)\10 if EQ(num, num) then\10 return _CT[num % 256]\10 end\10 while true do\10 end\10end\10\10local function _js(tbl)\10 local r, s = "", 3\10 local _sm = { [3] = 8, [8] = 999 }\10\10 while true do\10 if s == 3 then\10 for i = 1, #tbl do\10 r = r .. tbl[i]\10 end\10 s = _sm[3]\10 elseif s == 8 then\10 if EQ(r, r) then\10 return r\10 end\10 end\10 end\10end\10\10local function _gl(str)\10 _vrf()\10 local c = 0\10 for _ in str:gmatch(".") do\10 c = c + 1\10 end\10 if EQ(c, c) then\10 return c\10 end\10 return 0\10end\10\10local function _rp(str, pat, rep)\10 _vrf()\10 local r, pl, m = "", _gl(pat), true\10\10 for i = 1, pl do\10 if _gb(str, i) ~= _gb(pat, i) then\10 m = false\10 break\10 end\10 end\10\10 if m and EQ(m, true) then\10 r = rep\10 for i = pl + 1, _gl(str) do\10 local ch = ""\10 local cnt = 0\10 for c in str:gmatch(".") do\10 cnt = cnt + 1\10 if cnt == i then\10 ch = c\10 break\10 end\10 end\10 r = r .. ch\10 end\10 return r\10 end\10\10 return str\10end\10\10local function _cs(...)\10 local args, r = { ... }, ""\10 for i = 1, #args do\10 r = r .. args[i]\10 end\10 if EQ(r, r) then\10 return r\10 end\10 return ""\10end\10\10local function _gks(key, len)\10 _vrf()\10 local ks, kl, st = {}, _gl(key), 0\10\10 for i = 1, len do\10 local kp = ((i - 1) % kl) + 1\10 local kb = _gb(key, kp)\10 st = (st + kb + i + ((i * 11) % 256)) % 256\10 ks[i] = (kb + st + (i * 17) + ((kb * 3) % 256)) % 256\10 end\10\10 if EQ(#ks, len) then\10 return ks\10 end\10 return {}\10end\10\10local function _mix_key_material(key, salt)\10 _vrf()\10 local rev = key:reverse()\10 local out = {}\10 local src = _cs(key, salt, rev, _tc(_gl(key) % 256), _tc(_gl(salt) % 256))\10\10 for i = 1, _gl(src) do\10 local b = _gb(src, i)\10 b = bit32.bxor(b, (i * 29) % 256)\10 b = (b + ((i * 7) % 256)) % 256\10 out[i] = _tc(b)\10 end\10\10 return _js(out)\10end\10\10local function _derive_stream(key, salt, len)\10 _vrf()\10 local km = _mix_key_material(key, salt)\10 return _gks(km, len)\10end\10\10local function _randb()\10 return math.random(0, 255)\10end\10\10local function _gensalt128()\10 _vrf()\10 local t = {}\10 for i = 1, 16 do\10 t[i] = _tc(_randb())\10 end\10 return _js(t)\10end\10\10local function _secure_round_enc(key, data, salt, round_idx)\10 _vrf()\10 local dl = _gl(data)\10 local ks = _derive_stream(_cs(key, _tc(48 + round_idx)), salt, dl)\10 local r = {}\10 local st = (_gl(key) + _gl(salt) + round_idx * 37 + 91) % 256\10\10 for i = 1, dl do\10 local db = _gb(data, i)\10 local sb = _gb(salt, ((i + round_idx - 2) % 16) + 1)\10 local kk = ks[i]\10\10 st = (st + kk + sb + i + round_idx) % 256\10\10 local enc = db\10 enc = bit32.bxor(enc, kk)\10 enc = (enc + st + sb) % 256\10 enc = bit32.bxor(enc, ((i * 31) + sb + round_idx * 9) % 256)\10 enc = (enc + ((kk * 5) % 256)) % 256\10\10 r[i] = _tc(enc)\10 end\10\10 return _js(r)\10end\10\10local function _secure_round_dec(key, data, salt, round_idx)\10 _vrf()\10 local dl = _gl(data)\10 local ks = _derive_stream(_cs(key, _tc(48 + round_idx)), salt, dl)\10 local r = {}\10 local st = (_gl(key) + _gl(salt) + round_idx * 37 + 91) % 256\10\10 for i = 1, dl do\10 local sb = _gb(salt, ((i + round_idx - 2) % 16) + 1)\10 local kk = ks[i]\10\10 st = (st + kk + sb + i + round_idx) % 256\10\10 local eb = _gb(data, i)\10\10 local db = eb\10 db = (db - ((kk * 5) % 256) + 256) % 256\10 db = bit32.bxor(db, ((i * 31) + sb + round_idx * 9) % 256)\10 db = (db - st - sb + 512) % 256\10 db = bit32.bxor(db, kk)\10\10 r[i] = _tc(db)\10 end\10\10 return _js(r)\10end\10\10local function _ae(key, data, salt, rnd)\10 _vrf()\10 rnd = rnd or 3\10 local r = data\10\10 for rd = 1, rnd do\10 r = _secure_round_enc(key, r, salt, rd)\10 if not EQ(r, r) then\10 while true do\10 end\10 end\10 end\10\10 return r\10end\10\10local function _ad(key, data, salt, rnd)\10 _vrf()\10 rnd = rnd or 3\10 local r = data\10\10 for rd = rnd, 1, -1 do\10 r = _secure_round_dec(key, r, salt, rd)\10 if not EQ(r, r) then\10 while true do\10 end\10 end\10 end\10\10 return r\10end\10\10local _b64 = (function()\10 local chs = string.char(\10 65,\10 66,\10 67,\10 68,\10 69,\10 70,\10 71,\10 72,\10 73,\10 74,\10 75,\10 76,\10 77,\10 78,\10 79,\10 80,\10 81,\10 82,\10 83,\10 84,\10 85,\10 86,\10 87,\10 88,\10 89,\10 90,\10 97,\10 98,\10 99,\10 100,\10 101,\10 102,\10 103,\10 104,\10 105,\10 106,\10 107,\10 108,\10 109,\10 110,\10 111,\10 112,\10 113,\10 114,\10 115,\10 116,\10 117,\10 118,\10 119,\10 120,\10 121,\10 122,\10 48,\10 49,\10 50,\10 51,\10 52,\10 53,\10 54,\10 55,\10 56,\10 57,\10 43,\10 47\10 )\10\10 local function enc(data)\10 _vrf()\10 local r, dl = {}, _gl(data)\10 local i = 1\10\10 while i <= dl do\10 local b1 = _gb(data, i)\10 local b2 = i + 1 <= dl and _gb(data, i + 1) or 0\10 local b3 = i + 2 <= dl and _gb(data, i + 2) or 0\10\10 local n = b1 * 65536 + b2 * 256 + b3\10\10 local c1 = (n // 262144) % 64 + 1\10 local c2 = (n // 4096) % 64 + 1\10 local c3 = (n // 64) % 64 + 1\10 local c4 = n % 64 + 1\10\10 r[#r + 1] = _gb(chs, c1)\10 r[#r + 1] = _gb(chs, c2)\10 r[#r + 1] = i + 1 <= dl and _gb(chs, c3) or 61\10 r[#r + 1] = i + 2 <= dl and _gb(chs, c4) or 61\10\10 i = i + 3\10 end\10\10 local out = {}\10 for idx = 1, #r do\10 out[idx] = _tc(r[idx])\10 end\10\10 if EQ(_js(out), _js(out)) then\10 return _js(out)\10 end\10 return ""\10 end\10\10 local function dec(data)\10 _vrf()\10 local r, dl = {}, _gl(data)\10 local i = 1\10\10 while i <= dl do\10 local c1 = _gb(data, i)\10 local c2 = _gb(data, i + 1)\10 local c3 = _gb(data, i + 2)\10 local c4 = _gb(data, i + 3)\10\10 local function fp(byte)\10 if byte == 61 then\10 return 0\10 end\10 for p = 1, 64 do\10 if _gb(chs, p) == byte then\10 return p - 1\10 end\10 end\10 return 0\10 end\10\10 local n1, n2, n3, n4 = fp(c1), fp(c2), fp(c3), fp(c4)\10 local n = n1 * 262144 + n2 * 4096 + n3 * 64 + n4\10\10 r[#r + 1] = _tc((n // 65536) % 256)\10 if c3 ~= 61 then\10 r[#r + 1] = _tc((n // 256) % 256)\10 end\10 if c4 ~= 61 then\10 r[#r + 1] = _tc(n % 256)\10 end\10\10 i = i + 4\10 end\10\10 if EQ(_js(r), _js(r)) then\10 return _js(r)\10 end\10 return ""\10 end\10\10 return { encode = enc, decode = dec }\10end)()\10\10local function _seed_rng()\10 local seed = (os.time and os.time() or 12345)\10 + math.floor((os.clock and os.clock() or 0) * 100000)\10 + math.random(1, 999999)\10\10 math.randomseed(seed)\10 math.random()\10 math.random()\10 math.random()\10end\10\10_seed_rng()\10\10local function ebgzqifrwa(plaintext)\10 _vrf()\10 local k = _cs(_sp[5], _sp[6], _sp[7], _sp[8])\10 if not EQ(k, k) then\10 while true do\10 end\10 end\10\10 local salt = _gensalt128()\10 local enc = _ae(k, plaintext, salt, 3)\10 local payload = _cs(salt, enc)\10 local b64 = _b64.encode(payload)\10\10 if EQ(b64, b64) then\10 return _cs("BananaCat-", b64)\10 end\10 return ""\10end\10\10local function lebidlyjyf(encrypted)\10 _vrf()\10 local k = _cs(_sp[5], _sp[6], _sp[7], _sp[8])\10 if not EQ(k, k) then\10 while true do\10 end\10 end\10\10 local ed = _rp(encrypted, "BananaCat-", "")\10 local dc = _b64.decode(ed)\10\10 if _gl(dc) < 16 then\10 return ""\10 end\10\10 local salt_tbl = {}\10 local data_tbl = {}\10\10 for i = 1, 16 do\10 salt_tbl[#salt_tbl + 1] = _tc(_gb(dc, i))\10 end\10\10 for i = 17, _gl(dc) do\10 data_tbl[#data_tbl + 1] = _tc(_gb(dc, i))\10 end\10\10 local salt = _js(salt_tbl)\10 local data = _js(data_tbl)\10\10 if EQ(data, data) then\10 return _ad(k, data, salt, 3)\10 end\10 return ""\10end\10return ebgzqifrwa, lebidlyjyf\10'
)
Realm = require(game:GetService("ReplicatedStorage").Util.Realm)
function tryTeleport(K, R, m)
	local E, l = pcall(function()
		game:GetService("TeleportService"):TeleportToPlaceInstance(K, R, t)
	end)
	if E then
		m.done = true
	else
		warn("Teleport th\225\186\165t b\225\186\161i:", K, l)
	end
end
function teleportSmart(K)
	local R, m, E = Realm.safeGetCurrentSeaAsync(), {}, { done = false }
	for l, l in
		ipairs(
			(function() if R == "Sea1"
				then return { 2753915549, 85211729168715 }
				else return (function() if R == "Sea2"
					then return { 4442272183, 79091703265657 }
					else return (function() if R == "Sea3" then return { 7449423635, 100117331123089 } else return m end end)() end end)() end end)()
		)
	do
		task.spawn(function()
			if not E.done then
				tryTeleport(l, K, E)
			end
		end)
	end
end
SectionServer.CreateButton({ Title = "Join JobId" }, function()
	if Settings["Spam Join"] then
		while task.wait() do
			local K, R, R = G, f()
			local m = string.find
			game:GetService("ReplicatedStorage").__ServerBrowser
				:InvokeServer("teleport", (function() if m(G, "BananaCat-") then return (R(G)) else return K end end)())
		end
	else
		local K, R, R = G, f()
		local m = string.find
		game:GetService("ReplicatedStorage").__ServerBrowser
			:InvokeServer("teleport", (function() if m(G, "BananaCat-") then return (R(G)) else return K end end)())
	end
end)
SectionServer.CreateButton({ Title = "Copy JobId" }, function()
	setclipboard(tostring(game.JobId))
end)
local G, K = {}, {}
if not pcall(function()
	readfile("W/Jobid.json")
end) then
	writefile("W/Jobid.json", game:GetService("HttpService"):JSONEncode(G))
end
if not pcall(function()
	readfile("W/NotSameServers.json")
end) then
	writefile("W/NotSameServers.json", game:GetService("HttpService"):JSONEncode(G))
end
function CheckJobIdServer()
	local R, m, E, l = {}, next, game:GetService("HttpService"):JSONDecode(readfile("W/Jobid.json"))
	for Q, S in m, E, l do
		table.insert(R, Q)
	end
	return R
end
function HopServer(R)
	local function m()
		for E = 1, 100, 1 do
			for l, Q in pairs((game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer(E))) do
				if l ~= game.JobId and not table.find(CheckJobIdServer(), l) then
					game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", l)
					writefile("W/Jobid.json", game:GetService("HttpService"):JSONEncode(K))
					getgenv().limit_type("clearAll")
				end
			end
		end
	end
	local K = R or (Settings["Time Hop Server"] or 5)
	require(game:GetService("ReplicatedStorage").Notification)
		.new("<Color=Red>W : Wait " .. K .. "s [Hop Server]<Color=/>")
		:Display()
	while wait(K) do
		require(game:GetService("ReplicatedStorage").Notification)
			.new("<Color=Red>W : Hop Server<Color=/>")
			:Display()
		m()
	end
end
SectionServer.CreateButton({ Title = "Hop Server" }, function()
	HopServer()
end)
function HopLessAll()
	require(game:GetService("ReplicatedStorage").Notification)
		.new("<Color=Red>Banana Hub : Hop Server<Color=/>")
		:Display()
	local K, R, m, E = game.PlaceId, {}, "", os.date("!*t").hour
	if
		not pcall(function()
			R = game:GetService("HttpService"):JSONDecode(readfile("W/NotSameServers.json"))
		end)
	then
		table.insert(R, E)
		writefile("W/NotSameServers.json", game:GetService("HttpService"):JSONEncode(R))
	end
	function HopServerLess()
		local l, Q =
			(function() if m == ""
				then return (game.HttpService:JSONDecode(
					game:HttpGet("https://games.roblox.com/v1/games/" .. K .. "/servers/Public?sortOrder=Asc&limit=100")
				))
				else return (game.HttpService:JSONDecode(
					game:HttpGet(
						"https://games.roblox.com/v1/games/"
							.. K
							.. "/servers/Public?sortOrder=Asc&limit=100&cursor="
							.. m
					)
				)) end end)(),
			""
		local K = l.nextPageCursor and l.nextPageCursor ~= "null" and l.nextPageCursor ~= nil
		if K then
			m = l.nextPageCursor
		end
		K = 0
		for _mk, S in pairs(l.data) do
			local m = true
			Q = tostring(S.id)
			if tonumber(S.maxPlayers) > tonumber(S.playing) and tonumber(S.playing) <= 3 then
				for l, l in pairs(R) do
					if K ~= 0 then
						m = (function() if Q == tostring(l) then return false else return m end end)()
					elseif tonumber(E) ~= tonumber(l) then
						pcall(function()
							delfile("W/NotSameServers.json")
							R = {}
							table.insert(R, E)
						end)
					end
					K = K + ( 1)
				end
				if m == true then
					table.insert(R, Q)
					wait()
					pcall(function()
						writefile("W/NotSameServers.json", game:GetService("HttpService"):JSONEncode(R))
						wait()
						game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", Q)
						getgenv().limit_type("clearAll")
					end)
					wait(4)
				end
			end
		end
	end
	while wait() do
		HopServerLess()
	end
end
SectionServer.CreateButton({ Title = "Hop Server Less People" }, function()
	HopLessAll()
end)
function MoonTextureId()
	if game.PlaceId == getgenv().CheckPlaceId3 then
		return game:GetService("Lighting").Sky.MoonTextureId
	elseif game.PlaceId == getgenv().CheckPlaceId2 then
		return game:GetService("Lighting").FantasySky.MoonTextureId
	elseif game.PlaceId == getgenv().CheckPlaceId then
		return game:GetService("Lighting").Sky.MoonTextureId
	end
end
function CheckMoon()
	local K, R, m, E =
		"http://www.roblox.com/asset/?id=9709149431",
		"http://www.roblox.com/asset/?id=9709149052",
		MoonTextureId(),
		"Bad Moon"
	return (function() if m == K or m == R then return (function() if m == K then return "Full Moon" else return (function() if m == R then return "Next Night" else return E end end)() end end)() else return E end end)()
end
function function6()
	return math.floor(game.Lighting.ClockTime)
end
function getServerTime()
	RealTime = tostring(math.floor(game.Lighting.ClockTime * 100) / 100)
	RealTime = tostring(game.Lighting.ClockTime)
	RealTimeTable = RealTime:split(".")
	Minute, Second = RealTimeTable[1], tonumber(0 + tonumber(RealTimeTable[2] / 100)) * 60
	return Minute, Second
end
function function8()
	local K = game.Lighting.ClockTime
	if CheckMoon() == "Full Moon" and K <= 5 then
		return tostring(function6()) .. " ( Will End Moon In " .. math.floor(5 - K) .. " Minutes )"
	elseif CheckMoon() == "Full Moon" and (K > 5 and K < 12) then
		return tostring(function6()) .. " ( Fake Moon )"
	elseif CheckMoon() == "Full Moon" and (K > 12 and K < 18) then
		return tostring(function6()) .. " ( Will Full Moon In " .. math.floor(18 - K) .. " Minutes )"
	elseif CheckMoon() == "Full Moon" and (K > 18 and K <= 24) then
		return tostring(function6()) .. " ( Will End Moon In " .. math.floor(30 - K) .. " Minutes )"
	end
	if CheckMoon() == "Next Night" and K < 12 then
		return tostring(function6()) .. " ( Will Full Moon In " .. math.floor(18 - K) .. " Minutes )"
	elseif CheckMoon() == "Next Night" and K > 12 then
		return tostring(function6()) .. " ( Will Full Moon In " .. math.floor(30 - K) .. " Minutes )"
	end
	return tostring(function6())
end
function CheckAcientOneDracoStatus()
	if not game.Players.LocalPlayer.Character:FindFirstChild("RaceTransformed") then
		if game.PlaceId == getgenv().CheckPlaceId then
			local K = game.workspace.HydraIslandClient.RemoteFunction:InvokeServer("Interacted")
			if K == 1 or K == 2 or K == 3 or K == 4 then
				return "Ready For Trial"
			end
		end
		return "You have yet to achieve greatness"
	end
	local K, R, m = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Check", 2)
	if K == 1 then
		return "Required Train More"
	elseif K == 2 or K == 4 or K == 7 then
		return "Can Buy Gear With " .. m .. " Fragments"
	elseif K == 3 then
		return "Required Train More"
	elseif K == 5 then
		return "You Are Done Your Race."
	elseif K == 6 then
		return "Upgrades completed: " .. R - 2 .. "/3, Need Trains More"
	end
	if K ~= 8 then
		if K == 0 then
			return "Ready For Trial"
		else
			return "You have yet to achieve greatness"
		end
	end
	return "Remaining " .. 10 - R .. " training sessions."
end
do
	local function K()
		if not game.Players.LocalPlayer.Character:FindFirstChild("RaceTransformed") then
			return "You have yet to achieve greatness"
		end
		local R, m, E = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Check")
		if R == 1 then
			return "Required Train More"
		elseif R == 2 or R == 4 or R == 7 then
			return "Can Buy Gear With " .. E .. " Fragments"
		elseif R == 3 then
			return "Required Train More"
		elseif R == 5 then
			return "You Are Done Your Race."
		elseif R == 6 then
			return "Upgrades completed: " .. m - 2 .. "/3, Need Trains More"
		end
		if R ~= 8 then
			if R == 0 then
				return "Ready For Trial"
			else
				return "You have yet to achieve greatness"
			end
		end
		return "Remaining " .. 10 - m .. " training sessions."
	end
	local R
	local m = 0
	function CheckAcientOneStatus()
		if R and tick() - m < 1 then
			return R
		end
		R = K()
		m = tick()
		return R
	end
	function ResetRaceStatus()
		R = nil
	end
end
function CheckGoTrain()
	local K = CheckAcientOneStatus()
	if
		string.find(K, "Upgrades completed")
		or K == "Required Train More"
		or (string.find(K, "training sessions."))
		or (string.find(K, "Can Buy Gear"))
	then
		return true
	end
end
function CheckClockTime()
	local K = game.Lighting.ClockTime
	return (function() if K >= 18 or K < 5 then return "Night" else return "Day" end end)()
end
function StatusCheckLeviathan()
	if game.PlaceId == getgenv().CheckPlaceId then
		if
			game:GetService("ReplicatedStorage")
				:WaitForChild("Remotes")
				:WaitForChild("CommF_")
				:InvokeServer("InfoLeviathan", "1") ~= -1
		then
			if
				game:GetService("ReplicatedStorage")
					:WaitForChild("Remotes")
					:WaitForChild("CommF_")
					:InvokeServer("InfoLeviathan", "1") == 5
			then
				return "You can find leviathan now"
			else
				return "Buy Find leviathan"
			end
		else
			return "I DONT KNOW"
		end
	end
	return "..."
end
function IsMobAlive(K)
	if
		K
		and K.Parent
		and (K:FindFirstChild("HumanoidRootPart"))
		and (K:FindFirstChildWhichIsA("Humanoid"))
		and K.Humanoid.Health > 0
	then
		return true
	end
end
local K = { "Deandre", "Urban", "Diablo" }
function DetectEliteHunter()
	local R, m, E = next, game:GetService("ReplicatedStorage"):GetChildren()
	for l, l in R, m, E do
		if l:IsA("Model") and (table.find(K, l.Name)) and (IsMobAlive(l)) then
			return l
		end
	end
	E, m, R = next, game:GetService("Workspace").Enemies:GetChildren()
	for l, l in E, m, R do
		if l:IsA("Model") and (table.find(K, l.Name)) and (IsMobAlive(l)) then
			return l
		end
	end
end
local K = 0
lastCheckTime = tick()
function GetOldestLocation()
	local R, m = 1 / 0
	for _idx, l in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
		local E = l:GetAttribute("TimeIn")
		if E and E < R then
			R, m = E, l
		end
	end
	return m
end
spawn(function()
	while wait(0.25) do
		local R, R = pcall(function()
			local m = game.workspace.DistributedGameTime
			local E, l, Q = m % 60, math.floor(m / 60 % 60), math.floor(m / 3600)
			TimerLabel.SetText(string.format("Timer: %.0fh %.0fm %.0fs", Q, l, E))
			l = GetOldestLocation()
			if l then
				Q = l:GetAttribute("TimeIn")
				E, m = tick() - 25200 - Q, 14400
				math.floor(E / m)
				local S = m - E % m
				local m, L, d, I, _, o =
					math.floor(S / 3600),
					math.floor(S % 3600 / 60),
					math.floor(S % 60),
					math.floor(E / 3600),
					math.floor(E % 3600 / 60),
					math.floor(E % 60)
				TimerServerLabel.SetText(string.format("Server Timer: %.0fh %.0fm %.0fs", I, _, o))
				NextTimerServerLabel.SetText(
					string.format("Next Time Spawn Fist of Darkness or God's Chalice: %.0fh %.0fm %.0fs", m, L, d)
				)
				if tonumber(m) == 0 and tonumber(L) == 0 and tonumber(d) <= 5 then
					getgenv().GoCollectChest = true
				end
			end
			if DetectEliteHunter() then
				StatusEliteHunter.SetText("Elite Hunter: \226\156\133")
			else
				StatusEliteHunter.SetText("Elite Hunter: \226\157\140")
			end
			if game.PlaceId == getgenv().CheckPlaceId then
				K = 0
				Q = workspace.Map:FindFirstChild("TikiOutpost") and workspace.Map.TikiOutpost.IslandModel
				if Q then
					l = {}
					for m = 1, 4, 1 do
						E = Q:FindFirstChild("Eye" .. m, true)
						if E then
							table.insert(l, E)
						end
					end
					for _i2, Q in ipairs(l) do
						local m = Q.Transparency == 1 and K < 4
						if m then
							K = K + ( 1)
						end
					end
				end
			end
			StatusTyrant.SetText("Tyrant Eyes: " .. tostring(K) .. " Eyes")
			E = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CakePrinceSpawner", true) or ""
			if E and (E:find("open the portal now")) then
				game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CakePrinceSpawner")
			end
			StatusKatakuri.SetText("Cake Prince: " .. string.gsub(E, "%D", "") .. " Mobs")
			Statusspy.SetText("Leviathan: " .. StatusCheckLeviathan())
			if workspace.Map:FindFirstChild("MysticIsland") then
				StatusMirage.SetText("Mirage Island: \226\156\133")
			else
				StatusMirage.SetText("Mirage Island: \226\157\140")
			end
			if not workspace.Map:FindFirstChild("PrehistoricIsland") then
				StatusPrehistoricIsland.SetText("Prehistoric Island: \226\157\140")
			else
				StatusPrehistoricIsland.SetText("Prehistoric Island: \226\156\133")
			end
			if not workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
				StatusFrozenDimension.SetText("Frozen Dimension: \226\157\140")
			else
				StatusFrozenDimension.SetText("Frozen Dimension: \226\156\133")
			end
			StatusGear.SetText("Ancient One: " .. CheckAcientOneStatus())
			if getgenv().StatusGearDraco then
				getgenv().StatusGearDraco.SetText("Draco: " .. CheckAcientOneDracoStatus())
			end
			StatusMoon.SetText("Moon Phase: " .. CheckMoon() .. " | " .. function8())
		end)
		if R then
			print(R)
		end
	end
end)
LocalPlayerMain = Main.CreatePage({ Page_Name = "LocalPlayer", Page_Title = "LocalPlayer" })
SectionLocalPlayerMain = LocalPlayerMain.CreateSection("Local Player")
SectionLocalPlayerMain.CreateToggle(
	{
		Title = "Auto Translate",
		Desc = "It may take a bit longer to translate the first time.",
		Default = Settings["Auto Translate"] or false,
	},
	function(K)
		SaveSettings("Auto Translate", K)
	end
)
SectionLocalPlayerMain.CreateButton({ Title = "Stop Tween" }, function()
	getgenv().noclip = false
	TweenManager.CancelCurrent()
end)
SectionLocalPlayerMain.CreateButton({ Title = "Fix UI Button Game" }, function()
	require(game:GetService("ReplicatedStorage").Modules.LastInput).IsMobile = function()
		return true
	end
	wait(0.5)
	t.Character.Humanoid.Health = 0
end)
SectionLocalPlayerMain.CreateButton({ Title = "Load config in Web" }, function()
	local K = game:GetService("HttpService")
	game:GetService("RunService")
	local R, m, E = "https://cfg.banana-hub.xyz", getgenv().Key, game.Players.LocalPlayer.Name
	function ApplyConfigFromWeb(l)
		for _qk, S in pairs(l) do
			local Q = S.name and Options[S.name]
			if Q and S then
				if S.value ~= nil and Q.type ~= "slider_dropdown" and Q.type ~= "priority_dropdown" then
					if Q.FunctionCreate and Q.FunctionCreate.SetValue then
						if Q.type == "box" then
							Q.FunctionCreate.SetValue(tostring(S.value))
						elseif Q.type == "dropdown" then
							Q.FunctionCreate.SetValue(S.value)
						elseif Q.type == "slider" then
							Q.FunctionCreate.SetValue(S.value)
						else
							Q.FunctionCreate:SetValue(S.value)
						end
					elseif Q.FunctionCreate and Q.FunctionCreate.SetStage then
						Q.FunctionCreate.SetStage(S.value)
					end
				end
				if Q.type == "priority_dropdown" and S.selected then
					if Q.FunctionCreate and Q.FunctionCreate.SetValue then
						Q.FunctionCreate.SetValue(S.selected)
					end
				end
				if Q.type == "slider_dropdown" and S.values then
					for l, L in pairs(S.values) do
						if Q.FunctionCreate and Q.FunctionCreate.SetSubValue then
							Q.FunctionCreate:SetSubValue(l, L)
						end
					end
				end
			end
		end
	end
	local l, Q = pcall(function()
		return request({
			Url = string.format("%s/config/get?authId=%s&userId=%s&roblox=true", R, K:UrlEncode(m), K:UrlEncode(E)),
			Method = "GET",
		})
	end)
	if l and Q.StatusCode == 200 then
		ApplyConfigFromWeb((K:JSONDecode(Q.Body)))
	end
end)
SectionLocalPlayerMain.CreateButton(
	{ Title = "Push Data To Web ( just push when join game,if push again plz rejoin )" },
	function()
		local K, R = game:GetService("HttpService"), "https://cfg.banana-hub.xyz"
		function BuildSchema()
			local m, E = {}, 1
			for l, Q in pairs(Options) do
				local S, L, d = Q.Page_Name or "Default Page", Q.Section_Name or "Default Section", tostring(E)
				if Q.type == "toggle" then
					m[d] = { name = l, type = "toggle", value = Q.value, page = S, section = L }
				elseif Q.type == "button" then
					m[d] = { name = l, type = "button", value = l, text = l, page = S, section = L }
				elseif Q.type == "textlabel" then
					local I = Q.FunctionCreate and Q.FunctionCreate.GetText and (Q.FunctionCreate.GetText())
						or Q.text
						or l
					m[d] = {
						name = l,
						type = "label",
						value = I,
						text = I,
						color = Q.color or "#B8B8B8",
						size = Q.size or "14px",
						bold = Q.bold or false,
						page = S,
						section = L,
					}
				elseif Q.type == "box" then
					m[d] = { name = l, type = "box", value = Q.value or "", page = S, section = L }
				elseif Q.type == "slider" then
					m[d] = {
						name = l,
						type = "slider",
						min = Q.min or 0,
						max = Q.max or 100,
						step = Q.step or 1,
						value = Q.value or Q.min or 0,
						page = S,
						section = L,
					}
				elseif Q.type == "dropdown" then
					m[d] = {
						name = l,
						type = "dropdown",
						options = table.clone(Q.list or {}),
						value = Q.value or Q.list and Q.list[1] or "",
						page = S,
						section = L,
					}
				elseif Q.type == "priority_dropdown" then
					local I = table.clone(Q.value or {})
					m[d] = {
						name = l,
						type = "priority_dropdown",
						options = table.clone(Q.list or {}),
						selected = I,
						value = I,
						page = S,
						section = L,
					}
				elseif Q.type == "multi_toggle" then
					m[d] = {
						name = l,
						type = "multi_toggle",
						options = table.clone(Q.list or {}),
						value = table.clone(Q.value or {}),
						page = S,
						section = L,
					}
				elseif Q.type == "slider_dropdown" then
					local I, _ = {}, {}
					for o, V in pairs(Q.list or {}) do
						I[o] = { min = V.min or 0, max = V.max or 100, step = V.step or 1 }
						_[o] = Q.value and Q.value[o] or V.Default or V.min or 0
					end
					m[d] = { name = l, type = "slider_dropdown", sliders = I, values = _, page = S, section = L }
				end
				E = E + ( 1)
			end
			return m
		end
		function UploadSchemaToWeb(m, E)
			if not m or not E then
				warn("\226\157\140 Missing authId or userId for schema upload")
				return false
			end
			local l = BuildSchema()
			local Q, S = pcall(function()
				return request({
					Url = string.format("%s/schema/init?authId=%s&userId=%s", R, K:UrlEncode(m), K:UrlEncode(E)),
					Method = "POST",
					Headers = { ["Content-Type"] = "application/json" },
					Body = K:JSONEncode(l),
				})
			end)
			if Q and S.StatusCode == 200 then
				print("\226\156\133 Schema initialized (first time)")
				return true
			end
			if Q and S.StatusCode == 409 then
				print("\226\132\185\239\184\143 Schema already exists, skipping upload")
				return true
			end
			warn("\226\157\140 Schema upload failed")
			if Q then
				warn("Status:", S.StatusCode)
				warn("Body:", S.Body)
			end
			return false
		end
		function PushSchemaToWebupdate(m, E)
			if not m or not E then
				return
			end
			local l = BuildSchema()
			local Q, S = pcall(function()
				return request({
					Url = string.format("%s/schema/update?authId=%s&userId=%s", R, K:UrlEncode(m), K:UrlEncode(E)),
					Method = "POST",
					Headers = { ["Content-Type"] = "application/json" },
					Body = K:JSONEncode(l),
				})
			end)
			if Q and S.StatusCode == 200 then
				print("\226\156\133 Schema UPDATED \226\134\146 web will reload")
			else
				warn("\226\157\140 Push schema failed")
				if Q then
					warn("Status:", S.StatusCode)
					warn("Body:", S.Body)
				end
			end
		end
		local m, E = getgenv().Key, game.Players.LocalPlayer.Name
		if not m then
			warn("Missing Key, cannot push data")
			return
		end
		request({
			Url = "https://cfg.banana-hub.xyz/config/get?authId=" .. m .. "&userId=" .. E .. "&roblox=true",
			Method = "GET",
		})
		function ForceResetSchema(l, Q)
			pcall(function()
				request({
					Url = string.format("%s/schema/delete?authId=%s&userId=%s", R, K:UrlEncode(l), K:UrlEncode(Q)),
					Method = "DELETE",
				})
			end)
			wait(0.5)
			return UploadSchemaToWeb(l, Q)
		end
		ForceResetSchema(m, E)
	end
)
local K = require(game.ReplicatedStorage:WaitForChild("Controllers"):WaitForChild("UI"):WaitForChild("Inventory"))
SectionLocalPlayerMain.CreateButton({ Title = "Show Item" }, function()
	if not game:GetService("CoreGui").ExperienceChat.bubbleChat:FindFirstChild("Right") then
		local R, m, E = game.Players.LocalPlayer, game:GetService("CoreGui"), game:GetService("ReplicatedStorage")
		if not K.IsOpen then
			K:Open()
			task.wait(2)
		end
		local l, Q, S = R.PlayerGui.Inventory.Frame.Main.PageContent.Inner.TileGrid.Inner.Container, {}, {}
		t.PlayerGui:WaitForChild("Inventory"):WaitForChild("Frame")
		l.CanvasPosition = Vector2.new(0, 0)
		local L, d = l.CanvasSize.Y.Offset - l.AbsoluteWindowSize.Y, 0
		while l.CanvasPosition.Y < L and (task.wait(0.1)) do
			l.CanvasPosition = Vector2.new(0, d)
			for _i3, _ in pairs(l:GetChildren()) do
				if _:FindFirstChild("Details") and (_.Details:FindFirstChild("Line-1")) then
					local I = _.Details["Line-1"].ContentText
						.. (_.Details:FindFirstChild("Line-2") and _.Details["Line-2"].ContentText or "")
					if not Q[I] then
						Q[I] = true
						table.insert(S, _:Clone())
					end
				end
			end
			d = d + ( 20)
		end
		Q = { "Left", "Right" }
		for I, I in ipairs(Q) do
			l = m.ExperienceChat.bubbleChat:FindFirstChild(I)
			if l then
				l:Destroy()
			end
		end
		L = Instance.new("Frame", m.ExperienceChat.bubbleChat)
		L.Name = "Left"
		L.BackgroundTransparency = 1
		L.Size = UDim2.new(0.5, 0, 1, 0)
		Q = Instance.new("Frame", m.ExperienceChat.bubbleChat)
		Q.Name = "Right"
		Q.BackgroundTransparency = 1
		Q.Position = UDim2.new(0.5, 0, 0, 0)
		Q.Size = UDim2.new(0.5, 0, 1, 0)
		local function I(_)
			local o = Instance.new("UIListLayout", _)
			o.FillDirection = Enum.FillDirection.Vertical
			o.HorizontalAlignment = Enum.HorizontalAlignment.Center
			o.SortOrder = Enum.SortOrder.LayoutOrder
			o.Padding = UDim.new(0, 10)
			return o
		end
		I(L)
		I(Q)
		local function _(o)
			local V = Instance.new("UIGridLayout", o)
			V.CellPadding = UDim2.new(0, 8, 0, 8)
			V.CellSize = UDim2.new(0, 70, 0, 70)
			V.FillDirectionMaxCells = 8
			V.FillDirection = Enum.FillDirection.Horizontal
			V.SortOrder = Enum.SortOrder.LayoutOrder
			return V
		end
		l = Instance.new("Frame", L)
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 0, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.LayoutOrder = 1
		_(l)
		L = Instance.new("Frame", Q)
		L.BackgroundTransparency = 1
		L.Size = UDim2.new(1, 0, 0, 0)
		L.AutomaticSize = Enum.AutomaticSize.Y
		L.LayoutOrder = 1
		_(L)
		d = { Vector2.new(218, 225), Vector2.new(436, 225) }
		for o, o in ipairs(S) do
			I = o.Details.Category.ContentText
			if I == "Blox Fruit" and (table.find(d, o.ImageRectOffset)) then
				o.Parent = L
			elseif I ~= "Blox Fruit" then
				o.Parent = l
			end
		end
		S = Instance.new("Frame", Q)
		S.BackgroundTransparency = 1
		S.Size = UDim2.new(1, 0, 0, 0)
		S.AutomaticSize = Enum.AutomaticSize.Y
		S.LayoutOrder = 100
		_(S)
		local L, d, I =
			{
				Superhuman = Vector2.new(3, 2),
				DeathStep = Vector2.new(4, 3),
				ElectricClaw = Vector2.new(2, 0),
				SharkmanKarate = Vector2.new(0, 0),
				DragonTalon = Vector2.new(1, 5),
				Godhuman = "rbxassetid://10338473987",
			},
			{},
			{}
		for o, V in pairs(L) do
			if E.Remotes.CommF_:InvokeServer("Buy" .. o, true) == 1 then
				l = Instance.new("ImageLabel", S)
				l.BackgroundTransparency = 1
				if type(V) == "string" then
					l.Image = V
				else
					l.Image = "rbxassetid://9945562382"
					l.ImageRectSize = Vector2.new(100, 100)
					l.ImageRectOffset = V * 100
				end
				I[o] = l
				table.insert(d, o)
			end
		end
		local function S()
			local L = Instance.new("TextLabel")
			L.BackgroundTransparency = 1
			L.Size = UDim2.new(0.5, 0, 0.5, 0)
			L.Position = UDim2.new(0.5, 0, 0.5, 0)
			L.Font = Enum.Font.GothamBold
			L.TextColor3 = Color3.fromRGB(255, 255, 255)
			L.TextSize = 10
			L.TextXAlignment = Enum.TextXAlignment.Right
			L.TextYAlignment = Enum.TextYAlignment.Bottom
			L.ZIndex = 5
			return L
		end
		local function L(o)
			for V, V in pairs(R.Backpack:GetChildren()) do
				if V.Name:gsub(" ", "") == o then
					return V
				end
			end
		end
		spawn(function()
			local o, V = #d, 0
			while V < o do
				for d, o in pairs(I) do
					if not o:FindFirstChild("Ditme") then
						E.Remotes.CommF_:InvokeServer("Buy" .. d)
						task.wait(0.1)
						local E = L(d)
						if E then
							E:WaitForChild("Level")
							local L = S()
							L.Name = "Ditme"
							L.Text = E.Level.Value
							L.Parent = o
							V = V + ( 1)
						end
					end
				end
				task.wait()
			end
		end)
		task.wait(2)
		R.PlayerGui.Main.AwakeningToggler.Visible = true
		l = R.PlayerGui.Main.AwakeningToggler:Clone()
		l.LayoutOrder = 101
		R.PlayerGui.Main.AwakeningToggler.Visible = false
		l.Parent = Q
		l.Size = UDim2.new(1, 0, 0.3, 0)
		local function E(l)
			return tostring(l):reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
		end
		_ = R.PlayerGui.Main.Fragments:Clone()
		_.Parent = m.ExperienceChat.bubbleChat
		_.Position = UDim2.new(0, 6, 0.85799, 0)
		_.Text = "\198\146" .. E(R.Data.Fragments.Value)
		wait(2)
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.MenuButton.Visible = false
		end)
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.HP.Visible = false
		end)
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.Energy.Visible = false
		end)
		for R, R in pairs(game:GetService("Players").LocalPlayer.PlayerGui.Main:GetChildren()) do
			if R:IsA("ImageButton") then
				R.Visible = false
			end
		end
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.Compass.Visible = false
		end)
		K:Close()
	else
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.MenuButton.Visible = true
		end)
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.HP.Visible = true
		end)
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.Energy.Visible = true
		end)
		for K, K in pairs(game:GetService("Players").LocalPlayer.PlayerGui.Main:GetChildren()) do
			if K:IsA("ImageButton") then
				K.Visible = true
			end
		end
		pcall(function()
			game:GetService("Players").LocalPlayer.PlayerGui.Main.Compass.Visible = true
		end)
		for K, K in pairs(game:GetService("CoreGui").ExperienceChat.bubbleChat:GetChildren()) do
			if K.Name == "Left" or K.Name == "Right" or K.Name == "Fragments" then
				K:Destroy()
			end
		end
	end
end)
SectionLocalPlayerMain.CreateButton({ Title = "Open Devil Fruit Shop" }, function()
	local K = require(game.ReplicatedStorage.Controllers.UI.FruitShop)
	K.init()
	K:Open()
end)
SectionLocalPlayerMain.CreateButton({ Title = "Open Devil Fruit Shop Mirage" }, function()
	local K = require(game.ReplicatedStorage.Controllers.UI.FruitShop)
	K.init()
	K:Open("AdvancedFruitDealer")
end)
SectionLocalPlayerMain.CreateButton({ Title = "Open Title" }, function()
	game:GetService("Players").LocalPlayer.PlayerGui.Main.Titles.Visible = true
end)
SectionLocalPlayerMain.CreateButton({ Title = "Open Color" }, function()
	game:GetService("Players").LocalPlayer.PlayerGui.Main.Colors.Visible = true
end)
SectionLocalPlayerMain.CreateDropdown(
	{
		Title = "Select Stats",
		List = PrepareMultiSelectList(
			{ Melee = false, Defense = false, Sword = false, Gun = false, ["Demon Fruit"] = false },
			Settings["Select Stats"]
		),
		Search = true,
		Selected = true,
		Default = Settings["Select Stats"] or nil,
	},
	function(K, R)
		SaveSettings("Select Stats", K, R)
	end
)
SectionLocalPlayerMain.CreateToggle(
	{ Title = "Auto Stats", Desc = nil, Default = Settings["Auto Stats"] or false },
	function(K)
		spawn(function()
			while Settings["Auto Stats"] and (task.wait(0.3)) do
				pcall(function()
					for R, m in next, Settings["Select Stats"], nil do
						if
							m
							and game.Players.localPlayer.Data.Points.Value > 0
							and game:GetService("Players").LocalPlayer.Data.Stats[R].Level.Value < 2800
						then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AddPoint", R, 9999)
							wait(3)
						end
					end
				end)
			end
		end)
		SaveSettings("Auto Stats", K)
	end
)
SectionLocalPlayerMain.CreateDropdown(
	{
		Title = "Select Team",
		List = { "Pirate", "Marine" },
		Search = true,
		Selected = false,
		Default = Settings["Select Team"] or nil,
	},
	function(K)
		SaveSettings("Select Team", K)
	end
)
SectionLocalPlayerMain.CreateDropdown(
	{ Title = "Change Team", List = { "Pirates", "Marines" }, Search = true, Selected = false, Default = nil },
	function(K)
		if K then
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ [1] = "SetTeam", [2] = K }))
		end
	end
)
SectionLocalPlayerMain.CreateToggle({ Title = "Noclip", Desc = nil, Default = Settings.Noclip or false }, function(K)
	SaveSettings("Noclip", K)
end)
local K
function SetRobloxGUI(R)
	game.CoreGui.RobloxGui.Enabled = R
end
spawn(function()
	local R = tick()
	repeat
		wait(1)
		if tick() - R > 179 then
			game:Shutdown()
			wait(10)
		end
	until game:FindFirstChild("CoreGui") and game.Players.LocalPlayer and game.Players.LocalPlayer.Character
	R = tick()
	repeat
		wait(1)
		if tick() - R > 169 then
			game:Shutdown()
			wait(10)
		end
	until game.Players.LocalPlayer:FindFirstChild("Backpack") and (game.Players.LocalPlayer:GetMouse())
	R = Instance.new("ScreenGui")
	R.Parent = game:GetService("Players").LocalPlayer.PlayerGui
	R.ResetOnSpawn = false
	getgenv().SCGUI = R
	repeat
		wait(1)
	until SCGUI
	K = Instance.new("ImageLabel", SCGUI)
	K.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	K.Position = UDim2.new(0, 0, 0, -50)
	K.Size = UDim2.new(1, 0, 1, 50)
	K.Visible = false
	K.Name = "Black Screen"
	getgenv().BS_Text = Instance.new("TextLabel", K)
	BS_Text.TextSize = 30
	BS_Text.TextColor3 = Color3.fromRGB(255, 255, 255)
	BS_Text.AnchorPoint = Vector2.new(0.5, 0)
	BS_Text.Position = UDim2.new(0.5, 0, 0.6, 0)
	BS_Text.Font = Enum.Font.SourceSansBold
	BS_Text.RichText = true
	BS_Default = '\10<font color="rgb(45, 45, 45)"><font size="20">Black Screen</font></font>'
	getgenv().UpdateBlackScreenText = function(R)
		BS_Text.Text = R .. BS_Default
	end
	UpdateBlackScreenText("")
	getgenv().DisableBlackScreen = false
end)
local R, m = {}, {}
for E, E in pairs(game:GetService("Workspace").NPCs:GetChildren()) do
	if not string.find(E.Name, "Boat") and not string.find(E.Name, "Set Home") then
		table.insert(R, E.Name)
		table.insert(m, E)
	end
end
for E, E in pairs(game:GetService("ReplicatedStorage").NPCs:GetChildren()) do
	if not string.find(E.Name, "Boat") and not string.find(E.Name, "Set Home") then
		table.insert(R, E.Name)
		table.insert(m, E)
	end
end
local E = {}
if game.PlaceId == getgenv().CheckPlaceId3 then
	E = {
		["Start Island"] = CFrame.new(1045.99, 72.83, 1610.05),
		["Marine Start"] = CFrame.new(-2636.48, 85.61, 2001.42),
		["Middle Town"] = CFrame.new(-706.22, 48.31, 1586.53),
		Jungle = CFrame.new(-1514.13, 75.22, 63.81),
		["Pirate Village"] = CFrame.new(-1075.25, 69.30, 3914.24),
		Desert = CFrame.new(916.21, 37.65, 4412.62),
		["Frozen Village"] = CFrame.new(1305, 121, -1334),
		MarineFord = CFrame.new(-4716, 64, 4319),
		Colosseum = CFrame.new(-1266, 115, -2836),
		["Sky 1st Floor"] = CFrame.new(-4805.72, 943.49, -894.96),
		["Sky 2st Floor"] = CFrame.new(-4270.89, 1089.60, -407.52),
		["Sky 3st Floor"] = CFrame.new(-6044.16, 5502.59, 2173.78),
		Prison = CFrame.new(5060, 134, 736),
		["Magma Village"] = CFrame.new(-5369, 82, 8610),
		["UndeyWater City"] = CFrame.new(61351, 120, 1287),
		["Fountain City"] = CFrame.new(5142, 152, 4021),
		["House Cyborg's"] = CFrame.new(6311, 122, 4923),
		["Shank's Room"] = CFrame.new(-1501, 39, 15),
		["Mob Island"] = CFrame.new(-2868, 81, 5390),
	}
elseif game.PlaceId == getgenv().CheckPlaceId2 then
	E = {
		["First Spot"] = CFrame.new(82.9490662, 18.0710983, 2834.98779),
		["Kingdom of Rose"] = game.Workspace._WorldOrigin.Locations["Kingdom of Rose"].CFrame,
		["Dark Ares"] = game.Workspace._WorldOrigin.Locations["Dark Arena"].CFrame,
		["Flamingo Mansion"] = CFrame.new(-390.096313, 331.886475, 673.464966),
		["Flamingo Room"] = CFrame.new(2302.19019, 15.1778421, 663.811035),
		["Green bit"] = CFrame.new(-2372.14697, 72.9919434, -3166.51416),
		Cafe = CFrame.new(-385.250916, 73.0458984, 297.388397),
		Factroy = CFrame.new(430.42569, 210.019623, -432.504791),
		Colosseum = CFrame.new(-1836.58191, 44.5890656, 1360.30652),
		["Ghost Island"] = CFrame.new(-5571.84424, 195.182297, -795.432922),
		["Ghost Island 2nd"] = CFrame.new(-5931.77979, 5.19706631, -1189.6908),
		["Snow Mountain"] = CFrame.new(1384.68298, 453.569031, -4990.09766),
		["Hot and Cold"] = CFrame.new(-6026.96484, 14.7461271, -5071.96338),
		["Magma Side"] = CFrame.new(-5478.39209, 15.9775667, -5246.9126),
		["Cursed Ship"] = CFrame.new(902.059143, 124.752518, 33071.8125),
		["Door Ship"] = CFrame.new(-6495, 116, -112),
		["Frosted Island"] = CFrame.new(5400.40381, 28.21698, -6236.99219),
		["Forgotten Island"] = CFrame.new(-3043.31543, 238.881271, -10191.5791),
		["Usoapp Island"] = CFrame.new(4748.78857, 8.35370827, 2849.57959),
		["Raids Low"] = CFrame.new(-5554.95313, 329.075623, -5930.31396),
		Minisky = CFrame.new(-260.358917, 49325.7031, -35259.3008),
	}
elseif game.PlaceId == getgenv().CheckPlaceId then
	E = {
		["Port Town"] = CFrame.new(-287, 30, 5388),
		["Hydar Island"] = CFrame.new(
			3399.32227,
			72.4142914,
			1572.99963,
			-0.809679806,
			-4.48284467E-8,
			0.586871922,
			2.42332163E-8,
			1,
			1.09818842E-7,
			-0.586871922,
			1.0313989E-7,
			-0.809679806
		),
		["Room Enma/Yama & Secret Temple"] = CFrame.new(5247, 7, 1097),
		["House Hydar Island"] = CFrame.new(5245, 602, 251),
		["Great Tree"] = CFrame.new(2443, 36, -6573),
		["Castle on the sea"] = CFrame.new(-5500, 314, -2855),
		Mansion = CFrame.new(-12548, 337, -7481),
		["Floating Turtle"] = CFrame.new(-10016, 332, -8326),
		["Haunted Castle"] = CFrame.new(-9509.34961, 142.130661, 5535.16309),
		["Peanut Island"] = CFrame.new(-2131, 38, -10106),
		["Ice Cream Island"] = CFrame.new(-950, 59, -10907),
		CakeLoaf = CFrame.new(-1762, 38, -11878),
		Tiki = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375),
	}
end
b = {}
for l, Q in next, E, nil do
	table.insert(b, l)
end
SectionLocalPlayerMain.CreateDropdown(
	{ Title = "Select Npc", List = R, Search = true, Selected = false, Default = nil },
	function(l)
		g["Select Npc"] = l
	end
)
SectionLocalPlayerMain.CreateToggle({ Title = "Teleport To Npc", Desc = nil, Default = false }, function(l)
	g["Teleport To Npc"] = l
end)
SectionLocalPlayerMain.CreateDropdown(
	{ Title = "Select Island", List = b, Search = true, Selected = false, Default = nil },
	function(l)
		g["Select Island"] = l
	end
)
SectionLocalPlayerMain.CreateToggle({ Title = "Teleport To Island", Desc = nil, Default = false }, function(l)
	g["Teleport To Island"] = l
end)
SectionLocalPlayerMain.CreateToggle({ Title = "Teleport Mirage", Desc = nil, Default = false }, function(l)
	g["Teleport Mirage"] = l
end)
SectionLocalPlayerMain.CreateToggle({ Title = "Teleport Prehistoric Island", Desc = nil, Default = false }, function(l)
	g["Teleport Prehistoric Island"] = l
end)
function DetectPrehistoricIsland()
	local l, Q, S = next, workspace._WorldOrigin.Locations:GetChildren()
	for L, L in l, Q, S do
		if L.Name == "Prehistoric Island" and (L:GetAttribute("CFrame")) then
			return L
		end
	end
end
function SetNoClip(l)
	getgenv().noclip = l
	local Q = t.Character
	if not Q then
		return
	end
	local S, L = Q:FindFirstChild("HumanoidRootPart"), Q:FindFirstChildOfClass("Humanoid")
	if not l then
		for l, l in ipairs(Q:GetDescendants()) do
			if l:IsA("BasePart") then
				l.CanCollide = true
			end
		end
		if L then
			L.PlatformStand = false
		end
		if S and (S:FindFirstChild("FloatForce")) and not ToggleNoclip() then
			S.FloatForce:Destroy()
		end
	end
end
function ToggleNoclip()
	if
		Settings["Start Farm"]
		or Settings["Auto Present Event"]
		or Settings["Auto Celestial Soldier"]
		or Settings["Auto Rip Commander"]
		or Settings["Auto Event Halloween"]
		or Settings["Auto Attack Dungeon"]
		or Settings["Auto Fishing"]
		or Settings["Teleport To Fruit"]
		or Settings["Auto Factory"]
		or Settings["Auto Pirate Raid"]
		or Settings["Auto Elite Hunter"]
		or Settings["Auto Touch Pad Haki"]
		or Settings["Auto Summon Rip Indra"]
		or Settings["Attack Rip Indra"]
		or Settings["Attack Soul Reaper"]
		or Settings["Attack Dough King"]
		or Settings["Attack Darkbeard"]
		or Settings["Auto Raid"]
		or Settings["Auto Sea Event"]
		or Settings["Auto Shipwright"]
		or Settings["Teleport Acient Clock"]
		or Settings["Auto Upgrade Race V2-V3"]
		or Settings["Auto Trial"]
		or Settings["Auto Get Ghoul"]
		or Settings["Auto Get Cyborg"]
		or Settings["Auto Pull Lever"]
		or g["Teleport Mirage"]
		or g["Teleport To Island"]
		or g["Teleport To Npc"]
		or g["Teleport Prehistoric Island"]
		or g["Sanguine Art"]
		or g["God Human"]
		or g["Dragon Talon"]
		or g["Electric Claw"]
		or g["Sharkman Karate"]
		or g["Death Step"]
		or g.SuperHuman
		or g.DragonClaw
		or g.Electro
		or g["Fishman Karate"]
		or g["Black Leg"]
		or Settings["Teleport To Kitsune Island"]
		or Settings["Auto Spawn Kitsune Island"]
		or Settings["Auto Collect Soul Ember"]
		or Settings["Auto Summon Soul Ember"]
		or Settings["Auto Attack Leviathan"]
		or Settings["Auto Soul Guitar"]
		or Settings["Auto CDK"]
		or Settings["Auto Yama"]
		or Settings["Auto Tushita"]
		or Settings["Auto Upgrade Sword Inventory"]
		or Settings["Teleport Player"]
		or Settings["Auto Chest"]
		or Settings["Farm Observation"]
		or Settings["Auto Upgrade Gun Inventory"]
		or Settings["Kill Boss"]
		or Settings["Kill Mob"]
		or Settings["Auto UP Observation V2"]
		or Settings["Auto New World"]
		or Settings["Auto Third World"]
		or Settings["Tween Safe if have Items"]
		or Settings["Teleport Frozen Dimension"]
		or Settings["Auto Yoru Mini"]
		or Settings["Auto Quest Dojo Trainer"]
		or Settings["Auto Quest Dragon Hunter"]
		or Settings["Auto Crafting Volcanic Magnet"]
		or Settings["Auto Find Prehistoric Island"]
		or Settings["Auto Find Mirage"]
		or Settings["Auto Event Prehistoric Island"]
		or Settings["Auto Collect Bone"]
		or Settings["Auto Collect Berry"]
		or Settings["Auto Upgrade Race V2-V3 Draco"]
		or Settings["Auto Trial Draco"]
		or Settings["Auto Get Rainbow Haki"]
		or Settings["Follow Player Select"]
		or Settings["Auto Tween To Prehistoric Island"]
		or Settings["Auto Kill Golem"]
		or Settings["Auto Fix Volcano"]
		or Settings["Multi Find Leviathan"]
		or Settings["Fully Event Prehistoric Island"]
		or Settings["Auto Multi Raid"]
		or Settings["Auto Fire Shoot Heart Leviathan"]
		or Settings["Auto Buy Chip and Attack Law"]
		or Settings["Fully Trial Draco"]
		or Settings["Auto Finish Train Quest"]
		or Settings["Auto Destroy IDK"]
		or Settings["Auto Finish Train Draco Quest"]
		or Settings["Auto TTK"]
		or Settings["Auto Attack All Mob and Boss"]
		or Settings["Auto Collect Egg"]
		or Settings["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"]
	then
		return true
	end
end
local l = game:GetService("TweenService")
getgenv().TweenManager = {
	currentTween = nil,
	currentPart = nil,
	currentGoal = nil,
	TweenRunning = false,
	CancelTweenOnly = function()
		local Q, S = TweenManager.currentTween, getgenv().Tween
		if Q then
			pcall(function()
				Q:Cancel()
				Q:Destroy()
			end)
		end
		if S and S ~= Q then
			pcall(function()
				S:Cancel()
				S:Destroy()
			end)
		end
		TweenManager.currentTween = nil
		TweenManager.currentPart = nil
		TweenManager.currentGoal = nil
		TweenManager.TweenRunning = false
		getgenv().Tween = nil
	end,
	PlayTween = function(Q, S, L, d)
		if not Q or not S or not L or not L.CFrame then
			return
		end
		local I = (d or {}).TargetEpsilon or 12
		if
			TweenManager.currentTween
			and TweenManager.currentPart == Q
			and TweenManager.currentGoal
			and I >= (TweenManager.currentGoal.Position - L.CFrame.Position).Magnitude
		then
			return TweenManager.currentTween
		end
		TweenManager.CancelTweenOnly()
		local d = l:Create(Q, S, L)
		TweenManager.currentTween = d
		TweenManager.currentPart = Q
		TweenManager.currentGoal = L.CFrame
		TweenManager.TweenRunning = true
		getgenv().Tween = d
		d.Completed:Connect(function()
			if TweenManager.currentTween == d then
				TweenManager.currentTween = nil
				TweenManager.currentPart = nil
				TweenManager.currentGoal = nil
				TweenManager.TweenRunning = false
				getgenv().Tween = nil
				pcall(function()
					d:Destroy()
				end)
			end
		end)
		d:Play()
		return d
	end,
	CancelCurrent = function()
		local l = t.Character
		local Q = l and (l:FindFirstChild("HumanoidRootPart"))
		if TweenManager.currentTween or getgenv().Tween or Q and (Q:FindFirstChild("FloatForce")) then
			TweenManager.CancelTweenOnly()
			pcall(function()
				if not l then
					return
				end
				for S, S in ipairs(l:GetDescendants()) do
					if S:IsA("BasePart") then
						S.CanCollide = true
					end
				end
				local S = l:FindFirstChildOfClass("Humanoid")
				if S then
					S.PlatformStand = false
				end
				if Q and (Q:FindFirstChild("FloatForce")) then
					Q.FloatForce:Destroy()
				end
			end)
		end
	end,
}
TweenManager = getgenv().TweenManager
local l, Q, S, L, d =
	{
		Sea1 = {
			Colosseum = Vector3.new(-2143.41333, 152.074326, -3025.54614),
			Desert = Vector3.new(1330.68298, 103.55368, 4489.30615),
			Fountain = Vector3.new(5420.33643, 431.04068, 4396.38721),
			Jungle = Vector3.new(-1340.21948, 136.020538, -101.374214),
			["Marine Fortress"] = Vector3.new(-5180.23828, 281.343445, 4383.03174),
			["Middle Town"] = Vector3.new(-703.16748, 9.55188751, 1575.1864),
			["Pirate Village"] = Vector3.new(-807.662109, 27.8020515, 4119.30127),
			Prison = Vector3.new(5270.56934, 163.508469, 844.72821),
			Sky = Vector3.new(-4808.76904, 721.326355, -2668.81787),
			Snow = Vector3.new(1394.46399, 39.0448875, -1321.63904),
			["Starter Island"] = Vector3.new(1038.29968, 112.1365051, 1287.83447),
			["Starter Marine"] = Vector3.new(-3096.51929, 231.443558, 2087.51929),
			Underwater = Vector3.new(61147.9766, 20.5708408, 1366.09839),
			["Upper Sky"] = Vector3.new(-7950.03662, 5815.68457, -1968.3374),
			Volcano = Vector3.new(-5513.97852, 64.4943161, 8577.40039),
		},
		Sea2 = {
			Cafe = Vector3.new(-382, 74, 356),
			Colosseum = Vector3.new(-1836, 46, 1642),
			["Dark Arena"] = Vector3.new(3948, 13, -3479),
			["Docks 1"] = Vector3.new(-923, 8, 1810),
			["Docks 2"] = Vector3.new(-13, 39, 2708),
			["Docks 3"] = Vector3.new(-1944, 9, -2594),
			["Docks 4"] = Vector3.new(-5798, 1, -5021),
			Doghouse = Vector3.new(-1984, 125, -82),
			Graveyard = Vector3.new(-5710, 126, -775),
			["Haunted Ship"] = Vector3.new(937, 125, 32879),
			Lab = Vector3.new(-5542, 335, -5924),
			Lava = Vector3.new(-5280, 7, -5618),
			Mansion = Vector3.new(-494, 339, 593),
			Raid = Vector3.new(-6503, 251, -4495),
			Remote = Vector3.new(4766, 8, 2911),
			Skull = Vector3.new(-2956.24341, 123.399323, -9981.06934),
			Snow = Vector3.new(1210, 429, -4663),
			["Winter Castle"] = Vector3.new(5544.71777, 60.1393852, -6359.08887),
		},
		Sea3 = {
			["Cake Land"] = Vector3.new(-2098.970458984375, 76.39494323730469, -12128.359375),
			["Chocolate Land"] = Vector3.new(379.1396179199219, 130.20599365234375, -12720.83984375),
			["Great Tree"] = Vector3.new(4345.09375, 575.0524291992188, -6159.00439453125),
			["Haunted Castle"] = Vector3.new(-9515.0009765625, 149.18876647949, 5534.0502929688),
			["Hydra Arena"] = Vector3.new(5020.94580078125, 174.08645629882812, -2011.18505859375),
			["Hydra Town"] = Vector3.new(5288.62158203125, 1011.6527709960938, 392.4296875),
			["Ice Cream Land"] = Vector3.new(-917.54852294922, 63.364143371582, -10858.696289062),
			["Peanut Land"] = Vector3.new(-2037.8001708984, 13.651118278503, -9948.2021484375),
			Port = Vector3.new(-342.4343566894531, 23.8315486907959, 5547.345703125),
			["Sea Castle"] = Vector3.new(-5502.1787109375, 323.6708984375, -2863.4616699219),
			["Tiki Outpost"] = Vector3.new(-16456.4629, 530.251953, 436.231812),
			["Turtle Center"] = Vector3.new(-12007.979492188, 339.15548706055, -9178.580078125),
			["Turtle Entrance"] = Vector3.new(-10163.96484375, 340.29028320313, -8320.767578125),
			["Turtle Mansion"] = Vector3.new(-12538.421875, 339.39358520508, -7817.0708007813),
			["Turtle Mountain"] = Vector3.new(-12856.61328125, 852.75360107422, -10715.23046875),
		},
	},
	{},
	game:GetService("CollectionService"),
	0,
	false
local function I()
	L = tick() + 1.5
	if not S:HasTag(t, "Teleporting") then
		S:AddTag(t, "Teleporting")
		d = true
	end
end
task.spawn(function()
	while task.wait(0.1) do
		if d and tick() >= L then
			S:RemoveTag(t, "Teleporting")
			d = false
		end
	end
end)
spawn(function()
	local S = (game.ReplicatedStorage.Remotes.CommF_:InvokeServer("GetUnlockables"))
	repeat
		task.wait()
		S = (game.ReplicatedStorage.Remotes.CommF_:InvokeServer("GetUnlockables"))
	until S
	if S.DefeatedIndraTrueForm and game.PlaceId == getgenv().CheckPlaceId then
		Q["Caslte On The Sea"] = Vector3.new(-4967.6826171875, 314.88238525390625, -3157.098388671875)
		Q.Hydra = Vector3.new(5661.5302734375, 1013.4113159179688, -334.9619140625)
		Q.Mansion = Vector3.new(-12463.8740234375, 374.9144592285156, -7523.77392578125)
	end
	if game.PlaceId == getgenv().CheckPlaceId then
		Q["Temple Clock"] = Vector3.new(28282.5703125, 14896.8505859375, 105.1042709350586)
	end
	if game.PlaceId == getgenv().CheckPlaceId2 then
		Q["122"] = Vector3.new(923.21252441406, 126.9760055542, 32852.83203125)
		Q["3032"] = Vector3.new(-6508.5581054688, 89.034996032715, -132.83953857422)
	end
	if S.FlamingoAccess and game.PlaceId == getgenv().CheckPlaceId2 then
		Q.Mansion = Vector3.new(-288.46246337890625, 306.130615234375, 597.9988403320312)
		Q.Flamingo = Vector3.new(2284.912109375, 15.152046203613281, 905.48291015625)
	end
	local S, L = game.PlaceId, getgenv().CheckPlaceId3
	if S == L then
		Q = {
			["1"] = Vector3.new(-7894.6201171875, 5545.49169921875, -380.2467346191406),
			["2"] = Vector3.new(-4607.82275390625, 872.5422973632812, -1667.556884765625),
			["3"] = Vector3.new(61163.8515625, 11.759522438049316, 1819.7841796875),
			["4"] = Vector3.new(3876.280517578125, 35.10614013671875, -1939.3201904296875),
		}
	end
end)
local S, L, d = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("VirtualInputManager")
local function _()
	local o = t.Data:FindFirstChild("DevilFruit")
	if not o or o.Value ~= "Portal-Portal" then
		return false
	end
	local V = t.PlayerGui.Main.Skills:FindFirstChild(o.Value)
	o = V and (V:FindFirstChild("C"))
	if not o or not o:IsA("Frame") then
		V = t.Character:FindFirstChild("Portal-Portal") or (t.Backpack:FindFirstChild("Portal-Portal"))
		if not V then
			return false
		end
		t.Character:FindFirstChildOfClass("Humanoid"):EquipTool(V)
		return false
	end
	V = o:FindFirstChild("Cooldown")
	return o.Title.TextColor3 == Color3.new(1, 1, 1)
		and (V.Size == UDim2.new(0, 0, 1, -1) or V.Size == UDim2.new(1, 0, 1, -1))
end
local function o(V)
	local N = t.Character:FindFirstChild("Portal-Portal") or (t.Backpack:FindFirstChild("Portal-Portal"))
	if not N then
		return false
	end
	t.Character:FindFirstChildOfClass("Humanoid"):EquipTool(N)
	N = t.PlayerGui.Main:FindFirstChild("Gateway")
	if not N then
		return false
	end
	d:SendKeyEvent(true, "C", false, game)
	d:SendKeyEvent(false, "C", false, game)
	local y = tick() + 3
	repeat
		task.wait(0.1)
	until N.Visible or tick() > y
	if not N.Visible then
		return false
	end
	y = N:FindFirstChild("MainContent")
	if not y then
		return false
	end
	N = y.ScrollingFrame:FindFirstChild(tostring(V))
	if N and N.MouseButton1Click then
		for V, V in pairs(getconnections(N.MouseButton1Click)) do
			pcall(function()
				V.Function()
			end)
		end
		return true
	end
	return false
end
G = {
	[Vector3.new(-16455.29, 527.75, 436.11)] = Vector3.new(-4967.68, 314.88, -3157.1),
	[Vector3.new(-9513.47, 142.1, 5528.84)] = Vector3.new(-4967.68, 314.88, -3157.1),
	[Vector3.new(-340.89, 20.6, 5549.8)] = Vector3.new(5661.53, 1013.41, -334.96),
	[Vector3.new(-2100.75, 69.98, -12128.27)] = Vector3.new(28282.57, 14896.85, 105.1),
	[Vector3.new(380.74, 126.58, -12726.16)] = Vector3.new(28282.57, 14896.85, 105.1),
	[Vector3.new(-916.08, 56.24, -10858.4)] = Vector3.new(28282.57, 14896.85, 105.1),
	[Vector3.new(-2039.6, 9.67, -9947.76)] = Vector3.new(28282.57, 14896.85, 105.1),
}
do
	local G = Vector3.new(28282.5703125, 14896.8505859375, 105.1042709350586)
	local function V()
		local N = t.Character and (t.Character:FindFirstChild("HumanoidRootPart"))
		return N ~= nil and (N.Position - G).Magnitude < 1000
	end
	function BorrowTempleOfTime()
		local G = game.ReplicatedStorage.MapStash:FindFirstChild("Temple of Time")
		if not G then
			return
		end
		G:SetAttribute("ClientBorrowed", true)
		G.Parent = workspace.Map
		task.spawn(function()
			local N = tick() + 30
			repeat
				task.wait(0.25)
			until G.Parent ~= workspace.Map or (V()) or tick() > N
			G:SetAttribute("ClientBorrowed", nil)
			if not V() and G.Parent == workspace.Map then
				G.Parent = game.ReplicatedStorage.MapStash
			end
		end)
	end
	function GetTempleOfTime()
		local G = workspace.Map:FindFirstChild("Temple of Time")
		if G and not G:GetAttribute("ClientBorrowed") then
			return G
		end
	end
end
local G = false
getgenv().IsPlayerDead = function()
	if not t.Character or not t.Character:FindFirstChild("Humanoid") or t.Character.Humanoid.Health == 0 then
		return true
	end
end
CS = game:GetService("CollectionService")
cam = workspace.CurrentCamera
function LoadIslandByFakePoint(V)
	local N = Instance.new("Part")
	N.Transparency = 1
	N.CanCollide = false
	N.Anchored = true
	N.Size = Vector3.new(0, 0, 0)
	N.CFrame = CFrame.new(V:GetPivot().Position)
	CS:AddTag(N, "LoDPosition")
	N.Parent = cam
	return N
end
spawn(function()
	pcall(function()
		for V, V in ipairs(workspace:GetChildren()) do
			if V:IsA("Model") and (V:GetAttribute("LevelOfDetailDiameter")) then
				LoadIslandByFakePoint(V)
			end
		end
		for V, V in ipairs(workspace.Map:GetChildren()) do
			if V:IsA("Model") then
				LoadIslandByFakePoint(V)
			end
		end
		for V, V in ipairs(game:GetService("ReplicatedStorage").FakeIslands:GetChildren()) do
			if V:IsA("Model") then
				LoadIslandByFakePoint(V)
			end
		end
	end)
end)
getgenv().TweenGuidePart = nil
getgenv().TweenConnection = nil
getgenv().TweenInProgress = false
getgenv().lastTarget = nil
local function V(N)
	local y, x
	for _i4, P in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
		if P:IsA("BasePart") and not P:GetAttribute("IgnoreInTracking") then
			local k = (P.Position - N).Magnitude
			if not y or k < y then
				y, x = k, P
			end
		end
	end
	return x
end
local function N(y)
	local x = V(y)
	if not x then
		return nil
	end
	local k = x:FindFirstChild("Mesh")
	if k then
		if k.Scale.X / 2 >= (x.Position - y).Magnitude then
			return x
		else
			return nil
		end
	end
	return x
end
function DetectNpcOni()
	local y = t.Character and (t.Character:FindFirstChild("HumanoidRootPart"))
	if not y then
		return
	end
	local x, k, P, e = next, { workspace.NPCs, game:GetService("ReplicatedStorage").NPCs }, 1 / 0
	for Y, H in x, k, nil do
		local x, k, B = next, H:GetChildren()
		for _, H in x, k, B do
			if
				H:GetAttribute("NPCLoaded")
				and (H:GetAttribute("NPCReady"))
				and H:GetAttribute("DisplayName") == "Celestial Member"
				and (H:FindFirstChild("HumanoidRootPart"))
			then
				local dist = (y.Position - H.HumanoidRootPart.Position).Magnitude
				if dist < P then
					P, e = dist, H
				end
			end
		end
	end
	return e, P
end
CelestialDomainController =
	require(game:GetService("ReplicatedStorage").Controllers.MapServices.CelestialDomainController)
LocalPlayer = t
L = game:GetService("ReplicatedStorage")
WorldOrigin = workspace:WaitForChild("_WorldOrigin", 10)
travelFunctions = {}
PlayerSpawnsLot = {}
BypassTpLocation = {}
PlrData = game:GetService("Players").LocalPlayer.Data
localPlayerFunctions = {}
function localPlayerFunctions.IsAlive()
	local y = LocalPlayer.Character
	if not y then
		return false
	end
	local x = y:FindFirstChildOfClass("Humanoid")
	if not x then
		return false
	end
	return x.Health > 0
end
function getHRP()
	local y = LocalPlayer.Character
	if not y then
		return nil
	end
	return y:FindFirstChild("HumanoidRootPart") or (y:FindFirstChild("UpperTorso")) or (y:FindFirstChild("Torso"))
end
function travelFunctions.GetDistance(y, x)
	if not localPlayerFunctions.IsAlive() then
		return 1 / 0
	end
	if not x then
		local k = getHRP()
		if not k then
			return 1 / 0
		end
		x = k.Position
	end
	return (y - x).Magnitude
end
function travelFunctions.LoadBypassTPLocation()
	table.clear(PlayerSpawnsLot)
	table.clear(BypassTpLocation)
	local y, x = WorldOrigin:FindFirstChild("PlayerSpawns"), WorldOrigin:FindFirstChild("Locations")
	if not y or not x then
		return
	end
	for k, k in ipairs(y:GetChildren()) do
		for y, y in ipairs(k:GetChildren()) do
			if y:IsA("Model") then
				table.insert(PlayerSpawnsLot, { y.Name, y:GetModelCFrame() })
			end
		end
		k.ChildAdded:Connect(function(y)
			task.wait()
			if y:IsA("Model") then
				table.insert(PlayerSpawnsLot, { y.Name, y:GetModelCFrame() })
			end
		end)
	end
	local function y(k)
		if not k:IsA("BasePart") then
			return
		end
		BypassTpLocation[k.Name] = {}
		local P = k:FindFirstChildWhichIsA("SpecialMesh")
		local e = P and P.Scale.X or 1
		P = k.Size.X * e / 2
		for e, e in ipairs(PlayerSpawnsLot) do
			if (e[2].Position - k.Position).Magnitude <= P then
				table.insert(BypassTpLocation[k.Name], e)
			end
		end
	end
	for k, k in ipairs(x:GetChildren()) do
		y(k)
	end
	x.ChildAdded:Connect(function(x)
		task.wait(3)
		y(x)
	end)
end
function travelFunctions.GetTPLocation(y)
	local x = WorldOrigin:FindFirstChild("Locations")
	if not x then
		return nil
	end
	local k, P = 1 / 0
	for _i5, Y in ipairs(x:GetChildren()) do
		local e = BypassTpLocation[Y.Name]
		if e then
			local x = Y:FindFirstChildWhichIsA("SpecialMesh")
			local H = x and x.Scale.X or 1
			if Y.Size.X * H / 2 >= travelFunctions.GetDistance(y, Y.Position) then
				for _i6, Y in ipairs(e) do
					local x = travelFunctions.GetDistance(y, Y[2].Position)
					if x < k then
						k, P = x, Y[1]
					end
				end
			end
		end
	end
	return P
end
function travelFunctions.TweenBypass(y, x)
	x = x or 0
	if x >= 5 then
		return
	end
	local k, P = pcall(function()
		if not y then
			return
		end
		if not next(BypassTpLocation) then
			travelFunctions.LoadBypassTPLocation()
		end
		local e = LocalPlayer.Character
		if not e then
			return
		end
		if not getHRP() then
			return
		end
		local Y = {}
		for H, H in pairs(BypassTpLocation) do
			for B, B in ipairs(H) do
				if not table.find(Y, B[2]) then
					table.insert(Y, B[2])
				end
			end
		end
		if #Y == 0 then
			return
		end
		table.sort(Y, function(H, B)
			return travelFunctions.GetDistance(H.Position, y.Position)
				< travelFunctions.GetDistance(B.Position, y.Position)
		end)
		local H = e:FindFirstChild("LastSpawnPoint")
		if H then
			H.Disabled = true
		end
		task.wait()
		for _i7, Z in ipairs(Y) do
			local B = travelFunctions.GetTPLocation(Z.Position)
			if B then
				local Y = travelFunctions.GetDistance(Z.Position, y.Position)
				if
					travelFunctions.GetDistance(y.Position) > Y + 500
					and travelFunctions.GetDistance(Z.Position) >= 1000
				then
					CommF:InvokeServer("SetLastSpawnPoint", B)
					if PlrData.LastSpawnPoint.Value == B then
						e.Humanoid.Health = 0
						repeat
							task.wait()
						until localPlayerFunctions.IsAlive()
						if H then
							H.Disabled = false
						end
						travelFunctions.TweenBypass(y, x + 1)
						return true
					end
				end
			end
		end
		if H then
			H.Disabled = false
		end
	end)
	if not k then
		warn("[TweenBypass ERROR]:", P)
	end
	return false
end
function ShouldResetTeleportSmart(y)
	if not Settings["Reset Teleport"] then
		return false
	end
	if G or ReadyToDodge then
		return false
	end
	local x = getHRP()
	if not x then
		return false
	end
	local k, P = N(y.Position), N(x.Position)
	if not k then
		return true
	end
	if P and k and P.Name == k.Name then
		return false
	end
	return true
end
task.spawn(function()
	travelFunctions.LoadBypassTPLocation()
end)
BypassTp = travelFunctions
local function y(x)
	if x:FindFirstChild("FloatForce") then
		return
	end
	local k = Instance.new("BodyVelocity")
	k.Name = "FloatForce"
	k.Velocity = Vector3.new(0.0, 0.0, 0.0)
	k.MaxForce = Vector3.new(100000, 100000, 100000)
	k.P = 10000
	k.Parent = x
end
local x, k, P, e, Y =
	game:GetService("RunService"), { LastTP = 0, LastCF = nil, ActiveConnection = nil, LastCall = 0 }, 18, 120, 40
local function H()
	local B = getgenv().CharSpeed
	if not B then
		B = { cap = 1000, nextRaise = 0 }
		getgenv().CharSpeed = B
	end
	return B
end
local function B(Z, C, J, F)
	if not Z or typeof(C) ~= "CFrame" then
		return
	end
	local q = t.Character
	local c = q and (q:FindFirstChildOfClass("Humanoid"))
	if not q or Z.Parent ~= q or not c or c.Health <= 0 then
		return
	end
	if tick() - k.LastTP < 1 and C == k.LastCF then
		return
	end
	TweenManager.CancelTweenOnly()
	if k.ActiveConnection and coroutine.status(k.ActiveConnection) == "suspended" then
		pcall(coroutine.close, k.ActiveConnection)
	end
	J = math.max(tonumber(J) or 350, 1)
	F = tonumber(F) or 2.5
	k.LastTP = tick()
	k.LastCF = C
	local c, D = false
	local r = {}
	local function n()
		if k.ActiveConnection == D then
			k.ActiveConnection = nil
		end
		if TweenManager.currentTween == r then
			TweenManager.currentTween = nil
			TweenManager.currentPart = nil
			TweenManager.currentGoal = nil
			TweenManager.TweenRunning = false
		end
		if getgenv().Tween == r then
			getgenv().Tween = nil
		end
	end
	r.Pause = function(u)
		c = true
		if D and coroutine.status(D) == "suspended" then
			pcall(coroutine.close, D)
		end
	end
	r.Cancel = function(u)
		u:Pause()
		n()
	end
	r.Destroy = function(u)
		u:Cancel()
	end
	D = coroutine.create(function()
		local u, W = Z.Position, C.Position
		local O, z, U, h, p, w = (W - u).Magnitude, 1 / 0, (tick()), true
		while not c do
			local M = t.Character
			local j = M and (M:FindFirstChildOfClass("Humanoid"))
			if M ~= q or Z.Parent ~= M or not j or j.Health <= 0 or Z.Anchored or O <= F then
				break
			end
			local q, v0, T0 = x.Heartbeat:Wait(), H(), Z.Position
			M = (W - T0).Magnitude
			if M < z - 5 then
				z, U = M, (tick())
			else
				h = (function() if tick() - U > 2.5 then return false else return h end end)()
			end
			if h and p and w and M > w + Y then
				v0.cap = math.max(v0.cap * 0.7, e)
				v0.nextRaise = tick() + 3
				u = T0
			else
				u = (function() if h and p and (T0 - p).Magnitude > Y then return T0 else return u end end)()
			end
			j = W - u
			local e, Y = j.Magnitude, math.min(math.min(J, v0.cap) * q, P)
			if e > Y and tick() >= v0.nextRaise then
				v0.cap = math.min(v0.cap * 1.08, J)
				v0.nextRaise = tick() + 1.5
			end
			u = (function() if e <= Y or e <= 0.05 then return W else return u + j / e * Y end end)()
			O = (W - u).Magnitude
			I()
			getgenv().noclip = true
			Z.CFrame = CFrame.new(u)
			Z.AssemblyLinearVelocity = Vector3.new(0.0, 0.0, 0.0)
			Z.AssemblyAngularVelocity = Vector3.new(0.0, 0.0, 0.0)
			p, w = u, M
		end
		if not c and Z.Parent == t.Character and (W - Z.Position).Magnitude <= F then
			Z.CFrame = C
			Z.AssemblyLinearVelocity = Vector3.new(0.0, 0.0, 0.0)
			Z.AssemblyAngularVelocity = Vector3.new(0.0, 0.0, 0.0)
		end
		n()
	end)
	k.ActiveConnection = D
	TweenManager.currentTween = r
	TweenManager.currentPart = Z
	TweenManager.currentGoal = C
	TweenManager.TweenRunning = true
	getgenv().Tween = r
	if not coroutine.resume(D) then
		r:Cancel()
		return
	end
	return r
end

-- ===== SEA1 GATE: Sky2 <-> Sky3 | Xoáy Nước <-> Under City =====
do
	local Sea1Gate = {}
	getgenv().Sea1Gate = Sea1Gate
	local Sea2Gate = {}
	getgenv().Sea2Gate = Sea2Gate
	local CFG = {
		SKY2_POS = Vector3.new(-4210, 1092, -374),
		SKY_START_POS = Vector3.new(-6022, 5485, 2222),
		SKY_ENTRANCE_POS = Vector3.new(-4166.60986328125, 1093.697998046875, -347.16226196289062),
		UNDER_WAIT_POS = Vector3.new(4047, 10, -1816),
		UNDER_ENTRANCE_POS = Vector3.new(61163.8515625, 11.680007934570312, 1819.7840576171875),
		XOAY_WAIT_POS = Vector3.new(61170, 10, 1955),
		XOAY_ENTRANCE_POS = Vector3.new(3864.68798828125, 6.73699951171875, -1926.2139892578125),
		SKY3_Y = 4000,
		UNDER_X = 40000,
		CLICK_INTERVAL = 0.5,
	}
	local st = { lastClick = 0, arrivedAt = nil, lastEntrance = 0 }

	local function zoneOf(pos)
		if pos.X > CFG.UNDER_X then
			return "Under"
		end
		if pos.Y > CFG.SKY3_Y then
			return "Sky3"
		end
		return "Main"
	end

	local function flyTo(H, pos)
		B(H, CFrame.new(pos), tonumber(Settings["Speed Tween "]) or 300, 8)
	end

	local CLICK_UDIM = UDim2.new(0.15, 0, 0.15, 0)
	local function doClick()
		local vim = game:GetService("VirtualInputManager")
		local vp = workspace.CurrentCamera.ViewportSize
		local x = vp.X * CLICK_UDIM.X.Scale + CLICK_UDIM.X.Offset
		local y = vp.Y * CLICK_UDIM.Y.Scale + CLICK_UDIM.Y.Offset
		vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
		vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
	end

	-- bay tới điểm chờ -> delay -> requestEntrance (có throttle, tự lặp lại nếu chưa qua được)
	local function gate(H, waitPos, entrancePos, delay, after)
		if tick() < (st.cool or 0) then
			return false
		end
		if (H.Position - waitPos).Magnitude > 15 then
			st.arrivedAt = nil
			flyTo(H, waitPos)
			return true
		end
		local now = tick()
		if not st.arrivedAt then
			st.arrivedAt = now
			return true
		end
		if now - st.arrivedAt < delay or now - st.lastEntrance < 1.5 then
			return true
		end
		if not st.attemptStart or now - st.attemptStart > 60 then
			st.attemptStart, st.attempts = now, 0
		end
		st.attempts = st.attempts + 1
		if st.attempts > 5 then
			st.cool, st.arrivedAt, st.attemptStart = now + 30, nil, nil
			return false
		end
		st.lastEntrance = now
		I()
		pcall(function()
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", entrancePos)
		end)
		task.wait(0.6)
		if after then
			pcall(after)
		end
		return true
	end

	-- Main -> Sky3: bay tới Sky2, cầm melee, click liên tục tại UDim2(0.15,0.15) tới khi Y > SKY3_Y
	local function startClickLoop()
		if st.clicking then
			return
		end
		st.clicking = true
		task.spawn(function()
			local lastEquip = 0
			while tick() - (st.climbTick or 0) < 0.6 do
				local hrp = getHRP()
				if not hrp or hrp.Position.Y > CFG.SKY3_Y then
					break
				end
				if tick() - lastEquip >= 0.5 then
					lastEquip = tick()
					local name = NameWeapon and NameWeapon("Melee")
					if name and equiptool then
						equiptool(name)
					end
				end
				doClick()
				task.wait()
			end
			st.clicking = false
		end)
	end

	local function climbSky3(H)
		local d = (H.Position - CFG.SKY2_POS).Magnitude
		if d > 15 then
			flyTo(H, CFG.SKY2_POS)
		end
		if d < 60 then
			st.climbTick = tick()
			startClickLoop()
		end
		return true
	end

	-- return true = tick này đã bị cổng xử lý, toTarget phải return
	function Sea1Gate.Step(H, targetPos)
		local pz, tz = zoneOf(H.Position), zoneOf(targetPos)
		if pz == tz then
			st.arrivedAt = nil
			return false
		end
		getgenv().noclip = true
		if pz == "Under" then
			-- Cặp 2: Under City -> Xoáy Nước
			return gate(H, CFG.XOAY_WAIT_POS, CFG.XOAY_ENTRANCE_POS, 0.6)
		elseif pz == "Sky3" then
			-- Cặp 1: Sky3 -> Sky2
			return gate(H, CFG.SKY_START_POS, CFG.SKY_ENTRANCE_POS, 0.7, function()
				local hrp = getHRP()
				if hrp and hrp.Position.Y < CFG.SKY3_Y then
					hrp.CFrame = hrp.CFrame + Vector3.new(0, 30, 0)
				end
			end)
		elseif tz == "Sky3" then
			-- Cặp 1: Sky (1/2) -> Sky3
			return climbSky3(H)
		elseif tz == "Under" then
			-- Cặp 2: Xoáy Nước -> Under City
			return gate(H, CFG.UNDER_WAIT_POS, CFG.UNDER_ENTRANCE_POS, 0.6)
		end
		return false
	end

	-- ===== SEA 2: cặp 1 (Flamingo Mansion <-> Flamingo Room), cặp 2 (Cursed Ship <-> Door Ship) =====
	local C2 = {
		MANSION_WAIT = Vector3.new(-287, 328, 591),
		MANSION_ENTRANCE = Vector3.new(-286.9859619140625, 306.13739013671875, 597.8905029296875),
		ROOM_WAIT = Vector3.new(2285, 42, 911),
		ROOM_ENTRANCE = Vector3.new(2284.9091796875, 15.537796020507812, 905.4727783203125),
		MANSION_R = 900,
		MANSION_MIN_Y = 200,
		ROOM_R = 600,
		DOOR_WAIT = Vector3.new(-6498, 106, -119),
		SHIP_ENTRANCE = Vector3.new(923.2130126953125, 126.97599792480469, 32852.83203125),
		SHIP_WAIT = Vector3.new(923, 125, 32853),
		DOOR_ENTRANCE = Vector3.new(-6508.55810546875, 89.035003662109375, -132.83999633789062),
		SHIP_Z = 20000,
	}

	local SHIP_FLAG = nil -- nếu biết tên cờ unlock của Cursed Ship trong GetUnlockables thì điền vào đây

	local function horiz(a, b)
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end

	local function flamZone(pos)
		if pos.Y > C2.MANSION_MIN_Y and horiz(pos, C2.MANSION_WAIT) < C2.MANSION_R then
			return "Mansion"
		end
		if horiz(pos, C2.ROOM_WAIT) < C2.ROOM_R then
			return "Room"
		end
		return nil
	end

	local function lift(cond, dy)
		return function()
			local hrp = getHRP()
			if hrp and cond(hrp.Position) then
				hrp.CFrame = hrp.CFrame + Vector3.new(0, dy, 0)
			end
		end
	end

	-- return true = tick này đã bị cổng xử lý, toTarget phải return
	function Sea2Gate.Step(H, targetPos)
		local pos = H.Position
		local pShip, tShip = pos.Z > C2.SHIP_Z, targetPos.Z > C2.SHIP_Z

		-- Cặp 2: Cursed Ship <-> Door Ship
		if pShip ~= tShip then
			if SHIP_FLAG and not getgenv().IsUnlocked(SHIP_FLAG) then
				return false
			end
			getgenv().noclip = true
			if tShip then
				return gate(H, C2.DOOR_WAIT, C2.SHIP_ENTRANCE, 0.6, lift(function(p)
					return p.Z > C2.SHIP_Z
				end, 60))
			end
			return gate(H, C2.SHIP_WAIT, C2.DOOR_ENTRANCE, 0.6, lift(function(p)
				return p.Z < C2.SHIP_Z
			end, 30))
		end
		if pShip then
			st.arrivedAt = nil
			return false
		end

		-- Cặp 1: Flamingo Mansion <-> Flamingo Room (chỉ khi đã unlock Flamingo, giữ nguyên check cũ)
		if not getgenv().IsUnlocked("FlamingoAccess") then
			return false
		end
		local tz = flamZone(targetPos)
		if tz then
			local dM = (pos - C2.MANSION_WAIT).Magnitude
			local dR = (pos - C2.ROOM_WAIT).Magnitude
			if tz == "Mansion" and dR < dM then
				getgenv().noclip = true
				return gate(H, C2.ROOM_WAIT, C2.MANSION_ENTRANCE, 0.6, lift(function(p)
					return flamZone(p) == "Mansion"
				end, 30))
			elseif tz == "Room" and dM < dR then
				getgenv().noclip = true
				return gate(H, C2.MANSION_WAIT, C2.ROOM_ENTRANCE, 0.6, lift(function(p)
					return flamZone(p) == "Room"
				end, 30))
			end
		end
		st.arrivedAt = nil
		return false
	end
end

-- ===== SEA 3 v2: Hydra / Castle on the Sea / Mansion / Tiki (Castle là trung tâm) =====
do
	local Sea3Gate = {}
	getgenv().Sea3Gate = Sea3Gate
	local V3 = Vector3.new

	-- mỗi hop = 1 cặp cổng: bay tới `fly` -> chờ 0.6 -> (requestEntrance | nhảy) -> chờ 0.6 -> Y+100
	local HOP = {
		["Castle>Hydra"] = { to = "Hydra", fly = V3(-5027.0302734375, 330, -3206.70361328125), ent = V3(5662, 1013, -338), need = "indra" },
		["Hydra>Castle"] = { to = "Castle", fly = V3(5659, 1030, -334), ent = V3(-5021, 314, -3194), need = "indra" },
		["Mansion>Castle"] = { to = "Castle", fly = V3(-12463.6025390625, 398, -7566.0830078125), ent = V3(-5055, 314, -3179), need = "indra" },
		["Castle>Mansion"] = { to = "Mansion", fly = V3(-5060.41162109375, 330, -3193.224853515625), ent = V3(-12465, 374, -7554), need = "indra" },
		["Tiki>Castle"] = { to = "Castle", fly = V3(-16800, 59, 291), jump = "Castle", need = "tiki" },
		["Castle>Tiki"] = { to = "Tiki", fly = V3(-5098, 316, -3179), jump = "Tiki", need = "tiki" },
		-- tuyến tàu ngầm: Tiki -> Submerged Island (điểm bay tới lấy từ khối tele cũ của script)
		["Tiki>Submerged"] = { to = "Submerged", fly = V3(-16269.4082, 23.9799957, 1371.66235), sub = true, need = "tiki" },
	}
	local LIFT = 100

	-- điểm đại diện từng đảo (xác định player "gần" đảo nào)
	local REFS = {
		Hydra = { V3(3399, 72, 1572), V3(5245, 602, 251), V3(5288, 1011, 392), V3(5661, 1013, -334), V3(5659, 1030, -334) },
		Castle = { V3(-5500, 314, -2855), V3(-5055, 314, -3179), V3(-5027, 318, -3206), V3(-5060, 330, -3193), V3(-5098, 316, -3179) },
		Mansion = {
			V3(-12463, 375, -7549), V3(-12548, 337, -7481), V3(-12463.6, 398, -7566),
			V3(-12538, 339, -7817), -- Turtle Mansion
			V3(-12008, 339, -9179), -- Turtle Center
			V3(-10164, 340, -8321), -- Turtle Entrance
			V3(-12857, 853, -10715), -- Turtle Mountain
		},
		Tiki = { V3(-16204, 9, 479), V3(-16456, 530, 436), V3(-16800, 59, 291) },
	}
	local function minDist(pos, refs)
		local m = math.huge
		for _, r in ipairs(refs) do
			local d = (pos - r).Magnitude
			if d < m then
				m = d
			end
		end
		return m
	end

	local function nearestHub(pos)
		local best, bd
		for name, refs in pairs(REFS) do
			local d = minDist(pos, refs)
			if not bd or d < bd then
				best, bd = name, d
			end
		end
		return best, bd
	end

	-- đảo `name` có dùng được làm đích trung gian không (Castle luôn dùng được)
	local function hubOpen(name)
		if name == "Castle" then
			return true
		end
		local need = HOP["Castle>" .. name].need
		if need == "indra" then
			return getgenv().IsUnlocked("DefeatedIndraTrueForm")
		end
		if need == "tiki" then
			return getgenv().IsTikiBossKilled()
		end
		return true
	end

	-- đảo gần nhất trong các đảo đang mở (đích gần Tiki mà Tiki đóng -> lấy đảo gần nhất còn lại, thường là Castle)
	local function nearestOpenHub(pos)
		local best, bd
		for name, refs in pairs(REFS) do
			if hubOpen(name) then
				local d = minDist(pos, refs)
				if not bd or d < bd then
					best, bd = name, d
				end
			end
		end
		return best
	end

	-- các đảo đi bằng tàu ngầm (npc ở Submerged Island): tên dùng cho InitiateTeleport + vị trí đại diện
	local SUB_ISLANDS = {
		["Turtle Mountain"] = V3(-9537, 7, -8348),
		["Hydra Town"] = V3(3251, 5, 2431),
		["Chocolate Land"] = V3(-155, 7, -11938),
		["Sea Castle"] = V3(-6071, 16, -2155),
		["Haunted Castle"] = V3(-9517, 20, 4565),
		["Port"] = V3(6, 10, 5397),
		["Peanut Land"] = V3(-2041, 4, -9826),
		["Great Tree"] = V3(2041, 21, -6525),
		["Ice Cream Land"] = V3(-1007, 7, -10745),
		["Cake Land"] = V3(-1989, 9, -11411),
	}

	-- gần nhất trong (các đảo tàu ngầm + các đảo cổng đang mở); trả về tên đảo tàu ngầm nếu nó thắng
	local function nearestNode(pos, onlyOpen)
		local best, bd
		for name, p in pairs(SUB_ISLANDS) do
			local d = (pos - p).Magnitude
			if not bd or d < bd then
				best, bd = name, d
			end
		end
		for name, refs in pairs(REFS) do
			if not onlyOpen or hubOpen(name) then
				local d = minDist(pos, refs)
				if not bd or d < bd then
					best, bd = name, d
				end
			end
		end
		return best
	end

	-- dùng cho cả Sea3Gate.Step và khối Submerged trong toTarget
	getgenv().SubmarineDest = function(pos)
		if not Settings["Use Submarine Teleport"] then
			return nil
		end
		if not getgenv().IsTikiBossKilled() then
			return nil -- cổng Tiki đóng thì không đi tàu ngầm được
		end
		local best = nearestNode(pos, true)
		if SUB_ISLANDS[best] then
			return best
		end
		return nil
	end

	-- Castle làm trung tâm: A -> Castle -> B
	local function route(ph, dh)
		local hops = {}
		if ph ~= "Castle" then
			hops[#hops + 1] = ph .. ">Castle"
		end
		if dh ~= "Castle" then
			hops[#hops + 1] = "Castle>" .. dh
		end
		return hops
	end

	local running, cancelled, cool, fails = false, false, 0, 0

	local function dbg(...)
		if getgenv().DebugSea3 then
			print("[Sea3]", ...)
		end
	end
	local lastWhy = 0
	local function why(msg)
		if getgenv().DebugSea3 and tick() - lastWhy > 3 then
			lastWhy = tick()
			print("[Sea3] bỏ qua cổng:", msg)
		end
	end

	-- watchdog của script sẽ CancelCurrent (xoá FloatForce, bật CanCollide) nếu toTarget
	-- không được gọi trong 2s. Vì Sea3 chạy blocking nên phải tự làm mới LastCall.
	local function alive()
		k.LastCall = tick()
		getgenv().noclip = true
		I()
	end

	local function hold(t)
		local t0 = tick()
		while tick() - t0 < t do
			if cancelled then
				return
			end
			alive()
			task.wait(0.1)
		end
	end

	local function flyTo(pos, radius, timeout)
		radius = radius or 15
		local t0 = tick()
		while tick() - t0 < (timeout or 90) do
			if cancelled then
				return false
			end
			local hrp = getHRP()
			if not hrp then
				return false
			end
			if (hrp.Position - pos).Magnitude < radius then
				return true
			end
			alive()
			B(hrp, CFrame.new(pos), tonumber(Settings["Speed Tween "]) or 300, 8)
			task.wait(0.15)
		end
		dbg("flyTo timeout/huỷ", pos)
		return false
	end

	local function doJump()
		local ch = game:GetService("Players").LocalPlayer.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end
		alive()
		hum.Jump = true
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end)
		local vim = game:GetService("VirtualInputManager")
		vim:SendKeyEvent(true, "Space", false, game)
		task.wait(0.1)
		vim:SendKeyEvent(false, "Space", false, game)
	end

	-- đã gần thì thôi, chưa gần thì nhảy lặp lại ("gần" = đảo gần nhất là `name`)
	local function jumpUntilNear(name, timeout)
		local t0 = tick()
		while tick() - t0 < (timeout or 25) do
			if cancelled then
				return false
			end
			local hrp = getHRP()
			if not hrp then
				return false
			end
			if nearestHub(hrp.Position) == name then
				dbg("đã gần", name, "sau", math.floor((tick() - t0) * 10) / 10, "s")
				return true
			end
			dbg("chưa gần", name, "(đang gần", nearestHub(hrp.Position) .. ") -> nhảy")
			doJump()
			hold(0.6)
		end
		dbg("nhảy timeout, vẫn chưa tới", name)
		return false
	end

	local function runHop(h)
		dbg("hop ->", h.to, "bay tới", h.fly)
		if not flyTo(h.fly) then
			return false
		end
		hold(0.6)
		if h.sub then
			local b0 = getHRP()
			b0 = b0 and b0.Position
			pcall(function()
				game:GetService("ReplicatedStorage").Modules.Net
					:FindFirstChild("RF/SubmarineWorkerSpeak")
					:InvokeServer("TravelToSubmergedIsland")
			end)
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetLastSpawnPoint", "SubmergedIsland")
			end)
			hold(0.6)
			local c0 = getHRP()
			local moved = c0 and b0 and (c0.Position - b0).Magnitude > 500
			dbg("TravelToSubmergedIsland dịch chuyển:", moved)
			return moved and true or false
		end
		if h.ent then
			local before = getHRP()
			before = before and before.Position
			local moved = false
			for attempt = 1, 3 do
				I()
				local ok, res = pcall(function()
					return game.ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", h.ent)
				end)
				dbg("requestEntrance lần", attempt, h.ent, "ok=", ok, "res=", typeof(res), tostring(res))
				hold(0.6)
				local cur = getHRP()
				if cur and before and (cur.Position - before).Magnitude > 500 then
					moved = true
					break
				end
				dbg("chưa bị dịch chuyển, vị trí hiện tại", cur and cur.Position)
			end
			if not moved then
				dbg("requestEntrance KHÔNG dịch chuyển sau 3 lần ->", h.to)
				return false
			end
		else
			if not jumpUntilNear(h.jump) then
				return false
			end
			hold(0.6)
		end
		local hrp = getHRP()
		if not hrp then
			return false
		end
		hrp.CFrame = hrp.CFrame + Vector3.new(0, LIFT, 0)
		local hub = nearestHub(hrp.Position)
		dbg("xong hop, đang ở", hub, "mong đợi", h.to, hrp.Position)
		return hub == h.to
	end

	function Sea3Gate.Cancel()
		cancelled = true
	end

	-- return true = cổng đã xử lý (hoặc đang bận), toTarget phải return
	function Sea3Gate.Step(H, targetPos)
		if running then
			return true
		end
		if tick() < cool then
			return false
		end
		if (targetPos - Vector3.new(28282.5703125, 14896.8505859375, 105.1042709350586)).Magnitude <= 3000 then
			return false -- đích là Temple of Time: khối vào đền lo, không dùng cổng/tàu ngầm
		end
		local pos = H.Position
		local hops
		local island = getgenv().SubmarineDest(targetPos)
		if island then
			-- đích gần đảo đi tàu ngầm: tới Submerged bằng logic trung gian, rồi khối Submerged trong toTarget lo phần npc
			if nearestNode(pos, false) == island then
				why("player và đích cùng gần " .. island)
				return false
			end
			local ph = nearestHub(pos)
			hops = {}
			if ph ~= "Tiki" then
				if ph ~= "Castle" then
					hops[#hops + 1] = ph .. ">Castle"
				end
				hops[#hops + 1] = "Castle>Tiki"
			end
			hops[#hops + 1] = "Tiki>Submerged"
			dbg("tàu ngầm ->", island, "route", ph, table.concat(hops, " | "))
		else
			local dh = nearestOpenHub(targetPos) -- đích gần đảo (đang mở) nào
			local ph = nearestHub(pos) -- player gần đảo nào
			if getgenv().DebugSea3 and nearestHub(targetPos) ~= dh then
				dbg("đích gần", nearestHub(targetPos), "nhưng cổng đang đóng -> dùng", dh)
			end
			if ph == dh then
				why("player và đích cùng gần đảo " .. ph)
				return false
			end
			hops = route(ph, dh)
			dbg("route", ph, "->", dh, table.concat(hops, " | "))
		end
		-- check unlock: chỉ cần 1 hop còn đóng là bỏ cả chuỗi và bay thẳng
		for _, key in ipairs(hops) do
			local need = HOP[key].need
			if need == "indra" and not getgenv().IsUnlocked("DefeatedIndraTrueForm") then
				why("Indra chưa mở (" .. key .. ")")
				return false
			end
			if need == "tiki" and not getgenv().IsTikiBossKilled() then
				why("boss Tiki chưa mở (" .. key .. "), raw=" .. tostring(getgenv().TikiBossRaw))
				return false
			end
		end

		running, cancelled = true, false
		getgenv().noclip = true
		local allOk = true
		for _, key in ipairs(hops) do
			local ok, res = pcall(runHop, HOP[key])
			if not (ok and res) then
				allOk = false
				break
			end
		end
		running = false

		dbg("kết quả chuỗi:", allOk)
		if allOk then
			fails = 0
		else
			fails = fails + 1
			if fails >= 2 then
				fails = 0
				cool = tick() + 30 -- fail 2 lần liên tiếp: nghỉ 30s để toTarget bay bình thường
			end
		end
		return true
	end
end

-- ===== CLICK VÀO TOẠ ĐỘ WORLD (phá tree Tyrant bằng Skull Guitar, thay cho SpamGunSkullGuitar bị game fix) =====
do
	local st = { pos = nil, tick = 0, running = false }

	-- đổi toạ độ world của tree -> toạ độ trên màn hình; nếu tree ngoài màn hình thì quay camera về phía tree
	local function screenOf(pos)
		local cam = workspace.CurrentCamera
		local v = cam:WorldToViewportPoint(pos)
		local vp = cam.ViewportSize
		if v.Z <= 0 or v.X < 0 or v.Y < 0 or v.X > vp.X or v.Y > vp.Y then
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pos)
			v = cam:WorldToViewportPoint(pos)
		end
		local x = math.clamp(v.X, 1, vp.X - 1)
		local y = math.clamp(v.Y, 1, vp.Y - 1)
		if getgenv().ClickUseInset then
			y = y + game:GetService("GuiService"):GetGuiInset().Y
		end
		return x, y
	end

	-- gọi mỗi tick khi đang đứng gần tree: click liên tục (giống click lên Sky3) vào vị trí của tree trên màn hình
	getgenv().ClickWorldPos = function(pos)
		st.pos, st.tick = pos, tick()
		if st.running then
			return
		end
		st.running = true
		task.spawn(function()
			local vim = game:GetService("VirtualInputManager")
			while tick() - st.tick < 0.6 do
				local x, y = screenOf(st.pos)
				if getgenv().DebugTreeClick then
					print("[TreeClick]", math.floor(x), math.floor(y))
				end
				vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
				vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
				task.wait()
			end
			st.running = false
		end)
	end
end

-- ===== VÀO TEMPLE OF TIME (game fix vào từ xa: phải bay tới npc rồi mới chạy code vào đền) =====
do
	local NPC = Vector3.new(3033, 2281, -7324)
	local running = false

	local function alive()
		k.LastCall = tick() -- chống watchdog CancelCurrent khi chạy blocking
		getgenv().noclip = true
		I()
	end

	local function hold(t)
		local t0 = tick()
		while tick() - t0 < t do
			alive()
			task.wait(0.1)
		end
	end

	local function dbg(...)
		if getgenv().DebugTemple then
			print("[Temple]", ...)
		end
	end

	-- entry = toạ độ vào đền (Temple Clock) lấy từ bảng entrance trong toTarget
	getgenv().EnterTempleOfTime = function(entry)
		if running then
			return
		end
		running = true
		pcall(function()
			-- 1) fly tới npc
			local t0, arrived = tick(), false
			while tick() - t0 < 120 do
				local hrp = getHRP()
				if not hrp then
					return
				end
				if (hrp.Position - NPC).Magnitude < 15 then
					arrived = true
					break
				end
				alive()
				B(hrp, CFrame.new(NPC), tonumber(Settings["Speed Tween "]) or 300, 8)
				task.wait(0.15)
			end
			if not arrived then
				dbg("không bay tới được npc")
				return
			end
			-- 2) load map đền (mượn model từ MapStash) -> delay 0.6 -> RaceV4Progress Teleport -> delay 0.6
			BorrowTempleOfTime()
			hold(0.6)
			local inside = false
			for attempt = 1, 3 do
				BorrowTempleOfTime() -- no-op nếu model đã được mượn
				I()
				local ok, res = pcall(function()
					return game.ReplicatedStorage.Remotes.CommF_:InvokeServer("RaceV4Progress", "Teleport")
				end)
				dbg("RaceV4Progress Teleport lần", attempt, "ok=", ok, "res=", typeof(res), tostring(res))
				hold(0.6)
				local cur = getHRP()
				if cur and (cur.Position - entry).Magnitude < 3000 then
					inside = true
					break
				end
			end
			if not inside then
				dbg("RaceV4Progress Teleport không đưa được vào đền")
				return
			end
			-- 3) Y + 30 -> đích (toTarget các lượt sau bay tiếp)
			local hrp = getHRP()
			if hrp then
				hrp.CFrame = hrp.CFrame + Vector3.new(0, 30, 0)
			end
			dbg("đã vào đền")
		end)
		running = false
	end
end

-- ===== CHECK UNLOCK LIVE (GetUnlockables) =====
do
	local cache, last = {}, {}
	getgenv().IsUnlocked = function(flag)
		if cache[flag] then
			return true
		end
		if tick() - (last[flag] or 0) < 10 then
			return false
		end
		last[flag] = tick()
		local ok, res = pcall(function()
			return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetUnlockables")
		end)
		if getgenv().DebugUnlock then
			print("[Unlock]", flag, ok, typeof(res), type(res) == "table" and tostring(res[flag]) or "-")
		end
		if ok and type(res) == "table" and res[flag] then
			cache[flag] = true
		end
		return cache[flag] == true
	end
end

-- ===== CHECK ĐÃ ĐÁNH BOSS TIKI (mở SubmarineWorkerSpeak) =====
do
	local cache, lastAsk = false, 0
	getgenv().IsTikiBossKilled = function()
		if cache then
			return true
		end
		if tick() - lastAsk < 5 then
			return false
		end
		lastAsk = tick()
		local ok, res = pcall(function()
			local ev = game:GetService("ReplicatedStorage").Modules.Net:FindFirstChild("RF/SubmarineWorkerSpeak")
			return ev and ev:InvokeServer("AskKilledTikiBoss")
		end)
		getgenv().TikiBossRaw = res -- giá trị server trả về, dùng để kiểm tra
		if getgenv().DebugTikiBoss then
			print("[TikiBoss]", ok, typeof(res), tostring(res))
		end
		if ok and res == true then
			cache = true
		end
		return cache
	end
end

function toTarget(P, e)
	LPH_ATTRIBUTES(VM(NONE))
	if typeof(P) ~= "CFrame" then
		return
	end
	local Y = t.Character
	if not Y or not Y:FindFirstChild("HumanoidRootPart") then
		return
	end
	local H, Z = Y.HumanoidRootPart, Y:FindFirstChildOfClass("Humanoid")
	if not Z then
		return
	end
	k.LastCall = tick()
	if Z and Z.Sit then
		TweenManager.CancelCurrent()
		task.wait(0.1)
		getgenv().noclip = false
		d:SendKeyEvent(true, "Space", false, game)
		task.wait()
		d:SendKeyEvent(false, "Space", false, game)
		task.wait(0.1)
		if H:FindFirstChild("EffectsSY") then
			H.EffectsSY:Destroy()
		end
		Z.Jump = true
		task.wait(0.1)
		H.CFrame = H.CFrame * CFrame.new(0, 10, 0)
		return
	end
	if not H:FindFirstChild("FloatForce") then
		y(H)
	end
	Y = (P.Position - H.Position).Magnitude
	if Settings["Teleport Y"] then
		local d, y = Settings["% Health Player"] or 40, Z.Health / Z.MaxHealth
		local C = d / 100
		if y < C then
			G = true
		else
			d = Z.Health / Z.MaxHealth
			if d > 0.8 then
				G = false
			end
		end
	end
	if Y < (e and 8 or 150) and not G and not ReadyToDodge then
		TweenManager.CancelTweenOnly()
		I()
		H.CFrame = P
		return
	end
	if game.PlaceId ~= 122478697296975 then
		e = CFrame.new(28609.392578125, 14896.533203125, 106.4216537475586)
		if
			game.PlaceId == getgenv().CheckPlaceId
			and (P.Position - e.Position).Magnitude > 3000
			and (e.Position - H.Position).Magnitude <= 3000
		then
			B(H, e, 400, 8)
			if (e.Position - H.Position).Magnitude < 8 then
				game:GetService("ReplicatedStorage")
					:WaitForChild("Remotes")
					:WaitForChild("CommF_")
					:InvokeServer("RaceV4Progress", "Check")
				game:GetService("ReplicatedStorage")
					:WaitForChild("Remotes")
					:WaitForChild("CommF_")
					:InvokeServer("RaceV4Progress", "TeleportBack")
				TweenManager.CancelCurrent()
			end
			return
		end
		Z = Vector3.new(11538.599609375, -2154.7021484375, 9827.3125)
		if
			game.PlaceId == getgenv().CheckPlaceId
			and (P.Position - Z).Magnitude <= 3000
			and (Z - H.Position).Magnitude > 3000
			and getgenv().IsTikiBossKilled()
		then
			local d = CFrame.new(
				-16269.4082,
				23.9799957,
				1371.66235,
				-0.999388933,
				0,
				-0.0349550731,
				0,
				1,
				0,
				0.0349550731,
				0,
				-0.999388933
			)
			B(H, d, 350, 8)
			if (d.Position - H.Position).Magnitude < 8 then
				game:GetService("ReplicatedStorage").Modules.Net
					:FindFirstChild("RF/SubmarineWorkerSpeak")
					:InvokeServer(unpack({ [1] = "TravelToSubmergedIsland" }))
				game:GetService("ReplicatedStorage").Remotes.CommF_
					:InvokeServer(unpack({ [1] = "SetLastSpawnPoint", [2] = "SubmergedIsland" }))
				TweenManager.CancelCurrent()
			end
			return
		end
		if
			game.PlaceId == getgenv().CheckPlaceId
			and (P.Position - Z).Magnitude > 3000
			and (Z - H.Position).Magnitude <= 3000
		then
			local d = CFrame.new(
				11427.9189,
				-2156.36401,
				9726.24023,
				-0.929097056,
				-7.17796156E-34,
				0.369835705,
				-7.17796156E-34,
				1,
				1.37611875E-34,
				-0.369835705,
				-1.37611875E-34,
				-0.929097056
			)
			B(H, d, 350, 8)
			if (d.Position - H.Position).Magnitude < 8 then
				local subIsland = getgenv().SubmarineDest(P.Position)
				if subIsland then
					task.wait(0.6)
				end
				game:GetService("ReplicatedStorage").Modules.Net
					:FindFirstChild("RF/SubmarineTransportation")
					:InvokeServer(unpack({ [1] = "GetAvailableLocations" }))
				game:GetService("ReplicatedStorage").Modules.Net
					:FindFirstChild("RF/SubmarineTransportation")
					:InvokeServer(unpack({ [1] = "InitiateTeleport", [2] = subIsland or "Tiki Outpost" }))
				if subIsland then
					task.wait(0.6)
				end
				TweenManager.CancelCurrent()
			end
			return
		end
		if Settings["Use Portal Teleport"] then
			local d = t.Character:FindFirstChild("Portal-Portal") or (t.Backpack:FindFirstChild("Portal-Portal"))
			if d and d.Level.Value > 200 and (_()) then
				for d, _ in pairs(l[game.Workspace:GetAttribute("MAP")] or {}) do
					if (P.Position - _).Magnitude <= 3000 and Y >= 3000 then
						getgenv().noclip = true
						if o(d) then
							local l = tick() + 5
							repeat
								task.wait(0.2)
							until t.Character and (t.Character.HumanoidRootPart.Position - _).Magnitude < 500
								or tick() > l
							return
						end
					end
				end
			end
		end
		if game.PlaceId == getgenv().CheckPlaceId3 and getgenv().Sea1Gate.Step(H, P.Position) then
			return
		end
		if game.PlaceId == getgenv().CheckPlaceId2 and getgenv().Sea2Gate.Step(H, P.Position) then
			return
		end
		if game.PlaceId == getgenv().CheckPlaceId and getgenv().Sea3Gate.Step(H, P.Position) then
			return
		end
		local l, d, _
		if Y >= 3000 and game.PlaceId ~= getgenv().CheckPlaceId3 and game.PlaceId ~= getgenv().CheckPlaceId2 then
			for o, y in pairs(Q) do
				local Q = (P.Position - y).Magnitude
				if
					Q <= 3000
					and (not _ or Q < _)
					and not (
						game.PlaceId == getgenv().CheckPlaceId
						and (o == "Caslte On The Sea" or o == "Hydra" or o == "Mansion")
					)
				then
					_, l, d = Q, o, y
				end
			end
		end
		if d then
			getgenv().noclip = true
			if l == "Temple Clock" then
				getgenv().EnterTempleOfTime(d)
				return
			end
			I()
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", d)
			task.wait(0.1)
			return
		end
		local Q, I, o, y = N(H.Position), N(P.Position), V(P.Position), V(H.Position)
		if I and I.Name == "Celestial Domain" and (not Q or Q.Name ~= "Celestial Domain") then
			d = DetectNpcOni()
			if not d or not d:FindFirstChild("HumanoidRootPart") then
				return
			end
			_ = d.HumanoidRootPart.CFrame * CFrame.new(0, 0, 20)
			B(H, _, 350, 12)
			if (_.Position - H.Position).Magnitude < 300 then
				game:GetService("ReplicatedStorage").Modules.Net
					:WaitForChild("RF/CelestialDomainTransportation")
					:InvokeServer("InitiateTeleportToTemple")
				CelestialDomainController:LoadMap()
				TweenManager.CancelCurrent()
				task.wait(1)
			end
			return
		end
		if o and (o.Name == "Celestial Domain (Interior)" or o.Name == "Celestial Domain <Interior>") then
			if Q and Q.Name == "Celestial Domain" then
				game:GetService("ReplicatedStorage").Modules.Net
					:WaitForChild("RF/CelestialDomainTransportation")
					:InvokeServer("InitiateTeleportToInterior")
				TweenManager.CancelCurrent()
				task.wait(1)
				return
			end
			l = y and (y.Name == "Celestial Domain (Interior)" or y.Name == "Celestial Domain <Interior>")
			if not Q or Q.Name ~= "Celestial Domain" and not l then
				_ = DetectNpcOni()
				if not _ or not _:FindFirstChild("HumanoidRootPart") then
					return
				end
				d = _.HumanoidRootPart.CFrame * CFrame.new(0, 0, 20)
				B(H, d, 350, 12)
				if (d.Position - H.Position).Magnitude < 300 then
					game:GetService("ReplicatedStorage").Modules.Net
						:WaitForChild("RF/CelestialDomainTransportation")
						:InvokeServer("InitiateTeleportToTemple")
					CelestialDomainController:LoadMap()
					TweenManager.CancelCurrent()
					task.wait(1)
					game:GetService("ReplicatedStorage").Modules.Net
						:WaitForChild("RF/CelestialDomainTransportation")
						:InvokeServer("InitiateTeleportToInterior")
				end
				return
			end
		end
		if
			y
			and (y.Name == "Celestial Domain (Interior)" or y.Name == "Celestial Domain <Interior>")
			and (not o or o.Name ~= "Celestial Domain (Interior)" and o.Name ~= "Celestial Domain <Interior>")
		then
			game:GetService("ReplicatedStorage").Modules.Net
				:WaitForChild("RF/CelestialDomainTransportation")
				:InvokeServer("Leave")
			TweenManager.CancelCurrent()
			task.wait(1)
			return
		end
		if Q and Q.Name == "Celestial Domain" and (not I or I.Name ~= "Celestial Domain") then
			game:GetService("ReplicatedStorage").Modules.Net
				:WaitForChild("RF/CelestialDomainTransportation")
				:InvokeServer("Leave")
			TweenManager.CancelCurrent()
			return
		end
		if
			game.PlaceId == getgenv().CheckPlaceId
			and (workspace.Map:FindFirstChild("CakeLoaf"))
			and (workspace.Map.CakeLoaf:FindFirstChild("BigMirror"))
			and (workspace.Map.CakeLoaf.BigMirror:FindFirstChild("Main"))
			and (Vector3.new(-1990.67, 4532.97, -14973.67) - P.Position).Magnitude <= 1000
			and (Vector3.new(-1990.67, 4532.97, -14973.67) - H.Position).Magnitude > 1000
		then
			B(H, workspace.Map.CakeLoaf.BigMirror.Main.CFrame, 400, 8)
			return
		end
	end
	if ShouldResetTeleportSmart(P) then
		if BypassTp.TweenBypass(P) then
			return
		end
	end
	if H.Position.Y < -60 and H.Position.Y > -100 then
		H.CFrame = H.CFrame * CFrame.new(0, 20, 0)
	end
	Z = CFrame.new()
	Z = (function() if ReadyToDodge
		then return (CFrame.new(0, 200, 0))
		else return (function() if G then return (CFrame.new(0, Settings["Distance Teleport Y"] or 800, 0)) else return Z end end)() end end)()
	Y, e = Settings["Speed Tween "] or 300, P * Z
	if (e.Position - H.Position).Magnitude < 3 and not ReadyToDodge and not G then
		TweenManager.CancelTweenOnly()
		H.CFrame = e
		return
	end
	B(H, e, Y)
end
getgenv().BackupTween = toTarget
spawn(function()
	while wait(0.25) do
		local G, G = pcall(function()
			if g["Teleport To Island"] then
				for l, Q in next, E, nil do
					if l == g["Select Island"] then
						toTarget(Q)
					end
				end
			end
			if g["Teleport To Npc"] then
				for E, E in next, m, nil do
					if E.Name == g["Select Npc"] then
						toTarget(E.HumanoidRootPart.CFrame)
					end
				end
			end
			if g["Teleport Mirage"] then
				if game:GetService("Workspace").Map:FindFirstChild("MysticIsland") then
					local m = DetectNpc("Advanced Fruit Dealer")
					if m then
						toTarget(m.HumanoidRootPart.CFrame)
						return
					end
				end
			end
			if g["Teleport Prehistoric Island"] then
				if game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland") then
					local g = DetectNpc("Fossil Expert")
					if g then
						toTarget(g.HumanoidRootPart.CFrame)
						return
					end
				end
			end
			if Settings["Auto rejoin Disconnect"] then
				-- ErrorPrompt chi ton tai khi bi disconnect -> phai check truoc, khong thi bao loi lien tuc
				local pg = game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui")
				local ov = pg and pg:FindFirstChild("promptOverlay")
				local ep = ov and ov:FindFirstChild("ErrorPrompt")
				if ep then
					local msg = ep:FindFirstChild("MessageArea", true)
					msg = msg and msg:FindFirstChild("ErrorMessage", true)
					local txt = msg and msg.Text or ""
					if not string.find(txt, "Teleport") then
						game:GetService("TeleportService")
							:TeleportToPlaceInstance(game.PlaceId, game.JobId, game.Players.LocalPlayer)
					end
				end
			end
		end)
		if G then
			print(G)
		end
	end
end)
function equiptool(g)
	if g and (t:FindFirstChild("Backpack")) and (t.Backpack:FindFirstChild(g)) and not t.Character.Humanoid.Sit then
		t.Character.Humanoid:EquipTool(t.Backpack:FindFirstChild(g))
	end
end
function HoldDelay(key, toolName)
	local tool = t.Character and t.Character:FindFirstChild(toolName)
	local tip = tool and tool:IsA("Tool") and tool.ToolTip or ""
	return tonumber(Settings["Skill " .. tostring(key) .. " " .. tostring(tip)]) or 0.5
end
function NameWeapon(g, G)
	local function m(E)
		local l, Q, d = next, E:GetChildren()
		for E, E in l, Q, d do
			if E:IsA("Tool") and E.ToolTip == g then
				return G and E or E.Name
			end
		end
	end
	return m(t.Backpack) or (m(t.Character))
end
local g, G, m, E =
	require(game:GetService("ReplicatedStorage").Mouse),
	require(game:GetService("ReplicatedStorage").Modules.CombatUtil),
	require(game:GetService("ReplicatedStorage").Modules.Net),
	game:GetService("ReplicatedStorage").Modules.Net:WaitForChild("RE/RegisterAttack")
local l = m:RemoteEvent("RegisterHit", true)
local function m(Q, d, I)
	local _ = {}
	for o, o in pairs(Q:GetChildren()) do
		if o:IsA("BasePart") and (o.Position - d).Magnitude <= I then
			table.insert(_, o)
		end
	end
	return _
end
local function Q(d)
	local I = {}
	for _, _ in pairs(game:GetService("Workspace"):WaitForChild("Enemies"):GetChildren()) do
		table.insert(I, _)
	end
	if d then
		for d, d in pairs(game:GetService("Workspace"):WaitForChild("Characters"):GetChildren()) do
			table.insert(I, d)
		end
	end
	return I
end
getgenv().getBladeHits = function(d, I, _, o)
	local V = {}
	for _i8, y in pairs(Q(o)) do
		if y:IsDescendantOf(Workspace) and y ~= d and (y:FindFirstChild("HumanoidRootPart")) then
			local Q, d = y.HumanoidRootPart, S:GetPlayerFromCharacter(y) and _ / 1.5 or _
			local N = { Q.Position }
			if Q.Size.Y > 5 then
				table.insert(N, (Q.CFrame * CFrame.new(0, -Q.Size.Y * 1.5 + 3, 0)).Position)
			end
			for _, _ in pairs(N) do
				if (_ - I[1].Position).Magnitude < 10 + d + Q.Size.X / 2 then
					for _, _ in pairs(m(y, I[1].Position, d + Q.Size.X / 2)) do
						table.insert(V, _)
					end
					break
				end
			end
		end
	end
	return V
end
local m = {
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
	RightFoot = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	LeftFoot = true,
	UpperTorso = true,
	LowerTorso = true,
	Head = true,
}
function AttackAOE(Q, d)
	local I, _, o, V, N = {}, {}, getgenv().getBladeHits, t.Character, { t.Character.HumanoidRootPart }
	for _i9, P in o(V, N, Q or 80, d) do
		local y = G:GetRigOfHitPart(P)
		if y and not _[y] and m[P.Name] and (G:IsVulnerable(y)) then
			local m, Q = y:FindFirstChild("Summoner"), t.Character:FindFirstChild("Summoner")
			if
				y ~= t.Character
				and (not Q or y ~= Q.Value.Character)
				and (
					not S:GetPlayerFromCharacter(t.Character)
					or not m
					or m.Value ~= S:GetPlayerFromCharacter(t.Character)
				)
			then
				table.insert(I, { y, P })
				_[y] = true
			end
		end
	end
	return #I > 0 and I or nil
end
v_u_27 = 0
v_u_28 = false
v_u_33 = false
v_u_31 = nil
v_u_32 = 0
v_u_21 = 0
v_u_16 = 1
CameraShakerMain = require(game:GetService("ReplicatedStorage").Util.CameraShaker.Main)
CameraShaker = require(game:GetService("ReplicatedStorage").Util.CameraShaker)
function attackMelee(m)
	local Q = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Tool")
	if not Q then
		return
	end
	local d = AttackAOE(m, false)
	if not d then
		return
	end
	m = game.Players.LocalPlayer.Character.Humanoid
	local I = m and m.RootPart
	I = I and I.Parent
	local _ = G:GetMovesetAnimCache(m)
	if _ then
		m = G:GetWeaponName(Q)
		local Q = G:GetWeaponData(m)
		local o, V = Q.WeaponType, Q.Moveset
		if G:CanAttack(I, o) then
			v_u_33 = true
			v_u_32 = 5
			v_u_21 = os.clock()
			v_u_27 = v_u_27 + ( 1)
			if v_u_27 > #V.Basic then
				v_u_27 = 1
			end
			Q = _[G:GetPureWeaponName(m) .. "-basic" .. v_u_27]
			E:FireServer(Q.Length / (Q:GetAttribute("SpeedMult") or 1))
			l:FireServer(table.remove(d, 1)[2], d)
			Q:Play(0.100000001, 1, 1 * (Q:GetAttribute("SpeedMult") or 1))
			v_u_28 = true
			task.delay(Q.Length / (Q:GetAttribute("SpeedMult") or 1) * v_u_16, function()
				v_u_28 = false
			end)
			v_u_31 = Q
			table.clear(d)
		end
	end
end
-- Number of attack packets sent per tick (setting "Attack Burst"). Server tolerance is unverified.
function WAttackBurst()
	return math.clamp(math.floor(tonumber(Settings["Attack Burst"]) or 1), 1, 20)
end
-- Attack Interval: so giay toi thieu giua hai lan danh (mac dinh 0.1 = 10 lan/giay).
-- Cac vong farm goi ClickM1 moi frame, nen day la chot chan nhip danh. 0 = khong gioi han.
local WLastAttackAt = 0
function WAttackInterval()
	local v = tonumber(Settings["Attack Interval"])
	if v == nil then
		v = 0.1
	end
	return math.clamp(v, 0, 2)
end
AttackFunction = function(G)
	LPH_ATTRIBUTES(VM(NONE))
	if t.Character.Stun.Value ~= 0 then
		return
	end
	local nowT = time()
	if nowT - WLastAttackAt < WAttackInterval() then
		return
	end
	WLastAttackAt = nowT
	if not Settings["Attack No Animation "] then
		attackMelee(G)
	else
		local m = AttackAOE(G, false)
		if not m then
			return
		end
		local head = table.remove(m, 1)[2]
		for _ = 1, WAttackBurst() do
			E:FireServer(0)
			l:FireServer(head, m)
		end
		table.clear(m)
	end
end
getgenv().AttackFunctionnhungSuperTrial = function()
	LPH_ATTRIBUTES(VM(NONE))
	if t.Character.Stun.Value ~= 0 then
		return
	end
	local G = AttackAOE(80, true)
	if not G then
		return
	end
	local head = table.remove(G, 1)[2]
	for _ = 1, WAttackBurst() do
		E:FireServer(0)
		l:FireServer(head, G)
	end
	table.clear(G)
end
getgenv().AttackFunctionnhungSuper = getgenv().AttackFunctionnhungSuperTrial
local G = require(game:GetService("ReplicatedStorage").Mouse)
v_u_50 = nil
v_u_51 = 1
v_u_52 = time
v_u_53 = v_u_52()
local function m(E, l, Q)
	local d = t.Character
	local I = d and (d.PrimaryPart or (d:FindFirstChild("HumanoidRootPart")))
	if not I or not E then
		return false
	end
	local _ = Q and E.Position or E.PrimaryPart and E.PrimaryPart.Position
	if not _ then
		return false
	end
	local o, V, N =
		(_ - I.Position).Unit, ((g.Hit.Position - I.Position) * Vector3.new(1, 0, 1)).Unit, NameWeapon("Blox Fruit")
	I = N and (d:FindFirstChild(N))
	if not I then
		return false
	end
	d, E, Q = I:FindFirstChild("LeftClickRemote"), I:FindFirstChild("RemoteFunction"), I:FindFirstChild("RemoteEvent")
	if not d and E then
		if Q then
			Q:FireServer(_)
		end
		E:InvokeServer("TAP")
		return true
	end
	if d and N == "Mammoth-Mammoth" then
		d:FireServer(_)
		return true
	end
	if d then
		v_u_51 = v_u_51 + ( 1)
		if v_u_51 > 5 then
			v_u_51 = 1
		end
		d:FireServer(o, v_u_51)
		if l then
			d:FireServer(V, v_u_51)
		end
		return true
	end
	return false
end
getgenv().UseFruitM1 = function(g, E)
	return m(g, E, false)
end
getgenv().UseFruitM1Boat = function(g, E)
	return m(g, E, true)
end
getgenv().PathClickM1 = {}
local function g(m)
	m.ChildAdded:Connect(function(m)
		if m:IsA("Tool") then
			task.wait(0.5)
			local E = m:FindFirstChild("RemoteFunction")
			if E then
				getgenv().PathClickM1[m.Name] = E
			end
		end
	end)
end
if t.Character then
	g(t.Character)
end
t.CharacterAdded:Connect(g)
local function m(E)
	return t.Character
		and (t.Character:FindFirstChild("HumanoidRootPart"))
		and E
		and (E:FindFirstChild("HumanoidRootPart"))
		and E.Humanoid.Health > 0
		and (t.Character.HumanoidRootPart.Position - E.HumanoidRootPart.Position).Magnitude < 70
end
getgenv().ClickM1 = function(E, l)
	if not m(E) then
		return
	end
	if Settings["Select Weapon"] == "Blox Fruit" then
		if getgenv().UseFruitM1(E) then
			return
		end
	end
	AttackFunction(l and 80 or 30)
end
getgenv().ClickM1Dungeon = function(E, l)
	if not m(E) then
		return
	end
	if Settings["Select Weapon Dungeon"] == "Blox Fruit" then
		if getgenv().UseFruitM1(E) then
			return
		end
	end
	AttackFunction(l and 80 or 30)
end
getgenv().ClickM1Volcano = function(E, l)
	if not m(E) then
		return
	end
	if Settings["Select Weapon Kill Golem"] and Settings["Select Weapon Kill Golem"] == "Blox Fruit" then
		if getgenv().UseFruitM1(E) then
			return
		end
	end
	AttackFunction(l and 80 or 30)
end
local m = L:WaitForChild("Modules")
getgenv().SpamGunDragonStorm = function(E)
	local l, Q = require(m.CombatUtil), t.Character
	local d = Q and (Q:FindFirstChild("Dragonstorm"))
	if not d or (l:IsGunReloading(d)) then
		return
	end
	l = getupvalues(require(L.Controllers.CombatController).Attack)[9]
	local I, _, o, V, N, y, P =
		debug.getupvalue(l, 15),
		debug.getupvalue(l, 13),
		debug.getupvalue(l, 16),
		debug.getupvalue(l, 17),
		debug.getupvalue(l, 14),
		debug.getupvalue(l, 12),
		debug.getupvalue(l, 18)
	Q = y * _
	d = ((N * _ + y * I) % o * o + Q) % V
	N = math.floor(d / o)
	y = d - N * o
	P = P + ( 1)
	debug.setupvalue(l, 15, I)
	debug.setupvalue(l, 13, _)
	debug.setupvalue(l, 16, o)
	debug.setupvalue(l, 17, V)
	debug.setupvalue(l, 14, N)
	debug.setupvalue(l, 12, y)
	debug.setupvalue(l, 18, P)
	L.Remotes.Validator2:FireServer(math.floor(d / V * 16777215), P)
	m.Net:FindFirstChild("RE/ShootGunEvent"):FireServer(E.Position, { E })
end
function ShootM1(E)
	spawn(function()
		if
			not require(game:GetService("ReplicatedStorage").Modules.CombatUtil):IsGunReloading(
				t.Character[NameWeapon("Gun")]
			)
		then
			if NameWeapon("Gun") ~= "Skull Guitar" then
				local l =
					getupvalues(require(game:GetService("ReplicatedStorage").Controllers.CombatController).Attack)[9]
				local Q, d, I, _, o, V, N =
					debug.getupvalue(l, 15),
					debug.getupvalue(l, 13),
					debug.getupvalue(l, 16),
					debug.getupvalue(l, 17),
					debug.getupvalue(l, 14),
					debug.getupvalue(l, 12),
					debug.getupvalue(l, 18)
				local y = V * d
				local P = ((o * d + V * Q) % I * I + y) % _
				o = math.floor(P / I)
				V = P - o * I
				N = N + ( 1)
				debug.setupvalue(l, 15, Q)
				debug.setupvalue(l, 13, d)
				debug.setupvalue(l, 16, I)
				debug.setupvalue(l, 17, _)
				debug.setupvalue(l, 14, o)
				debug.setupvalue(l, 12, V)
				debug.setupvalue(l, 18, N)
				game.ReplicatedStorage.Remotes.Validator2:FireServer(math.floor(P / _ * 16777215), N)
				if NameWeapon("Gun") == "Cannon" then
					game:GetService("ReplicatedStorage").Modules.Net
						:FindFirstChild("RE/ShootGunEvent")
						:FireServer(unpack({ [1] = E }))
				else
					_ = { [1] = E.HumanoidRootPart.Position, [2] = { [1] = E.HumanoidRootPart } }
					game:GetService("ReplicatedStorage").Modules.Net
						:FindFirstChild("RE/ShootGunEvent")
						:FireServer(unpack(_))
				end
				task.wait(t.Character[NameWeapon("Gun")].Cooldown.Value)
			else
				local l = { [1] = "TAP", [2] = E.HumanoidRootPart.Position }
				game:GetService("Players").LocalPlayer.Character
					:FindFirstChild("Skull Guitar").RemoteEvent
					:FireServer(unpack(l))
				task.wait(t.Character[NameWeapon("Gun")].Cooldown.Value)
			end
		end
	end)
end
getgenv().SpamGunSkullGuitar = function(E)
	local l, Q = require(m.CombatUtil), t.Character
	local m = Q and (Q:FindFirstChild("Skull Guitar"))
	if not m or (l:IsGunReloading(m)) then
		return
	end
	m.RemoteEvent:FireServer("TAP", E.Position)
end
local function m(E, l)
	local Q, d, I, _, o, V, N =
		require(game:GetService("ReplicatedStorage").Modules.CombatUtil),
		getgenv().getBladeHits,
		E.Character,
		{ E.Character.HumanoidRootPart },
		1 / 0
	for _i10, P in d(I, _, l, true) do
		local y = Q:GetRigOfHitPart(P)
		if y and (Q:IsVulnerable(y)) then
			local l = (E.Character.HumanoidRootPart.Position - P.Position).Magnitude
			if l < o then
				o, V, N = l, y, P
			end
		end
	end
	if V and N then
		return { V, N }
	end
	return nil
end
function DetectItemPlr(E)
	if t.Character:FindFirstChild(E) or (t.Backpack:FindFirstChild(E)) then
		return true
	end
end
function sizepart(E)
	AttackingMob = E
	if not E or not E.Parent or not E:FindFirstChild("HumanoidRootPart") then
		return
	end
	if t:DistanceFromCharacter(E.HumanoidRootPart.Position) <= 50 then
		local l, Q, d = next, E:GetDescendants()
		for E, E in l, Q, d do
			if (E:IsA("Part") or (E:IsA("MeshPart"))) and E.CanCollide then
				E.CanCollide = false
			end
		end
	end
end
local E, l
function DeleteIgnoredMob()
	for Q, Q in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
		if Q:IsA("Model") and (Q:FindFirstChild("Ignored")) then
			Q.Ignored:Destroy()
		end
	end
end
function DetectMob(Q)
	local d, I = 1 / 0
	for _i11, o in pairs(game.Workspace.Enemies:GetChildren()) do
		if (typeof(Q) == "table" and (table.find(Q, o.Name)) or o.Name == Q) and (IsMobAlive(o)) then
			local _ = (
				o.HumanoidRootPart.Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position
			).magnitude
			if _ < d then
				d, I = _, o
			end
		end
	end
	return I
end
function CheckNameBoss(Q)
	local d, I, _ = next, game.ReplicatedStorage:GetChildren()
	for o, o in d, I, _ do
		if (typeof(Q) == "table" and (table.find(Q, o.Name)) or o.Name == Q) and (IsMobAlive(o)) then
			return o
		end
	end
	d, _, I = next, game.Workspace.Enemies:GetChildren()
	for o, o in d, _, I do
		if (typeof(Q) == "table" and (table.find(Q, o.Name)) or o.Name == Q) and (IsMobAlive(o)) then
			return o
		end
	end
end
getgenv().TableMobSpawn = {}
spawn(function()
	for Q, Q in pairs(getnilinstances()) do
		if
			(function() if Q:GetAttribute("DisplayName") and (string.find(Q:GetAttribute("DisplayName"), "Lv."))
				then return (Q:GetAttribute("DisplayName"):gsub(" %pLv. %d+%p", ""))
				else return nil end end)()
		then
			table.insert(TableMobSpawn, Q)
		end
	end
	for Q, Q in pairs(game:GetService("Workspace")._WorldOrigin.EnemySpawns:GetChildren()) do
		if
			(function() if Q:GetAttribute("DisplayName") and (string.find(Q:GetAttribute("DisplayName"), "Lv."))
				then return (Q:GetAttribute("DisplayName"):gsub(" %pLv. %d+%p", ""))
				else return nil end end)()
		then
			table.insert(TableMobSpawn, Q)
		end
	end
end)
function getcenter(Q)
	if string.find(Q, "Lv.") then
		name1 = Q:gsub(" %pLv. %d+%p", "")
	end
	local d
	local I = 0
	for _i12, o in pairs(TableMobSpawn) do
		local _ = (function() if string.find(o.Name, "Lv.") then return (o.Name:gsub(" %pLv. %d+%p", "")) else return nil end end)()
		if o:IsA("Part") and (_ and _ == Q or Q == o.Name or name1 and o.Name == name1) then
			if d == nil then
				d, I = o.Position, I + 1
			else
				d, I = d + o.Position, I + 1
			end
		end
	end
	d = d / ( I)
	return CFrame.new(d)
end
function DetectPartMobBring(Q, d, I, _)
	local o, V = {}, (function() if string.find(Q, "Lv.") then return (Q:gsub(" %pLv. %d+%p", "")) else return nil end end)()
	for _i13, y in pairs(TableMobSpawn) do
		local N = (function() if string.find(y.Name, "Lv.") then return (y.Name:gsub(" %pLv. %d+%p", "")) else return nil end end)()
		if y:IsA("Part") and (N and N == Q or Q == y.Name or V and y.Name == V) then
			table.insert(o, y)
		end
	end
	if I then
		Q, V = 1 / 0
		for _i14, N in next, o, nil do
			local I = (d.HumanoidRootPart.Position - N.Position).Magnitude
			if Q > I then
				Q, V = I, N
			end
		end
		return V
	else
		local Q = {}
		for d, d in next, o, nil do
			if (_.Position - d.Position).Magnitude <= 200 then
				table.insert(Q, d)
			end
		end
		if #Q < #o then
			return true
		end
	end
end
function isnetworkowner2(Q)
	local d, I, _ = next, game.Workspace.Characters:GetChildren()
	for o, o in d, I, _ do
		if
			o.Name ~= t.Name
			and (o:FindFirstChild("HumanoidRootPart"))
			and (o.HumanoidRootPart.Position - Q.Position).Magnitude <= 300
		then
			return false
		end
	end
	return true
end
function BringMob(Q)
	if not Settings["Bring Mob"] then
		return
	end
	if Q and E ~= Q then
		E = Q
		l = DetectPartMobBring(Q.Name, Q, true).CFrame
		local d = game:GetService("Players").LocalPlayer.Data.Race.Value == "Cyborg"
			and (t.Character:FindFirstChild("RaceTransformed"))
			and t.Character.RaceTransformed.Value
		if d then
			l = getcenter(Q.Name)
		end
		DeleteIgnoredMob()
	end
	if DaBringMob then
		delay(0.1, function()
			getgenv().DaBringMob = false
		end)
		return
	end
	local d = {}
	if not Q:FindFirstChild("Ignored") then
		table.insert(d, Q)
	end
	local I = Settings["Bring Mob Count"] or 2
	local _, o = (function() if I > 2 then return 350 else return 200 end end)()
	if
		game:GetService("Players").LocalPlayer.Data.Race.Value == "Cyborg"
		and (t.Character:FindFirstChild("RaceTransformed"))
		and t.Character.RaceTransformed.Value
	then
		_, o = 300, 6
	else
		o = I
	end
	if Settings["Bring All Mobs"] ~= false then
		-- "Bring All Mobs" (default on): every same-name mob within 700 studs, capped at 40 per pull
		_, o = math.max(_, 700), math.max(o, 40)
	end
	for I, I in pairs(workspace.Enemies:GetChildren()) do
		if
			I ~= Q
			and I.Name == Q.Name
			and not I:FindFirstChild("Ignored")
			and (IsMobAlive(I))
			and (isnetworkowner2(I.HumanoidRootPart))
		then
			if (I.HumanoidRootPart.Position - l.Position).Magnitude <= _ and #d < o then
				table.insert(d, I)
			end
		end
	end
	if
		l
		and (t.Character.HumanoidRootPart.Position - Q.HumanoidRootPart.Position).Magnitude <= 50
		and (isnetworkowner2(t.Character.HumanoidRootPart))
		and #d >= 2
	then
		for Q, Q in pairs(d) do
			sizepart(Q)
			if not isnetworkowner2(Q.HumanoidRootPart) then
				Q.HumanoidRootPart.CFrame = Q.WorldPivot
				Instance.new("IntValue", Q).Name = "Ignored"
				task.wait(0.3)
			else
				Q.HumanoidRootPart.CFrame = l * CFrame.new(0, math.random(0, 2), math.random(0, 2))
				task.spawn(function()
					local d = Q.Humanoid.Health
					task.wait(2.2)
					if Q.Humanoid.Health == d and not Q:FindFirstChild("Ignored") then
						Q.HumanoidRootPart.CFrame = Q.WorldPivot
						Instance.new("IntValue", Q).Name = "Ignored"
						task.wait(0.3)
					end
				end)
			end
			getgenv().DaBringMob = true
		end
	end
end
task.wait(1)
SettingFarmMain = Main.CreatePage({ Page_Name = "Setting Farm", Page_Title = "Setting Farm" })
SettingFarmMainSection = SettingFarmMain.CreateSection("Setting Farm")
local Q, d =
	false,
	SettingFarmMainSection.CreateDropdown(
		{
			Title = "Select Weapon",
			List = { "Melee", "Sword", "Blox Fruit" },
			Search = true,
			Selected = false,
			Default = Settings["Select Weapon"] or nil,
		},
		function(I)
			SaveSettings("Select Weapon", I)
		end
	)
SettingFarmMainSection.CreateToggle(
	{ Title = "Attack No Animation ", Desc = nil, Default = Settings["Attack No Animation "] or true },
	function(I)
		SaveSettings("Attack No Animation ", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{ Title = "Attack Burst", Min = 1, Max = 20, Default = Settings["Attack Burst"] or 3, Precise = false },
	function(I)
		SaveSettings("Attack Burst", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{ Title = "Attack Interval", Min = 0, Max = 1, Default = Settings["Attack Interval"] or 0.1, Precise = true },
	function(I)
		SaveSettings("Attack Interval", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{
		Title = "Kill Aura Only Raid And Volcano",
		Desc = nil,
		Default = Settings["Kill Aura Only Raid And Volcano"] or false,
	},
	function(I)
		SaveSettings("Kill Aura Only Raid And Volcano", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{ Title = "Time Delay Kill", Min = 0, Max = 5, Default = Settings["Time Delay Kill"] or 5, Precise = true },
	function(I)
		SaveSettings("Time Delay Kill", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Auto Click", Desc = nil, Default = Settings["Auto Click"] or false },
	function(I)
		if I then
			spawn(function()
				while Settings["Auto Click"] and (task.wait()) do
					local _, _ = pcall(function()
						local o = NameWeapon("Blox Fruit")
						if o and (t.Character:FindFirstChild(o)) then
							local o = AttackAOE(80, true)
							if not o then
								return
							end
							getgenv().UseFruitM1(o[1][1])
						else
							getgenv().AttackFunctionnhungSuperTrial()
						end
					end)
					if _ then
						print(_)
					end
				end
			end)
		end
		SaveSettings("Auto Click", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Kill Aura With DragonStorm", Desc = nil, Default = Settings["Kill Aura With DragonStorm"] or false },
	function(I)
		if I then
			spawn(function()
				while Settings["Kill Aura With DragonStorm"] and (wait()) do
					pcall(function()
						if t.Character:FindFirstChild("Dragonstorm") and getgenv().SpamGunDragonStorm then
							local _ = m(game.Players.LocalPlayer, 150)
							if _ then
								local m, o = _[1], _[2]
								SpamGunDragonStorm(m.PrimaryPart)
							end
						end
					end)
				end
			end)
		end
		SaveSettings("Kill Aura With DragonStorm", I)
	end
)
function FFCMatch(m, I)
	for _, _ in pairs(m:GetChildren()) do
		if string.match(_.Name, I) then
			return _
		end
	end
	return nil
end
SettingFarmMainSection.CreateToggle(
	{ Title = "Auto Turn On Buso", Desc = nil, Default = Settings["Auto Turn On Buso"] or true },
	function(m)
		if m then
			spawn(function()
				while Settings["Auto Turn On Buso"] and (wait(1)) do
					pcall(function()
						if not FFCMatch(t.Character, "_BusoLayer1") and not t.Character:FindFirstChild("HasBuso") then
							CommF:InvokeServer("Buso")
							task.wait(2)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Turn On Buso", m)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Auto Turn On Observation", Desc = nil, Default = Settings["Auto Turn On Observation"] or false },
	function(m)
		if m then
			spawn(function()
				while Settings["Auto Turn On Observation"] and (wait(1)) do
					pcall(function()
						if not game:GetService("Lighting").Blur.Enabled then
							game:GetService("VirtualInputManager"):SendKeyEvent(true, "E", false, game)
							wait()
							game:GetService("VirtualInputManager"):SendKeyEvent(false, "E", false, game)
							wait(3)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Turn On Observation", m)
	end
)
function TurnOnV4()
	local m = t.Character
	local I, _ = m and (m:FindFirstChild("RaceEnergy")), m and (m:FindFirstChild("RaceTransformed"))
	if not I or I.Value < 1 or not _ or _.Value then
		return
	end
	_ = t.Backpack:FindFirstChild("Awakening") or (m:FindFirstChild("Awakening"))
	if _ then
		_.RemoteFunction:InvokeServer(true)
	end
end
local m = SettingFarmMainSection.CreateToggle(
	{ Title = "Auto Turn On V4", Desc = nil, Default = Settings["Auto Turn On V4"] or false },
	function(I)
		if I then
			spawn(function()
				while Settings["Auto Turn On V4"] and (task.wait(1)) do
					pcall(TurnOnV4)
				end
			end)
		end
		SaveSettings("Auto Turn On V4", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Auto Turn On V3", Desc = nil, Default = Settings["Auto Turn On V3"] or false },
	function(I)
		if I then
			spawn(function()
				while Settings["Auto Turn On V3"] and (task.wait(1)) do
					game:GetService("ReplicatedStorage").Remotes.CommE:FireServer("ActivateAbility")
					wait(2)
				end
			end)
		end
		SaveSettings("Auto Turn On V3", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Auto Dodge Skill Mobs", Desc = nil, Default = Settings["Auto Dodge Skill Mobs"] or false },
	function(I)
		SaveSettings("Auto Dodge Skill Mobs", I)
	end
)
local I
game:GetService("Workspace").Enemies.DescendantAdded:Connect(function(_)
	if
		Settings["Auto Dodge Skill Mobs"]
		and I
		and I.Parent
		and not Doding
		and (_.Name == "BodyGyro" or _.Name == "BodyPosition" or _.Name == "KiBlastFireShort")
		and _.Parent.Parent.Name == I.Name
	then
		getgenv().Doding = true
		getgenv().ReadyToDodge = true
		local I = tick()
		repeat
			wait()
		until not _ or not _.Parent or tick() - I > 14
		if tick() - I < 2 then
			wait(0.5)
		end
		getgenv().Doding = false
		getgenv().ReadyToDodge = false
	end
end)
SettingFarmMainSection.CreateToggle(
	{ Title = "Teleport Y if low health", Desc = nil, Default = Settings["Teleport Y"] or false },
	function(I)
		SaveSettings("Teleport Y", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{ Title = "% Health Player", Min = 0, Max = 100, Default = Settings["% Health Player"] or 40, Precise = true },
	function(I)
		SaveSettings("% Health Player", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{
		Title = "Distance Teleport Y",
		Min = 0,
		Max = 10000,
		Default = Settings["Distance Teleport Y"] or 800,
		Precise = true,
	},
	function(I)
		SaveSettings("Distance Teleport Y", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Tween Safe if have Items", Desc = nil, Default = Settings["Tween Safe if have Items"] or false },
	function(I)
		if I then
			spawn(function()
				while Settings["Tween Safe if have Items"] and (wait(0.25)) do
					pcall(function()
						if CheckNameBoss("Darkbeard") and Settings["Attack Darkbeard"] then
							return
						end
						if DetectItemPlr("Fist of Darkness") and Settings["Summon Darkbeard"] then
							return
						end
						if
							(DetectItemPlr("Fist of Darkness") or (DetectItemPlr("God's Chalice")))
							and Settings["Tween Safe if have Items"]
						then
							if game.PlaceId == getgenv().CheckPlaceId2 then
								toTarget(CFrame.new(-385.250916, 73.0458984, 297.388397))
							else
								toTarget(CFrame.new(-12463, 374, -7523))
							end
						end
					end)
				end
			end)
		end
		SaveSettings("Tween Safe if have Items", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{ Title = "Time Hop Server", Min = 0, Max = 60, Default = Settings["Time Hop Server"] or 10, Precise = true },
	function(I)
		SaveSettings("Time Hop Server", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Use Portal Teleport", Desc = nil, Default = Settings["Use Portal Teleport"] or false },
	function(I)
		SaveSettings("Use Portal Teleport", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{ Title = "Bring Mob Count", Min = 2, Max = 6, Default = Settings["Bring Mob Count"] or 2, Precise = true },
	function(I)
		SaveSettings("Bring Mob Count", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Bring Mob", Desc = nil, Default = Settings["Bring Mob"] or true },
	function(I)
		SaveSettings("Bring Mob", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{
		Title = "Bring All Mobs",
		Desc = "Gather every same-name mob in range (up to 40) instead of Bring Mob Count",
		Default = Settings["Bring All Mobs"] ~= false,
	},
	function(I)
		SaveSettings("Bring All Mobs", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Reset Teleport [ Beta ]", Desc = nil, Default = Settings["Reset Teleport"] or false },
	function(I)
		SaveSettings("Reset Teleport", I)
	end
)
SettingFarmMainSection.CreateToggle(
	{ Title = "Use Submarine Teleport", Desc = nil, Default = Settings["Use Submarine Teleport"] or false },
	function(I)
		SaveSettings("Use Submarine Teleport", I)
	end
)
SettingFarmMainSection.CreateSlider(
	{ Title = "Speed Tween ", Min = 0, Max = 1000, Default = Settings["Speed Tween "] or 300, Precise = true },
	function(I)
		SaveSettings("Speed Tween ", I)
	end
)
SettingFarmMainSection.CreateLabel({
	Title = "Recommended: 350. If you\226\128\153re farming spots close to each other, use a higher speed",
})
SettingSkillMain =
	Main.CreatePage({ Page_Name = "Hold and Select Skill", Page_Title = "Setting Hold and Select Skill" })
SelectSkillsSection = SettingSkillMain.CreateSection("Select Skills")
local function I(_, o)
	local V, N = "Select Skills " .. _, {}
	for y, y in ipairs(o) do
		N[y] = false
	end
	EnsureAllTrueDefaults(V, o)
	_ = PrepareMultiSelectList(N, Settings[V], true)
	SelectSkillsSection.CreateDropdown(
		{ Title = V, List = _, Search = true, Selected = true, Default = Settings[V] or nil },
		function(_, o)
			SaveSettings(V, _, o)
		end
	)
end
I("Melee", { "Z", "X", "C" })
I("Sword", { "Z", "X" })
I("Gun", { "Z", "X" })
I("Blox Fruit", { "Z", "X", "C", "V", "F" })
HoldSkillsSection = SettingSkillMain.CreateSection("Hold Skills")
local function _(o, V)
	local N = {}
	for y, y in ipairs(V) do
		N[y] = {
			Title = y,
			KeyName = y,
			Min = 0,
			Max = 5,
			Default = Settings["Skill " .. y .. " " .. o] or 0.5,
			Precise = true,
		}
	end
	HoldSkillsSection.CreateDropdown({ Title = "Set Delay " .. o, List = N, Slider = true }, function(V, V)
		if V and V.KeyName then
			SaveSettings("Skill " .. V.KeyName .. " " .. o, V.Default)
		end
	end)
end
HoldSkillsSection.CreateToggle(
	{ Title = "Use skill fast dont hold", Desc = nil, Default = Settings["Use skill fast dont hold"] or false },
	function(o)
		SaveSettings("Use skill fast dont hold", o)
	end
)
_("Melee", { "Z", "X", "C" })
_("Sword", { "Z", "X" })
_("Gun", { "Z", "X" })
_("Blox Fruit", { "Z", "X", "C", "V", "F" })
FarmMain = Main.CreatePage({ Page_Name = "Farming", Page_Title = "Farming" })
SettingAutoFarmSection = FarmMain.CreateSection("Setting Farm")
SettingAutoFarmSection.CreateDropdown(
	{
		Title = "Select Method Farm",
		List = { "Level Farm", "Farm Bones", "Farm Katakuri", "Farm Tyrant of the Skies", "Aura Farm" },
		Search = false,
		Selected = false,
		Default = Settings["Select Method Farm"] or nil,
	},
	function(o)
		SaveSettings("Select Method Farm", o)
	end
)
SettingAutoFarmSection.CreateSlider(
	{
		Title = "Distance Farm Aura",
		Min = 0,
		Max = 1000,
		Default = Settings["Distance Farm Aura"] or 300,
		Precise = true,
	},
	function(o)
		SaveSettings("Distance Farm Aura", o)
	end
)
SettingAutoFarmSection.CreateToggle(
	{ Title = "Ignore Attack Katakuri", Desc = nil, Default = Settings["Ignore Attack Katakuri"] or false },
	function(o)
		SaveSettings("Ignore Attack Katakuri", o)
	end
)
SettingAutoFarmSection.CreateToggle(
	{ Title = "Hop Find Katakuri", Desc = nil, Default = Settings["Hop Find Katakuri"] or false },
	function(o)
		SaveSettings("Hop Find Katakuri", o)
	end
)
SettingAutoFarmSection.CreateToggle(
	{
		Title = "Auto Quest [Katakuri/Bone/Tyrant]",
		Desc = nil,
		Default = Settings["Auto Quest [Katakuri/Bone/Tyrant]"] or false,
	},
	function(o)
		SaveSettings("Auto Quest [Katakuri/Bone/Tyrant]", o)
	end
)
local o = SettingAutoFarmSection.CreateToggle(
	{ Title = "Start Farm", Desc = nil, Default = Settings["Start Farm"] or false },
	function(V)
		SaveSettings("Start Farm", V)
	end
)
MasteryFarmSection = FarmMain.CreateSection("Mastery Farm")
MasteryFarmSection.CreateDropdown(
	{
		Title = "Select Method Farm Mastery",
		List = { "Blox Fruit", "Gun" },
		Search = true,
		Selected = false,
		Default = Settings["Select Method Farm Mastery"] or nil,
	},
	function(V)
		SaveSettings("Select Method Farm Mastery", V)
	end
)
MasteryFarmSection.CreateSlider(
	{ Title = "Health %", Min = 0, Max = 100, Default = Settings["Health %"] or 40, Precise = true },
	function(V)
		SaveSettings("Health %", V)
	end
)
MasteryFarmSection.CreateToggle(
	{ Title = "Farm Mastery", Desc = nil, Default = Settings["Farm Mastery"] or false },
	function(V)
		SaveSettings("Farm Mastery", V)
		if V and not Settings["Start Farm"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Start Farm Plz", ShowTime = 5 })
		end
	end
)
FarmingMaterialSection = FarmMain.CreateSection("Farming Material")
FarmingMaterialSection.CreateDropdown(
	{
		Title = "Select Material",
		List = TableMaterials,
		Search = true,
		Selected = false,
		Default = Settings["Select Material"] or nil,
	},
	function(V)
		SaveSettings("Select Material", V)
	end
)
FarmingMaterialSection.CreateToggle(
	{ Title = "Farm Material", Desc = nil, Default = Settings["Farm Material"] or false },
	function(V)
		SaveSettings("Farm Material", V)
		if V and not Settings["Start Farm"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Start Farm Plz", ShowTime = 5 })
		end
	end
)
local V, N, y, P, e, Y =
	{ "BartiloQuest", "Trainees", "MarineQuest", "CitizenQuest" },
	{},
	{ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" },
	{ "Cocoa Warrior", "Chocolate Bar Battler", "Candy Rebel", "Sweet Thief" },
	{ "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" },
	{ "Isle Champion", "Serpent Hunter", "Skull Slayer", "Sun-kissed Warrior" }
getgenv().NameMobQuest = ""
getgenv().NameQuest = ""
getgenv().IDQuest = 0
getgenv().questpoint = {}
local H = require(game.ReplicatedStorage.Quests)
local function B()
	local Z, C = t.Data.Level.Value, 0
	if Z >= 1450 and game.PlaceId == getgenv().CheckPlaceId2 then
		getgenv().NameMobQuest = "Water Fighter"
		getgenv().NameQuest = "ForgottenQuest"
		getgenv().IDQuest = 2
	elseif Z >= 700 and game.PlaceId == getgenv().CheckPlaceId3 then
		getgenv().NameMobQuest = "Galley Captain"
		getgenv().NameQuest = "FountainQuest"
		getgenv().IDQuest = 2
	else
		for J, F in pairs(H) do
			for q, c in pairs(F) do
				if not table.find(V, J) then
					local F = c.LevelReq
					for D, r in pairs(c.Task) do
						if Z >= F and F >= C and r > 1 then
							getgenv().NameMobQuest = D
							getgenv().NameQuest = J
							getgenv().IDQuest = q
							C = F
						end
					end
				end
			end
		end
	end
end
function CountQuest()
	local Z = {}
	for C, C in pairs(H) do
		for J, J in pairs(C) do
			for F, q in pairs(J.Task) do
				if F == getgenv().mobv then
					for J, J in pairs(C) do
						if J.LevelReq <= t.Data.Level.Value and J.Name ~= "Town Raid" then
							for C, F in pairs(J.Task) do
								if F > 1 then
									table.insert(Z, C)
								end
							end
						end
					end
				end
			end
		end
	end
	return Z
end
local Z = require(game.ReplicatedStorage:WaitForChild("GuideModule"))
function DontQuest()
	return Z.Data and Z.Data.QuestData ~= nil
end
function GetNameDoubleQuest()
	if DontQuest() then
		for C, J in next, Z.Data.QuestData.Task, nil do
			return C
		end
	end
end
function DoubleQuest()
	wait(0.5)
	B()
	local B = {}
	if DontQuest() and GetNameDoubleQuest() == getgenv().NameMobQuest and #CountQuest() >= 2 then
		for C, J in pairs(H) do
			for F, F in pairs(J) do
				for q in pairs(F.Task) do
					if tostring(q) == getgenv().mobv then
						for F, q in pairs(J) do
							for J, c in pairs(q.Task) do
								if J ~= getgenv().mobv and c > 1 then
									B.Name = J
									B.NameQuest = C
									B.ID = F
									return B
								end
							end
						end
					end
				end
			end
		end
	else
		B.Name = getgenv().NameMobQuest
		B.NameQuest = getgenv().NameQuest
		B.ID = getgenv().IDQuest
	end
	return B
end
function CFrameQuest()
	local B = {}
	for C, J in next, H, nil do
		if C ~= "MarineQuest" then
			for F, F in next, J, nil do
				B[F.LevelReq] = C
			end
		end
	end
	getgenv().questpoint = {}
	for C, J in next, Z.Data.NPCList, nil do
		for _i15, q in next, J.Levels, nil do
			local F = B[q]
			if C.Parent.Name ~= "Marine Leader" and F and not getgenv().questpoint[F] then
				getgenv().questpoint[F] = CFrame.new(J.Position)
			end
		end
	end
	getgenv().questpoint.SkyExp1Quest = CFrame.new(-7857.28516, 5544.34033, -382.321503)
end
local function B(C)
	local J = Z.Data.QuestData
	local F, q, c = J and (next(J.Task)), 0, {}
	for _i16, r in pairs(Z.Data.NPCList) do
		if not table.find(V, r.InternalQuestName) then
			for V, n in pairs(r.Levels) do
				local D = H[r.InternalQuestName][V]
				if D then
					local u, W = next(D.Task)
					if W and W > 1 and n <= C and n >= q then
						c = {
							Level = n,
							Name = r.NPCName,
							QuestName = r.InternalQuestName,
							Pos = r.Position,
							Id = V,
							Mob = u,
						}
						if F == u and V > 1 then
							J = H[r.InternalQuestName][V - 1]
							if J and J.Task then
								for H, C in pairs(J.Task) do
									if H ~= F and C > 1 then
										c.Mob = H
										c.Id = V - 1
										break
									end
								end
							end
						end
						q = n
					end
				end
			end
		end
	end
	return c
end

TakeQuestLevel = function()
	local V = B(t.Data.Level.Value)
	if getgenv().DebugFarmLevel then
		print(("[TakeQuestLevel] Level=%s Found=%s Pos=%s Mob=%s QuestName=%s"):format(
			tostring(t.Data.Level.Value),
			tostring(V ~= nil),
			tostring(V and V.Pos),
			tostring(V and V.Mob),
			tostring(V and V.QuestName)
		))
	end
	if not V or not V.Pos then
		return
	end
	local H, B, C =
		typeof(V.Pos) == "CFrame" and V.Pos.Position or V.Pos,
		t.Character and (t.Character:FindFirstChild("HumanoidRootPart")),
		t.Character and (t.Character:FindFirstChild("Humanoid"))
	if not B or not C then
		return
	end
	if (H - B.Position).Magnitude <= 8 and C.Health > 0 then
		wait(2)
		CommF:InvokeServer("StartQuest", tostring(V.QuestName), V.Id)
	else
		toTarget(CFrame.new(H) * CFrame.new(0, 4, 2), true)
	end
end

GetLevelQuestMob = function()
	local ok, info = pcall(B, t.Data.Level.Value)
	if ok and info and info.Mob then
		return info.Mob
	end
end

function DetectPartSpawnMob(V, H)
	local function B(C)
		return C:gsub(" %p?Lv%.? %d+%p?", "")
	end
	local C = string.find(V, "Lv.") and (B(V)) or V
	for _i17, F in pairs(TableMobSpawn) do
		if F:IsA("Part") then
			local J = string.find(F.Name, "Lv.") and (B(F.Name)) or F.Name
			if (J == V or J == C) and (not H or not F:FindFirstChild("Ignored")) then
				return F
			end
		end
	end
	for _i18, F in pairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
		if F:IsA("Part") then
			local J = string.find(F.Name, "Lv.") and (B(F.Name)) or F.Name
			if (J == V or J == C) and (not H or not F:FindFirstChild("Ignored")) then
				table.insert(TableMobSpawn, F)
				return F
			end
		end
	end
	for _i19, F in pairs(getnilinstances()) do
		if F:IsA("Part") then
			local J = string.find(F.Name, "Lv.") and (B(F.Name)) or F.Name
			if (J == V or J == C) and (not H or not F:FindFirstChild("Ignored")) then
				table.insert(TableMobSpawn, F)
				return F
			end
		end
	end
	return nil
end
function DeleteIgnoredMobSpawn()
	for V, V in pairs(TableMobSpawn) do
		if V:FindFirstChild("Ignored") then
			V.Ignored:Destroy()
		end
	end
end
function DetectNameTablePart(V)
	for H, H in next, V, nil do
		if not table.find(N, H) then
			return H
		end
	end
end
function TeleportSpawnMob(V)
	if typeof(V) == "table" then
		if #N >= #V then
			N = {}
			return
		end
		local H = DetectPartSpawnMob(DetectNameTablePart(V))
		if H then
			toTarget(H.CFrame * CFrame.new(0, 60, 0))
			wait(0.5)
		end
	else
		wait(0.5)
		local H = DetectPartSpawnMob(V, true)
		if H then
			if (H.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100 or (DetectMob(V)) then
				Instance.new("IntValue", H).Name = "Ignored"
			end
			toTarget(H.CFrame * CFrame.new(0, 60, 0))
		else
			DeleteIgnoredMobSpawn()
		end
	end
end
function QuestBoneAndkatakuri(V, H)
	local B = getgenv().questpoint[V]
	if not B then
		CFrameQuest()
		task.wait(1.5)
		B = getgenv().questpoint[V]
		if not B then
			return
		end
	end
	local C, J =
		t.Character and (t.Character:FindFirstChild("HumanoidRootPart")),
		t.Character and (t.Character:FindFirstChildOfClass("Humanoid"))
	if not C or not J then
		return
	end
	if (B.Position - C.Position).Magnitude <= 8 then
		if J.Health > 0 then
			CommF:InvokeServer("StartQuest", V, H)
			task.wait(0.5)
		end
	else
		toTarget(B * CFrame.new(0, 4, 2), true)
	end
end
local V = { "Control-Control", "Buddha-Buddha", "Diamond-Diamond", "Falcon-Falcon" }
local function H(B, C)
	local J = t.PlayerGui.Main.Skills[B]:FindFirstChild(C)
	if not J then
		return false
	end
	return J:IsA("Frame") and J.Title.TextColor3 == Color3.new(1, 1, 1) and J.Cooldown.Size == UDim2.new(0, 0, 1, -1)
		or J.Cooldown.Size == UDim2.new(1, 0, 1, -1)
end
local function B(C)
	if H(C, "Z") then
		local H = game:GetService("VirtualInputManager")
		H:SendKeyEvent(true, "Z", false, game)
		H:SendKeyEvent(false, "Z", false, game)
	end
end
local function H(C)
	local J = t.PlayerGui.Main.Skills[C.Name]
	if not J then
		return nil
	end
	for F, F in ipairs(J:GetChildren()) do
		if
			F:IsA("Frame")
			and F.Name ~= "Template"
			and (F.Name ~= "Z" or F.Name == "Z" and not table.find(V, C.Name))
			and Settings["Select Skills " .. C.ToolTip]
			and Settings["Select Skills " .. C.ToolTip][F.Name]
			and (
				F.Title.TextColor3 == Color3.new(1, 1, 1) and F.Cooldown.Size == UDim2.new(0, 0, 1, -1)
				or F.Cooldown.Size == UDim2.new(1, 0, 1, -1)
			)
		then
			return F.Name
		end
	end
end
function UsedualFlock()
	equiptool(NameWeapon(Settings["Select Weapon"] or "Melee"))
end
function FarmMastery(V)
	if not V or not V:FindFirstChild("Humanoid") or not V:FindFirstChild("HumanoidRootPart") then
		return
	end
	getgenv().AimPos = V.HumanoidRootPart.CFrame
	if not Settings["Farm Mastery"] then
		UsedualFlock()
		return
	end
	if V.Humanoid.Health / V.Humanoid.MaxHealth > (Settings["Health %"] or 100) / 100 then
		UsedualFlock()
		return
	end
	local C = Settings["Select Method Farm Mastery"]
	local J, F = NameWeapon(C), NameWeapon(C, true)
	if not J or not F then
		return
	end
	if C == "Gun" and (t.Character:FindFirstChild(J)) then
		ShootM1(V)
	end
	equiptool(J)
	if J == "Control-Control" then
		C = workspace._WorldOrigin:FindFirstChild("Globe")
		if not C or t:DistanceFromCharacter(C.Position) > C.AB.CurveSize0 / 1.75 then
			B(J)
			return
		end
	elseif J == "Buddha-Buddha" then
		if not t.Character.HumanoidRootPart:FindFirstChild("Buddha") then
			B(J)
			return
		end
	elseif J == "Diamond-Diamond" then
		if not t.Character:FindFirstChild("DiamondBody") then
			B(J)
			return
		end
	elseif J == "Falcon-Falcon" then
		if not t.Character:FindFirstChild("FalconWings") then
			B(J)
			return
		end
	end
	C = H(F)
	if C then
		V, J = Settings["Skill " .. C .. " " .. F.ToolTip] or 0.5, game:GetService("VirtualInputManager")
		J:SendKeyEvent(true, C, false, game)
		if Settings["Use skill fast dont hold"] then
			task.wait(0.05)
		else
			task.wait(V)
		end
		J:SendKeyEvent(false, C, false, game)
	end
end
getgenv().StackFarm = true
getgenv().StackFarmOther = true
StackFarm = getgenv().StackFarm
StackFarmOther = getgenv().StackFarmOther
function DetectMobAura()
	local V, H = typeof(Settings["Distance Farm Aura"]) ~= "number" and (tonumber(Settings["Distance Farm Aura"]))
		or Settings["Distance Farm Aura"]
		or 300
	for _i20, C in pairs(game.Workspace.Enemies:GetChildren()) do
		if IsMobAlive(C) then
			local B = (
				C.HumanoidRootPart.Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position
			).magnitude
			if B < V then
				V, H = B, C.Name
			end
		end
	end
	return H
end
getgenv().StackFarm = true
getgenv().YPosFruit = 20
function CheckCDSkillTransformation(V, H)
	local B, C, J = next, game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills[V.Name]:GetChildren()
	for F, F in B, C, J do
		if F:IsA("Frame") then
			if
				F.Name ~= "Template"
					and not string.find(F.Title.Text, "Transformation")
					and H[F.Name]
					and F.Title.TextColor3 == Color3.new(1, 1, 1)
					and F.Cooldown.Size == UDim2.new(0, 0, 1, -1)
				or F.Cooldown.Size == UDim2.new(1, 0, 1, -1)
			then
				return F, Settings["Skill " .. F.Name .. " " .. V.ToolTip]
			end
		end
	end
end
function AutoAllSkill(V)
	local V, H, B, C, J =
		NameWeapon("Melee", true) or false,
		NameWeapon("Sword", true) or false,
		NameWeapon("Blox Fruit", true) or false,
		NameWeapon("Gun", true) or false,
		game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills
	if V and not J:FindFirstChild(V.Name) then
		equiptool(V.Name)
		return
	end
	if H and not J:FindFirstChild(H.Name) then
		equiptool(H.Name)
		return
	end
	if B and not J:FindFirstChild(B.Name) then
		equiptool(B.Name)
		return
	end
	if C and not J:FindFirstChild(C.Name) then
		equiptool(C.Name)
		return
	end
	J = (function() if V and (CheckCDSkillTransformation(V, Settings["Select Skills " .. V.ToolTip]))
		then return (CheckCDSkillTransformation(V, Settings["Select Skills " .. V.ToolTip]))
		else return (function() if H and (CheckCDSkillTransformation(H, Settings["Select Skills " .. H.ToolTip]))
			then return (CheckCDSkillTransformation(H, Settings["Select Skills " .. H.ToolTip]))
			else return (function() if C and (CheckCDSkillTransformation(C, Settings["Select Skills " .. C.ToolTip]))
				then return (CheckCDSkillTransformation(C, Settings["Select Skills " .. C.ToolTip]))
				else return (function() if B and (CheckCDSkillTransformation(B, Settings["Select Skills " .. B.ToolTip]))
					then return (CheckCDSkillTransformation(B, Settings["Select Skills " .. B.ToolTip]))
					else return nil end end)() end end)() end end)() end end)()
	if J then
		B = J.Parent.Name
		equiptool(B)
		if t.Character:FindFirstChild(B) then
			game:GetService("VirtualInputManager"):SendKeyEvent(true, J.Name, false, game)
			if Settings["Use skill fast dont hold"] then
				task.wait(0.05)
			else
				task.wait(HoldDelay(J.Name, B))
			end
			game:GetService("VirtualInputManager"):SendKeyEvent(false, J.Name, false, game)
		end
	end
end
local V, H =
	require(game:GetService("ReplicatedStorage"):WaitForChild("ItemReplicationService")),
	require(game:GetService("ReplicatedStorage"):WaitForChild("ItemConfig"))
local function B()
	local C, J = {}, require(game:GetService("ReplicatedStorage"):WaitForChild("ItemReplicationService")).KEYS
	for F, F in V:GetItems(J.QUANTITY) do
		if F.Value and F.Value > 0 then
			local q, c = pcall(function()
				return H.match(F.ItemId):unwrap()
			end)
			if q and c and c.Display then
				local H, q = c.Display.Category, c.Index and c.Index.StorageKey
				local D, r =
					(function() if H == "Blox Fruit"
						then return q or c.Display.Name or "ItemId_" .. F.ItemId
						else return c.Display.Name or q or "ItemId_" .. F.ItemId end end)(),
					V:ReadItem(J.MASTERY, F.ItemId, F.NetworkedUID) or 0
				table.insert(
					C,
					{ Name = D, Type = H, Count = F.Value, Mastery = r, ItemId = F.ItemId, UID = F.NetworkedUID }
				)
			end
		end
	end
	return C
end
do
	local V
	local H = 0
	function CheckItemInventory(C)
		if not V or tick() - H > 1 then
			V = {}
			for J, J in B() do
				V[J.Name] = true
			end
			H = tick()
		end
		return V[C] == true
	end
end
function DetectModelDestroyTyrant()
	local V, H, C =
		next,
		(workspace.Map:FindFirstChild("TikiOutpost") and (workspace.Map.TikiOutpost.IslandModel:FindFirstChild(
			"EagleBossArena",
			true
		))):GetChildren()
	for J, J in V, H, C do
		if J.Name == "Tree" and not J:GetAttribute("AlreadyDestroyedClient") then
			return J
		end
	end
end
(function()
	local V = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	return {
		encode = function(H)
			return (H:gsub(".", function(C)
				local J, F = C:byte(), ""
				for C = 8, 1, -1 do
					F = F .. ( J % 2 ^ C - J % 2 ^ (C - 1) > 0 and "1" or "0")
				end
				return F
			end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(C)
				if #C < 6 then
					return ""
				end
				local J = 0
				for F = 1, 6, 1 do
					J = J + ( C:sub(F, F) == "1" and 2 ^ (6 - F) or 0)
				end
				return V:sub(J + 1, J + 1)
			end) .. ({ "", "==", "=" })[#H % 3 + 1]
		end,
		decode = function(H)
			return string
				.gsub(H, "[^" .. V .. "=]", "")
				:gsub(".", function(H)
					if H == "=" then
						return ""
					end
					local C, J = V:find(H) - 1, ""
					for V = 6, 1, -1 do
						J = J .. ( C % 2 ^ V - C % 2 ^ (V - 1) > 0 and "1" or "0")
					end
					return J
				end)
				:gsub("%d%d%d?%d?%d?%d?%d?%d?", function(V)
					if #V ~= 8 then
						return ""
					end
					local H = 0
					for C = 1, 8, 1 do
						H = H + ( V:sub(C, C) == "1" and 2 ^ (8 - C) or 0)
					end
					return string.char(H)
				end)
		end,
	}
end)()
local V = "https://raw.banana-hub.xyz/api"
local function H(C, J)
	local J
	local F, F = pcall(function()
		J =
			ExploitReq({ Url = ("%s/data/recent?name=%s&limit=%s"):format(V, C, 100):gsub(" ", "%%20"), Method = "GET" })
	end)
	if F then
		return false
	end
	return J.Body
end
local V
function SpecialHop(C)
	if getgenv().Key and #getgenv().Key == 32 then
		return
	end
	if V and tick() - V < 5 then
		return
	end
	local J, F = {}, H(C, 700)
	if not F then
		return
	end
	Servers = game:GetService("HttpService"):JSONDecode(F)
	for H, q in next, Servers.data, nil do
		if q and q.name == C then
			table.insert(J, H)
		end
	end
	V = tick()
	if #J > 0 then
		F = {}
		for V, V in next, Servers.data, nil do
			if V and V.name == C then
				local H, C, J, q, q = V.jobid, V.Players, V.placeid, f()
				H = (function() if string.find(H, "BananaCat") then return (q(H)) else return H end end)()
				if
					H
					and H ~= game.JobId
					and not table.find(F, H)
					and not CheckIsplayingRaid()
					and not Settings[H]
					and (C and C < game.Players.MaxPlayers or not V.Players)
					and (J and game.PlaceId == J or not J)
				then
					table.insert(F, H)
					game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", tostring(H))
					SaveSettings(tostring(H), true)
					getgenv().limit_type("clearAll")
				end
			end
		end
	end
end
function FarmMethod()
	local f, V, H = Settings["Select Method Farm"]
	local C, J = 9999, 2
	if f == "Farm Katakuri" then
		C, V, H = 2275, y, "CakeQuest2"
	elseif f == "Farm Bones" then
		C, V, H = 2050, e, "HauntedQuest2"
	elseif f == "Farm Tyrant of the Skies" then
		C, V, H = 2575, Y, "TikiQuest3"
	else
		V = (function() if f == "Aura Farm" and (DetectMobAura()) then return { DetectMobAura() } else return V end end)()
	end
	if Settings["Farm Material"] then
		V = NameMaterials[Settings["Select Material"]]
		if not NameWorldMaterials[Settings["Select Material"]][game.PlaceId] then
			f = NameWorldMaterials[Settings["Select Material"]][getgenv().CheckPlaceId2]
				or NameWorldMaterials[Settings["Select Material"]][getgenv().CheckPlaceId3]
				or NameWorldMaterials[Settings["Select Material"]][getgenv().CheckPlaceId]
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(f)
			return
		end
	end
	f = V or (GetNameDoubleQuest()) or (GetLevelQuestMob and GetLevelQuestMob()) or ""
	if getgenv().DebugFarmLevel then
		print(("[FarmMethod] HasQuest=%s f=%s"):format(tostring(HasQuest()), tostring(f)))
	end
	if not HasQuest() and typeof(f) == "string" then
		TakeQuestLevel()
	else
		if
			Settings["Auto Quest [Katakuri/Bone/Tyrant]"]
			and t.Data.Level.Value >= C
			and not HasQuest()
		then
			QuestBoneAndkatakuri(H, J)
			return
		end
		if not Settings["Farm Material"] and Settings["Select Method Farm"] == "Farm Tyrant of the Skies" then
			if CheckNameBoss("Tyrant of the Skies") then
				V = CheckNameBoss("Tyrant of the Skies")
				repeat
					task.wait()
					sizepart(V)
					if
						game:GetService("Players").LocalPlayer.PlayerGui.TransformationHUD.ImageLabel.Visible
						and (Settings["Auto Finish Train Quest"] or Settings["Auto Finish Train Draco Quest"])
					then
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					elseif Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
					UsedualFlock()
					ClickM1(V)
				until not IsMobAlive(V) or not Settings["Start Farm"] or not StackFarm
				return
			else
				local V = workspace:FindFirstChild("Map", true)
					and (workspace.Map:FindFirstChild("TikiOutpost", true))
					and (workspace.Map.TikiOutpost:FindFirstChild("IslandModel", true))
				if V then
					local Y, H, C, J =
						V:FindFirstChild("Eye1", true),
						V:FindFirstChild("Eye2", true),
						V:FindFirstChild("Eye3", true),
						V:FindFirstChild("Eye4", true)
					if
						Y
						and H
						and C
						and J
						and Y.Transparency == 0
						and H.Transparency == 0
						and C.Transparency == 0
						and J.Transparency == 0
					then
						local V = DetectModelDestroyTyrant()
						if V then
							if t:DistanceFromCharacter(V.WorldPivot.Position) > 10 then
								toTarget(V.WorldPivot)
							elseif CheckItemInventory("Skull Guitar") then
								if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Skull Guitar" then
									game:GetService("ReplicatedStorage").Remotes.CommF_
										:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Skull Guitar" }))
								else
									equiptool(NameWeapon("Gun"))
									getgenv().ClickWorldPos(V.WorldPivot.Position)
								end
							else
								getgenv().AimPos = V.WorldPivot
								AutoAllSkill()
							end
						end
						return
					end
				end
			end
		end
		if
			not Settings["Farm Material"]
			and Settings["Select Method Farm"] == "Farm Katakuri"
			and not Settings["Ignore Attack Katakuri"]
		then
			if CheckNameBoss("Cake Prince") then
				local V = CheckNameBoss("Cake Prince")
				repeat
					task.wait()
					sizepart(V)
					if
						game:GetService("Players").LocalPlayer.PlayerGui.TransformationHUD.ImageLabel.Visible
						and (Settings["Auto Finish Train Quest"] or Settings["Auto Finish Train Draco Quest"])
					then
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					elseif Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
					UsedualFlock()
					ClickM1(V)
				until not IsMobAlive(V) or not Settings["Start Farm"] or not StackFarm
				return
			else
				spawn(function()
					if Settings["Hop Find Katakuri"] then
						SpecialHop("Cake Prince")
					end
				end)
			end
		end
		local V = DetectMob(f)
		if not V then
			if typeof(f) == "table" then
				if #N >= #f then
					N = {}
					return
				end
				local Y = DetectNameTablePart(f)
				local H = DetectPartSpawnMob(Y)
				if H then
					table.insert(N, Y)
					repeat
						task.wait()
						toTarget(H.CFrame * CFrame.new(0, 60, 0))
					until (H.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob(f))
						or not Settings["Start Farm"]
						or not StackFarm
					wait(1)
				end
			else
				local Y = DetectPartSpawnMob(f, true)
				if Y then
					Instance.new("IntValue", Y).Name = "Ignored"
					repeat
						task.wait()
						toTarget(Y.CFrame * CFrame.new(0, 60, 0))
					until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob(f))
						or not Settings["Start Farm"]
						or not StackFarm
					wait(1)
				else
					DeleteIgnoredMobSpawn()
				end
			end
		else
			repeat
				task.wait()
				sizepart(V)
				BringMob(V)
				FarmMastery(V)
				ClickM1(V)
				if
					game:GetService("Players").LocalPlayer.PlayerGui.TransformationHUD.ImageLabel.Visible
					and (Settings["Auto Finish Train Quest"] or Settings["Auto Finish Train Draco Quest"])
				then
					toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				elseif Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(V.HumanoidRootPart.CFrame * CFrame.new(-7, getgenv().YPosFruit, 0))
				else
					toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(V) or not Settings["Start Farm"] or not StackFarm
			if getgenv().QuestTrainer and getgenv().QuestTrainer.CountKillMob then
				getgenv().QuestTrainer.CountKillMob = getgenv().QuestTrainer.CountKillMob + 1
			end
		end
	end
end
-- [Cafe hub FIX] Watchdog: StackFarm bi cac toggle chuoi (Auto New World, Auto Elite Hunter, ...) dat = false
-- khi chung chay. Neu khong con toggle chuoi nao bat ma StackFarm van false (do toggle do loi/tat giua chung)
-- thi farm se dung vinh vien, nhin nhu "vua bat Start Farm da tu tat". Tu khoi phuc sau 5s.
task.spawn(function()
	local stuckSince = nil
	while task.wait(1) do
		if Settings["Start Farm"] then
			if not StackFarm then
				if not stuckSince then stuckSince = tick() end
				if tick() - stuckSince > 5 then StackFarm = true stuckSince = nil end
			else stuckSince = nil end
		else stuckSince = nil end
	end
end)
spawn(function()
	while task.wait() do
		local f, f = pcall(function()
			-- [Cafe hub FIX] Cho nhan vat hoi sinh xong (co HRP + con song) moi farm.
			-- Truoc day chet/respawn giua chung -> t.Character.HumanoidRootPart = nil -> FarmMethod loi
			-- lien tuc, farm dung im, nhin nhu toggle tu tat.
			if Settings["Start Farm"] and StackFarm then
				local ch = t.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 then FarmMethod() end
			end
		end)
		if f then
			print(f)
		end
	end
end)
stackFarmMain = Main.CreatePage({ Page_Name = "Stack Farming", Page_Title = "Stack Farming" })
AutoWorldSection = stackFarmMain.CreateSection("Auto World")
AutoWorldSection.CreateToggle(
	{ Title = "Auto New World", Desc = nil, Default = Settings["Auto New World"] or false },
	function(f)
		SaveSettings("Auto New World", f)
	end
)
AutoWorldSection.CreateToggle(
	{ Title = "Auto Third World", Desc = nil, Default = Settings["Auto Third World"] or false },
	function(f)
		SaveSettings("Auto Third World", f)
	end
)
getgenv().GetTime = nil
NotiGetTime = true
function timeToSeconds(f)
	local V, Y, H = f:match("^(%d+):(%d+):(%d+)$")
	if not V then
		Y, H = f:match("^(%d+):(%d+)$")
		V = 0
	end
	return tonumber(V) * 3600 + tonumber(Y) * 60 + tonumber(H)
end
function secondsToTime(f)
	local V, Y, H = math.floor(f / 3600), math.floor(f % 3600 / 60), f % 60
	return string.format("%d:%02d:%02d", V, Y, H)
end
function DetectPresent()
	for f, f in t.Backpack:GetChildren() do
		if string.find(f.Name, "Holiday Gift") then
			return f
		end
	end
	for f, f in t.Character:GetChildren() do
		if string.find(f.Name, "Holiday Gift") then
			return f
		end
	end
end
function DetectPresentStore()
	for f, f in t.Backpack:GetChildren() do
		if string.find(f.Name, "Holiday Gift") and not f:FindFirstChild("Ignored") then
			return f
		end
	end
	for f, f in t.Character:GetChildren() do
		if string.find(f.Name, "Holiday Gift") and not f:FindFirstChild("Ignored") then
			return f
		end
	end
end
function GetCountDownTime()
	if not getgenv().GetTime and not game.workspace:FindFirstChild("Countdown") then
		return "Go Get Time"
	end
	if workspace:FindFirstChild("Countdown") and (workspace.Countdown.SurfaceGui.TextLabel.Text:find("START")) then
		return 0
	end
	local f = workspace:FindFirstChild("Countdown") and workspace.Countdown.SurfaceGui.TextLabel.Text
		or (secondsToTime(getgenv().GetTime))
	if tonumber(f:split(":")[1]) == 0 then
		return tonumber(f:split(":")[2])
	else
		return 55
	end
end
function getGift()
	if not workspace._WorldOrigin:FindFirstChild("Present") then
		return
	end
	for f, f in pairs(workspace._WorldOrigin:GetChildren()) do
		if
			f.Name == "Present"
			and (f:FindFirstChild("Highlight"))
			and (f:FindFirstChild("Box"))
			and (f.Box:FindFirstChild("ProximityPrompt"))
		then
			return f
		end
	end
end
StackDevilFruitSection = stackFarmMain.CreateSection("Devil Fruit")
StackDevilFruitSection.CreateToggle(
	{
		Title = "Collect Chest When Server Spawn\10God's Chalice or Fist of Darkness",
		Desc = nil,
		Default = Settings["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"] or false,
	},
	function(f)
		SaveSettings("Collect Chest When Server Spawn God's Chalice or Fist of Darkness", f)
	end
)
StackDevilFruitSection.CreateToggle(
	{ Title = "Teleport To Fruit", Desc = nil, Default = Settings["Teleport To Fruit"] or false },
	function(f)
		SaveSettings("Teleport To Fruit", f)
	end
)
StackDevilFruitSection.CreateToggle(
	{
		Title = "Teleport To Fruit [ Hop Server ]",
		Desc = nil,
		Default = Settings["Teleport To Fruit [ Hop Server ]"] or false,
	},
	function(f)
		SaveSettings("Teleport To Fruit [ Hop Server ]", f)
	end
)
EventGameSection = stackFarmMain.CreateSection("Event Game")
EventGameSection.CreateToggle(
	{ Title = "Auto Factory", Desc = nil, Default = Settings["Auto Factory"] or false },
	function(f)
		SaveSettings("Auto Factory", f)
	end
)
EventGameSection.CreateToggle(
	{ Title = "Auto Pirate Raid", Desc = nil, Default = Settings["Auto Pirate Raid"] or false },
	function(f)
		SaveSettings("Auto Pirate Raid", f)
	end
)
BossRipIndraSection = stackFarmMain.CreateSection("Boss Rip Indra")
BossRipIndraSection.CreateToggle(
	{ Title = "Auto Elite Hunter", Desc = nil, Default = Settings["Auto Elite Hunter"] or false },
	function(f)
		SaveSettings("Auto Elite Hunter", f)
	end
)
BossRipIndraSection.CreateToggle(
	{
		Title = 'Hop Server Elite Hunter"',
		Desc = "Hop if u have God chalice and teleport in safezone",
		Default = Settings["Hop Server Elite Hunter"] or false,
	},
	function(f)
		SaveSettings("Hop Server Elite Hunter", f)
	end
)
BossRipIndraSection.CreateToggle(
	{ Title = "Auto Touch Pad Haki", Desc = nil, Default = Settings["Auto Touch Pad Haki"] or false },
	function(f)
		SaveSettings("Auto Touch Pad Haki", f)
	end
)
BossRipIndraSection.CreateToggle(
	{ Title = "Auto Summon Rip Indra", Desc = nil, Default = Settings["Auto Summon Rip Indra"] or false },
	function(f)
		SaveSettings("Auto Summon Rip Indra", f)
	end
)
BossRipIndraSection.CreateToggle(
	{ Title = "Attack Rip Indra", Desc = nil, Default = Settings["Attack Rip Indra"] or false },
	function(f)
		SaveSettings("Attack Rip Indra", f)
	end
)
BossSoulReaperSection = stackFarmMain.CreateSection("Boss Soul Reaper")
BossSoulReaperSection.CreateToggle(
	{ Title = "Attack Soul Reaper", Desc = nil, Default = Settings["Attack Soul Reaper"] or false },
	function(f)
		SaveSettings("Attack Soul Reaper", f)
	end
)
BossSoulReaperSection.CreateToggle(
	{ Title = "Summon Soul Reaper", Desc = nil, Default = Settings["Summon Soul Reaper"] or false },
	function(f)
		if f and not Settings["Attack Soul Reaper"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Attack Soul Reaper Plz", ShowTime = 5 })
		end
		SaveSettings("Summon Soul Reaper", f)
	end
)
BossDoughKingSection = stackFarmMain.CreateSection("Boss Dough King")
BossDoughKingSection.CreateToggle(
	{ Title = "Attack Dough King", Desc = nil, Default = Settings["Attack Dough King"] or false },
	function(f)
		SaveSettings("Attack Dough King", f)
	end
)
BossDoughKingSection.CreateToggle(
	{ Title = "Summon Dough King", Desc = nil, Default = Settings["Summon Dough King"] or false },
	function(f)
		if f and not Settings["Attack Dough King"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Attack Dough King Plz", ShowTime = 5 })
		end
		if f then
			spawn(function()
				while Settings["Summon Dough King"] and (task.wait()) do
					if DetectItemPlr("Sweet Chalice") then
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CakePrinceSpawner")
					end
				end
			end)
		end
		SaveSettings("Summon Dough King", f)
	end
)
BossDoughKingSection.CreateToggle(
	{ Title = "Hop Find Dough King", Desc = nil, Default = Settings["Hop Find Dough King"] or false },
	function(f)
		if f and not Settings["Attack Dough King"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Attack Dough King Plz", ShowTime = 5 })
		end
		SaveSettings("Hop Find Dough King", f)
	end
)
BossDarkbeardSection = stackFarmMain.CreateSection("Boss Darkbeard")
BossDarkbeardSection.CreateToggle(
	{ Title = "Attack Darkbeard", Desc = nil, Default = Settings["Attack Darkbeard"] or false },
	function(f)
		SaveSettings("Attack Darkbeard", f)
	end
)
BossDarkbeardSection.CreateToggle(
	{ Title = "Summon Darkbeard", Desc = nil, Default = Settings["Summon Darkbeard"] or false },
	function(f)
		if f and not Settings["Attack Darkbeard"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Attack Darkbeard Plz", ShowTime = 5 })
		end
		SaveSettings("Summon Darkbeard", f)
	end
)
BossDarkbeardSection.CreateToggle(
	{ Title = "Hop Find Darkbeard", Desc = nil, Default = Settings["Hop Find Darkbeard"] or false },
	function(f)
		if f and not Settings["Attack Darkbeard"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Attack Darkbeard Plz", ShowTime = 5 })
		end
		SaveSettings("Hop Find Darkbeard", f)
	end
)
function GetPathFruit()
	local f, V, Y = next, game.Workspace:GetChildren()
	for H, H in f, V, Y do
		if (H:IsA("Tool") or (H:IsA("Model"))) and (string.find(H.Name, "Fruit")) and (H:FindFirstChild("Handle")) then
			return H
		end
	end
end
function GetPirateRaid(f)
	for V, V in ipairs(((function() if f then return game.ReplicatedStorage else return game.workspace.Enemies end end)()):GetChildren()) do
		if
			V:IsA("Model")
			and V.Name ~= "Oni2"
			and not string.find(V.Name, "Boss")
			and not string.find(V.Name, "Friend")
			and not string.find(V.Name, "Wraith")
			and V.Name ~= "rip_indra True Form"
			and (IsMobAlive(V))
			and (V.HumanoidRootPart.Position - Vector3.new(-5543, 313, -2964)).magnitude < 1000
		then
			return V
		end
	end
end
function DetectButtons()
	local f, V, Y = next, game:GetService("Workspace").Map["Boat Castle"].Summoner.Circle:GetChildren()
	for H, H in f, V, Y do
		if H:IsA("Part") and H.Part.BrickColor.Name ~= "Lime green" then
			return H
		end
	end
end
local f = { "Winter Sky", "Pure Red", "Snow White" }
function IsMisisngLegHaki(V)
	V = V and {}
	local Y
	for H, H in pairs(CommF:InvokeServer("getColors")) do
		if table.find(f, H.HiddenName) and not H.Unlocked then
			if V then
				table.insert(V, H.HiddenName)
			else
				Y = (function() if not Y then return H.HiddenName else return Y .. ", " .. H.HiddenName end end)()
			end
		end
	end
	if V then
		return V
	end
	return Y
end
function TouchPadHaki()
	local f = DetectButtons()
	if f then
		if f.BrickColor.Name == "Hot pink" then
			game:GetService("ReplicatedStorage").Modules.Net
				:FindFirstChild("RF/FruitCustomizerRF")
				:InvokeServer(unpack({ [1] = { StorageName = "Winter Sky", Type = "AuraSkin", Context = "Equip" } }))
			toTarget(f.CFrame)
			wait(2)
		elseif f.BrickColor.Name == "Really red" then
			game:GetService("ReplicatedStorage").Modules.Net
				:FindFirstChild("RF/FruitCustomizerRF")
				:InvokeServer(unpack({ [1] = { StorageName = "Pure Red", Type = "AuraSkin", Context = "Equip" } }))
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("activateColor", "Pure Red")
			toTarget(f.CFrame)
			wait(2)
		elseif f.BrickColor.Name == "Oyster" then
			game:GetService("ReplicatedStorage").Modules.Net
				:FindFirstChild("RF/FruitCustomizerRF")
				:InvokeServer(unpack({ [1] = { StorageName = "Snow White", Type = "AuraSkin", Context = "Equip" } }))
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("activateColor", "Snow White")
			toTarget(f.CFrame)
			wait(2)
		end
	end
end
getgenv().CheckCountItem = function(f, V)
	local Y, H, C = next, B()
	for J, J in Y, H, C do
		if J.Name == f and J.Count and J.Count >= V then
			return true
		end
	end
	return false
end
function getbackpack()
	mybackpack = {}
	local f, V, Y = next, game.Players.LocalPlayer.Backpack:GetChildren()
	for H, H in f, V, Y do
		if H:IsA("Tool") and (table.find(whitelistedfruit, H.Name)) then
			table.insert(mybackpack, H.Name)
		end
	end
	f, Y, V = next, game.Players.LocalPlayer.Character:GetChildren()
	for H, H in f, Y, V do
		if H:IsA("Tool") and (table.find(whitelistedfruit, H.Name)) then
			table.insert(mybackpack, H.Name)
		end
	end
	return mybackpack
end
function CheckFruitplr()
	local f
	for V, V in pairs(t.Backpack:GetChildren()) do
		f = (function() if string.find(V.Name, "Fruit") then return V.Name else return f end end)()
	end
	for V, V in pairs(t.Character:GetChildren()) do
		f = (function() if string.find(V.Name, "Fruit") then return V.Name else return f end end)()
	end
	return f
end
function TakeFruitInventory(f)
	local V, Y, H = next, B()
	local C, J = 1 / 0
	for F, F in V, Y, H do
		if F.Type == "Blox Fruit" then
			if not f then
				for f, V in pairs(getgenv().tablefruitausea3) do
					if F.Name == f then
						if tonumber(V) < tonumber(C) then
							C, J = V, f
						end
					end
				end
			elseif not getgenv().tablefruitausea3[F.Name] then
				return F.Name
			end
		end
	end
	return J
end
cframethangdaubuoiredhead = CFrame.new(
	-1926.78772,
	12.1678171,
	1739.80884,
	0.956294656,
	-0.0,
	-0.292404652,
	0,
	1,
	-0.0,
	0.292404652,
	0,
	0.956294656
)
function StopThirdSea()
	if game.PlaceId == getgenv().CheckPlaceId2 and t.Data.Level.Value >= 1500 then
		if game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 3 then
			if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TalkTrevor", "1") ~= 0 then
				if #getbackpack() >= 1 then
					return true
				elseif not CheckFruitplr() and (TakeFruitInventory()) then
					StopStoreFruit = true
					game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadFruit", TakeFruitInventory())
				end
			elseif not game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Check") then
				if CheckNameBoss("Don Swan") then
					return true
				end
			elseif game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Check") == 0 then
				return true
			end
		else
			return true
		end
	end
end
function checkplatebarito()
	return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate1.BrickColor
			== BrickColor.new("Sand yellow")
		then return "Plate1"
		else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate2.BrickColor
				== BrickColor.new("Sand yellow")
			then return "Plate2"
			else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate3.BrickColor
					== BrickColor.new("Sand yellow")
				then return "Plate3"
				else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate4.BrickColor
						== BrickColor.new("Sand yellow")
					then return "Plate4"
					else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate5.BrickColor
							== BrickColor.new("Sand yellow")
						then return "Plate5"
						else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate6.BrickColor
								== BrickColor.new("Sand yellow")
							then return "Plate6"
							else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate7.BrickColor
									== BrickColor.new("Sand yellow")
								then return "Plate7"
								else return (function() if game:GetService("Workspace").Map.Dressrosa.BartiloPlates.Plate8.BrickColor
										== BrickColor.new("Sand yellow")
									then return "Plate8"
									else return nil end end)() end end)() end end)() end end)() end end)() end end)() end end)() end end)()
end
function AutoQuestBarito()
	if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 0 then
		if
			QuestHas("Swan Pirates")
			and (QuestHas("50"))
			and HasQuest()
		then
			local f, V = "Swan Pirate", DetectMob("Swan Pirate")
			if not V then
				if typeof(f) == "table" then
					if #N >= 11 then
						N = {}
						return
					end
					local Y = DetectPartSpawnMob(DetectNameTablePart(f))
					if Y then
						table.insert(N, DetectNameTablePart(f))
						repeat
							wait()
							toTarget(Y.CFrame * CFrame.new(0, 60, 0))
						until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100 or (DetectMob(f))
						wait(1)
					end
				else
					local Y = DetectPartSpawnMob(f, true)
					if Y then
						Instance.new("IntValue", Y).Name = "Ignored"
						repeat
							wait()
							toTarget(Y.CFrame * CFrame.new(0, 60, 0))
						until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100 or (DetectMob(f))
						wait(1)
					else
						DeleteIgnoredMobSpawn()
					end
				end
			else
				repeat
					task.wait()
					sizepart(V)
					BringMob(V)
					UsedualFlock()
					ClickM1(V)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(V)
			end
		elseif
			(t.Character.HumanoidRootPart.Position - CFrame.new(-456.28952, 73.0200958, 299.895966).Position).Magnitude
			> 8
		then
			toTarget(CFrame.new(-456.28952, 73.0200958, 299.895966))
		else
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer(unpack({ [1] = "StartQuest", [2] = "BartiloQuest", [3] = 1 }))
		end
	elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 1 then
		local f = CheckNameBoss("Jeremy")
		if f then
			repeat
				task.wait()
				sizepart(f)
				UsedualFlock()
				ClickM1(f)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(f.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(f)
		end
	elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 2 then
		repeat
			task.wait()
			if (t.Character.HumanoidRootPart.Position - Vector3.new(-1835.65, 10.4325, 1679.75)).Magnitude > 100 then
				toTarget(CFrame.new(-1835.65, 10.4325, 1679.75))
			else
				t.Character.HumanoidRootPart.CFrame =
					game:GetService("Workspace").Map.Dressrosa.BartiloPlates[checkplatebarito()].CFrame
				task.wait()
				firetouchinterest(
					game:GetService("Workspace").Map.Dressrosa.BartiloPlates[checkplatebarito()],
					game.Players.LocalPlayer.Character.HumanoidRootPart,
					0
				)
				firetouchinterest(
					game:GetService("Workspace").Map.Dressrosa.BartiloPlates[checkplatebarito()],
					game.Players.LocalPlayer.Character.HumanoidRootPart,
					1
				)
			end
		until game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 3
	end
end
function SeaThird()
	if
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TalkTrevor", "1") == 0
		and game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Check") == 1
		and game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Zou") == 0
	then
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelZou")
	end
	if game.PlaceId == getgenv().CheckPlaceId2 and t.Data.Level.Value >= 1500 then
		if game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 3 then
			if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TalkTrevor", "1") ~= 0 then
				if #getbackpack() >= 1 then
					toTarget(CFrame.new(-339.79840087891, 331.86065673828, 643.83178710938))
					if
						(
							Vector3.new(-339.79840087891, 331.86065673828, 643.83178710938)
							- t.Character.HumanoidRootPart.Position
						).Magnitude <= 5
					then
						if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TalkTrevor", "1") ~= 1 then
							local f, V, Y = next, getbackpack()
							for H, H in f, V, Y do
								t.Character.Humanoid:EquipTool(game.Players.LocalPlayer.Backpack:FindFirstChild(H))
							end
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TalkTrevor", "1")
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TalkTrevor", "2")
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TalkTrevor", "3")
						end
					end
				elseif not CheckFruitplr() and (TakeFruitInventory()) then
					game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadFruit", TakeFruitInventory())
				end
			elseif
				game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TalkTrevor", "1") == 0
				and game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Check") == 1
				and game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Zou") == 0
			then
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelZou")
			elseif not game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Check") then
				if CheckNameBoss("Don Swan") then
					local f = CheckNameBoss("Don Swan")
					repeat
						task.wait()
						sizepart(f)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(f.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
						UsedualFlock()
						ClickM1(f)
					until not f or not f.Parent or f.Humanoid.Health == 0
				end
			elseif game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Check") == 0 then
				if
					(t.Character.HumanoidRootPart.Position - game:GetService("Workspace").Map.IndraIsland.Part.Position).Magnitude
					> 1000
				then
					toTarget(cframethangdaubuoiredhead)
					if (cframethangdaubuoiredhead.p - t.Character.HumanoidRootPart.Position).Magnitude <= 5 then
						game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("ZQuestProgress", "Begin")
					end
				else
					local f, V, Y = next, workspace.Enemies:GetChildren()
					for H, H in f, V, Y do
						if
							H.Name == "rip_indra"
							and (H:FindFirstChild("HumanoidRootPart"))
							and (H:FindFirstChild("Humanoid"))
							and H.Humanoid.Health > 0
						then
							if
								(H.HumanoidRootPart.Position - t.Character.HumanoidRootPart.Position).Magnitude > 300
							then
								toTarget(H.HumanoidRootPart.CFrame)
							else
								repeat
									task.wait()
									sizepart(H)
									if Settings["Select Weapon"] == "Blox Fruit" then
										toTarget(H.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
									else
										toTarget(H.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
									end
									ClickM1(H)
									UsedualFlock()
								until not workspace.Enemies:FindFirstChild("rip_indra")
							end
						end
					end
				end
			end
		else
			AutoQuestBarito()
		end
	end
end
local f = 0
function PathFindChest()
	local V, Y, H = next, game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()
	for C, C in V, Y, H do
		if C:IsA("Model") and (C:FindFirstChild("Part")) and not C:FindFirstChild("Ignored") then
			return C
		end
	end
end
function GetNearestChest()
	local V, Y, H = next, game:GetService("CollectionService"):GetTagged("_ChestTagged")
	local C, J, F = 1 / 0
	for _i21, c in V, Y, H do
		if not c:GetAttribute("IsDisabled") and not c:FindFirstChild("Ignored") then
			local q = t:DistanceFromCharacter(c.Position)
			if q < C then
				C, J, F = q, i, c
			end
		end
	end
	return F
end
getgenv().DetectRaidCastle = false
getgenv().ValueCollectChestSpawnGod = 0
task.spawn(function()
	while task.wait() do
		local V, V = pcall(function()
			if Settings["Auto New World"] then
				if game.PlaceId == getgenv().CheckPlaceId3 and t.Data.Level.Value >= 700 then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Auto New World")
					if
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Dressrosa") ~= 0
					then
						if game.Workspace.Map.Ice.Door.CanCollide then
							if not t.Character:FindFirstChild("Key") and not t.Backpack:FindFirstChild("Key") then
								if
									(
										CFrame.new(4852.2895507813, 5.651451587677, 718.53070068359).Position
										- t.Character.HumanoidRootPart.Position
									).magnitude < 5
								then
									game.ReplicatedStorage.Remotes.CommF_:InvokeServer(
										"DressrosaQuestProgress",
										"Detective"
									)
									equiptool("Key")
								else
									toTarget(CFrame.new(4852.2895507813, 5.651451587677, 718.53070068359))
								end
							else
								equiptool("Key")
								if t.Character:FindFirstChild("Key") then
									toTarget(game.Workspace.Map.Ice.Door.CFrame)
								end
							end
						elseif CheckNameBoss("Ice Admiral") then
							local Y = CheckNameBoss("Ice Admiral")
							repeat
								task.wait()
								sizepart(Y)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
								end
								ClickM1(Y)
								UsedualFlock()
							until not Y or not Y.Parent or Y.Humanoid.Health == 0 or not Settings["Auto New World"]
						end
					else
						game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelDressrosa")
					end
					return
				end
			end
			if
				Settings["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"]
				and getgenv().GoCollectChest
			then
				StackFarm = false
				StackFarmOther = false
				BananaOwner("Collect Chest When Server Spawn God's Chalice or Fist of Darkness")
				if getgenv().ValueCollectChestSpawnGod >= 10 then
					getgenv().GoCollectChest = false
					getgenv().ValueCollectChestSpawnGod = 0
				end
				local Y = GetNearestChest()
				if Y then
					getgenv().ValueCollectChestSpawnGod = getgenv().ValueCollectChestSpawnGod + 1
					local H
					repeat
						task.wait()
						if
							(game.Players.LocalPlayer.Character.HumanoidRootPart.Position - Y.Position).Magnitude <= 5
						then
							if not H then
								H = (tick())
							elseif tick() - H >= 5 then
								Instance.new("IntValue", Y).Name = "Ignored"
								wait(0.1)
							end
							if not Settings["Use Method Teleport"] then
								game:GetService("VirtualInputManager"):SendKeyEvent(true, "Space", false, game)
								wait()
								game:GetService("VirtualInputManager"):SendKeyEvent(false, "Space", false, game)
							end
							TweenManager.CancelCurrent()
						end
						if Settings["Use Method Teleport"] then
							t.Character.HumanoidRootPart.CFrame = Y.CFrame
							TweenManager.CancelCurrent()
						else
							toTarget(Y.CFrame, true)
						end
					until not Y
						or not Y.Parent
						or not Settings["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"]
						or (Y:GetAttribute("IsDisabled"))
						or (Y:FindFirstChild("Ignored"))
						or not Y:FindFirstChild("TouchInterest")
					return
				else
					local Y = PathFindChest()
					if Y then
						toTarget(Y.Part.CFrame)
						if
							(Y.Part.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (GetNearestChest())
						then
							Instance.new("IntValue", Y).Name = "Ignored"
						end
					else
						for Y, Y in pairs(game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
							if Y:FindFirstChild("Ignored") then
								Y:FindFirstChild("Ignored"):Destroy()
							end
						end
					end
				end
			end
			if game.PlaceId == getgenv().CheckPlaceId2 and Settings["Auto Third World"] then
				if StopThirdSea() then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Auto Third World")
					SeaThird()
					return
				end
			end
			if Settings["Attack Darkbeard"] then
				local Y = CheckNameBoss("Darkbeard")
				if Y then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Attack Darkbeard")
					repeat
						task.wait()
						sizepart(Y)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
						ClickM1(Y)
						UsedualFlock()
					until not IsMobAlive(Y) or not Settings["Attack Darkbeard"]
					return
				else
					if Settings["Summon Darkbeard"] and (DetectItemPlr("Fist of Darkness")) then
						StackFarm = false
						StackFarmOther = false
						BananaOwner("Summon Darkbeard")
						if
							(
								game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection.Position
								- t.Character.HumanoidRootPart.Position
							).Magnitude <= 5
						then
							equiptool("Fist of Darkness")
							firetouchinterest(
								game.Players.LocalPlayer.Character["Fist of Darkness"].Handle,
								game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
								0
							)
							firetouchinterest(
								game.Players.LocalPlayer.Character["Fist of Darkness"].Handle,
								game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
								1
							)
							firetouchinterest(
								t.Character.HumanoidRootPart,
								game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
								0
							)
							firetouchinterest(
								t.Character.HumanoidRootPart,
								game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
								1
							)
						else
							toTarget(game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection.CFrame)
						end
						return
					end
					spawn(function()
						if Settings["Hop Find Darkbeard"] then
							SpecialHop("Darkbeard")
						end
					end)
				end
			end
			if Settings["Attack Rip Indra"] then
				local Y = CheckNameBoss("rip_indra True Form")
				if Y then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Attack Rip Indra")
					repeat
						task.wait()
						sizepart(Y)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
						ClickM1(Y)
						UsedualFlock()
					until not IsMobAlive(Y) or not Settings["Attack Rip Indra"]
					return
				end
			end
			if Settings["Auto Touch Pad Haki"] and Settings["Auto Summon Rip Indra"] then
				if DetectItemPlr("God's Chalice") then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Auto Touch Pad Haki")
					if
						not game:GetService("Workspace").Map:FindFirstChild("Boat Castle")
						or not game:GetService("Workspace").Map["Boat Castle"].Summoner.Circle
							:FindFirstChildOfClass("Part")
					then
						toTarget(CFrame.new(-5500, 314, -2855))
						return
					end
					if DetectButtons() then
						TouchPadHaki()
						return
					elseif not DetectButtons() then
						equiptool("God's Chalice")
						toTarget(game:GetService("Workspace").Map["Boat Castle"].Summoner.Detection.CFrame)
						return
					end
				end
			elseif Settings["Auto Touch Pad Haki"] then
				StackFarm = false
				StackFarmOther = false
				BananaOwner("Auto Touch Pad Haki")
				if
					not game:GetService("Workspace").Map:FindFirstChild("Boat Castle")
					or not game:GetService("Workspace").Map["Boat Castle"].Summoner.Circle:FindFirstChildOfClass("Part")
				then
					toTarget(CFrame.new(-5500, 314, -2855))
					return
				end
				if DetectButtons() then
					TouchPadHaki()
				end
				return
			elseif Settings["Auto Summon Rip Indra"] and (DetectItemPlr("God's Chalice")) then
				StackFarm = false
				StackFarmOther = false
				BananaOwner("Auto Summon Rip Indra")
				if
					not game:GetService("Workspace").Map:FindFirstChild("Boat Castle")
					or not game:GetService("Workspace").Map["Boat Castle"].Summoner.Circle:FindFirstChildOfClass("Part")
				then
					toTarget(CFrame.new(-5500, 314, -2855))
					return
				end
				equiptool("God's Chalice")
				toTarget(game:GetService("Workspace").Map["Boat Castle"].Summoner.Detection.CFrame)
				return
			end
			if Settings["Attack Soul Reaper"] then
				local Y = CheckNameBoss("Soul Reaper")
				if Y then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Attack Soul Reaper")
					repeat
						task.wait()
						sizepart(Y)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
						ClickM1(Y)
						UsedualFlock()
					until not IsMobAlive(Y) or not Settings["Attack Soul Reaper"]
					return
				else
					StackFarm = false
					StackFarmOther = false
					BananaOwner(Settings["Summon Soul Reaper"] and "Summon Soul Reaper" or "Attack Soul Reaper")
					if Settings["Summon Soul Reaper"] and (DetectItemPlr("Hallow Essence")) then
						if
							not game:GetService("Workspace").Map:FindFirstChild("Haunted Castle")
							or not game:GetService("Workspace").Map["Haunted Castle"].Summoner
								:FindFirstChild("Detection")
						then
							toTarget((CFrame.new(-9513.466796875, 142.09776306152344, 5528.83740234375)))
							return
						end
						if
							(
								t.Character.HumanoidRootPart.Position
								- game:GetService("Workspace").Map["Haunted Castle"].Summoner.Detection.Position
							).Magnitude > 8
						then
							toTarget(game:GetService("Workspace").Map["Haunted Castle"].Summoner.Detection.CFrame)
						else
							equiptool("Hallow Essence", true)
						end
						return
					end
				end
			end
			if Settings["Attack Dough King"] then
				local Y = CheckNameBoss("Dough King")
				if Y then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Attack Dough King")
					repeat
						task.wait()
						sizepart(Y)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
						ClickM1(Y)
						UsedualFlock()
					until not IsMobAlive(Y) or not Settings["Attack Dough King"]
					return
				else
					spawn(function()
						if Settings["Hop Find Dough King"] then
							SpecialHop("Dough King")
						end
					end)
					if Settings["Summon Dough King"] then
						if not DetectItemPlr("Sweet Chalice") then
							if
								game.ReplicatedStorage.Remotes.CommF_:InvokeServer("SweetChaliceNpc")
								== "Where are the items?"
							then
								if not CheckCountItem("Conjured Cocoa", 10) then
									StackFarm = false
									StackFarmOther = false
									BananaOwner("Summon Dough King")
									if not DetectMob(P) then
										if typeof(P) == "table" then
											if #N >= #P then
												N = {}
												return
											end
											local Y = DetectPartSpawnMob(DetectNameTablePart(P))
											if Y then
												table.insert(N, DetectNameTablePart(P))
												repeat
													wait()
													toTarget(Y.CFrame * CFrame.new(0, 60, 0))
												until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude
														<= 100
													or (DetectMob(P))
													or not Settings["Attack Dough King"]
												wait(1)
											end
										else
											local Y = DetectPartSpawnMob(P, true)
											if Y then
												Instance.new("IntValue", Y).Name = "Ignored"
												repeat
													wait()
													toTarget(Y.CFrame * CFrame.new(0, 60, 0))
												until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude
														<= 100
													or (DetectMob(P))
													or not Settings["Attack Dough King"]
												wait(1)
											else
												DeleteIgnoredMobSpawn()
											end
										end
									else
										local Y = DetectMob(P)
										repeat
											task.wait()
											sizepart(Y)
											BringMob(Y)
											UsedualFlock()
											ClickM1(Y)
											if Settings["Select Weapon"] == "Blox Fruit" then
												toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
											else
												toTarget(Y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
											end
										until not Y
											or not Y.Parent
											or Y.Humanoid.Health == 0
											or not Settings["Attack Dough King"]
									end
								elseif not DetectItemPlr("God's Chalice") then
									local P = DetectEliteHunter()
									if P then
										StackFarm = false
										StackFarmOther = false
										BananaOwner("Summon Dough King")
										if not EnsureEliteQuest(P.Name) then
											task.wait()
										else
											repeat
												task.wait()
												sizepart(P)
												if Settings["Select Weapon"] == "Blox Fruit" then
													toTarget(P.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
												else
													toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
												end
												ClickM1(P)
												UsedualFlock()
											until not P
												or not P.Parent
												or P.Humanoid.Health == 0
												or not Settings["Attack Dough King"]
										end
										return
									else
										A.CreateNoti({
											Title = "Cafe hub",
											Desc = "Waiting Elite Hunter",
											ShowTime = 5,
										})
										wait(5)
									end
								end
							end
						elseif not DetectMob(y) then
							if typeof(y) == "table" then
								if #N >= #y then
									N = {}
									return
								end
								local P = DetectPartSpawnMob(DetectNameTablePart(y))
								if P then
									table.insert(N, DetectNameTablePart(y))
									repeat
										wait()
										toTarget(P.CFrame * CFrame.new(0, 60, 0))
									until (P.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
										or (DetectMob(y))
										or not Settings["Attack Dough King"]
									wait(1)
								end
							else
								local P = DetectPartSpawnMob(y, true)
								if P then
									Instance.new("IntValue", P).Name = "Ignored"
									repeat
										wait()
										toTarget(P.CFrame * CFrame.new(0, 60, 0))
									until (P.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
										or (DetectMob(y))
										or not Settings["Attack Dough King"]
									wait(1)
								else
									DeleteIgnoredMobSpawn()
								end
							end
						else
							local P = DetectMob(y)
							repeat
								task.wait()
								sizepart(P)
								BringMob(P)
								UsedualFlock()
								ClickM1(P)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(P.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
								end
							until not P or not P.Parent or P.Humanoid.Health == 0 or not Settings["Attack Dough King"]
						end
					end
				end
			end
			if Settings["Auto Elite Hunter"] then
				local y = DetectEliteHunter()
				if y then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Auto Elite Hunter")
					if not EnsureEliteQuest(y.Name) then
						task.wait()
					else
						repeat
							task.wait()
							sizepart(y)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
							else
								toTarget(y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
							ClickM1(y)
							UsedualFlock()
						until not IsMobAlive(y) or not Settings["Auto Elite Hunter"]
						if getgenv().QuestTrainer and getgenv().QuestTrainer.CountKillMob then
							getgenv().QuestTrainer.CountKillMob = getgenv().QuestTrainer.CountKillMob + 1
						end
					end
					return
				elseif Settings["Hop Server Elite Hunter"] then
					if not DetectItemPlr("God's Chalice") then
						HopServer()
					else
						toTarget(CFrame.new(-12463.8740234375, 374.9144592285156, -7523.77392578125))
					end
				end
			end
			if Settings["Auto Factory"] then
				CoreBoss = CheckNameBoss("Core")
				if CoreBoss then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Auto Factory")
					repeat
						task.wait()
						toTarget(CoreBoss.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0))
						ClickM1(CoreBoss)
						UsedualFlock()
					until not IsMobAlive(CoreBoss) or not Settings["Auto Factory"]
					return
				end
			end
			if Settings["Auto Pirate Raid"] then
				local y = GetPirateRaid() or (GetPirateRaid(true))
				if y then
					getgenv().DetectRaidCastle = true
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Auto Pirate Raid")
					local P = Settings["Select Weapon"] == "Blox Fruit" and (CFrame.new(-7, 20, 0))
						or (CFrame.new(7, 20, 0))
					repeat
						task.wait()
						UsedualFlock()
						sizepart(y)
						ClickM1(y)
						toTarget(y.HumanoidRootPart.CFrame * P)
					until not IsMobAlive(y) or not Settings["Auto Pirate Raid"]
				elseif getgenv().DetectRaidCastle then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Auto Pirate Raid")
					local y, P = os.clock(), false
					repeat
						task.wait()
						P = (function() if GetPirateRaid() or (GetPirateRaid(true)) then return true else return P end end)()
					until os.clock() - y >= 10 or P
					if not P then
						getgenv().DetectRaidCastle = false
					end
				end
			end
			if Settings["Teleport To Fruit"] then
				local y = GetPathFruit()
				if y then
					StackFarm = false
					StackFarmOther = false
					BananaOwner("Teleport To Fruit")
					if (y.Handle.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 5 then
						getgenv().noclip = false
						game:GetService("VirtualInputManager"):SendKeyEvent(true, "Space", false, game)
						wait()
						game:GetService("VirtualInputManager"):SendKeyEvent(false, "Space", false, game)
					else
						toTarget(y.Handle.CFrame, true)
					end
					return
				elseif Settings["Teleport To Fruit [ Hop Server ]"] then
					HopServer()
					wait(5)
				end
			end
			if not StackFarm then
				StackFarm = true
			end
			if not StackFarmOther then
				StackFarmOther = true
			end
		end)
		if V then
			print(V)
		end
	end
end)
FarmotherMain = Main.CreatePage({ Page_Name = "Farming Other", Page_Title = "Farming Other" })
EventEasterSection = FarmotherMain.CreateSection("Event Easter")
EventEasterSection.CreateButton({ Title = "Open Easter Shop" }, function()
	require(game.ReplicatedStorage.Controllers.UI.EventShop):Open("Easter2026")
end)
function DetectEgg()
	local V, y, P = t.Character.PrimaryPart.Position, 1 / 0
	for _i22, H in pairs(game:GetService("CollectionService"):GetTagged("EasterEgg26")) do
		local Y = (V - H:GetAttribute("CFrame").Position).Magnitude
		if Y < y then
			y, P = Y, H
		end
	end
	return P
end
EventEasterSection.CreateToggle(
	{ Title = "Auto Collect Egg Easter", Desc = nil, Default = Settings["Auto Collect Egg Easter"] or false },
	function(V)
		if V then
			spawn(function()
				while Settings["Auto Collect Egg Easter"] and (task.wait()) do
					local y, y = pcall(function()
						if not StackFarmOther then
							return
						end
						local P = DetectEgg()
						if P then
							toTarget(P:GetAttribute("CFrame"))
						end
					end)
					if y then
						print(y)
					end
				end
			end)
		end
		SaveSettings("Auto Collect Egg Easter", V)
	end
)
FishingSection = FarmotherMain.CreateSection("Fishing")
FishingSection.CreateToggle(
	{ Title = "Change Size Reel", Desc = nil, Default = Settings["Change Size Reel"] or false },
	function(V)
		if V then
			spawn(function()
				while Settings["Change Size Reel"] and (task.wait()) do
					pcall(function()
						if game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Fishing_Reeling") then
							game:GetService("Players").LocalPlayer.PlayerGui.Fishing_Reeling.Minigame.Container.ReelZone.Size =
								UDim2.new(0.98, 0, 0.13, 0)
						end
					end)
				end
			end)
		end
		SaveSettings("Change Size Reel", V)
	end
)
FishingSection.CreateToggle(
	{
		Title = "Auto Slap Battle",
		Desc = "There\226\128\153s still a chance of a misclick",
		Default = Settings["Auto Slap Battle"] or false,
	},
	function(V)
		if V then
			spawn(function()
				while Settings["Auto Slap Battle"] and (task.wait()) do
					pcall(function()
						if not game:GetService("Players").LocalPlayer:FindFirstChild("RemoteEvent") then
							repeat
								wait()
							until game:GetService("Players").LocalPlayer:FindFirstChild("RemoteEvent")
							local y, P = game:GetService("Players").LocalPlayer.RemoteEvent
							y.OnClientEvent:Connect(function(Y, H, C, J, F, F, F, q)
								if Y == "startBar" and J == game.Players.LocalPlayer then
									local J, q = 0.96 / (C * 0.5), 0.2 / (C * 1.5)
									if P then
										P:Disconnect()
									end
									P = game:GetService("RunService").Heartbeat:Connect(function()
										local c = workspace:GetServerTimeNow()
										local D = 0.02 + (c - H) % C * J
										D = (function() if D >= 0.98 then return 0.98 - (D - 0.98) else return D end end)()
										local J
										if F then
											J = 0.5
										else
											J = 0.4 + (c - H) % (C * 3) * q
											J = (function() if J >= 0.6 then return 0.6 - (J - 0.6) else return J end end)()
										end
										if math.abs(D - J) < 0.03 then
											y:FireServer("Jump", workspace:GetServerTimeNow())
										end
									end)
								elseif Y == "killBar" then
									if P then
										P:Disconnect()
										P = nil
									end
								end
							end)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Slap Battle", V)
	end
)
_, R = Settings["Save Position Fishing"], "Position : "
if _ then
	I = Vector3.new(_.posX, _.posY, _.posZ)
	R = (
		string.format(
			"Position : %.2f, %.2f, %.2f | Angle(deg) : %.1f, %.1f, %.1f",
			I.X,
			I.Y,
			I.Z,
			math.deg(_.rx),
			math.deg(_.ry),
			math.deg(_.rz)
		)
	)
end
LocalPositionPlantSeed = FishingSection.CreateLabel({ Title = R })
FishingSection.CreateButton({ Title = "Save Position Fishing" }, function()
	local _ = t.Character and (t.Character:FindFirstChild("HumanoidRootPart"))
	if not _ then
		return
	end
	local V = _.CFrame
	local _, y, P, Y = V.Position, V:ToOrientation()
	LocalPositionPlantSeed.SetText(
		string.format(
			"Position : %.2f, %.2f, %.2f | Angle(deg) : %.1f, %.1f, %.1f",
			_.X,
			_.Y,
			_.Z,
			math.deg(y),
			math.deg(P),
			math.deg(Y)
		)
	)
	SaveSettings("Save Position Fishing", { posX = _.X, posY = _.Y, posZ = _.Z, rx = y, ry = P, rz = Y })
end)
a = {}
for _, V in next, require(game:GetService("ReplicatedStorage").FishReplicated.BaitData).Types, nil do
	table.insert(a, _)
end
FishingSection.CreateDropdown(
	{ Title = "Select Bait", List = a, Search = true, Selected = false, Default = Settings["Select Bait"] or nil },
	function(_)
		SaveSettings("Select Bait", _)
	end
)
local _, V, y, P, Y, H =
	game.ReplicatedStorage.FishReplicated.FishingRequest,
	require(game.ReplicatedStorage.Modules.Net):RemoteEvent("FishingRemote", true),
	require(game.ReplicatedStorage.Util.GetWaterHeightAtLocation),
	game:GetService("CollectionService"),
	require(game.ReplicatedStorage.FishReplicated.FishingClient.Config).WATER_BODY_TAG,
	require(game.ReplicatedStorage.FishReplicated.FishingClient.Config).Rod
require(game:GetService("ReplicatedStorage").FishReplicated.FishingClient.Components)
local function C(J, F, q)
	local c, D, r =
		y(J.Position),
		J.Parent.Head.Position,
		J.CFrame.LookVector * (F:GetAttribute("MaxLaunchDistance") or H.MaxLaunchDistance) * (0.5 + q / 201)
	q, F = workspace:FindPartOnRayWithIgnoreList(Ray.new(D, r), { J.Parent, workspace.Characters, workspace.Enemies })
	D, r = workspace:FindPartOnRayWithIgnoreList(
		Ray.new(F + Vector3.new(0, 3, 0), Vector3.new(0, -500, 0)),
		{ J.Parent, workspace.Characters, workspace.Enemies }
	)
	if not r then
		return
	end
	J = Vector3.new(F.X, math.max(r.Y, c), F.Z)
	return J, D and (P:HasTag(D, Y)) or J.Y <= c
end
function DetectRod()
	if not t then
		return nil
	end
	local y = (t.Character or (t.CharacterAdded:Wait())):FindFirstChild("FishingRodData", true)
	if y then
		return y.Parent
	end
	for y, y in ipairs(t.Backpack:GetChildren()) do
		if y:FindFirstChild("FishingRodData") then
			return y
		end
	end
	return nil
end
require(game:GetService("ReplicatedStorage").FishReplicated.FishingClient.Components.CatchingMinigame)
local function y()
	local P = t.Character
	local Y, H = P and (P:FindFirstChild("HumanoidRootPart")), DetectRod()
	if not Y or not H then
		return
	end
	if H.Parent == t.Backpack then
		equiptool(H.Name)
		task.wait(0.5)
		return
	end
	P = H:GetAttribute("ServerState")
	if P then
		StatusFishingLabel.SetText("Status Fishing : " .. P)
	end
	if H:GetAttribute("SkillChargeAlpha") >= 1 then
		game:GetService("ReplicatedStorage").Modules.Net
			:FindFirstChild("RF/JobToolAbilities")
			:InvokeServer(unpack({ "Z", true }))
	end
	if not P or P == "ReeledIn" then
		getgenv().delaytimeBiting = nil
		_:InvokeServer("StartCasting")
		task.wait(0.7)
		local J, F = C(Y, H, 98)
		if not J then
			return
		end
		if not _:InvokeServer("CastLineAtLocation", J, 98, F) then
			equiptool(NameWeapon("Melee"))
			return
		end
		if not getgenv().LoadFishingRemote then
			V.OnClientEvent:Connect(function(V, Y, ...)
				if Settings["Auto Fishing"] then
					if V ~= t then
						return
					end
					if Y == "SpawnFishOnBob" then
						task.wait(0.2)
						_:InvokeServer("Catching", true, { fastBite = true })
						task.wait(2)
						game.ReplicatedStorage.FishReplicated.FishingRequest:InvokeServer("Catch", 1, 1, 1)
						game.ReplicatedStorage.FishReplicated.FishingRequest:InvokeServer("Catch", 1, 0, 1)
					end
				end
			end)
			getgenv().LoadFishingRemote = true
		end
	elseif P == "Biting" then
		if not getgenv().delaytimeBiting then
			getgenv().delaytimeBiting = tick()
		end
		if tick() - (getgenv().delaytimeBiting or 0) >= 5 then
			equiptool(NameWeapon("Melee"))
			task.wait(1)
		end
	else
		getgenv().delaytimeBiting = nil
	end
end
local function _(V, P)
	local Y, H = 1 / 0
	for _i23, J in ipairs((P or (workspace:WaitForChild("Map"))):GetDescendants()) do
		if J:IsA("BasePart") and J.CanCollide then
			if J.Position.Y + J.Size.Y / 2 > V.Y then
				local C = (J.Position - V).Magnitude
				if C < Y then
					Y, H = C, J
				end
			end
		end
	end
	if H then
		return Vector3.new(H.Position.X, H.Position.Y + H.Size.Y / 2, H.Position.Z), H
	end
	return nil
end
local function V(P, Y)
	local H = (Vector3.new(Y.X, P.Position.Y, Y.Z) - P.Position).Unit
	P.CFrame = CFrame.new(P.Position, P.Position + H)
end
X = game.Players.LocalPlayer.Character.HumanoidRootPart
function GetGoldenVortex()
	local X, P, Y = next, workspace.ActiveFishingSpots:GetChildren()
	local H, C = 1 / 0
	for _i24, F in X, P, Y do
		if F.Name == "GoldenVortex" then
			local J = (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - F.Position).Magnitude
			if J < H then
				H, C = J, F
			end
		end
	end
	return C
end
okz, execc = pcall(function()
	return identifyexecutor and (identifyexecutor())
end)
if okz and typeof(execc) == "string" then
	if execc:find("Seliware") then
		task.wait(2)
	elseif execc:find("Velocity") or (execc:find("Delta")) or (execc:find("Real")) then
		task.wait(5)
	end
end
ElevateIdentity()
StatusFishingLabel = FishingSection.CreateLabel({ Title = "Status Fishing :" })
FishingSection.CreateToggle(
	{
		Title = "Auto Tween To Event Fishing Spot",
		Desc = nil,
		Default = Settings["Auto Tween To Event Fishing Spot"] or false,
	},
	function(X)
		SaveSettings("Auto Tween To Event Fishing Spot", X)
	end
)
function CheckChestplr()
	local X
	for P, P in pairs(t.Backpack:GetChildren()) do
		X = (function() if string.find(P.Name, "Chest") then return P else return X end end)()
	end
	for P, P in pairs(t.Character:GetChildren()) do
		X = (function() if string.find(P.Name, "Chest") then return P else return X end end)()
	end
	return X
end
FishingSection.CreateToggle(
	{ Title = "Auto Fishing", Desc = nil, Default = Settings["Auto Fishing"] or false },
	function(X)
		if X then
			spawn(function()
				while Settings["Auto Fishing"] and (task.wait()) do
					local P, P = pcall(function()
						if not StackFarmOther then
							return
						end
						if Settings["Auto Celestial Soldier"] and getgenv().AttackOniSoldier then
							return
						end
						if Settings["Auto Rip Commander"] and getgenv().AttackBossRedCommander then
							return
						end
						if
							game:GetService("Players").LocalPlayer.Data.FishingData:GetAttribute("SelectedBait")
							and game:GetService("Players").LocalPlayer.Data.FishingData:GetAttribute("SelectedBait")
								~= "None"
						then
							local Y = t.Character and (t.Character:FindFirstChild("HumanoidRootPart"))
							if Settings["Auto Tween To Event Fishing Spot"] and (GetGoldenVortex()) then
								if not getgenv().Vortex or not getgenv().Vortex.Parent then
									getgenv().Vortex = GetGoldenVortex()
									task.wait(1)
									local H = getgenv()
									H.higherPos, getgenv().partHigher =
										_(getgenv().Vortex.Position, workspace:WaitForChild("Map"))
									return
								end
								if getgenv().Vortex then
									local _ = GetGoldenVortex().Position
									if not ((Y.CFrame.Position - getgenv().higherPos).Magnitude <= 5) then
										toTarget(CFrame.new(getgenv().higherPos))
									else
										if t:DistanceFromCharacter(_) > 100 then
											getgenv().Vortex = nil
											return
										end
										V(Y, _)
										y()
									end
									return
								end
							end
							local _ = Settings["Save Position Fishing"]
							if not _ then
								return
							end
							local V = Vector3.new(_.posX, _.posY, _.posZ)
							local H = CFrame.new(V) * CFrame.fromOrientation(_.rx, _.ry, _.rz)
							if Y then
								_ = Y.CFrame
								if not ((_.Position - V).Magnitude <= 10 and _.LookVector:Dot(H.LookVector) > 0.99) then
									toTarget(H)
								else
									y()
								end
							end
						else
							local _ = Settings["Select Bait"] or "Basic Bait"
							if CheckItemInventory(_) then
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer(unpack({ [1] = "LoadItem", [2] = _, [3] = { [1] = "Usables" } }))
							else
								game:GetService("ReplicatedStorage").Modules.Net
									:FindFirstChild("RF/Craft")
									:InvokeServer(unpack({ [1] = "Craft", [2] = _, [3] = 1, [4] = {} }))
							end
						end
					end)
					if P then
						print(P)
					end
				end
			end)
		end
		SaveSettings("Auto Fishing", X)
	end
)
local X = require(game.ReplicatedStorage.JobsReplicated)
FishingSection.CreateToggle(
	{ Title = "Auto Sell Fishing", Desc = nil, Default = Settings["Auto Sell Fishing"] or false },
	function(_)
		if _ then
			spawn(function()
				while Settings["Auto Sell Fishing"] and (task.wait(0.2)) do
					local V, V = pcall(function()
						X.InvokeServer("FishingNPC", "SellFish")
					end)
					if V then
						print(V)
					end
				end
			end)
		end
		SaveSettings("Auto Sell Fishing", _)
	end
)
FishingSection.CreateToggle(
	{ Title = "Auto Open Chest", Desc = nil, Default = Settings["Auto Open Chest"] or false },
	function(_)
		if _ then
			spawn(function()
				while Settings["Auto Open Chest"] and (task.wait(0.2)) do
					local V, V = pcall(function()
						local y = CheckChestplr()
						if y then
							y.RemoteEvent:FireServer(unpack({ [1] = "Visual" }))
							task.wait(0.1)
							y.RemoteEvent:FireServer(unpack({ [1] = "Open" }))
						end
					end)
					if V then
						print(V)
					end
				end
			end)
		end
		SaveSettings("Auto Open Chest", _)
	end
)
local _ = {}
for V, V in next, require(game:GetService("ReplicatedStorage").Modules.Asset.RarityUtil.RarityData), nil do
	_[V.Name] = false
end
function DetectQuestFishing()
	local V = GetNameDoubleQuest()
	if not V then
		return false
	end
	local y
	for P, Y in pairs(_) do
		if string.find(V, P) then
			y = P
			break
		end
	end
	if y and Settings["Select Quest Fishing"] then
		for y, P in next, Settings["Select Quest Fishing"], nil do
			if string.find(V, y) then
				return true
			end
		end
		return false
	end
	return true
end
FishingSection.CreateDropdown(
	{
		Title = "Select Quest Fishing",
		List = PrepareMultiSelectList(_, Settings["Select Quest Fishing"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Quest Fishing"] or nil,
	},
	function(_, V)
		SaveSettings("Select Quest Fishing", _, V)
	end
)
FishingSection.CreateToggle(
	{ Title = "Auto Accept Quest Fishing", Desc = nil, Default = Settings["Auto Accept Quest Fishing"] or false },
	function(_)
		if _ then
			spawn(function()
				while Settings["Auto Accept Quest Fishing"] and (task.wait()) do
					local V, V = pcall(function()
						if Settings["Auto Event Pain"] and getgenv().AttackEventLightning then
							return
						end
						if Settings["Auto Celestial Soldier"] and getgenv().AttackOniSoldier then
							return
						end
						if Settings["Auto Rip Commander"] and getgenv().AttackBossRedCommander then
							return
						end
						if not StackFarmOther then
							return
						end
						X.InvokeServer("FishingNPC", "Angler", "CheckQuest")
						local y = X.InvokeServer("FishingNPC", "Angler", "Speak")
						if y.canAccept then
							X.InvokeServer("FishingNPC", "Angler", "AskQuest")
						elseif y.FailedAnglerQuest or not DetectQuestFishing() then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AbandonQuest")
						end
						task.wait(2)
					end)
					if V then
						print(V)
					end
				end
			end)
		end
		SaveSettings("Auto Accept Quest Fishing", _)
	end
)
QuestDragonSection = FarmotherMain.CreateSection("Quest Dragon")
function QuestDojoTrainer()
	return game:GetService("ReplicatedStorage")
		:WaitForChild("Modules")
		:WaitForChild("Net")
		:WaitForChild("RF/InteractDragonQuest")
		:InvokeServer(unpack({ [1] = { NPC = "Dojo Trainer", Command = "RequestQuest" } }))
end
AttackAllMobSection = FarmotherMain.CreateSection("Attack All Mobs")
function DetectAllMob()
	local X, _, V = next, game:GetService("Workspace").Enemies:GetChildren()
	for y, y in X, _, V do
		if y.Name ~= "Spirit Tree" and (y:GetAttribute("Level")) and (y:GetAttribute("FruitType")) then
			return y
		end
	end
	X, _, V = next, game:GetService("ReplicatedStorage"):GetChildren()
	for y, y in X, _, V do
		if y.Name ~= "Spirit Tree" and (y:GetAttribute("Level")) and (y:GetAttribute("FruitType")) then
			return y
		end
	end
end
AttackAllMobSection.CreateToggle(
	{ Title = "Auto Attack All Mob and Boss", Desc = nil, Default = Settings["Auto Attack All Mob and Boss"] or false },
	function(X)
		spawn(function()
			while Settings["Auto Attack All Mob and Boss"] and (wait()) do
				local _, _ = pcall(function()
					if not StackFarmOther then
						return
					end
					local V = DetectAllMob()
					if V then
						repeat
							task.wait()
							UsedualFlock()
							ClickM1(V)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(V.HumanoidRootPart.CFrame * CFrame.new(-7, getgenv().YPosFruit, 0))
							else
								toTarget(V.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
						until not IsMobAlive(V) or not Settings["Auto Attack All Mob and Boss"] or not StackFarmOther
					end
				end)
				if _ then
					print(_)
				end
			end
		end)
		SaveSettings("Auto Attack All Mob and Boss", X)
	end
)
local X, _ = { "PirateBrigade", "PirateGrandBrigade" }, { "Fish Crew Member", "Shark" }
function DetectQuestSeaDragon()
	local V, y, P = next, game:GetService("Workspace").Enemies:GetChildren()
	for Y, Y in V, y, P do
		if
			Y:FindFirstChild("Engine")
			and (Y:FindFirstChild("Health"))
			and Y.Health.Value > 0
			and t:DistanceFromCharacter(Y.Engine.Position) < 500
		then
			return Y
		end
	end
	V = DetectMob(_)
	if V and t:DistanceFromCharacter(V.HumanoidRootPart.Position) < 500 then
		return V
	end
	V = DetectMob("Piranha")
	if V and t:DistanceFromCharacter(V.HumanoidRootPart.Position) < 500 then
		return V
	end
end
function checkboat()
	local V = t.Name
	V = (function() if Settings["Auto Sea Event With Friend"] and Settings["Auto Sea Event"] then return Settings["Select Friend"] else return V end end)()
	local y, P, Y = next, game:GetService("Workspace").Boats:GetChildren()
	for H, H in y, P, Y do
		if H:IsA("Model") then
			if H:FindFirstChild("Owner") and tostring(H.Owner.Value) == V and H.Humanoid.Value > 0 then
				return H
			end
		end
	end
	return false
end
getgenv().PosSEaY = -50
function TeleportSeaEvents(V)
	if not V then
		return
	end
	if V:FindFirstChild("Engine") and (V:FindFirstChild("Health")) and V.Health.Value > 0 then
		local y = Settings["Use Click M1 Fruit For Sea Event"] and -25 or -15
		toTarget(V.Engine.CFrame * CFrame.new(0, y, 0))
		return
	end
	if V.Name == "SeaBeast1" and (V:FindFirstChild("HumanoidRootPart")) then
		if
			(Vector3.new(0, V:FindFirstChild("HumanoidRootPart").Position.Y, 0) - Vector3.new(0, -60, 0)).Magnitude
			<= 175
		then
			if Settings["Use Click M1 Fruit For Sea Event"] then
				toTarget(V.HumanoidRootPart.CFrame * CFrame.new(0, 200 + PosDodgeskill, 0), true)
			else
				toTarget(V.HumanoidRootPart.CFrame * CFrame.new(0, 200 + PosDodgeskill, 50), true)
			end
		else
			toTarget(CFrame.new(V.HumanoidRootPart.Position.X, 140, V.HumanoidRootPart.Position.Z), true)
		end
	else
		local y = V.Name
		local P = (function() if Settings["Use Click M1 Fruit For Sea Event"] then return 20 else return (function() if y == "Terrorshark" then return 60 else return 20 end end)() end end)()
		if V:FindFirstChildWhichIsA("Humanoid") and V.Humanoid.Health > 0 then
			toTarget(V.HumanoidRootPart.CFrame * CFrame.new(0, P, 0))
		end
	end
end
local V = 0
function DecectPartRoughSea()
	local y, P, Y = next, game.workspace._WorldOrigin.Locations:GetChildren()
	for H, H in y, P, Y do
		if
			H.Name == "Rough Sea"
			and t:DistanceFromCharacter(H.Position) <= 3000
			and Vector3.new(0.0010000000474974513, 0.0010000000474974513, 0.0010000000474974513) ~= workspace._WorldOrigin.RainEmitterPart.Size
			and not H:FindFirstChild("Ignored")
		then
			return H
		end
	end
end
function AutoQuestDojo()
	local y, P =
		QuestDojoTrainer(), CFrame.new(5868.453125, 1207.7784423828125, 870.819580078125) * CFrame.new(0, 4, -2)
	if not getgenv().QuestTrainer then
		if t:DistanceFromCharacter(P.Position) > 8 then
			toTarget(P)
		elseif y then
			if y.Quest.Progress >= y.Quest.Goal then
				game:GetService("ReplicatedStorage")
					:WaitForChild("Modules")
					:WaitForChild("Net")
					:WaitForChild("RF/InteractDragonQuest")
					:InvokeServer(unpack({ [1] = { NPC = "Dojo Trainer", Command = "ClaimQuest" } }))
				wait(1)
				return
			end
			if y.Quest.BeltName == "White" then
				getgenv().QuestTrainer = { BeltName = "White", CountKillMob = 0 }
			elseif y.Quest.BeltName == "Yellow" then
				getgenv().QuestTrainer = { BeltName = "Yellow", CountKillMob = 0 }
			elseif y.Quest.BeltName == "Green" then
				getgenv().QuestTrainer = { BeltName = "Green", CountKillMob = 300, Progress = y.Quest.Progress }
			elseif y.Quest.BeltName == "Purple" then
				getgenv().QuestTrainer = { BeltName = "Purple", CountKillMob = 0 }
			elseif y.Quest.BeltName == "Red" then
				getgenv().QuestTrainer = { BeltName = "Red", CountKillMob = 0 }
			else
				A.CreateNoti({
					Title = "Cafe hub",
					Desc = "That's enough training for today... Come back tomorrow and we can continue.\10 or dont support Belt Currently",
					ShowTime = 5,
				})
				wait(5)
				return
			end
		end
	elseif getgenv().QuestTrainer.BeltName == "White" and getgenv().QuestTrainer.CountKillMob < 20 then
		SaveSettings("QuestDojo", true)
		local y = GetNameDoubleQuest() or ""
		if not HasQuest() and typeof(y) == "string" then
			TakeQuestLevel()
		else
			local P = DetectMob(y)
			if not P then
				local Y = DetectPartSpawnMob(y, true)
				if Y then
					Instance.new("IntValue", Y).Name = "Ignored"
					repeat
						task.wait()
						toTarget(Y.CFrame * CFrame.new(0, 60, 0))
					until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob(y))
						or not Settings["Auto Quest Dojo Trainer"]
					wait(1)
				else
					DeleteIgnoredMobSpawn()
				end
			else
				repeat
					task.wait()
					sizepart(P)
					BringMob(P)
					UsedualFlock()
					ClickM1(P)
					if
						game:GetService("Players").LocalPlayer.PlayerGui.TransformationHUD.ImageLabel.Visible
						and (Settings["Auto Finish Train Quest"] or Settings["Auto Finish Train Draco Quest"])
					then
						toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					elseif Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(P.HumanoidRootPart.CFrame * CFrame.new(-7, getgenv().YPosFruit, 0))
					else
						toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(P) or not Settings["Auto Quest Dojo Trainer"]
				if getgenv().QuestTrainer and getgenv().QuestTrainer.CountKillMob then
					getgenv().QuestTrainer.CountKillMob = getgenv().QuestTrainer.CountKillMob + 1
				end
			end
		end
	elseif getgenv().QuestTrainer.BeltName == "White" and getgenv().QuestTrainer.CountKillMob >= 20 then
		SaveSettings("QuestDojo", false)
		getgenv().QuestTrainer = nil
	elseif getgenv().QuestTrainer.BeltName == "Yellow" and getgenv().QuestTrainer.CountKillMob < 5 then
		SaveSettings("QuestDojo", true)
		local y, P = DetectQuestSeaDragon(), checkboat()
		if not y then
			if not P then
				local Y = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
				if (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
					toTarget(Y)
				else
					game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade")
				end
			else
				task.spawn(function()
					NoclipBoat(P)
				end)
				local Y = DecectPartRoughSea()
				if Y then
					wait(1)
					V = (function() if V == 0 then return 7000 else return 0 end end)()
					Instance.new("IntValue", Y).Name = "Ignored"
					wait(0.5)
				end
				getgenv().RoughSea = V
				Y = CFrame.new(-32975.9921875, P.WorldPivot.Y, 25963.7109375)
					* CFrame.new(0, P.WorldPivot.Y, 0 + RoughSea)
				if not t.Character.Humanoid.Sit then
					toTarget(P.VehicleSeat.CFrame)
				else
					manageTween(P.VehicleSeat, Y, 350, "TweenBoat")
				end
			end
		else
			repeat
				task.wait()
				TeleportSeaEvents(y)
				local P = y:FindFirstChild("HumanoidRootPart") or (y:FindFirstChild("Engine"))
				getgenv().AimPos = CFrame.new(P.Position.X, 40, P.Position.Z)
				if y:FindFirstChildWhichIsA("Humanoid") then
					UsedualFlock()
					ClickM1(y, true)
				elseif t:DistanceFromCharacter(P.Position) < 400 then
					AutoAllSkill()
				end
			until not y
				or not y.Parent
				or y:FindFirstChildWhichIsA("Humanoid") and y.Humanoid.Health <= 0
				or y:FindFirstChild("Health") and y.Health.Value <= 0
				or not Settings["Auto Quest Dojo Trainer"]
			if getgenv().QuestTrainer and getgenv().QuestTrainer.CountKillMob then
				getgenv().QuestTrainer.CountKillMob = getgenv().QuestTrainer.CountKillMob + 1
			end
		end
	elseif getgenv().QuestTrainer.BeltName == "Yellow" and getgenv().QuestTrainer.CountKillMob >= 5 then
		SaveSettings("QuestDojo", false)
		getgenv().QuestTrainer = nil
	elseif getgenv().QuestTrainer.BeltName == "Purple" and getgenv().QuestTrainer.CountKillMob < 3 then
		SaveSettings("QuestDojo", true)
		local y = DetectEliteHunter()
		if y then
			StackFarm = false
			BananaOwner("Auto Quest Dojo Trainer")
			if not EnsureEliteQuest(y.Name) then
				task.wait()
			else
				repeat
					task.wait()
					sizepart(y)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
					ClickM1(y)
					UsedualFlock()
				until not IsMobAlive(y) or not Settings["Auto Quest Dojo Trainer"]
				if getgenv().QuestTrainer and getgenv().QuestTrainer.CountKillMob then
					getgenv().QuestTrainer.CountKillMob = getgenv().QuestTrainer.CountKillMob + 1
				end
			end
			return
		end
	elseif getgenv().QuestTrainer.BeltName == "Purple" and getgenv().QuestTrainer.CountKillMob >= 3 then
		SaveSettings("QuestDojo", false)
		getgenv().QuestTrainer = nil
	elseif getgenv().QuestTrainer.BeltName == "Green" and getgenv().QuestTrainer.CountKillMob == 300 then
		SaveSettings("QuestDojo", true)
		if
			game:GetService("Players").LocalPlayer.PlayerGui.Main.Compass.Frame.DangerLevel.Visible
			and tonumber(
					game:GetService("Players").LocalPlayer.PlayerGui.Main.Compass.Frame.DangerLevel.TextLabel.Text
				)
				== 6
		then
			local y = tick()
			repeat
				wait()
			until tick() - y >= getgenv().QuestTrainer.Progress
				or not game:GetService("Players").LocalPlayer.PlayerGui.Main.Compass.Frame.DangerLevel.Visible
				or not Settings["Auto Quest Dojo Trainer"]
			getgenv().QuestTrainer = nil
			SaveSettings("QuestDojo", false)
		else
			local y = checkboat()
			if not y then
				local P = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
				if (P.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
					toTarget(P)
				else
					game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade")
				end
			else
				task.spawn(function()
					NoclipBoat(y)
				end)
				local P = DecectPartRoughSea()
				if P then
					wait(1)
					V = (function() if V == 0 then return 7000 else return 0 end end)()
					Instance.new("IntValue", P).Name = "Ignored"
					wait(0.5)
				end
				getgenv().RoughSea = V
				P = CFrame.new(-32975.9921875, y.WorldPivot.Y, 25963.7109375)
					* CFrame.new(0, y.WorldPivot.Y, 0 + RoughSea)
				if not t.Character.Humanoid.Sit then
					toTarget(y.VehicleSeat.CFrame)
				else
					manageTween(y.VehicleSeat, P, 350, "TweenBoat")
				end
			end
		end
	elseif getgenv().QuestTrainer.BeltName == "Red" and getgenv().QuestTrainer.CountKillMob == 0 then
		SaveSettings("QuestDojo", true)
		local y, P = CheckNameBoss("Terrorshark"), checkboat()
		if not y then
			if not P then
				local Y = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
				if (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
					toTarget(Y)
				else
					game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade")
				end
			else
				local Y = DecectPartRoughSea()
				if Y then
					wait(1)
					V = (function() if V == 0 then return 7000 else return 0 end end)()
					Instance.new("IntValue", Y).Name = "Ignored"
					wait(0.5)
				end
				getgenv().RoughSea = V
				Y = CFrame.new(-32975.9921875, P.WorldPivot.Y, 25963.7109375)
					* CFrame.new(0, P.WorldPivot.Y, 0 + RoughSea)
				if not t.Character.Humanoid.Sit then
					toTarget(P.VehicleSeat.CFrame)
				else
					manageTween(P.VehicleSeat, Y, 350, "TweenBoat")
				end
			end
		else
			repeat
				task.wait()
				TeleportSeaEvents(y)
				local P = y:FindFirstChild("HumanoidRootPart")
				getgenv().AimPos = CFrame.new(P.Position.X, 40, P.Position.Z)
				if y:FindFirstChildWhichIsA("Humanoid") then
					UsedualFlock()
					ClickM1(y, true)
				elseif t:DistanceFromCharacter(P.Position) < 400 then
					AutoAllSkill()
				end
			until not y or not y.Parent or y.Humanoid.Health <= 0 or not Settings["Auto Quest Dojo Trainer"]
			getgenv().QuestTrainer.CountKillMob = getgenv().QuestTrainer.CountKillMob + 1
		end
	elseif getgenv().QuestTrainer.BeltName == "Red" and getgenv().QuestTrainer.CountKillMob > 0 then
		SaveSettings("QuestDojo", false)
		getgenv().QuestTrainer = nil
	end
end
QuestDragonSection.CreateToggle(
	{ Title = "Auto Quest Dojo Trainer", Desc = nil, Default = Settings["Auto Quest Dojo Trainer"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Auto Quest Dojo Trainer"] and (task.wait()) do
					local P, P = pcall(function()
						AutoQuestDojo()
					end)
					if P then
						print(P)
					end
				end
			end)
		end
		SaveSettings("Auto Quest Dojo Trainer", y)
	end
)
game:GetService("Players").LocalPlayer.PlayerGui.Notifications.ChildAdded:Connect(function(y)
	if y.Name == "NotificationTemplate" then
		repeat
			wait()
		until y:FindFirstChild("TranslateMe")
		local label = y.TranslateMe
		-- thông báo hoàn thành là 1 khối nhiều dòng (Obtained.../Task completed!/Head back to the Dojo...), nên phải tìm chuỗi con chứ không so sánh bằng
		local function CheckQuestDone()
			local text = tostring(label.Text):gsub("<[^>]+>", ""):gsub("{[^}]*}", "")
			if string.find(text, "Head back to the Dojo", 1, true) then
				getgenv().QuestHunterDragon = nil
			end
		end
		CheckQuestDone()
		label:GetPropertyChangedSignal("Text"):Connect(CheckQuestDone)
	end
	if y.Name == "NotificationTemplate" then
		repeat
			wait()
		until y:FindFirstChild("TranslateMe")
		if y.TranslateMe.Text == "{color1_Red}[ERROR]{color1_/} Can't perform actions while preparing to teleport!" then
			y:Destroy()
		end
	end
end)
-- thông báo hoàn thành quest đi qua remote CommE: ("Notify", "<Color=Green>Task completed!<Color=/>") rồi ("Notify", "Head back to the Dojo to complete more tasks.")
task.spawn(function()
	local CommE = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommE")
	CommE.OnClientEvent:Connect(function(kind, text)
		if kind ~= "Notify" or type(text) ~= "string" then
			return
		end
		local clean = text:gsub("<[^>]+>", ""):gsub("{[^}]*}", "")
		if string.find(clean, "Task completed", 1, true) or string.find(clean, "Head back to the Dojo", 1, true) then
			getgenv().QuestHunterDragon = nil
		end
	end)
end)
function DetectTree()
	local y = workspace.Map:FindFirstChild("Waterfall") and (workspace.Map.Waterfall:FindFirstChild("IslandModel"))
	if not y then
		toTarget((CFrame.new(5251.900390625, 17.18115234375, 453.6025390625)))
		return nil
	end
	local function P(Y)
		for _i25, C in ipairs(Y:GetChildren()) do
			if
				C:IsA("Model")
				and not C:FindFirstChild("Ignored")
				and C.Name == "Tree"
				and not C:GetAttribute("AlreadyDestroyedClient")
				and (C:FindFirstChild("Group"))
				and (C.Group:FindFirstChild("Meshes/bambootree") or (C.Group:FindFirstChild("Meshes/plant1_Icosphere")))
				and not workspace:FindFirstChild("EmberTemplate")
			then
				return C
			end
			local H = P(C)
			if H then
				return H
			end
		end
		return nil
	end
	local Y = P(y)
	if not Y then
		local function P(H)
			for C, C in ipairs(H:GetChildren()) do
				if C:FindFirstChild("Ignored") then
					C.Ignored:Destroy()
				end
				P(C)
			end
		end
		P(y)
	end
	return Y
end
function DetectEmberTemplate()
	for y, y in game.workspace:GetChildren() do
		if
			y.Name == "EmberTemplate"
			and not y:FindFirstChild("Ignored")
			and (y:FindFirstChild("Part"))
			and y.Part.Position.Y > -100
		then
			return y
		end
	end
end
function AutoDragonHunter()
	local y = DetectNpc("Dragon Hunter")
	-- nhặt ember trước (cả lúc quest vừa xong và chưa nhận quest mới)
	local ember = DetectEmberTemplate()
	if ember then
		Instance.new("IntValue", ember).Name = "Ignored"
		repeat
			wait()
			toTarget(ember.Part.CFrame)
		until not ember or not ember.Parent
		return
	end
	if not getgenv().QuestHunterDragon then
		if t:DistanceFromCharacter(y.HumanoidRootPart.Position) > 8 then
			toTarget(y.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4))
		else
			local y = game:GetService("ReplicatedStorage")
				:WaitForChild("Modules")
				:WaitForChild("Net")
				:WaitForChild("RF/DragonHunter")
				:InvokeServer(unpack({ [1] = { Context = "Check" } }))
			if not y or y and not y.Text then
				getgenv().QuestHunterDragon = game:GetService("ReplicatedStorage")
					:WaitForChild("Modules")
					:WaitForChild("Net")
					:WaitForChild("RF/DragonHunter")
					:InvokeServer(unpack({ [1] = { Context = "RequestQuest" } })).Text
			else
				getgenv().QuestHunterDragon = y.Text
			end
		end
	else
		local questText = getgenv().QuestHunterDragon
		if string.find(questText, "Hydra Enforcers") then
			local P = DetectMob("Hydra Enforcer")
			if not P then
				local Y = DetectPartSpawnMob("Hydra Enforcer", true)
				if Y then
					Instance.new("IntValue", Y).Name = "Ignored"
					repeat
						wait()
						toTarget(Y.CFrame * CFrame.new(0, 60, 0))
					until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob("Hydra Enforcer"))
						or not Settings["Auto Quest Dragon Hunter"]
						or not getgenv().QuestHunterDragon
					wait(1)
				else
					DeleteIgnoredMobSpawn()
				end
			else
				repeat
					task.wait()
					sizepart(P)
					BringMob(P)
					UsedualFlock()
					ClickM1(P)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(P.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(P) or not Settings["Auto Quest Dragon Hunter"] or not getgenv().QuestHunterDragon
			end
		elseif string.find(questText, "Venomous Assailants") then
			local P = DetectMob("Venomous Assailant")
			if not P then
				local Y = DetectPartSpawnMob("Venomous Assailant", true)
				if Y then
					Instance.new("IntValue", Y).Name = "Ignored"
					repeat
						wait()
						toTarget(Y.CFrame * CFrame.new(0, 60, 0))
					until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob("Venomous Assailant"))
						or not Settings["Auto Quest Dragon Hunter"]
						or not getgenv().QuestHunterDragon
					wait(1)
				else
					DeleteIgnoredMobSpawn()
				end
			else
				repeat
					task.wait()
					sizepart(P)
					BringMob(P)
					UsedualFlock()
					ClickM1(P)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(P.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(P) or not Settings["Auto Quest Dragon Hunter"] or not getgenv().QuestHunterDragon
			end
		elseif string.find(questText, "trees") then
			local P, Y = workspace.CurrentCamera, DetectTree()
			if Y then
				Instance.new("IntValue", Y).Name = "Ignored"
				local H = tick()
				-- có Skull Guitar: dùng logic phá tree của farm Tyrant (cầm đàn + click vào tree); không có thì spam skill như cũ
				local hasGuitar = CheckItemInventory("Skull Guitar")
				local timeout = hasGuitar and 30 or 15
				repeat
					task.wait()
					local C = Y.WorldPivot.Position
					if hasGuitar then
						if t:DistanceFromCharacter(C) > 10 then
							toTarget(Y.WorldPivot)
						elseif not NameWeapon("Gun") or NameWeapon("Gun") ~= "Skull Guitar" then
							game:GetService("ReplicatedStorage").Remotes.CommF_
								:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Skull Guitar" }))
						else
							equiptool(NameWeapon("Gun"))
							-- click vào model player (HumanoidRootPart) thay vì click vào model tree
							local hrp = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
							if hrp then
								getgenv().ClickWorldPos(hrp.Position)
							end
						end
					else
						if t:DistanceFromCharacter(C) < 50 then
							AutoAllSkill()
						end
						if Y:FindFirstChild("Meshes/plant1_Icosphere", true) then
							toTarget(Y.WorldPivot)
							getgenv().AimPos = Y.WorldPivot
							G.Hit = CFrame.new(P.CFrame.Position, C)
							G.Target = Y
						else
							local C2, J =
								(Y.WorldPivot * CFrame.new(5, -20, 0)).Position,
								(Y.WorldPivot * CFrame.new(0, -20, 0)).Position
							toTarget(CFrame.new(C2))
							getgenv().AimPos = CFrame.new(J)
							G.Hit = CFrame.new(P.CFrame.Position, J)
							G.Target = Y
						end
					end
				until not Y
					or not Y.Parent
					or not Settings["Auto Quest Dragon Hunter"]
					or not getgenv().QuestHunterDragon
					or (Y:GetAttribute("AlreadyDestroyedClient"))
					or tick() - H >= timeout
			end
		end
	end
end
QuestDragonSection.CreateToggle(
	{ Title = "Auto Quest Dragon Hunter", Desc = nil, Default = Settings["Auto Quest Dragon Hunter"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Auto Quest Dragon Hunter"] and (task.wait(0.1)) do
					local P, P = pcall(function()
						AutoDragonHunter()
					end)
					if P then
						print(P)
					end
				end
			end)
		end
		SaveSettings("Auto Quest Dragon Hunter", y)
	end
)
function DetectBerryCFrame(y)
	for P, P in next, y, nil do
		if P then
			return P
		end
	end
end
function DetectBerry()
	local y, P, Y = next, game:GetService("CollectionService"):GetTagged("BerryBush")
	for H, H in y, P, Y do
		if DetectBerryCFrame(H:GetAttributes()) then
			return H
		end
	end
end
function DetectBerryESP()
	local y, P, Y = next, game:GetService("CollectionService"):GetTagged("BerryBush")
	for _i26, C in y, P, Y do
		if not C.Parent:FindFirstChild("Ignored") then
			local H = DetectBerryCFrame(C:GetAttributes())
			if H then
				return C, H
			end
		end
	end
end
function DetectModelBerry(y)
	for P, P in pairs(y:GetChildren()) do
		if P then
			return P
		end
	end
end
function GetCFrameSpawnBerry()
	local y, P, Y = next, game:GetService("CollectionService"):GetTagged("BerryBush")
	local H, C = 1 / 0
	for _i27, F in y, P, Y do
		if not F.Parent:FindFirstChild("IgnoredBerry") then
			local J = t:DistanceFromCharacter(F.Parent:GetAttribute("CFrame").Position)
			if H > J then
				H, C = J, F
			end
		end
	end
	return C
end
BerrySection = FarmotherMain.CreateSection("Berry")
BerrySection.CreateToggle(
	{ Title = "Hop Find Berry", Desc = nil, Default = Settings["Hop Find Berry"] or false },
	function(y)
		SaveSettings("Hop Find Berry", y)
	end
)
BerrySection.CreateToggle(
	{ Title = "Auto Collect Berry", Desc = nil, Default = Settings["Auto Collect Berry"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Auto Collect Berry"] and (task.wait(0.1)) do
					pcall(function()
						local P = DetectBerry()
						if P then
							local Y = DetectModelBerry(P)
							if not Y then
								toTarget(P.Parent.WorldPivot)
							else
								toTarget(Y.WorldPivot)
								local P = Y:FindFirstChild("ProximityPrompt")
								if P then
									fireproximityprompt(P)
								end
							end
						else
							A.CreateNoti({ Title = "Cafe hub", Desc = "Waiting Berry spawn", ShowTime = 5 })
							if Settings["Hop Find Berry"] then
								HopServer()
							end
							wait(5)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Collect Berry", y)
	end
)
FarmChestSection = FarmotherMain.CreateSection("Farm Chest")
FarmChestSection.CreateSlider(
	{
		Title = "Value Collect Chest to Hop",
		Min = 0,
		Max = 100,
		Default = Settings["Value Collect Chest to Hop"] or 20,
		Precise = true,
	},
	function(y)
		SaveSettings("Value Collect Chest to Hop", y)
	end
)
function AutoChest()
	if not StackFarmOther then
		return
	end
	local y = Settings["Value Collect Chest to Hop"] or 20
	if CheckNameBoss("Darkbeard") and Settings["Attack Darkbeard"] then
		f = y
		return
	end
	if DetectItemPlr("Fist of Darkness") and Settings["Summon Darkbeard"] then
		f = y
		return
	end
	if
		(DetectItemPlr("Fist of Darkness") or (DetectItemPlr("God's Chalice"))) and Settings["Tween Safe if have Items"]
	then
		return
	end
	if f and f >= y and Settings["Auto Chest Hop"] then
		HopServer()
		return
	end
	y = GetNearestChest()
	if y then
		f = f + ( 1)
		local P
		repeat
			task.wait()
			if (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - y.Position).Magnitude <= 5 then
				if not P then
					P = (tick())
				elseif tick() - P >= 5 then
					Instance.new("IntValue", y).Name = "Ignored"
					wait(0.1)
				end
				if not Settings["Use Method Teleport"] then
					game:GetService("VirtualInputManager"):SendKeyEvent(true, "Space", false, game)
					wait()
					game:GetService("VirtualInputManager"):SendKeyEvent(false, "Space", false, game)
				end
				TweenManager.CancelCurrent()
			end
			if Settings["Use Method Teleport"] then
				t.Character.HumanoidRootPart.CFrame = y.CFrame
				TweenManager.CancelCurrent()
			else
				toTarget(y.CFrame, true)
			end
		until not y
			or not y.Parent
			or not Settings["Auto Chest"]
			or (y:GetAttribute("IsDisabled"))
			or (y:FindFirstChild("Ignored"))
			or not y:FindFirstChild("TouchInterest")
			or not StackFarmOther
	else
		local y = PathFindChest()
		if y then
			toTarget(y.Part.CFrame)
			if (y.Part.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100 or (GetNearestChest()) then
				Instance.new("IntValue", y).Name = "Ignored"
			end
		else
			for y, y in pairs(game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
				if y:FindFirstChild("Ignored") then
					y:FindFirstChild("Ignored"):Destroy()
				end
			end
		end
	end
end
FarmChestSection.CreateToggle(
	{ Title = "Auto Chest Hop", Desc = nil, Default = Settings["Auto Chest Hop"] or false },
	function(y)
		SaveSettings("Auto Chest Hop", y)
	end
)
FarmChestSection.CreateToggle(
	{ Title = "Use Method Teleport [ Risk ]", Desc = nil, Default = Settings["Use Method Teleport"] or false },
	function(y)
		SaveSettings("Use Method Teleport", y)
	end
)
FarmChestSection.CreateToggle(
	{ Title = "Auto Chest", Desc = nil, Default = Settings["Auto Chest"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Auto Chest"] and (task.wait(0.1)) do
					local P, P = pcall(function()
						AutoChest()
					end)
					if P then
						print(P)
					end
				end
			end)
		end
		SaveSettings("Auto Chest", y)
	end
)
RaidLawSection = FarmotherMain.CreateSection("Raid Law")
RaidLawSection.CreateToggle(
	{ Title = "Auto Buy Chip and Attack Law", Desc = nil, Default = Settings["Auto Buy Chip and Attack Law"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Auto Buy Chip and Attack Law"] and (task.wait()) do
					pcall(function()
						if DetectItemPlr("Core Brain") then
							fireclickdetector(
								game:GetService("Workspace").Map.CircleIsland.RaidSummon.Button.Main.ClickDetector
							)
							return
						end
						local P = CheckNameBoss("Order")
						if P then
							repeat
								task.wait()
								sizepart(P)
								UsedualFlock()
								ClickM1(P)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(P.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
								end
							until not IsMobAlive(P) or not Settings["Auto Buy Chip and Attack Law"]
						elseif
							not DetectItemPlr("Microchip") and game.Players.LocalPlayer.Data.Fragments.Value >= 1000
						then
							BuyChipLaw()
							wait(2)
						elseif DetectItemPlr("Microchip") then
							fireclickdetector(
								game:GetService("Workspace").Map.CircleIsland.RaidSummon.Button.Main.ClickDetector
							)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Buy Chip and Attack Law", y)
	end
)
FarmObservationSection = FarmotherMain.CreateSection("Farm Observation")
function FarmObservation()
	local y = game.PlaceId == getgenv().CheckPlaceId2 and "Marine Captain" or "Marine Commodore"
	local P = DetectMob(y)
	if not game:GetService("Lighting").Blur.Enabled then
		game:GetService("VirtualInputManager"):SendKeyEvent(true, "E", false, game)
		game:GetService("VirtualInputManager"):SendKeyEvent(false, "E", false, game)
		task.wait()
		local Y, H =
			P and P.HumanoidRootPart or (DetectPartSpawnMob(y)), P and (CFrame.new(0, 0, 50)) or (CFrame.new(0, 60, 0))
		toTarget(Y.CFrame * H)
		task.wait(3)
		if not game:GetService("Lighting").Blur.Enabled and Settings["Farm Observation [ Hop Server ]"] then
			HopServer()
		end
	else
		local Y, H =
			P and P.HumanoidRootPart or (DetectPartSpawnMob(y)), P and (CFrame.new(0, 0, 3)) or (CFrame.new(0, 60, 0))
		if P then
			repeat
				task.wait()
				toTarget(Y.CFrame * H)
			until not Settings["Farm Observation"] or not game:GetService("Lighting").Blur.Enabled
		else
			toTarget(Y.CFrame * H)
		end
	end
end
function ObservationV2()
	if game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen") == 0 then
		if
			QuestHas("Forest Pirate")
			and (QuestHas("50"))
			and HasQuest()
		then
			local y = DetectMob("Forest Pirate")
			if not y then
				local P = "Forest Pirate"
				if typeof(P) == "table" then
					if #N >= 13 then
						N = {}
						return
					end
					local Y = DetectPartSpawnMob(DetectNameTablePart(P))
					if Y then
						table.insert(N, DetectNameTablePart(P))
						repeat
							wait()
							toTarget(Y.CFrame * CFrame.new(0, 60, 0))
						until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (DetectMob(P))
							or not Settings["Auto UP Observation V2"]
						wait(1)
					end
				else
					local Y = DetectPartSpawnMob(P, true)
					if Y then
						Instance.new("IntValue", Y).Name = "Ignored"
						repeat
							wait()
							toTarget(Y.CFrame * CFrame.new(0, 60, 0))
						until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (DetectMob(P))
							or not Settings["Auto UP Observation V2"]
						wait(1)
					else
						DeleteIgnoredMobSpawn()
					end
				end
			else
				repeat
					task.wait()
					sizepart(y)
					BringMob(y)
					UsedualFlock()
					ClickM1(y)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(y) or not Settings["Auto UP Observation V2"]
			end
		elseif t:DistanceFromCharacter(Vector3.new(-12441.5908203125, 331.4884948730469, -7676.197265625)) < 10 then
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer(unpack({ [1] = "StartQuest", [2] = "CitizenQuest", [3] = 1 }))
		else
			toTarget(CFrame.new(-12441.5908203125, 331.4884948730469, -7676.197265625))
		end
	elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen") == 1 then
		if
			QuestHas("Captain Elephant")
			and (QuestHas("1"))
			and HasQuest()
		then
			local y = CheckNameBoss("Captain Elephant")
			if y then
				repeat
					wait()
					sizepart(y)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
					ClickM1(y)
					equiptool(NameWeapon(Settings["Select Weapon"]))
				until not IsMobAlive(y) or not Settings["Auto UP Observation V2"]
			else
				A.CreateNoti({ Title = "Cafe hub", Desc = "Waiting Boss Captain Elephant", ShowTime = 5 })
				wait(5)
			end
		elseif t:DistanceFromCharacter(Vector3.new(-12441.5908203125, 331.4884948730469, -7676.197265625)) < 10 then
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer(unpack({ [1] = "StartQuest", [2] = "CitizenQuest", [3] = 1 }))
		else
			toTarget(CFrame.new(-12441.5908203125, 331.4884948730469, -7676.197265625))
		end
	elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen") == 2 then
		toTarget(CFrame.new(-12513.8, 336.167, -9872.91))
	elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen") == 3 then
		if
			tonumber((string.gsub(game.ReplicatedStorage.Remotes.CommF_:InvokeServer("KenTalk", "Status"), "%D", "")))
			>= 5000
		then
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("KenTalk2", "Start")
			if
				t.Data.Beli.Value >= 5000000
					and (DetectItemPlr("Pineapple") and (DetectItemPlr("Apple")) and (DetectItemPlr("Banana")))
				or (DetectItemPlr("Fruit Bowl"))
			then
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen")
				game.ReplicatedStorage.Remotes.CommF_:InvokeServer("KenTalk2", "Buy")
			else
				local y = { "PineappleSpawner", "BananaSpawner", "AppleSpawner" }
				for P, P in pairs(y) do
					if game:GetService("Workspace"):FindFirstChild(P) then
						if game:GetService("Workspace"):FindFirstChild(P):FindFirstChildOfClass("Tool") then
							firetouchinterest(
								t.Character.HumanoidRootPart,
								game:GetService("Workspace"):FindFirstChild(P):FindFirstChildOfClass("Tool").Handle,
								0
							)
						else
							A.CreateNoti({ Title = "Cafe hub", Desc = "Wating Fruit", ShowTime = 5 })
							wait(3)
						end
					end
				end
			end
		else
			local y, P, Y = next, game.workspace.Enemies:GetChildren()
			local H
			for C, C in y, P, Y do
				H = (function() if C:IsA("Model")
						and C.Name == "Marine Commodore"
						and (C:FindFirstChild("HumanoidRootPart"))
						and C.Humanoid.Health > 0
					then return C
					else return H end end)()
			end
			if not game:GetService("Lighting").Blur.Enabled then
				if H then
					toTarget(H.HumanoidRootPart.CFrame * CFrame.new(0, 0, 50))
				end
				game:GetService("VirtualInputManager"):SendKeyEvent(true, "E", false, game)
				game:GetService("VirtualInputManager"):SendKeyEvent(false, "E", false, game)
				wait(2)
			elseif not H then
				GetPart = DetectPartSpawnMob("Marine Commodore")
				toTarget(GetPart.CFrame * CFrame.new(0, 60, 0))
			else
				repeat
					task.wait()
					toTarget(H.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
				until not Settings["Auto UP Observation V2"] or not game:GetService("Lighting").Blur.Enabled
			end
		end
	end
end
FarmObservationSection.CreateToggle(
	{ Title = "Auto UP Observation V2", Desc = nil, Default = Settings["Auto UP Observation V2"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Auto UP Observation V2"] and (wait(0.1)) do
					pcall(function()
						ObservationV2()
					end)
				end
			end)
		end
		SaveSettings("Auto UP Observation V2", y)
	end
)
FarmObservationSection.CreateToggle(
	{ Title = "Farm Observation", Desc = nil, Default = Settings["Farm Observation"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Farm Observation"] and (wait(0.1)) do
					pcall(function()
						FarmObservation()
					end)
				end
			end)
		end
		SaveSettings("Farm Observation", y)
	end
)
FarmObservationSection.CreateToggle(
	{
		Title = "Farm Observation [ Hop Server ]",
		Desc = nil,
		Default = Settings["Farm Observation [ Hop Server ]"] or false,
	},
	function(y)
		if y and not Settings["Farm Observation"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Farm Observation plz", ShowTime = 5 })
		end
		SaveSettings("Farm Observation [ Hop Server ]", y)
	end
)
AutoKillMobSection = FarmotherMain.CreateSection("Auto Kill Mob")
function TableMob()
	local y, P, Y, H, C = {}, {}, next, require(game:GetService("ReplicatedStorage").Quests)
	for J, J in Y, H, C do
		for Y, Y in next, J, nil do
			for H, C in next, Y.Task, nil do
				if C > 1 then
					table.insert(P, H)
				end
			end
		end
	end
	if game:GetService("Workspace")._WorldOrigin.EnemySpawns:FindFirstChildWhichIsA("Part") then
		for Y, Y in pairs(game:GetService("Workspace")._WorldOrigin.EnemySpawns:GetChildren()) do
			if not string.find(Y.Name, "Boss") and y[Y.Name] == nil then
				y[Y.Name] = false
			end
		end
		if string.find(game:GetService("Workspace")._WorldOrigin.EnemySpawns:GetChildren()[1].Name, "Lv.") then
			for Y, Y in pairs(getnilinstances()) do
				if table.find(P, tostring(Y.Name:gsub(" %pLv. %d+%p", ""))) and y[Y.Name] == nil then
					y[Y.Name] = false
				end
			end
		else
			for Y, Y in pairs(getnilinstances()) do
				if table.find(P, Y.Name) and y[Y.Name] == nil then
					y[Y.Name] = false
				end
			end
		end
	end
	return y
end
AutoKillMobSection.CreateDropdown(
	{
		Title = "Select Mob",
		List = PrepareMultiSelectList(TableMob(), Settings["Select Mob"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Mob"] or nil,
	},
	function(y, P)
		SaveSettings("Select Mob", y, P)
	end
)
function FarmSelectMob()
	if not StackFarmOther then
		return
	end
	local y = {}
	for P, Y in next, Settings["Select Mob"], nil do
		Y = P:gsub(" %pLv. %d+%p", "")
		table.insert(y, Y)
	end
	local P = DetectMob(y)
	if not P then
		if typeof(y) == "table" then
			if #N >= #y then
				N = {}
				return
			end
			local Y = DetectPartSpawnMob(DetectNameTablePart(y))
			if Y then
				table.insert(N, DetectNameTablePart(y))
				repeat
					wait()
					toTarget(Y.CFrame * CFrame.new(0, 60, 0))
				until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
					or (DetectMob(y))
					or not Settings["Kill Mob"]
				wait(1)
			end
		else
			local Y = DetectPartSpawnMob(y, true)
			if Y then
				Instance.new("IntValue", Y).Name = "Ignored"
				repeat
					wait()
					toTarget(Y.CFrame * CFrame.new(0, 60, 0))
				until (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
					or (DetectMob(y))
					or not Settings["Kill Mob"]
				wait(1)
			else
				DeleteIgnoredMobSpawn()
			end
		end
	else
		repeat
			task.wait()
			sizepart(P)
			BringMob(P)
			UsedualFlock()
			ClickM1(P)
			if Settings["Select Weapon"] == "Blox Fruit" then
				toTarget(P.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
			else
				toTarget(P.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
			end
		until not IsMobAlive(P) or not Settings["Kill Mob"] or not StackFarmOther
	end
end
AutoKillMobSection.CreateToggle({ Title = "Kill Mob", Desc = nil, Default = Settings["Kill Mob"] or false }, function(y)
	if y then
		spawn(function()
			while Settings["Kill Mob"] and (task.wait(0.1)) do
				local P, P = pcall(function()
					FarmSelectMob()
				end)
				if P then
					print(P)
				end
			end
		end)
	end
	SaveSettings("Kill Mob", y)
end)
AutoKillBossSection = FarmotherMain.CreateSection("Auto Boss")
local y = {
	"Gorilla King",
	"Bobby",
	"The Saw",
	"Yeti",
	"Mob Leader",
	"Vice Admiral",
	"Saber Expert",
	"Warden",
	"Chief Warden",
	"Swan",
	"Magma Admiral",
	"Fishman Lord",
	"Wysper",
	"Thunder God",
	"Cyborg",
	"Ice Admiral",
	"Diamond",
	"Jeremy",
	"Orbitus",
	"Don Swan",
	"Smoke Admiral",
	"Awakened Ice Admiral",
	"Tide Keeper",
	"Stone",
	"Island Empress",
	"Kilo Admiral",
	"Captain Elephant",
	"Beautiful Pirate",
	"Longma",
	"Cake Queen",
	"GreyBeard",
	"Order",
	"Cursed Captain",
	"Darkbeard",
	"Soul Reaper",
	"rip_indra True Form",
	"Mihawk",
	"Cake Prince",
	"Dough King",
}
function TableBoss()
	local P = {}
	for Y, Y in pairs(game.Workspace.Enemies:GetChildren()) do
		if table.find(y, Y.Name) then
			table.insert(P, Y.Name)
		end
	end
	for Y, Y in pairs(game.ReplicatedStorage:GetChildren()) do
		if table.find(y, Y.Name) then
			table.insert(P, Y.Name)
		end
	end
	return P
end
local y = AutoKillBossSection.CreateDropdown(
	{
		Title = "Select Boss",
		List = TableBoss(),
		Search = true,
		Selected = false,
		Default = Settings["Select Boss"] or nil,
	},
	function(P)
		SaveSettings("Select Boss", P)
	end
)
AutoKillBossSection.CreateButton({ Title = "Refresh Boss" }, function()
	y:GetNewList(TableBoss())
end)
function AutoKillBoss()
	local y = (function() if Settings["Kill All Boss"]
		then return (CheckNameBoss(TableBoss()))
		else return (CheckNameBoss(Settings["Select Boss"])) end end)()
	if y then
		repeat
			wait()
			sizepart(y)
			if Settings["Select Weapon"] == "Blox Fruit" then
				toTarget(y.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
			else
				toTarget(y.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
			end
			ClickM1(y)
			UsedualFlock()
		until not IsMobAlive(y) or not Settings["Kill Boss"]
	elseif Settings["Hop Server Find Boss"] then
		HopServer()
		wait(5)
	end
end
AutoKillBossSection.CreateToggle(
	{ Title = "Kill Boss", Desc = nil, Default = Settings["Kill Boss"] or false },
	function(y)
		spawn(function()
			while Settings["Kill Boss"] and (wait()) do
				pcall(function()
					AutoKillBoss()
				end)
			end
		end)
		SaveSettings("Kill Boss", y)
	end
)
AutoKillBossSection.CreateToggle(
	{ Title = "Kill All Boss", Desc = nil, Default = Settings["Kill All Boss"] or false },
	function(y)
		if y and not Settings["Kill Boss"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Kill Boss plz", ShowTime = 5 })
		end
		SaveSettings("Kill All Boss", y)
	end
)
AutoKillBossSection.CreateToggle(
	{ Title = "Hop Server Find Boss", Desc = nil, Default = Settings["Hop Server Find Boss"] or false },
	function(y)
		SaveSettings("Hop Server Find Boss", y)
	end
)
DFRaidMain = Main.CreatePage({ Page_Name = "Fruit and Raid, Dungeon", Page_Title = "Fruit and Raid and Dungeon Tab" })
DevilFruitSection = DFRaidMain.CreateSection("Devil Fruit")
DevilFruitSection.CreateToggle(
	{ Title = "Random Devil Fruit", Desc = nil, Default = Settings["Random Devil Fruit"] or false },
	function(y)
		SaveSettings("Random Devil Fruit", y)
	end
)
DevilFruitSection.CreateToggle(
	{ Title = "Auto Store Fruit", Desc = nil, Default = Settings["Auto Store Fruit"] or false },
	function(y)
		SaveSettings("Auto Store Fruit", y)
	end
)
DevilFruitSection.CreateDropdown(
	{
		Title = "Blox Fruit Sniper Shop",
		List = PrepareMultiSelectList(TableDevilFruit, Settings["Blox Fruit Sniper Shop"]),
		Search = true,
		Selected = true,
		Default = Settings["Blox Fruit Sniper Shop"] or nil,
	},
	function(y, P)
		SaveSettings("Blox Fruit Sniper Shop", y, P)
	end
)
DevilFruitSection.CreateToggle(
	{ Title = "Buy Blox Fruit Sniper Shop", Desc = nil, Default = Settings["Buy Blox Fruit Sniper Shop"] or false },
	function(y)
		SaveSettings("Buy Blox Fruit Sniper Shop", y)
	end
)
RaidsSection = DFRaidMain.CreateSection("Raids")
g, b, s, R = {}, next, require(game.ReplicatedStorage.Raids)
for y, y in b, s, R do
	for b, b in next, y, nil do
		table.insert(g, b)
	end
end
RaidsSection.CreateDropdown(
	{ Title = "Select Raid", List = g, Search = true, Selected = false, Default = Settings["Select Raid"] or nil },
	function(b)
		SaveSettings("Select Raid", b)
	end
)
RaidsSection.CreateToggle(
	{
		Title = "Get Fruit In Inventory Low Beli",
		Desc = nil,
		Default = Settings["Get Fruit In Inventory Low Beli"] or false,
	},
	function(b)
		SaveSettings("Get Fruit In Inventory Low Beli", b)
	end
)
getgenv().KillRaidEnemy = function()
	for b, b in ipairs(game.workspace.Enemies:GetChildren()) do
		if IsMobAlive(b) then
			b.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
		end
	end
end
getgenv().KillRaidEnemyLowhealth = function()
	for b, b in ipairs(game.workspace.Enemies:GetChildren()) do
		if IsMobAlive(b) and b.Humanoid.Health / b.Humanoid.MaxHealth < 0.2 then
			b.Humanoid.Health = 0
		end
	end
end
function DetectMobRaid()
	for b, b in ipairs(game.workspace.Enemies:GetChildren()) do
		if IsMobAlive(b) and t:DistanceFromCharacter(b.HumanoidRootPart.Position) <= 400 then
			return b
		end
	end
end
function BringMobNearst(b)
	if DaBringMob then
		delay(0.15, function()
			getgenv().DaBringMob = false
		end)
		return
	end
	if l and (t.Character.HumanoidRootPart.Position - b.HumanoidRootPart.Position).Magnitude <= 50 then
		for y, y in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
			if
				y ~= b
				and not y:FindFirstChild("Ignored")
				and (IsMobAlive(y))
				and (isnetworkowner2(y.HumanoidRootPart))
			then
				if (y.HumanoidRootPart.Position - l.Position).Magnitude <= 350 then
					sizepart(y)
					y.HumanoidRootPart.CFrame = l * CFrame.new(0, math.random(0, 2), math.random(0, 2))
					getgenv().DaBringMob = true
				end
			end
		end
	end
end
function BringMobRaid(b)
	if not Settings["Bring Mob"] then
		return
	end
	if b and E ~= b then
		E = b
		l = b.HumanoidRootPart.CFrame
		DeleteIgnoredMob()
	end
	if DaBringMob then
		delay(0.1, function()
			getgenv().DaBringMob = false
		end)
		return
	end
	local E = {}
	if not b:FindFirstChild("Ignored") then
		table.insert(E, b)
	end
	for y, y in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
		if
			y ~= b
			and y.Name == b.Name
			and not y:FindFirstChild("Ignored")
			and (IsMobAlive(y))
			and (isnetworkowner2(y.HumanoidRootPart))
		then
			if (y.HumanoidRootPart.Position - l.Position).Magnitude <= 200 and #E < 1 then
				table.insert(E, y)
			end
		end
	end
	if
		l
		and (t.Character.HumanoidRootPart.Position - b.HumanoidRootPart.Position).Magnitude <= 50
		and (isnetworkowner2(t.Character.HumanoidRootPart))
	then
		for b, b in pairs(E) do
			sizepart(b)
			b.HumanoidRootPart.CFrame = l * CFrame.new(0, math.random(0, 2), math.random(0, 2))
			task.spawn(function()
				local E = b.Humanoid.Health
				task.wait(3.5)
				if b.Humanoid.Health == E and not b:FindFirstChild("Ignored") then
					b.HumanoidRootPart.CFrame = b.WorldPivot
					Instance.new("IntValue", b).Name = "Ignored"
					task.wait(0.3)
				end
			end)
			getgenv().DaBringMob = true
		end
	end
end
function GetLastRaidIsland()
	local b, E = 0
	for _i28, y in ipairs(wOrigin.Locations:GetChildren()) do
		if string.find(y.Name, "Island ") and t:DistanceFromCharacter(y.Position) < 3000 then
			local l = tonumber((y.Name:gsub("Island ", "")))
			if b < l then
				b, E = l, y
			end
		end
	end
	return E
end
function CheckInRaid()
	for b, b in ipairs(wOrigin.Locations:GetChildren()) do
		if string.find(b.Name, "Island ") and t:DistanceFromCharacter(b.Position) < 3000 then
			return true
		end
	end
end
function CheckAutoRaid()
	if
		not getgenv().buychip
		or game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible and (CheckInRaid())
	then
		return true
	end
end
getgenv().CheckIsplayingRaid = function()
	if
		DetectItemPlr("Special Microchip")
		or not getgenv().buychip
		or game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible and (CheckInRaid())
	then
		return true
	end
end
getgenv().buychip = true
RaidsSection.CreateToggle({ Title = "Auto Raid", Desc = nil, Default = Settings["Auto Raid"] or false }, function(b)
	if b then
		spawn(function()
			while Settings["Auto Raid"] and (task.wait()) do
				local E, E = pcall(function()
					local l = game.PlaceId == getgenv().CheckPlaceId2
						and (game:GetService("Workspace").Map.CircleIsland.RaidSummon2.Button:FindFirstChild("Main"))
					l = (function() if game.PlaceId == getgenv().CheckPlaceId
						then return game:GetService("Workspace").Map:FindFirstChild("Boat Castle") and (game:GetService(
							"Workspace"
						).Map["Boat Castle"].RaidSummon2.Button
							:FindFirstChild("Main"))
						else return l end end)()
					print("cc")
					if not t.PlayerGui.Main.TopHUDList.RaidTimer.Visible and not CheckInRaid() then
						if getgenv().TickTeleCastle and tick() - getgenv().TickTeleCastle < 5 then
							return
						end
						if not l then
							if not DetectItemPlr("Special Microchip") then
								toTarget(CFrame.new(-5500, 314, -2855))
							else
								toTarget(CFrame.new(-5500, 314, -2855), false, true)
							end
							return
						end
					end
					if DetectItemPlr("Special Microchip") then
						if getgenv().waitgoraid then
							wait(5)
							getgenv().waitgoraid = false
						end
						getgenv().buychip = false
						fireclickdetector(l.ClickDetector)
						getgenv().TickTeleCastle = tick()
						if getgenv().Tween then
							getgenv().Tween:Pause()
							getgenv().Tween:Cancel()
						end
						return
					end
					if t.PlayerGui.Main.TopHUDList.RaidTimer.Visible and (CheckInRaid()) then
						getgenv().waitgoraid = true
						getgenv().buychip = true
						l = DetectMobRaid()
						if l then
							repeat
								task.wait()
								if not getgenv().KillMobRaid and Settings["Kill Aura Only Raid And Volcano"] then
									getgenv().KillMobRaid = true
									local y = Settings["Time Delay Kill"] or 5
									l.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
									delay(y, function()
										getgenv().KillMobRaid = false
									end)
								end
								UsedualFlock()
								ClickM1(l)
								sizepart(l)
								BringMobRaid(l)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(l.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(l.HumanoidRootPart.CFrame * CFrame.new(10, 20, 0))
								end
							until not IsMobAlive(l)
						else
							local y = GetLastRaidIsland()
							if y then
								if y.Name == "Island 2" and Settings["Select Raid"] == "Phoenix" then
									toTarget(y.CFrame * CFrame.new(300, 60, 0))
								else
									toTarget(y.CFrame * CFrame.new(0, 60, 0))
								end
							end
						end
						return
					end
					if
						getgenv().buychip
						and t.Data.Level.Value >= 1100
						and not t.PlayerGui.Main.TopHUDList.RaidTimer.Visible
						and not DetectItemPlr("Special Microchip")
						and not CheckInRaid()
					then
						if Settings["Hop Sever Raid"] then
							l = GetPathFruit()
							if l then
								if not ((l.Handle.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 5) then
									toTarget(l.Handle.CFrame, true)
								end
								return
							elseif not CheckFruitplr() then
								HopServer()
								wait(5)
								return
							end
						end
						if
							not CheckFruitplr()
							and (TakeFruitInventory(true))
							and Settings["Get Fruit In Inventory Low Beli"]
						then
							game:GetService("ReplicatedStorage").Remotes.CommF_
								:InvokeServer("LoadFruit", TakeFruitInventory(true))
						end
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer("RaidsNpc", "Check")
						game.ReplicatedStorage.Remotes.CommF_:InvokeServer(
							"RaidsNpc",
							"Select",
							Settings["Select Raid"] or "Flame"
						)
						wait(1)
					end
				end)
				if E then
					print(E)
				end
			end
		end)
	end
	SaveSettings("Auto Raid", b)
end)
RaidsSection.CreateToggle(
	{ Title = "Hop Sever Raid", Desc = nil, Default = Settings["Hop Sever Raid"] or false },
	function(b)
		if b and not Settings["Auto Raid"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Auto Raid Plz", ShowTime = 5 })
		end
		SaveSettings("Hop Sever Raid", b)
	end
)
RaidsSection.CreateToggle(
	{ Title = "Auto Awake Fruit", Desc = nil, Default = Settings["Auto Awake Fruit"] or false },
	function(b)
		SaveSettings("Auto Awake Fruit", b)
	end
)
MultiRaidsSection = DFRaidMain.CreateSection("Multi Raid")
function DetectNamePlayerMulti()
	local b = {}
	for E, E in pairs(game:GetService("Players"):GetChildren()) do
		if E.Name ~= t.Name then
			b[E.Name] = false
		end
	end
	return b
end
DropdownSelectPlayerMultiRaid = MultiRaidsSection.CreateDropdown(
	{
		Title = "Select Player Multi Raid",
		List = PrepareMultiSelectList(DetectNamePlayerMulti(), Settings["Select Player Multi Raid"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Player Multi Raid"] or nil,
	},
	function(b, E)
		SaveSettings("Select Player Multi Raid", b, E)
	end
)
MultiRaidsSection.CreateButton({ Title = "Refresh Player" }, function()
	DropdownSelectPlayerMultiRaid:GetNewList(DetectNamePlayerMulti())
end)
MultiRaidsSection.CreateToggle(
	{ Title = "Account Buy Chip", Desc = nil, Default = Settings["Account Buy Chip"] or false },
	function(b)
		SaveSettings("Account Buy Chip", b)
	end
)
MultiRaidsSection.CreateToggle(
	{ Title = "Account Pick Slot Raid", Desc = nil, Default = Settings["Account Pick Slot Raid"] or false },
	function(b)
		SaveSettings("Account Pick Slot Raid", b)
	end
)
function DetectSlotRaid(b)
	local E, l, y = next, b:GetChildren()
	for b, b in E, l, y do
		if b:FindFirstChild("Hitbox") and b.Color.BrickColor.Name ~= "Lime green" then
			return b
		end
	end
end
function NearSlotRaid(b)
	local E, l, y = next, b:GetChildren()
	for b, b in E, l, y do
		if b:FindFirstChild("Hitbox") then
			if t:DistanceFromCharacter(b.Hitbox.Position) < 10 then
				return true
			end
		end
	end
end
function DetectMultiStartRaid(b)
	local E = {}
	if Settings["Select Player Multi Raid"] then
		local l, y, P = next, b:GetChildren()
		for b, b in l, y, P do
			if b:FindFirstChild("Hitbox") then
				for l, y in next, Settings["Select Player Multi Raid"], nil do
					if game.Players[l]:DistanceFromCharacter(b.Hitbox.Position) > 10 then
						table.insert(E, l)
					end
				end
			end
		end
	end
	if #E == 0 then
		return true
	end
end
function Multiraid(b)
	local E = game.PlaceId == getgenv().CheckPlaceId2
		and (game:GetService("Workspace").Map.CircleIsland.RaidSummon2.Button:FindFirstChild("Main"))
	E = (function() if game.PlaceId == getgenv().CheckPlaceId
		then return game:GetService("Workspace").Map:FindFirstChild("Boat Castle")
			and (game:GetService("Workspace").Map["Boat Castle"].RaidSummon2.Button:FindFirstChild("Main"))
		else return E end end)()
	if not t.PlayerGui.Main.TopHUDList.RaidTimer.Visible and not CheckInRaid() then
		if not E then
			if not DetectItemPlr("Special Microchip") then
				toTarget(CFrame.new(-5500, 314, -2855))
			else
				toTarget(CFrame.new(-5500, 314, -2855), false, true)
			end
			return
		end
	end
	if Settings["Account Pick Slot Raid"] then
		if
			not t.PlayerGui.Main.TopHUDList.RaidTimer.Visible
			and not CheckInRaid()
			and not NearSlotRaid(E.Parent.Parent)
		then
			local l = Random.new():NextNumber(0, 2)
			task.wait(l)
			toTarget(DetectSlotRaid(E.Parent.Parent).Hitbox.CFrame * CFrame.new(0, -2, 0))
		end
	end
	if DetectItemPlr("Special Microchip") then
		if getgenv().waitgoraid then
			wait(5)
			getgenv().waitgoraid = false
		end
		getgenv().buychip = false
		if DetectMultiStartRaid(E.Parent.Parent) and Settings["Account Buy Chip"] then
			fireclickdetector(E.ClickDetector)
		end
		if getgenv().Tween then
			getgenv().Tween:Pause()
			getgenv().Tween:Cancel()
		end
		return
	end
	if t.PlayerGui.Main.TopHUDList.RaidTimer.Visible and (CheckInRaid()) then
		getgenv().waitgoraid = true
		getgenv().buychip = true
		E = DetectMobRaid()
		if E then
			repeat
				task.wait()
				UsedualFlock()
				ClickM1(E)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(E.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(E.HumanoidRootPart.CFrame * CFrame.new(10, 20, 0))
				end
			until not IsMobAlive(E)
		else
			local E = GetLastRaidIsland()
			if E then
				if E.Name == "Island 2" and Settings["Select Raid"] == "Phoenix" then
					toTarget(E.CFrame * CFrame.new(300, 60, 0))
				else
					toTarget(E.CFrame * CFrame.new(0, 60, 0))
				end
			end
		end
		return
	end
	if
		Settings["Account Buy Chip"]
		and getgenv().buychip
		and t.Data.Level.Value >= 1100
		and not t.PlayerGui.Main.TopHUDList.RaidTimer.Visible
		and not DetectItemPlr("Special Microchip")
		and not CheckInRaid()
	then
		if not CheckFruitplr() and (TakeFruitInventory(true)) and Settings["Get Fruit In Inventory Low Beli"] then
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadFruit", TakeFruitInventory(true))
		end
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("RaidsNpc", "Check")
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", b or "Flame")
		wait(1)
	end
end
MultiRaidsSection.CreateToggle(
	{ Title = "Auto Multi Raid", Desc = nil, Default = Settings["Auto Multi Raid"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Auto Multi Raid"] and (task.wait(0.1)) do
					local E, E = pcall(function()
						Multiraid(Settings["Select Raid"])
					end)
					if E then
						print(E)
					end
				end
			end)
		end
		SaveSettings("Auto Multi Raid", b)
	end
)
local b = require(game:GetService("ReplicatedStorage").Controllers.BannerClient)
local function E()
	local l = b.TryGetBannerItemIfActiveAsync()
	if l and l.BoxName then
		return l.BoxName, l
	end
	return "DLCBoxData", nil
end
local function b()
	-- chạy thẳng lệnh mua gacha từ xa
	local ok, res = pcall(function()
		return game:GetService("ReplicatedStorage").Modules.Net["RF/GachaNetworkRF"]:InvokeServer({
			Context = "Purchase",
			BoxName = "ZiolesGacha",
		})
	end)
	if getgenv().DebugGacha then
		print("[Gacha] Purchase ok=", ok, "res=", typeof(res), tostring(res))
	end
	return ok and res ~= nil and res ~= false
end
function RandomFruit()
	b()
end
function DetectCountDF()
	local b = getbackpack()
	if #b < 1 then
		return
	end
	local E, l = t.Data.FruitCap.Value, B()
	for _i29, P in b, nil, nil do
		local y = P:GetAttribute("OriginalName")
		for b, b in l, nil, nil do
			if b.Type == "Blox Fruit" and (b.Name == y and b.Count < E or b.Name ~= y) then
				return true
			end
		end
	end
end
local b = require(game:GetService("ReplicatedStorage").FruitInfo)
function StoreFruit(E)
	for _i30, y in pairs(E:GetChildren()) do
		if y:IsA("Tool") and (string.find(y.Name, "Fruit")) and not y:FindFirstChild("Ignored") then
			local l = string.gsub(y.Name, " Fruit", "")
			local E
			E = y:GetAttribute("OriginalName") or l .. "-" .. l
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("StoreFruit", E, y)
			end)
			local l = Instance.new("IntValue")
			l.Name = "Ignored"
			l.Parent = y
			if
				Settings["Webhook Store Fruit"]
				and Settings["Select Rarity Fruit"]
				and (b.List[E] and Settings["Select Rarity Fruit"][b.List[E].Rarity.Name] or SkinFruit[y.Name])
			then
				getgenv().WebhookStoreFruit(y.Name)
			end
			task.wait(2)
		end
	end
end
function DetectFruitShop()
	local b, E, l = next, game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits", false)
	for y, y in b, E, l do
		if Settings["Blox Fruit Sniper Shop"][y.Name] then
			if y.OnSale then
				return y.Name
			end
		end
	end
end
function BuyFruitShop()
	local b = DetectFruitShop()
	if not Settings["Blox Fruit Sniper Shop"][game:GetService("Players").LocalPlayer.Data.DevilFruit.Value] and b then
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PurchaseRawFruit", b)
	end
end
DungeonJoinSection = DFRaidMain.CreateSection("Join Dungeon")
function DetectNamePlayer()
	local b = {}
	for E, E in pairs(game:GetService("Players"):GetChildren()) do
		if E.Name ~= t.Name and not table.find(b, E.Name) then
			table.insert(b, E.Name)
		end
	end
	return b
end
DropdownDropdownSelectAccountJoin = DungeonJoinSection.CreateDropdown(
	{
		Title = "Select Account Join",
		List = DetectNamePlayer(),
		Search = true,
		Selected = false,
		Default = Settings["Select Account Join"] or nil,
	},
	function(b)
		SaveSettings("Select Account Join", b)
	end
)
DungeonJoinSection.CreateButton({ Title = "Refresh Player" }, function()
	DropdownDropdownSelectAccountJoin:GetNewList(DetectNamePlayer())
end)
function DetectPadJoinDungeon(b)
	local E, l, y = next, workspace.Map["Simulation Hub"].Pads:GetChildren()
	for P, P in E, l, y do
		if
			b and P:GetAttribute("Initiator") == game.Players.LocalPlayer.UserId
			or P:GetAttribute("NumPlayersOnPad") == 0
		then
			return P
		end
	end
end
DungeonJoinSection.CreateSlider(
	{
		Title = "Min Player Join Dungeon",
		Min = 0,
		Max = 4,
		Default = Settings["Min Player Join Dungeon"] or 2,
		Precise = true,
	},
	function(b)
		SaveSettings("Min Player Join Dungeon", b)
	end
)
DungeonJoinSection.CreateDropdown(
	{
		Title = "Select Difficulty",
		List = { "Normal", "Hard", "Challenge" },
		Search = true,
		Selected = false,
		Default = Settings["Select Difficulty"] or nil,
	},
	function(b)
		SaveSettings("Select Difficulty", b)
	end
)
DungeonJoinSection.CreateToggle(
	{
		Title = "Account Start Dungeon",
		Desc = "Account Start Dungeon",
		Default = Settings["Account Start Dungeon"] or false,
	},
	function(b)
		SaveSettings("Account Start Dungeon", b)
	end
)
DungeonJoinSection.CreateToggle(
	{ Title = "Auto Join Dungeon", Desc = "Auto Join Dungeon", Default = Settings["Auto Join Dungeon"] or false },
	function(b)
		spawn(function()
			while Settings["Auto Join Dungeon"] and (task.wait()) do
				local E, E = pcall(function()
					if
						game:GetService("ReplicatedStorage").DungeonReplicationObjects:FindFirstChildWhichIsA("Folder")
					then
						return
					end
					if Settings["Account Start Dungeon"] then
						if
							not game:GetService("Players").LocalPlayer.PlayerGui
								:FindFirstChild("DungeonQueueSettingsMenu")
							or not game:GetService("Players").LocalPlayer.PlayerGui.DungeonQueueSettingsMenu.Enabled
						then
							local l = DetectPadJoinDungeon()
							if l then
								toTarget(l.PrimaryPart.CFrame * CFrame.new(0, 5, 0))
							end
						else
							local l = DetectPadJoinDungeon(true)
							local y, P =
								l and (l:GetAttribute("NumPlayersOnPad")) or 0,
								Settings["Select Difficulty"] or "Normal"
							if l:GetAttribute("Difficulty") ~= P then
								l.DungeonSettingsChanged:FireServer(unpack({ [1] = "Difficulty", [2] = P }))
							end
							if y >= Settings["Min Player Join Dungeon"] then
								l:FindFirstChild("DungeonSettingsChanged"):FireServer("Start")
								wait(2)
							end
						end
					elseif
						not game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("DungeonQueueSettingsMenu")
						or not game:GetService("Players").LocalPlayer.PlayerGui.DungeonQueueSettingsMenu.Enabled
					then
						local l = game:GetService("Players"):FindFirstChild(Settings["Select Account Join"] or "")
						if l then
							toTarget(l.Character.HumanoidRootPart.CFrame)
						end
					end
				end)
				if E then
					print(E)
				end
			end
		end)
		SaveSettings("Auto Join Dungeon", b)
	end
)
DungeonSection = DFRaidMain.CreateSection("Dungeon")
DungeonSection.CreateDropdown(
	{
		Title = "Select Weapon Dungeon",
		List = { "Melee", "Sword", "Blox Fruit", "Gun" },
		Search = true,
		Selected = false,
		Default = Settings["Select Weapon Dungeon"] or nil,
	},
	function(b)
		SaveSettings("Select Weapon Dungeon", b)
	end
)
function GetInfoDungeon(b)
	local E = game.ReplicatedStorage:WaitForChild("DungeonReplicationObjects"):FindFirstChild(b, true)
	if E then
		return E
	end
end
function GetCurrentFloor()
	local b = t:GetAttribute("ExplorerGUID")
	local E = b and (GetInfoDungeon(b))
	if E then
		return E:GetAttribute("FloorId")
	end
end
function GetHightFloor()
	local b = t:GetAttribute("ExplorerGUID")
	local E = b and (GetInfoDungeon(b))
	if E then
		return E.Parent.Parent:GetAttribute("CurrentExploredLevel")
	end
end
function IsPointInsideModel(b, E)
	if not b or not b:IsA("Model") then
		return false
	end
	local l, y = b:GetBoundingBox()
	local b, P = l:PointToObjectSpace(E), y * 0.5
	return math.abs(b.X) <= P.X and math.abs(b.Y) <= P.Y and math.abs(b.Z) <= P.Z
end
function DetectMobDungeon()
	local b = t.Character
	local E = b and (b:FindFirstChild("HumanoidRootPart"))
	if not E then
		return nil
	end
	b = GetHightFloor()
	if not b then
		return nil
	end
	local l = workspace.Map.Dungeon:FindFirstChild(tostring(b))
	if not l then
		return nil
	end
	local y, P = 1 / 0
	for _i31, H in ipairs(workspace.Enemies:GetChildren()) do
		if IsMobAlive(H) and H.Name ~= "Blank Buddy" then
			local Y = H:FindFirstChild("HumanoidRootPart")
			H:FindFirstChildOfClass("Humanoid")
			if IsPointInsideModel(l, Y.Position) then
				b = (Y.Position - E.Position).Magnitude
				if b < y then
					y, P = b, H
				end
			end
		end
	end
	return P
end
function DetectPropHitboxPlaceholder()
	local b = t.Character
	local E = b and (b:FindFirstChild("HumanoidRootPart"))
	if not E then
		return nil
	end
	b = GetHightFloor()
	if not b then
		return nil
	end
	local l = workspace.Map.Dungeon:FindFirstChild(tostring(b))
	if not l then
		return nil
	end
	local y, P = 1 / 0
	for _i32, H in ipairs(workspace.Enemies:GetChildren()) do
		if IsMobAlive(H) and H.Name == "PropHitboxPlaceholder" then
			b = H:FindFirstChild("HumanoidRootPart")
			H:FindFirstChildOfClass("Humanoid")
			if IsPointInsideModel(l, b.Position) then
				local Y = (b.Position - E.Position).Magnitude
				if Y < y then
					y, P = Y, H
				end
			end
		end
	end
	return P
end
ExplorerBuffs = require(game:GetService("ReplicatedStorage").DungeonShared.ExplorerBuffs)
function stripFont(b)
	return (b:gsub("<.->", ""))
end
DisplayNameToKey = {}
for b, E in pairs(ExplorerBuffs.ExplorerBuffs) do
	if E.DisplayName then
		DisplayNameToKey[stripFont(E.DisplayName)] = b
	end
end
CORE_BUFF_KEYS = {
	"Lifesteal",
	"AllCooldown",
	"AttackSpeedMultiplier",
	"FruitTAPCooldown",
	"Armor",
	"Sniper",
	"Overflow",
	"Gun",
	"Sword",
	"Melee",
	"Fruit",
	"Defense",
}
TableCardpriority = {}
for _i33, E in ipairs(CORE_BUFF_KEYS) do
	local b = ExplorerBuffs.ExplorerBuffs[E]
	if b and b.DisplayName then
		table.insert(TableCardpriority, stripFont(b.DisplayName))
	end
end
function BuildPriorityMap(b)
	local E = {}
	for _i34, y in ipairs(b) do
		local l = DisplayNameToKey[y]
		if l then
			E[l] = true
		end
	end
	return E
end
function IsSkillCooldown(b)
	if not b then
		return false
	end
	if b:find("Cooldown") then
		if b:find("ZCooldown") or (b:find("XCooldown")) or (b:find("CCooldown")) or (b:find("VCooldown")) then
			return true
		end
	end
	return false
end
DungeonSection.CreateDropdown(
	{
		Title = "Select Card Priority",
		List = TableCardpriority,
		Search = true,
		Priority = true,
		Default = Settings["Select Card Priority"] or {},
	},
	function(b)
		if typeof(b) ~= "table" then
			return
		end
		SaveSettings("Select Card Priority", table.clone(b))
	end
)
function AutoPickDungeonCard()
	local b, E, l, y = Settings["Select Card Priority"] or {}, {}, 1 / 0
	for _i35, Y in pairs(t.PlayerGui:GetChildren()) do
		local H, C, J =
			Y:FindFirstChild("DisplayName", true),
			Y:FindFirstChild("BuffDescription", true),
			Y:FindFirstChildWhichIsA("TextButton", true)
		if H and C and J and (H:IsA("TextLabel")) then
			local P = DisplayNameToKey[stripFont(H.Text)]
			if P then
				if not IsSkillCooldown(P) then
				for Y, H in ipairs(b) do
					if DisplayNameToKey[H] == P then
						if Y < l then
							l, y = Y, J
						end
						break
					end
				end
				table.insert(E, J)
				end
			end
		end
	end
	if y then
		print("AUTO PICK (PRIORITY INDEX):", l)
		for l, l in pairs(getconnections(y.Activated)) do
			l.Function()
		end
		return true
	end
	if #E > 0 then
		b = E[math.random(1, #E)]
		print("AUTO PICK (RANDOM)")
		for E, E in pairs(getconnections(b.Activated)) do
			E.Function()
		end
		return true
	end
	return false
end
DungeonSection.CreateToggle(
	{
		Title = "Auto Attack Dungeon",
		Desc = "Auto Attack Mob and go next Floor",
		Default = Settings["Auto Attack Dungeon"] or false,
	},
	function(b)
		SaveSettings("Auto Attack Dungeon", b)
		if not b then
			return
		end
		task.spawn(function()
			while Settings["Auto Attack Dungeon"] do
				task.wait()
				local b, b = pcall(function()
					if t.Character.Humanoid.Health <= 0 then
						return
					end
					local E, l = GetCurrentFloor(), GetHightFloor()
					if not E or not l then
						return
					end
					if E ~= l then
						getgenv().AutoDungeonNextFloor = true
						local y = l - 1
						local P = workspace.Map.Dungeon:FindFirstChild(tostring(y))
						if
							P
							and (P:FindFirstChild("ExitTeleporter"))
							and (P.ExitTeleporter:FindFirstChild("Root"))
							and (P.ExitTeleporter.Root:FindFirstChild("TouchInterest"))
						then
							if t:DistanceFromCharacter(P.ExitTeleporter.Root.Position) > 15 then
								task.wait(1)
								toTarget(P.ExitTeleporter.Root.CFrame * CFrame.new(0, 5, 0))
							else
								task.wait(3)
							end
						end
						return
					end
					if getgenv().AutoDungeonNextFloor then
						TweenManager.CancelCurrent()
						getgenv().AutoDungeonNextFloor = false
					end
					l, E = DetectMobDungeon(), DetectPropHitboxPlaceholder()
					if not l or not IsMobAlive(l) then
						return
					end
					if E then
						repeat
							task.wait()
							if not Settings["Auto Attack Dungeon"] then
								break
							end
							if not IsMobAlive(E) then
								break
							end
							if not GetCurrentFloor() or GetCurrentFloor() ~= GetHightFloor() then
								break
							end
							local y = Settings["Select Weapon Dungeon"] or "Melee"
							equiptool(NameWeapon(y))
							if y == "Gun" then
								if NameWeapon(y) == "Dragonstorm" then
									SpamGunDragonStorm(E.HumanoidRootPart)
								else
									ShootM1(E)
								end
							else
								ClickM1Dungeon(E)
							end
							sizepart(E)
							if y == "Blox Fruit" then
								toTarget(E.HumanoidRootPart.CFrame * CFrame.new(-7, 12, 0))
							else
								toTarget(E.HumanoidRootPart.CFrame * CFrame.new(10, 20, 0))
							end
						until t.Character.Humanoid.Health <= 0
					else
						repeat
							task.wait()
							if not Settings["Auto Attack Dungeon"] then
								break
							end
							if not IsMobAlive(l) then
								break
							end
							if not GetCurrentFloor() or GetCurrentFloor() ~= GetHightFloor() then
								break
							end
							local E = Settings["Select Weapon Dungeon"] or "Melee"
							equiptool(NameWeapon(E))
							if E == "Gun" then
								if NameWeapon(E) == "Dragonstorm" then
									SpamGunDragonStorm(l.HumanoidRootPart)
								else
									ShootM1(l)
								end
							else
								ClickM1Dungeon(l)
							end
							sizepart(l)
							if E == "Blox Fruit" then
								toTarget(l.HumanoidRootPart.CFrame * CFrame.new(-7, 12, 0))
							else
								toTarget(l.HumanoidRootPart.CFrame * CFrame.new(10, 20, 0))
							end
						until t.Character.Humanoid.Health <= 0 or (DetectPropHitboxPlaceholder())
					end
				end)
				if b then
					warn("[Auto Dungeon Error]:", b)
				end
			end
		end)
	end
)
DungeonSection.CreateToggle(
	{ Title = "Auto Pick Card Dungeon", Desc = nil, Default = Settings["Auto Pick Card Dungeon"] or false },
	function(b)
		SaveSettings("Auto Pick Card Dungeon", b)
		if not b then
			return
		end
		task.spawn(function()
			while Settings["Auto Pick Card Dungeon"] do
				task.wait()
				local b, b = pcall(function()
					AutoPickDungeonCard()
				end)
				if b then
					warn("[Auto Pick Card Dungeon Error]:", b)
				end
			end
		end)
	end
)
local b, E =
	{
		["Zone 1"] = CFrame.new(-21767.4765625, 0, 5815.41259765625),
		["Zone 2"] = CFrame.new(-26017.931640625, 0, 5657.8837890625),
		["Zone 3"] = CFrame.new(-29545.703125, 0, 6377.98974609375),
		["Zone 4"] = CFrame.new(-33609.7578125, 0, 7422.890625),
		["Zone 5"] = CFrame.new(-38480.42578125, 0, 10350.943359375),
		["Zone 6"] = CFrame.new(-32975.9921875, 0, 25963.7109375),
	},
	{ Melee = false, Sword = false, Gun = false, ["Blox Fruit"] = false }
SeaEventTab = Main.CreatePage({ Page_Name = "Sea Event", Page_Title = "Sea Event Tab" })
SettingSeaEventSection = SeaEventTab.CreateSection("Setting")
SettingSeaEventSection.CreateDropdown(
	{
		Title = "Select Zone",
		List = { "Zone 1", "Zone 2", "Zone 3", "Zone 4", "Zone 5", "Zone 6" },
		Search = true,
		Selected = false,
		Default = Settings["Select Zone"] or nil,
	},
	function(l)
		SaveSettings("Select Zone", l)
	end
)
SettingSeaEventSection.CreateDropdown(
	{
		Title = "Select Sea Events",
		List = PrepareMultiSelectList(
			{
				SeaBeast = false,
				Ship = false,
				Shark = false,
				Terrorshark = false,
				Piranha = false,
				["Only Farm Ship Brigade"] = false,
			},
			Settings["Select Sea Events"]
		),
		Search = true,
		Selected = true,
		Default = Settings["Select Sea Events"] or nil,
	},
	function(l, y)
		SaveSettings("Select Sea Events", l, y)
	end
)
SettingSeaEventSection.CreateDropdown(
	{
		Title = "Select Boat",
		List = { "Beast Hunter", "Guardian", "Lantern", "Seleigh", "Brigade", "GrandBrigade" },
		Search = true,
		Selected = false,
		Default = Settings["Select Boat"] or nil,
	},
	function(l)
		SaveSettings("Select Boat", l)
	end
)
SettingSeaEventSection.CreateDropdown(
	{
		Title = "Select Weapons Use Skill",
		List = PrepareMultiSelectList(E, Settings["Select Weapons Use Skill"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Weapons Use Skill"] or nil,
	},
	function(l, y)
		SaveSettings("Select Weapons Use Skill", l, y)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Use Dragonstorm For Sea Event",
		Desc = "Only Farm Boat and Fish and TerrorShark",
		Default = Settings["Use Dragonstorm For Sea Event"] or false,
	},
	function(l)
		SaveSettings("Use Dragonstorm For Sea Event", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Use Click M1 Skull Guitar For Sea Event",
		Desc = "Only Farm Boat and Seabeast",
		Default = Settings["Use Click M1 Skull Guitar For Sea Event"] or false,
	},
	function(l)
		SaveSettings("Use Click M1 Skull Guitar For Sea Event", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Auto Change Dragonstorm With Skull Guitar",
		Desc = "When Kill Boat and Fish and TerrorShark use Dragonstorm\10Kill Seabeast use Seabeast",
		Default = Settings["Auto Change Dragonstorm With Skull Guitar"] or false,
	},
	function(l)
		SaveSettings("Auto Change Dragonstorm With Skull Guitar", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Auto Change Dragonstorm When Kill Boat",
		Desc = nil,
		Default = Settings["Auto Change Dragonstorm When Kill Boat"] or false,
	},
	function(l)
		SaveSettings("Auto Change Dragonstorm When Kill Boat", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Use Click M1 Fruit For Sea Event",
		Desc = nil,
		Default = Settings["Use Click M1 Fruit For Sea Event"] or false,
	},
	function(l)
		SaveSettings("Use Click M1 Fruit For Sea Event", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Reset Character Buy Boat",
		Desc = "if u spawn in tiki it will reset for buy boat",
		Default = Settings["Reset Character Buy Boat"] or false,
	},
	function(l)
		SaveSettings("Reset Character Buy Boat", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{ Title = "Auto Dodge Skill Terrorshark", Desc = nil, Default = Settings["Auto Dodge Skill Terrorshark"] or false },
	function(l)
		SaveSettings("Auto Dodge Skill Terrorshark", l)
	end
)
local l = { "rbxassetid://8708221792", "rbxassetid://8708222556" }
game.workspace._WorldOrigin.ChildAdded:Connect(function(y)
	if
		(Settings["Auto Sea Event"] or Settings["Auto Shipwright"])
		and Settings["Auto Dodge Skill Terrorshark"]
		and getgenv().PathTerrorshark
	then
		if
			y:IsA("Part")
			and (y.Name == "SharkSplash" or y.Name == "ChargeUp")
			and (getgenv().PathTerrorshark.HumanoidRootPart.Position - y.Position).Magnitude < 20
		then
			getgenv().Doding = true
			getgenv().ReadyToDodge = true
			local P = tick()
			repeat
				wait(0.2)
			until not y or not y.Parent or tick() - P > 14
			if tick() - P < 1 then
				wait(2.5)
			end
			getgenv().Doding = false
			getgenv().ReadyToDodge = false
		end
	end
end)
getgenv().PosDodgeskill = 0
function AddAnimationSeabeastPlayed(y)
	getgenv().PathAnimationSeabit = y.Humanoid.AnimationPlayed:Connect(function(y)
		if table.find(l, tostring(y.Animation.AnimationId)) then
			getgenv().PosDodgeskill = 0
			if tostring(y.Animation.AnimationId) == "rbxassetid://8708222556" then
				task.wait(0.7)
			else
				task.wait(1.9)
			end
			local l = tick()
			getgenv().PosDodgeskill = 600
			repeat
				task.wait()
			until not y.IsPlaying or tick() - l >= 10
			getgenv().PosDodgeskill = 0
		end
	end)
end
SettingSeaEventSection.CreateToggle(
	{
		Title = "Auto Dodge Skill Seabeast",
		Desc = "Dodge Only Skill Kameha and waterbeam",
		Default = Settings["Auto Dodge Skill Seabeast"] or false,
	},
	function(l)
		if l then
			spawn(function()
				while Settings["Auto Dodge Skill Seabeast"] and (task.wait(0.15)) do
					pcall(function()
						if getgenv().PathSeaBeast then
							local y = getgenv().PathSeaBeast
							spawn(function()
								AddAnimationSeabeastPlayed(y)
							end)
							repeat
								wait(0.1)
							until not y
								or not y.Parent
								or getgenv().PathSeaBeast ~= y
								or not Settings["Auto Dodge Skill Seabeast"]
							if getgenv().PathAnimationSeabit then
								getgenv().PathAnimationSeabit:Disconnect()
							end
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Dodge Skill Seabeast", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Teleport Boat Other CFrame if Rough Sea",
		Desc = nil,
		Default = Settings["Teleport Boat Other CFrame if Rough Sea"] or false,
	},
	function(l)
		SaveSettings("Teleport Boat Other CFrame if Rough Sea", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{
		Title = "Tween Until Have Sea Event",
		Desc = "When there's a sea event, it will stop to fight, and after finishing the fight, it will continue tweening",
		Default = Settings["Tween Until Have Sea Event"] or false,
	},
	function(l)
		SaveSettings("Tween Until Have Sea Event", l)
	end
)
SettingSeaEventSection.CreateToggle(
	{ Title = "Will Back When over 10km", Desc = nil, Default = Settings["Will Back When over 10km"] or false },
	function(l)
		SaveSettings("Will Back When over 10km", l)
	end
)
local function l(y)
	local P = t and t.Character
	if not P then
		return
	end
	for Y, Y in ipairs(P:GetDescendants()) do
		if Y:IsA("BasePart") then
			Y.CanCollide = not y
		end
	end
end
local y, P, Y = setmetatable({}, { __mode = "k" }), 0, getgenv().BoatSpeed
if type(Y) ~= "table" then
	Y = { cap = 100, ceiling = 1 / 0, nextRaise = 0 }
	getgenv().BoatSpeed = Y
end
local H = 5
local function C()
	local J, F = pcall(function()
		return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	return J and F / 1000 or 0.1
end
function manageTween(J, F, q, c)
	if not J or not J:IsA("BasePart") or typeof(F) ~= "CFrame" then
		return
	end
	q, c = math.max(tonumber(Settings["Value Speed Tween Boat"]) or (tonumber(q)) or 350, 1), c or "TweenBoat"
	if not y[J] and (J.Position - F.Position).Magnitude <= H then
		return
	end
	local D = y[J]
	if D and D.TweenKey == c and D.PlaybackState == Enum.PlaybackState.Playing then
		D.Target = F
		D.Speed = q
		getgenv()[c] = D
		return D
	end
	if D then
		D:Cancel()
	end
	local D = getgenv()[c]
	if D then
		pcall(function()
			D:Cancel()
		end)
	end
	local D, r, n, u, W =
		{ PlaybackState = Enum.PlaybackState.Playing, Speed = q, Target = F, TweenKey = c },
		false,
		false,
		false,
		J.CFrame
	local function F(q)
		if u then
			return
		end
		u = true
		D.PlaybackState = q
		P = math.max(P - 1, 0)
		if y[J] == D then
			y[J] = nil
		end
		if getgenv()[c] == D then
			getgenv()[c] = nil
		end
		if P == 0 and not (type(ToggleNoclip) == "function" and ToggleNoclip() == true) then
			l(false)
			getgenv().noclip = false
		end
	end
	D.Play = function(q)
		if u then
			return
		end
		n = false
		q.PlaybackState = Enum.PlaybackState.Playing
	end
	D.Pause = function(q)
		if u then
			return
		end
		n = true
		q.PlaybackState = Enum.PlaybackState.Paused
	end
	D.Cancel = function(q)
		if u then
			return
		end
		r = true
		F(Enum.PlaybackState.Cancelled)
	end
	D.Destroy = function(q)
		q:Cancel()
	end
	y[J] = D
	getgenv()[c] = D
	P = P + ( 1)
	l(true)
	getgenv().noclip = true
	task.spawn(function()
		while not r and not u and J.Parent do
			local l = x.Heartbeat:Wait()
			if not n then
				local y = t.Character and (t.Character:FindFirstChildOfClass("Humanoid"))
				if not y or y.SeatPart ~= J then
					WarnOnce(
						"BoatNotSeated",
						"Chua ngoi tren ghe thuyen nen server khong nhan vi tri tween. Da dung tween."
					)
					F(Enum.PlaybackState.Cancelled)
					break
				end
				local y, P = math.min(D.Speed, Y.cap), D.Target
				local q, c = (P.Position - W.Position).Magnitude, y * l
				if (J.Position - W.Position).Magnitude > math.max(20, c * 3) then
					Y.ceiling = y * 0.9
					Y.cap = math.max(y * 0.7, 40)
					Y.nextRaise = tick() + math.max(C() * 4, 1)
					W = J.CFrame
					c, q = Y.cap * l, (P.Position - W.Position).Magnitude
				elseif q > c and Y.cap <= D.Speed and Y.cap < Y.ceiling and tick() >= Y.nextRaise then
					Y.cap = math.min(Y.cap * 1.08, Y.ceiling)
					Y.nextRaise = tick() + math.max(C() * 4, 1)
				end
				if q <= c or q <= H then
					W = P
					J.CFrame = P
					J.AssemblyLinearVelocity = Vector3.new(0.0, 0.0, 0.0)
					J.AssemblyAngularVelocity = Vector3.new(0.0, 0.0, 0.0)
					F(Enum.PlaybackState.Completed)
					break
				end
				W = W:Lerp(P, c / q)
				J.CFrame = W
				J.AssemblyLinearVelocity = Vector3.new(0.0, 0.0, 0.0)
				J.AssemblyAngularVelocity = Vector3.new(0.0, 0.0, 0.0)
			end
		end
		if not u then
			F(Enum.PlaybackState.Cancelled)
		end
	end)
	return D
end
local function l(y, P, Y)
	if not (y and (y:FindFirstChild("VehicleSeat"))) then
		return
	end
	return manageTween(y.VehicleSeat, P, Y or 350, "TweenBoat")
end
local function y()
	local P = getgenv().TweenBoat
	if P then
		pcall(function()
			P:Cancel()
		end)
	end
	getgenv().TweenBoat = nil
end
NumberSpinBoat = NumberSpinBoat or 1
if not CFrameSpinBoat then
	-- PLACEHOLDER: ban goc bi mat, dung 6 goc xoay 60 do quanh truc Y
	CFrameSpinBoat = {}
	for i = 0, 5 do
		CFrameSpinBoat[i + 1] = CFrame.Angles(0, math.rad(60 * i), 0)
	end
end
function SpinBoat()
	local P = checkboat()
	if
		getgenv().PathSpinBoat
		and P
		and not Settings["Auto Sea Event With Friend"]
		and game.PlaceId == getgenv().CheckPlaceId
		and not t.Character.Humanoid.Sit
	then
		RoughSeaSpin = Settings["Teleport Boat Other CFrame if Rough Sea"] and V or 0
		local Y, H =
			SelectedZoneCFrame() * CFrame.new(0, P.WorldPivot.Y, 0 + RoughSeaSpin) * CFrameSpinBoat[NumberSpinBoat],
			tick()
		local C = l(P, Y, 300)
		repeat
			task.wait()
		until tick() - H >= 3
			or not getgenv().PathSpinBoat
			or not Settings["Auto Sea Event"]
			or not C
			or C.PlaybackState == Enum.PlaybackState.Completed
		if NumberSpinBoat >= 6 then
			NumberSpinBoat = 1
		else
			NumberSpinBoat = NumberSpinBoat + ( 1)
		end
	end
end
function NoclipBoat(P)
	for Y, Y in ipairs(P:GetDescendants()) do
		if (Y:IsA("BasePart") or (Y:IsA("Part")) or (Y:IsA("MeshPart"))) and Y.CanCollide then
			Y.CanCollide = false
		end
	end
end
function TurnOffNoclipBoat(P)
	for Y, Y in ipairs(P:GetDescendants()) do
		if (Y:IsA("BasePart") or (Y:IsA("Part")) or (Y:IsA("MeshPart"))) and not Y.CanCollide then
			Y.CanCollide = true
		end
	end
end
function BuyBoatAndTeleBoat(P)
	local Y = checkboat()
	if Settings["Auto Sea Event With Friend"] and Settings["Auto Sea Event"] then
		toTarget(game:GetService("Players")[Settings["Select Friend"]].Character.HumanoidRootPart.CFrame)
		return
	end
	if not Settings["Auto Sea Event"] and not P then
		return
	end
	if not Y or Y and t:DistanceFromCharacter(Y.VehicleSeat.Position) >= 4000 then
		local H = CFrame.new(-13.488054275512695, 10.311711311340332, 2927.692)
		H = (function() if game.PlaceId == getgenv().CheckPlaceId
			then return (CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375))
			else return H end end)()
		if (H.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
			if
				(H.Position - t.Character.HumanoidRootPart.Position).Magnitude > 1000
				and game.PlaceId == getgenv().CheckPlaceId
			then
				if Settings["Reset Character Buy Boat"] then
					if not t:GetAttribute("CurrentLocation") or t:GetAttribute("CurrentLocation") ~= "Tiki Outpost" then
						if
							game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value == "Tiki"
							or game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value == "Tiki2"
						then
							t.Character.Humanoid.Health = 0
							return
						end
					end
				end
			end
			toTarget(H)
		else
			local H = Settings["Select Boat"]
			if not H then
				WarnOnce("SelectBoat", "Chon thuyen o Sea Event > Select Boat truoc da.")
				return
			end
			local C = H == "Brigade"
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer("BuyBoat", (function() if C or H == "GrandBrigade" then return "Pirate" .. H else return H end end)())
			task.wait(3)
		end
	else
		task.spawn(function()
			NoclipBoat(Y)
		end)
		if Settings["Tween Until Have Sea Event"] then
			local H = CFrame.new(-118834.515625, Y.WorldPivot.Y, 999920.0494155884)
			if not t.Character.Humanoid.Sit then
				toTarget(Y.VehicleSeat.CFrame)
			else
				l(Y, H, 350)
			end
		else
			local H, C = CFrame.new(654.3875732421875, Y.WorldPivot.Y, 6321.95947265625), DecectPartRoughSea()
			if C then
				task.wait(1)
				V = (function() if V == 0 then return 7000 else return 0 end end)()
				Instance.new("IntValue", C).Name = "Ignored"
				task.wait(0.5)
			end
			getgenv().RoughSea = Settings["Teleport Boat Other CFrame if Rough Sea"] and V or 0
			H = (function() if game.PlaceId == getgenv().CheckPlaceId
				then return SelectedZoneCFrame() * CFrame.new(0, Y.WorldPivot.Y, 0 + RoughSea)
				else return H end end)()
			if (Y.VehicleSeat.Position - H.Position).Magnitude > 200 then
				C = CFrame.new(H.Position.X, Y.WorldPivot.Y, H.Position.Z)
				if not t.Character.Humanoid.Sit then
					toTarget(Y.VehicleSeat.CFrame)
				else
					l(Y, C, 350)
				end
			else
				if Settings["Auto Repair Ur Ship"] then
					if t.PlayerGui.Main.BottomHUDList.ShipHealthBar.Visible then
						local C = string.gsub(
							game:GetService("Players").LocalPlayer.PlayerGui.Main.BottomHUDList.ShipHealthBar.TextLabel.Text,
							"Ship ",
							""
						)
						C = string.split(C, "/")
						if tonumber(C[1]) < tonumber(C[2]) then
							if t:DistanceFromCharacter(Y.PrimaryPart.Position) < 20 then
								if not t.Character.Humanoid.Sit then
									if t.Character:FindFirstChild("_RepairHammer") then
										if t.Character._RepairHammer:FindFirstChild("M1UP") then
											t.Character._RepairHammer.M1UP:Destroy()
										elseif not t.Character._RepairHammer:GetAttribute("Repairing") then
											t.Character._RepairHammer.M1Down:FireServer("Default")
											task.wait(0.5)
										end
									else
										game:GetService("ReplicatedStorage").Remotes.SubclassNetwork.UseSubclass
											:InvokeServer(unpack({ [1] = { Action = "RequestHammer" } }))
										task.wait(3)
									end
								else
									toTarget(Y.PrimaryPart.CFrame * CFrame.new(0, 15, 0))
								end
							else
								toTarget(Y.PrimaryPart.CFrame * CFrame.new(0, 15, 0))
							end
							return
						end
					end
				end
				if not P then
					if not t.Character.Humanoid.Sit then
						toTarget(Y.VehicleSeat.CFrame)
					end
					local P = CFrame.new(H.Position.X, Y.WorldPivot.Y, H.Position.Z)
					if DetectSeaEvents(true) then
						local H = tick()
						repeat
							task.wait()
							toTarget(P * CFrame.new(0, 2500, 0))
						until tick() - H >= 12
					elseif t.Character.Humanoid.Sit then
						l(Y, P, 350)
					end
				end
			end
		end
	end
end
function SafeMultiSelect(l)
	local P = Settings[l]
	if type(P) ~= "table" then
		P = {}
		Settings[l] = P
	end
	return P
end
function SelectedZoneCFrame()
	local l = Settings["Select Zone"]
	return l and b[l] or b["Zone 1"]
end
function WarnOnce(b, l)
	getgenv().__BFWarned = getgenv().__BFWarned or {}
	local P = getgenv().__BFWarned[b]
	if P and tick() - P < 15 then
		return
	end
	getgenv().__BFWarned[b] = tick()
	pcall(function()
		A.CreateNoti({ Title = "Cafe hub", Desc = l, ShowTime = 5 })
	end)
end
function DetectSeaEvents(b)
	local l = SafeMultiSelect("Select Sea Events")
	if b or l.SeaBeast then
		local P, Y, H = next, game:GetService("Workspace").SeaBeasts:GetChildren()
		for C, C in P, Y, H do
			if C.Name == "SeaBeast1" and (C:FindFirstChild("HumanoidRootPart")) and (C:FindFirstChild("HealthBBG")) then
				local P, Y = C.HealthBBG.Frame.TextLabel.Text:gsub("/%d+,%d+", ""), C.HealthBBG.Frame.TextLabel.Text
				if
					tonumber(
							(
								((function() if string.find(P, ",") then return (Y:gsub("%d+,%d+/", "")) else return (Y:gsub("%d+/", "")) end end)()):gsub(
									",",
									""
								)
							)
						)
						>= 90000
					and t:DistanceFromCharacter(C.HumanoidRootPart.Position) < 2000
				then
					return C
				end
			end
		end
	end
	if b or l.Terrorshark then
		local P = CheckNameBoss("Terrorshark")
		if P and t:DistanceFromCharacter(P.HumanoidRootPart.Position) < 2000 then
			return P
		end
	end
	if b or l.Ship then
		local P, Y, H = next, game:GetService("Workspace").Enemies:GetChildren()
		for C, C in P, Y, H do
			if
				C:FindFirstChild("Engine")
				and (C:FindFirstChild("Health"))
				and C.Health.Value > 0
				and t:DistanceFromCharacter(C.Engine.Position) < 2000
			then
				if l["Only Farm Ship Brigade"] then
					if table.find(X, C.Name) then
						return C
					end
				else
					return C
				end
			end
		end
	end
	if b or l.Shark then
		local X = DetectMob(_)
		if X and t:DistanceFromCharacter(X.HumanoidRootPart.Position) < 2000 then
			return X
		end
	end
	if b or l.Piranha then
		local b = DetectMob("Piranha")
		if b and t:DistanceFromCharacter(b.HumanoidRootPart.Position) < 2000 then
			return b
		end
	end
	return false
end
function UseSkillGun()
	local b = NameWeapon("Gun", true) or false
	if b and not game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills:FindFirstChild(b.Name) then
		equiptool(b.Name)
		return
	end
	local X = (function() if b and (CheckCDSkillTransformation(b, Settings["Select Skills " .. b.ToolTip]))
		then return (CheckCDSkillTransformation(b, Settings["Select Skills " .. b.ToolTip]))
		else return nil end end)()
	if X then
		b = X.Parent.Name
		equiptool(b)
		if t.Character:FindFirstChild(b) then
			task.wait(0.2)
			game:GetService("VirtualInputManager"):SendKeyEvent(true, X.Name, false, game)
			if Settings["Use skill fast dont hold"] then
				task.wait(0.05)
			else
				task.wait(HoldDelay(X.Name, b))
			end
			game:GetService("VirtualInputManager"):SendKeyEvent(false, X.Name, false, game)
		end
	end
end
function AutoUseSkillSeabeast(b)
	b = SafeMultiSelect("Select Weapons Use Skill")
	local X, l, _, P, Y =
		b.Melee and (NameWeapon("Melee", true)) or false,
		b.Sword and (NameWeapon("Sword", true)) or false,
		b["Blox Fruit"] and (NameWeapon("Blox Fruit", true)) or false,
		b.Gun and (NameWeapon("Gun", true)) or false,
		game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills
	if X and not Y:FindFirstChild(X.Name) then
		equiptool(X.Name)
		return
	end
	if l and not Y:FindFirstChild(l.Name) then
		equiptool(l.Name)
		return
	end
	if _ and not Y:FindFirstChild(_.Name) then
		equiptool(_.Name)
		return
	end
	if P and not Y:FindFirstChild(P.Name) then
		equiptool(P.Name)
		return
	end
	Y = (function() if X and (CheckCDSkillTransformation(X, Settings["Select Skills " .. X.ToolTip]))
		then return (CheckCDSkillTransformation(X, Settings["Select Skills " .. X.ToolTip]))
		else return (function() if l and (CheckCDSkillTransformation(l, Settings["Select Skills " .. l.ToolTip]))
			then return (CheckCDSkillTransformation(l, Settings["Select Skills " .. l.ToolTip]))
			else return (function() if P and (CheckCDSkillTransformation(P, Settings["Select Skills " .. P.ToolTip]))
				then return (CheckCDSkillTransformation(P, Settings["Select Skills " .. P.ToolTip]))
				else return (function() if _ and (CheckCDSkillTransformation(_, Settings["Select Skills " .. _.ToolTip]))
					then return (CheckCDSkillTransformation(_, Settings["Select Skills " .. _.ToolTip]))
					else return nil end end)() end end)() end end)() end end)()
	if Y then
		X = Y.Parent.Name
		equiptool(X)
		if t.Character:FindFirstChild(X) then
			game:GetService("VirtualInputManager"):SendKeyEvent(true, Y.Name, false, game)
			if Settings["Use skill fast dont hold"] then
				task.wait(0.05)
			else
				task.wait(HoldDelay(Y.Name, X))
			end
			game:GetService("VirtualInputManager"):SendKeyEvent(false, Y.Name, false, game)
		end
	end
end
function UseSkillonlyFruit()
	local b = NameWeapon("Blox Fruit", true)
	if b and not game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills:FindFirstChild(b.Name) then
		equiptool(b.Name)
		return
	end
	local X = (function() if b and (CheckCDSkillTransformation(b, Settings["Select Skills " .. b.ToolTip]))
		then return (CheckCDSkillTransformation(b, Settings["Select Skills " .. b.ToolTip]))
		else return nil end end)()
	if X then
		b = X.Parent.Name
		equiptool(b)
		if t.Character:FindFirstChild(b) then
			game:GetService("VirtualInputManager"):SendKeyEvent(true, X.Name, false, game)
			if Settings["Use skill fast dont hold"] then
				task.wait(0.05)
			else
				task.wait(HoldDelay(X.Name, b))
			end
			game:GetService("VirtualInputManager"):SendKeyEvent(false, X.Name, false, game)
		end
	end
end
function AutoSeabeast()
	if not StackFarmOther then
		return
	end
	local b = false
	for X, l in next, SafeMultiSelect("Select Sea Events"), nil do
		if l and X ~= "Only Farm Ship Brigade" then
			b = true
			break
		end
	end
	if not b then
		WarnOnce("NoSeaEvent", "Chua chon su kien nao o Sea Event > Select Sea Events.")
		return
	end
	b = DetectSeaEvents()
	if not b then
		getgenv().PathSeaBeast = false
		getgenv().PathTerrorshark = false
		getgenv().PathSpinBoat = false
		BuyBoatAndTeleBoat()
	else
		y()
		if b.Name == "Terrorshark" then
			getgenv().PathTerrorshark = b
		end
		getgenv().PathSpinBoat = b
		repeat
			task.wait()
			TeleportSeaEvents(b)
			if b:FindFirstChildWhichIsA("Humanoid") then
				if Settings["Use Dragonstorm For Sea Event"] then
					if Settings["Auto Change Dragonstorm With Skull Guitar"] then
						if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Dragonstorm" then
							game:GetService("ReplicatedStorage").Remotes.CommF_
								:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Dragonstorm" }))
						end
					end
					equiptool(NameWeapon("Gun"))
					SpamGunDragonStorm(b.HumanoidRootPart)
					if t:DistanceFromCharacter(b.HumanoidRootPart.Position) < 400 then
						UseSkillGun()
					end
				elseif Settings["Use Click M1 Fruit For Sea Event"] then
					equiptool(NameWeapon("Blox Fruit"))
					local X = NameWeapon("Blox Fruit")
					if t.Character:FindFirstChild(X) and (t.Character[X]:FindFirstChild("LeftClickRemote")) then
						getgenv().UseFruitM1(b)
					end
				else
					UsedualFlock()
					ClickM1(b, true)
				end
			else
				local X = b:FindFirstChild("HumanoidRootPart") or (b:FindFirstChild("Engine"))
				if X then
					if b.Name == "SeaBeast1" then
						getgenv().PathSeaBeast = b
						getgenv().AimPos = CFrame.new(X.Position.X, 40, X.Position.Z)
					else
						getgenv().AimPos = CFrame.new(
							t.Character.HumanoidRootPart.Position.X,
							-58,
							t.Character.HumanoidRootPart.Position.Z
						)
					end
					if Settings["Use Dragonstorm For Sea Event"] and b.Name ~= "SeaBeast1" then
						if Settings["Auto Change Dragonstorm With Skull Guitar"] then
							if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Dragonstorm" then
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Dragonstorm" }))
							end
						end
						equiptool(NameWeapon("Gun"))
						SpamGunDragonStorm(X)
						if t:DistanceFromCharacter(X.Position) < 400 then
							UseSkillGun()
						end
					elseif Settings["Use Click M1 Skull Guitar For Sea Event"] then
						if Settings["Auto Change Dragonstorm With Skull Guitar"] then
							if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Skull Guitar" then
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Skull Guitar" }))
							end
						end
						equiptool(NameWeapon("Gun"))
						SpamGunSkullGuitar(X)
						if t:DistanceFromCharacter(X.Position) < 400 then
							UseSkillGun()
						end
					elseif
						Settings["Auto Change Dragonstorm When Kill Boat"]
						and (b:FindFirstChild("Health"))
						and b.Health.Value > 0
						and (b:FindFirstChild("Engine"))
					then
						if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Dragonstorm" then
							game:GetService("ReplicatedStorage").Remotes.CommF_
								:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Dragonstorm" }))
						end
						equiptool(NameWeapon("Gun"))
						SpamGunDragonStorm(X)
						if t:DistanceFromCharacter(X.Position) < 400 then
							UseSkillGun()
						end
					elseif Settings["Use Click M1 Fruit For Sea Event"] then
						equiptool(NameWeapon("Blox Fruit"))
						local l = NameWeapon("Blox Fruit")
						if t.Character:FindFirstChild(l) and (t.Character[l]:FindFirstChild("LeftClickRemote")) then
							if b.Name == "SeaBeast1" then
								getgenv().UseFruitM1(b)
							else
								getgenv().UseFruitM1Boat(X.CFrame * CFrame.new(0, -35, 0))
							end
						end
					elseif t:DistanceFromCharacter(X.Position) < 400 then
						AutoUseSkillSeabeast()
					end
				end
			end
		until not b
			or not b.Parent
			or not Settings["Auto Sea Event"]
			or b:FindFirstChild("Health") and b.Health.Value == 0
			or b:FindFirstChildWhichIsA("Humanoid") and b.Humanoid.Health == 0
			or not StackFarmOther
	end
end
FarmingSeaEventSection = SeaEventTab.CreateSection("Farming")
local b = FarmingSeaEventSection.CreateDropdown(
	{
		Title = "Select Friend",
		List = DetectNamePlayer(),
		Search = true,
		Selected = false,
		Default = Settings["Select Friend"] or nil,
	},
	function(X)
		SaveSettings("Select Friend", X)
	end
)
FarmingSeaEventSection.CreateButton({ Title = "Refresh Player" }, function()
	b:GetNewList(DetectNamePlayer())
end)
FarmingSeaEventSection.CreateToggle(
	{ Title = "Auto Sea Event With Friend", Desc = nil, Default = Settings["Auto Sea Event With Friend"] or false },
	function(b)
		SaveSettings("Auto Sea Event With Friend", b)
	end
)
local b, X, l = 0, 0, false
spawn(function()
	repeat
		wait()
	until game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main")
		and (game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main"):FindFirstChild("DmgCounter"))
	game:GetService("Players").LocalPlayer.PlayerGui.Main.DmgCounter.Text
		:GetPropertyChangedSignal("Text")
		:Connect(function()
			if tonumber(game:GetService("Players").LocalPlayer.PlayerGui.Main.DmgCounter.Text.Text) == 0 then
				b, X, l = 0, 0, false
			else
				l = true
				b = tonumber(game:GetService("Players").LocalPlayer.PlayerGui.Main.DmgCounter.Text.Text) - X
			end
		end)
end)
FarmingSeaEventSection.CreateToggle(
	{ Title = "Auto Repair Ur Ship", Desc = nil, Default = Settings["Auto Repair Ur Ship"] or false },
	function(_)
		SaveSettings("Auto Repair Ur Ship", _)
	end
)
FarmingSeaEventSection.CreateToggle(
	{ Title = "Auto Sea Event", Desc = nil, Default = Settings["Auto Sea Event"] or false },
	function(_)
		if _ then
			getgenv().StopBoatSeaEvent = true
			spawn(function()
				while Settings["Auto Sea Event"] and (task.wait()) do
					local P, Y = pcall(function()
						AutoSeabeast()
					end)
					if not P and Y then
						print(Y)
					end
				end
			end)
		elseif getgenv().StopBoatSeaEvent then
			y()
			getgenv().StopBoatSeaEvent = false
		end
		SaveSettings("Auto Sea Event", _)
	end
)
local _
if game.PlaceId == getgenv().CheckPlaceId then
	_ = require(game:GetService("ReplicatedStorage").DangerDistance)
end
function DistanceFindLeviathan()
	local y = Z:GetNearestNPC(game.Players.LocalPlayer.Character.HumanoidRootPart.Position, 2600)[1]
	return (
		math.floor((Z:GetDistance(y) - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).magnitude / 10)
	)
end
ToggleFindMirage = FarmingSeaEventSection.CreateToggle(
	{ Title = "Auto Find Mirage", Desc = nil, Default = Settings["Auto Find Mirage"] or false },
	function(y)
		spawn(function()
			while Settings["Auto Find Mirage"] and (wait(0.1)) do
				pcall(function()
					if not game:GetService("Workspace").Map:FindFirstChild("MysticIsland") then
						getgenv().RespawnMirage = true
						local P = checkboat()
						if not P or P and t:DistanceFromCharacter(P.VehicleSeat.Position) >= 4000 then
							local Y = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
							if (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
								if (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude > 1000 then
									if game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value == "Tiki" then
										t.Character.Humanoid.Health = 0
										return
									end
								end
								toTarget(Y)
							else
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer("BuyBoat", "PirateBrigade")
								wait(3)
							end
						elseif t.Character.Humanoid.Sit then
							local Y, H, Z =
								CFrame.new(-118834.515625, 160, -78.9505844116211) * CFrame.new(0, 0, 99999999),
								CFrame.new(-32975.9921875, 160, 25963.7109375),
								(function() if Settings["Will Back When over 10km"]
									then return (function() if DistanceFindLeviathan() >= 12000
										then return true
										else return (function() if DistanceFindLeviathan() <= 4800 then return false else return false end end)() end end)()
									else return false end end)()
							repeat
								task.wait(0.5)
								NoclipBoat(P)
								if Settings["Will Back When over 10km"] then
									Z = (function() if DistanceFindLeviathan() >= 10000
										then return true
										else return (function() if DistanceFindLeviathan() <= 4800 then return false else return Z end end)() end end)()
									if Z then
										manageTween(P.VehicleSeat, H, 350, "TweenBoatBack")
									end
								end
								if not Z or not Settings["Will Back When over 10km"] then
									manageTween(P.VehicleSeat, Y, 350, "TweenBoat")
								end
							until not Settings["Auto Find Mirage"]
								or not t.Character.Humanoid.Sit
								or (game:GetService("Workspace").Map:FindFirstChild("MysticIsland"))
							if getgenv().TweenBoat then
								getgenv().TweenBoat:Pause()
								getgenv().TweenBoat:Cancel()
							end
							if getgenv().TweenBoatBack then
								getgenv().TweenBoatBack:Pause()
								getgenv().TweenBoatBack:Cancel()
							end
						else
							if getgenv().TweenBoat then
								getgenv().TweenBoat:Pause()
								getgenv().TweenBoat:Cancel()
							end
							if getgenv().TweenBoatBack then
								getgenv().TweenBoatBack:Pause()
								getgenv().TweenBoatBack:Cancel()
							end
							toTarget(P.VehicleSeat.CFrame)
						end
					else
						if getgenv().RespawnMirage and Settings["Webhook Find Mirage"] then
							getgenv().RespawnMirage = false
							WebhookFindMirage()
						end
						if getgenv().TweenBoat then
							getgenv().TweenBoat:Pause()
							getgenv().TweenBoat:Cancel()
						end
						A.CreateNoti({ Title = "Cafe hub", Desc = "Mirage Island Spawned", ShowTime = 5 })
						ToggleFindMirage:SetStage(false)
						wait(5)
					end
				end)
			end
		end)
		SaveSettings("Auto Find Mirage", y)
	end
)
KitsuneEventSection = SeaEventTab.CreateSection("Kitsune Event")
KitsuneEventSection.CreateToggle(
	{ Title = "Teleport To Kitsune Island", Desc = nil, Default = Settings["Teleport To Kitsune Island"] or false },
	function(y)
		SaveSettings("Teleport To Kitsune Island", y)
	end
)
KitsuneEventSection.CreateToggle(
	{
		Title = "Hop Server [ Next Night or Near Full Moon > 2m ]",
		Desc = nil,
		Default = Settings["Hop Server Kitsune Island"] or false,
	},
	function(y)
		SaveSettings("Hop Server Kitsune Island", y)
	end
)
KitsuneEventSection.CreateToggle(
	{ Title = "Auto Spawn Kitsune Island", Desc = nil, Default = Settings["Auto Spawn Kitsune Island"] or false },
	function(y)
		if y then
			A.CreateNoti({
				Title = "Cafe hub",
				Desc = "Turn On after Status Full Moon|( Will Full Moon In >= 0 Minutes )",
				ShowTime = 5,
			})
		end
		SaveSettings("Auto Spawn Kitsune Island", y)
	end
)
KitsuneEventSection.CreateToggle(
	{ Title = "Auto Summon Soul Ember", Desc = nil, Default = Settings["Auto Summon Soul Ember"] or false },
	function(y)
		SaveSettings("Auto Summon Soul Ember", y)
	end
)
KitsuneEventSection.CreateToggle(
	{ Title = "Auto Collect Soul Ember", Desc = nil, Default = Settings["Auto Collect Soul Ember"] or false },
	function(y)
		SaveSettings("Auto Collect Soul Ember", y)
	end
)
KitsuneEventSection.CreateSlider(
	{ Title = "Values Azure Ember", Min = 0, Max = 25, Default = Settings["Values Azure Ember"] or 10, Precise = true },
	function(y)
		SaveSettings("Values Azure Ember", y)
	end
)
KitsuneEventSection.CreateToggle(
	{ Title = "Auto Trade Azure Ember", Desc = nil, Default = Settings["Auto Trade Azure Ember"] or false },
	function(y)
		SaveSettings("Auto Trade Azure Ember", y)
	end
)
function DetectIslandKitsune()
	if
		game.workspace.Map:FindFirstChild("KitsuneIsland")
		and workspace.Map.KitsuneIsland.ShrineDialogPart.ProximityPrompt.Enabled
	then
		return true
	end
end
function AutoSpawnKitsune()
	local y, P = game.Lighting.ClockTime, checkboat()
	if Settings["Hop Server Kitsune Island"] then
		local Y = CheckMoon()
		if
			not (
				Y == "Full Moon" and math.floor(18 - y) <= 5 and math.floor(18 - y) >= 0
				or Y == "Next Night"
				or Y == "Full Moon" and y <= 5 and math.floor(5 - y) >= 11
			)
		then
			HopServer()
			return
		end
	end
	if not P then
		local Y = CFrame.new(-13.488054275512695, 10.311711311340332, 2927.692)
		Y = (function() if game.PlaceId == getgenv().CheckPlaceId
			then return (CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375))
			else return Y end end)()
		if (Y.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
			toTarget(Y)
		else
			local Y = Settings["Select Boat"]
			if not Y then
				WarnOnce("SelectBoat", "Chon thuyen o Sea Event > Select Boat truoc da.")
				return
			end
			local H = Y == "Brigade"
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer("BuyBoat", (function() if H or Y == "GrandBrigade" then return "Pirate" .. Y else return Y end end)())
			task.wait(3)
		end
		return
	end
	NoclipBoat(P)
	local Y = P.WorldPivot.Y
	local H = CFrame.new(-32975.9921875, Y, 25963.7109375) * CFrame.new(0, 0, 1000)
	if CheckMoon() == "Full Moon" and math.floor(18 - y) <= 0 then
		if (P.VehicleSeat.Position - H.Position).Magnitude > 200 then
			if not t.Character.Humanoid.Sit then
				toTarget(P.VehicleSeat.CFrame)
			else
				manageTween(P.VehicleSeat, H, 350, "TweenBoat")
			end
		elseif not t.Character.Humanoid.Sit then
			toTarget(P.VehicleSeat.CFrame)
		end
	else
		if (P.VehicleSeat.Position - H.Position).Magnitude > 200 then
			manageTween(P.VehicleSeat, H, 350, "TweenBoat")
		end
		toTarget(H * CFrame.new(0, 2000, 0))
	end
end
function DetectSoulEmber()
	local y, P, Y = next, game.Workspace:GetChildren()
	for H, H in y, P, Y do
		if H.Name == "EmberTemplate" and (H:FindFirstChild("Part")) then
			return H
		end
	end
end
function CollectSoulEmber()
	local y = DetectSoulEmber()
	if y then
		if t:DistanceFromCharacter(y.Part.Position) > 100 then
			toTarget(y.Part.CFrame)
		else
			t.Character.HumanoidRootPart.CFrame = y.Part.CFrame
		end
	else
		toTarget(game.workspace._WorldOrigin.Locations["Kitsune Island"].CFrame)
	end
end
function AutoSummonAzureEmber()
	if
		not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
		and (DetectIslandKitsune())
	then
		if t:DistanceFromCharacter(game.Workspace.Map.KitsuneIsland.ShrineInactive.WorldPivot.Position) >= 10 then
			toTarget(game.Workspace.Map.KitsuneIsland.ShrineInactive.WorldPivot)
		else
			game:GetService("ReplicatedStorage").Modules.Net:FindFirstChild("RE/TouchKitsuneStatue"):FireServer()
			wait(5)
		end
	end
end
function TradeAzureEmber()
	if
		CheckCountItem("Azure Ember", tonumber(Settings["Values Azure Ember"]))
		and game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
	then
		game:GetService("ReplicatedStorage").Modules.Net:FindFirstChild("RF/KitsuneStatuePray"):InvokeServer()
		wait(5)
	end
end
spawn(function()
	repeat
		wait(0.15)
	until Settings["Teleport To Kitsune Island"]
		or Settings["Auto Spawn Kitsune Island"]
		or Settings["Auto Collect Soul Ember"]
		or Settings["Auto Trade Azure Ember"]
	while task.wait(0.1) do
		pcall(function()
			if Settings["Teleport To Kitsune Island"] then
				if game.workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island") then
					toTarget(game.workspace._WorldOrigin.Locations["Kitsune Island"].CFrame)
				end
			end
			if Settings["Auto Spawn Kitsune Island"] then
				pcall(function()
					if not DetectIslandKitsune() then
						AutoSpawnKitsune()
					end
				end)
			end
			if Settings["Auto Collect Soul Ember"] then
				if game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
					CollectSoulEmber()
				end
			end
			if Settings["Auto Summon Soul Ember"] then
				AutoSummonAzureEmber()
			end
			if Settings["Auto Trade Azure Ember"] then
				TradeAzureEmber()
			end
		end)
	end
end)
LeviathanEventSection = SeaEventTab.CreateSection("Leviathan Event")
LeviathanEventSection.CreateButton({ Title = "Buy Spy" }, function()
	local y = require(game.ReplicatedStorage.DialoguesList).Spy
	require(game.ReplicatedStorage.DialogueController):Start(y)
end)
LeviathanEventSection.CreateButton({ Title = "Teleport your boat to current Position" }, function()
	checkboat().VehicleSeat.CFrame = t.Character.HumanoidRootPart.CFrame
end)
LeviathanEventSection.CreateToggle(
	{ Title = "Auto Buy Spy", Desc = nil, Default = Settings["Auto Buy Spy"] or false },
	function(y)
		if y then
			spawn(function()
				while Settings["Auto Buy Spy"] and (task.wait(5)) do
					pcall(function()
						if StatusCheckLeviathan() == "Buy Find leviathan" then
							game.ReplicatedStorage.Remotes.CommF_:InvokeServer("InfoLeviathan", "1")
							game.ReplicatedStorage.Remotes.CommF_:InvokeServer("InfoLeviathan", "2")
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Buy Spy", y)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Auto Buy Boat Beast Hunter", Desc = nil, Default = Settings["Auto Buy Boat Beast Hunter"] or false },
	function(y)
		SaveSettings("Auto Buy Boat Beast Hunter", y)
	end
)
function checkboatFind()
	local y, P, Y = next, game:GetService("Workspace").Boats:GetChildren()
	for H, H in y, P, Y do
		if H:IsA("Model") then
			if
				H:FindFirstChild("Owner")
				and t:DistanceFromCharacter(H.VehicleSeat.Position) < 10
				and t.Character.Humanoid.SeatPart
				and t.Character.Humanoid.SeatPart.Name == "VehicleSeat"
				and H.Humanoid.Value > 0
			then
				return H
			end
		end
	end
end
g, s, a, I = {}, next, game:GetService("ReplicatedStorage").RockGenerator.Rocks:GetChildren()
for y, y in s, a, I do
	table.insert(g, y.Name)
end
function DetectRockNear(s)
	local g, I = s.VehicleSeat.Position, s:GetAttribute("Size")
	s = workspace:FindPartsInRegion3(Region3.new(g - I / 2, g + I / 2), nil, 1 / 0)
	if #s > 0 then
		for g, g in pairs(s) do
			return true
		end
	end
end
local function s(g, I)
	return I - g
end
function DetectSeaEventDodge(g)
	if g then
		local I, y, P = next, game:GetService("Workspace").SeaBeasts:GetChildren()
		for Y, Y in I, y, P do
			if Y.Name == "SeaBeast1" and (Y:FindFirstChild("HumanoidRootPart")) and (Y:FindFirstChild("HealthBBG")) then
				local I, y = Y.HealthBBG.Frame.TextLabel.Text:gsub("/%d+,%d+", ""), Y.HealthBBG.Frame.TextLabel.Text
				if
					tonumber(
							(
								((function() if string.find(I, ",") then return (y:gsub("%d+,%d+/", "")) else return (y:gsub("%d+/", "")) end end)()):gsub(
									",",
									""
								)
							)
						)
						>= 90000
					and t:DistanceFromCharacter(Y.HumanoidRootPart.Position) < 2000
				then
					return Y
				end
			end
		end
	end
	if g then
		local I = CheckNameBoss("Terrorshark")
		if I and t:DistanceFromCharacter(I.HumanoidRootPart.Position) < 2000 then
			return I
		end
	end
	if g then
		local g, I, y = next, game:GetService("Workspace").Enemies:GetChildren()
		for P, P in g, I, y do
			if
				P:FindFirstChild("Engine")
				and (P:FindFirstChild("Health"))
				and P.Health.Value > 0
				and t:DistanceFromCharacter(P.Engine.Position) < 2000
			then
				return P
			end
		end
	end
	return false
end
function AutoFindLeviathan()
	if Settings["Auto Destroy IDK"] and getgenv().DesIdk then
		getgenv().DesIdk2 = true
		return
	end
	if Settings["Auto Destroy IDK"] and getgenv().DesIdk2 then
		toTarget(getgenv().OldBoat.VehicleSeat.CFrame)
		if t.Character.Humanoid.Sit then
			getgenv().DesIdk2 = false
		end
		return
	end
	local g = checkboatFind()
	if not game.workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
		getgenv().RespawnLeviathan = true
		local I = checkboat()
		if not I and Settings["Auto Buy Boat Beast Hunter"] then
			local y = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
			if (y.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
				if (y.Position - t.Character.HumanoidRootPart.Position).Magnitude > 1000 then
					if game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value == "Tiki" then
						t.Character.Humanoid.Health = 0
						return
					end
				end
				toTarget(y)
			else
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "Beast Hunter")
				wait(3)
			end
		elseif g then
			getgenv().noclip = false
			local y, P, Y, H, Z =
				CFrame.new(-118834.515625, 160, -78.9505844116211) * CFrame.new(0, 0, 99999999),
				CFrame.new(-32975.9921875, 160, 25963.7109375),
				(function() if Settings["Will Back When over 10km"]
					then return (function() if DistanceFindLeviathan() >= 12000
						then return true
						else return (function() if DistanceFindLeviathan() <= 4800 then return false else return false end end)() end end)()
					else return false end end)(),
				g.VehicleSeat.Position.Y,
				g.VehicleSeat.BodyVelocity.MaxForce
			wait(0.5)
			local C = false
			g.VehicleSeat.BodyVelocity.MaxForce = Vector3.new(1 / 0, 1 / 0, 1 / 0)
			local J = s(g.VehicleSeat.Position.Y, 1000)
			if not t.PlayerGui.Main.Compass.Frame.DangerLevel.Visible then
				wait(0.2)
				g.VehicleSeat.CFrame = g.VehicleSeat.CFrame * CFrame.new(0, J, 0)
				wait(1)
				C = true
			else
				wait(0.2)
				g.VehicleSeat.CFrame = g.VehicleSeat.CFrame * CFrame.new(0, s(g.VehicleSeat.Position.Y, 160), 0)
				wait(1)
			end
			J = false
			repeat
				task.wait(0.5)
				NoclipBoat(g)
				if t.Character:FindFirstChild("HumanoidRootPart") and (t.Character:FindFirstChild("Humanoid")) then
					local F, q, c = next, t.Character:GetDescendants()
					for D, D in F, q, c do
						if (D:IsA("MeshPart") or (D:IsA("Part"))) and D.CanCollide then
							D.CanCollide = false
						end
					end
				end
				if
					C
					and (
						t.PlayerGui.Main.Compass.Frame.DangerLevel.Visible
							and t.PlayerGui.Main.Compass.Frame.DangerText.Visible
							and tonumber(
								game:GetService("Players").LocalPlayer.PlayerGui.Main.Compass.Frame.DangerLevel.TextLabel.Text
							) >= 1
						or _(t.Character.HumanoidRootPart.CFrame) >= 4000
					)
				then
					getgenv().TweenBoat:Pause()
					getgenv().TweenBoat:Cancel()
					wait(0.5)
					g.VehicleSeat.CFrame = g.VehicleSeat.CFrame * CFrame.new(0, s(g.VehicleSeat.Position.Y, 160), 0)
					wait(0.5)
					C = false
				end
				if not C and g.VehicleSeat.Position.Y < 150 then
					if getgenv().TweenBoat then
						getgenv().TweenBoat:Pause()
						getgenv().TweenBoat:Cancel()
					end
					if getgenv().TweenBoatBack then
						getgenv().TweenBoatBack:Pause()
						getgenv().TweenBoatBack:Cancel()
					end
					wait(0.5)
					g.VehicleSeat.CFrame = g.VehicleSeat.CFrame * CFrame.new(0, s(g.VehicleSeat.Position.Y, 160), 0)
				end
				if not J and (DetectSeaEventDodge(true)) and g.VehicleSeat.Position.Y < 500 then
					y, P =
						CFrame.new(-118834.515625, 500, -78.9505844116211) * CFrame.new(0, 0, 99999999),
						CFrame.new(-32975.9921875, 500, 25963.7109375)
					if getgenv().TweenBoat then
						getgenv().TweenBoat:Pause()
						getgenv().TweenBoat:Cancel()
					end
					if getgenv().TweenBoatBack then
						getgenv().TweenBoatBack:Pause()
						getgenv().TweenBoatBack:Cancel()
					end
					wait(0.5)
					g.VehicleSeat.CFrame = g.VehicleSeat.CFrame * CFrame.new(0, s(g.VehicleSeat.Position.Y, 500), 0)
					wait(0.5)
					J = true
				elseif J and not DetectSeaEventDodge(true) then
					y, P =
						CFrame.new(-118834.515625, 160, -78.9505844116211) * CFrame.new(0, 0, 99999999),
						CFrame.new(-32975.9921875, 160, 25963.7109375)
					if getgenv().TweenBoat then
						getgenv().TweenBoat:Pause()
						getgenv().TweenBoat:Cancel()
					end
					if getgenv().TweenBoatBack then
						getgenv().TweenBoatBack:Pause()
						getgenv().TweenBoatBack:Cancel()
					end
					wait(0.5)
					g.VehicleSeat.CFrame = g.VehicleSeat.CFrame * CFrame.new(0, s(g.VehicleSeat.Position.Y, 160), 0)
					wait(0.5)
					J = false
				end
				if Settings["Will Back When over 10km"] then
					Y = (function() if DistanceFindLeviathan() >= 10000
						then return true
						else return (function() if DistanceFindLeviathan() <= 4800 then return false else return Y end end)() end end)()
					if Y then
						manageTween(g.VehicleSeat, P, 350, "TweenBoatBack")
					end
				end
				if not Y or not Settings["Will Back When over 10km"] then
					manageTween(g.VehicleSeat, y, 350, "TweenBoat")
				end
			until not Settings["Auto Find Leviathan"]
				or not t.Character.Humanoid.Sit
				or (game.workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension"))
				or Settings["Auto Destroy IDK"] and getgenv().DesIdk
			g.VehicleSeat.BodyVelocity.MaxForce = Z
			getgenv().OldBoat = g
			if getgenv().TweenBoat then
				getgenv().TweenBoat:Pause()
				getgenv().TweenBoat:Cancel()
			end
			if getgenv().TweenBoatBack then
				getgenv().TweenBoatBack:Pause()
				getgenv().TweenBoatBack:Cancel()
			end
			g.VehicleSeat.CFrame = CFrame.new(g.VehicleSeat.Position.X, H, g.VehicleSeat.Position.Z)
		elseif I and Settings["Auto Buy Boat Beast Hunter"] then
			if not t.Character.Humanoid.Sit then
				toTarget(I.VehicleSeat.CFrame)
			end
		end
	else
		if getgenv().TweenBoat then
			getgenv().TweenBoat:Pause()
			getgenv().TweenBoat:Cancel()
		end
		if getgenv().TweenBoatBack then
			getgenv().TweenBoatBack:Pause()
			getgenv().TweenBoatBack:Cancel()
		end
		A.CreateNoti({ Title = "Cafe hub", Desc = "Frozen Dimension Spawned", ShowTime = 5 })
		if getgenv().RespawnLeviathan and Settings["Webhook Find Leviathan"] then
			getgenv().RespawnLeviathan = false
			WebhookFindLeviathan()
		end
		wait(5)
	end
end
function DestroyIDK()
	if StatusCheckLeviathan() == "I DONT KNOW" then
		getgenv().WebhookIDK = true
		local s = DetectSeaEvents(true)
		if not s then
			getgenv().PathSeaBeast = false
			getgenv().PathTerrorshark = false
			getgenv().PathSpinBoat = false
		else
			getgenv().DesIdk = true
			if getgenv().TweenBoat then
				getgenv().TweenBoat:Pause()
				getgenv().TweenBoat:Cancel()
			end
			if s.Name == "Terrorshark" then
				getgenv().PathTerrorshark = s
			end
			getgenv().PathSpinBoat = s
			repeat
				task.wait()
				spawn(function()
					TeleportSeaEvents(s)
				end)
				if s:FindFirstChildWhichIsA("Humanoid") then
					if Settings["Use Dragonstorm For Sea Event"] then
						if Settings["Auto Change Dragonstorm With Skull Guitar"] then
							if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Dragonstorm" then
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Dragonstorm" }))
							end
						end
						equiptool(NameWeapon("Gun"))
						SpamGunDragonStorm(s.HumanoidRootPart)
						if t:DistanceFromCharacter(s.HumanoidRootPart.Position) < 400 then
							UseSkillGun()
						end
					elseif Settings["Use Click M1 Fruit For Sea Event"] then
						equiptool(NameWeapon("Blox Fruit"))
						local g = NameWeapon("Blox Fruit")
						if t.Character:FindFirstChild(g) and (t.Character[g]:FindFirstChild("LeftClickRemote")) then
							getgenv().UseFruitM1(s)
						end
					else
						UsedualFlock()
						ClickM1(s, true)
					end
				else
					local g = s:FindFirstChild("HumanoidRootPart") or (s:FindFirstChild("Engine"))
					if s.Name == "SeaBeast1" then
						getgenv().PathSeaBeast = s
						getgenv().AimPos = CFrame.new(g.Position.X, 40, g.Position.Z)
					else
						getgenv().AimPos = CFrame.new(
							t.Character.HumanoidRootPart.Position.X,
							-58,
							t.Character.HumanoidRootPart.Position.Z
						)
					end
					if Settings["Use Dragonstorm For Sea Event"] and s.Name ~= "SeaBeast1" then
						if Settings["Auto Change Dragonstorm With Skull Guitar"] then
							if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Dragonstorm" then
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Dragonstorm" }))
							end
						end
						equiptool(NameWeapon("Gun"))
						SpamGunDragonStorm(g)
						if t:DistanceFromCharacter(g.Position) < 400 then
							UseSkillGun()
						end
					elseif Settings["Use Click M1 Skull Guitar For Sea Event"] then
						if Settings["Auto Change Dragonstorm With Skull Guitar"] then
							if not NameWeapon("Gun") or NameWeapon("Gun") ~= "Skull Guitar" then
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer(unpack({ [1] = "LoadItem", [2] = "Skull Guitar" }))
							end
						end
						equiptool(NameWeapon("Gun"))
						SpamGunSkullGuitar(g)
						if t:DistanceFromCharacter(g.Position) < 400 then
							UseSkillGun()
						end
					elseif Settings["Use Click M1 Fruit For Sea Event"] then
						equiptool(NameWeapon("Blox Fruit"))
						local I = NameWeapon("Blox Fruit")
						if t.Character:FindFirstChild(I) and (t.Character[I]:FindFirstChild("LeftClickRemote")) then
							if s.Name == "SeaBeast1" then
								getgenv().UseFruitM1(s)
							else
								getgenv().UseFruitM1Boat(g.CFrame * CFrame.new(0, -35, 0))
							end
						end
					elseif t:DistanceFromCharacter(g.Position) < 400 then
						AutoUseSkillSeabeast()
					end
				end
			until not s
				or not s.Parent
				or not Settings["Auto Destroy IDK"]
				or s:FindFirstChild("Health") and s.Health.Value == 0
				or s:FindFirstChildWhichIsA("Humanoid") and s.Humanoid.Health == 0
			getgenv().DesIdk = false
		end
	elseif getgenv().WebhookIDK and Settings["Webhook Destroy IDK"] then
		getgenv().WebhookDestroyIdk()
		getgenv().WebhookIDK = false
	end
	getgenv().DesIdk = false
end
getgenv().SpeedTeleportTiki = 70
local s = LeviathanEventSection.CreateDropdown(
	{
		Title = "Select Owner Boat Find Leviathan",
		List = DetectNamePlayer(),
		Search = true,
		Selected = false,
		Default = Settings["Select Owner Boat Find Leviathan"] or nil,
	},
	function(g)
		SaveSettings("Select Owner Boat Find Leviathan", g)
	end
)
LeviathanEventSection.CreateButton({ Title = "Refresh Player" }, function()
	s:GetNewList(DetectNamePlayer())
end)
function checkboatMulti()
	local s, g, I, _ =
		Settings["Select Owner Boat Find Leviathan"], next, game:GetService("Workspace").Boats:GetChildren()
	local y
	for P, P in g, I, _ do
		y = (function() if P:IsA("Model")
			then return (function() if P:FindFirstChild("Owner") and tostring(P.Owner.Value) == s and P.Humanoid.Value > 0 then return P else return y end end)()
			else return y end end)()
	end
	if y then
		I, g, s = next, y:GetChildren()
		for _, _ in I, g, s do
			if _.Name == "Cannon" and not _.Seat:FindFirstChild("SeatWeld") then
				return _
			end
		end
	end
	return false
end
LeviathanEventSection.CreateToggle(
	{ Title = "Multi Find Leviathan", Desc = nil, Default = Settings["Multi Find Leviathan"] or false },
	function(s)
		if s then
			spawn(function()
				while Settings["Multi Find Leviathan"] and (task.wait(0.1)) do
					pcall(function()
						if Settings["Auto Destroy IDK"] and getgenv().DesIdk then
							return
						end
						local g = checkboatMulti()
						if g and not t.Character.Humanoid.Sit then
							toTarget(g.Seat.CFrame)
						elseif
							t.Character.Humanoid.Sit
							and (t.Character:FindFirstChild("HumanoidRootPart"))
							and (t.Character:FindFirstChild("HumanoidRootPart"):FindFirstChild("FloatForce"))
						then
							TweenManager.CancelCurrent()
						end
					end)
				end
			end)
		end
		SaveSettings("Multi Find Leviathan", s)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Auto Find Leviathan", Desc = nil, Default = Settings["Auto Find Leviathan"] or false },
	function(s)
		if s then
			spawn(function()
				while Settings["Auto Find Leviathan"] and (task.wait()) do
					local g, g = pcall(function()
						AutoFindLeviathan()
					end)
					if g then
						print(g)
					end
				end
			end)
		end
		SaveSettings("Auto Find Leviathan", s)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Auto Start Leviathan", Desc = nil, Default = Settings["Auto Start Leviathan"] or false },
	function(s)
		if s then
			spawn(function()
				while Settings["Auto Start Leviathan"] and (task.wait(2.5)) do
					local g, g = pcall(function()
						if game.workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
							local I
							for _, _ in pairs(game:GetService("Workspace").NPCs:GetChildren()) do
								I = (function() if _.Name == "Frozen Watcher" then return _ else return I end end)()
							end
							for _, _ in pairs(game:GetService("ReplicatedStorage").NPCs:GetChildren()) do
								I = (function() if _.Name == "Frozen Watcher" then return _ else return I end end)()
							end
							if I and t:DistanceFromCharacter(I.HumanoidRootPart.Position) < 8 then
								game.ReplicatedStorage.Remotes.CommF_:InvokeServer("OpenLeviathanGate")
							else
								toTarget(I.HumanoidRootPart.CFrame)
							end
						end
					end)
					if g then
						print(g)
					end
				end
			end)
		end
		SaveSettings("Auto Start Leviathan", s)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Auto Destroy IDK", Desc = nil, Default = Settings["Auto Destroy IDK"] or false },
	function(s)
		if s then
			spawn(function()
				while Settings["Auto Destroy IDK"] and (task.wait(0.1)) do
					local g, g = pcall(function()
						DestroyIDK()
					end)
					if g then
						print(g)
					end
				end
			end)
		end
		SaveSettings("Auto Destroy IDK", s)
	end
)
LeviathanEventSection.CreateToggle(
	{
		Title = "Attack Multi Segments Leviathan",
		Desc = "Please enable the damage counter so I can calculate the damage dealt to that segment.\10plz Turn on multi Segments first.",
		Default = Settings["Attack Multi Segments Leviathan"] or false,
	},
	function(s)
		if s and not Settings["Auto Attack Leviathan"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Auto Attack Leviathan, plz", ShowTime = 5 })
		end
		SaveSettings("Attack Multi Segments Leviathan", s)
	end
)
LeviathanEventSection.CreateSlider(
	{
		Title = "Value Damage Multi Segments",
		Min = 0,
		Max = 1000000,
		Default = Settings["Value Damage Multi Segments"] or 30000,
		Precise = true,
	},
	function(s)
		SaveSettings("Value Damage Multi Segments", s)
	end
)
function DetectLeviathan(s, g)
	local I, _, y = next, s:GetChildren()
	for P, P in I, _, y do
		if P.Name == "Leviathan Tail" and (P:GetAttribute("HealthEnabled")) and P.Health.Value > 0 then
			return P
		end
	end
	y, I, _ = next, s:GetChildren()
	for P, P in y, I, _ do
		if P.Name == "Leviathan" and not P:GetAttribute("Armored") and P.Health.Value > 0 then
			return P
		end
	end
	if g then
		_, I, y = next, s:GetChildren()
		for s, s in _, I, y do
			if s.Name == "Leviathan Segment" and s:GetAttribute("SegmentId") == g and s.Health.Value > 0 then
				return s
			end
		end
	end
end
function MultiSegmentLeviathan(s, g)
	if g then
		local I, _, y, P = Settings["Value Damage Multi Segments"] or 30000, next, s:GetChildren()
		for s, s in _, y, P do
			if
				s.Name == "Leviathan Segment"
				and s:GetAttribute("SegmentId") == g
				and s.Health.Value > 0
				and (not s:FindFirstChild("Tinhdamage") or s:FindFirstChild("Tinhdamage") and s.Tinhdamage.Value < I)
			then
				return s
			end
		end
	end
end
getgenv().CFrameLeviathan = CFrame.new(0, 142, 0)
function AutoAttackLeviathan()
	local s = MultiSegmentLeviathan(game.workspace.SeaBeasts, 2)
		or (MultiSegmentLeviathan(game.workspace.SeaBeasts, 3))
		or (MultiSegmentLeviathan(game.workspace.SeaBeasts, 4))
	if Settings["Attack Multi Segments Leviathan"] then
		local g = Settings["Value Damage Multi Segments"] or 30000
		if s then
			repeat
				task.wait()
				if not s:FindFirstChild("Tinhdamage") then
					Instance.new("IntValue", s).Name = "Tinhdamage"
				end
				if s:FindFirstChild("Tinhdamage") and s.Tinhdamage.Value < g then
					if game:GetService("Players").LocalPlayer.PlayerGui.Main.DmgCounter.Visible and l then
						s.Tinhdamage.Value = s.Tinhdamage.Value + b
						X, l = b, false
						task.wait(0.1)
					end
				end
				if s.Name == "Leviathan" then
					getgenv().AimPos = s.Hitbox11.CFrame
					spawn(function()
						toTarget((CFrame.new(s.HumanoidRootPart.Position.X, 140, s.HumanoidRootPart.Position.Z)))
					end)
				else
					getgenv().AimPos = s.Hitbox11.CFrame
					spawn(function()
						toTarget((CFrame.new(s.HumanoidRootPart.Position.X, 142, s.HumanoidRootPart.Position.Z)))
					end)
				end
				if Settings["Use Click M1 Fruit Leviathan"] then
					equiptool(NameWeapon("Blox Fruit"))
					local b = NameWeapon("Blox Fruit")
					if t.Character:FindFirstChild(b) and (t.Character[b]:FindFirstChild("LeftClickRemote")) then
						getgenv().UseFruitM1(s, true)
					end
				elseif Settings["Use Click M1 Skull Guitar Leviathan"] then
					equiptool(NameWeapon("Gun"))
					SpamGunSkullGuitar(v.Hitbox11)
					if t:DistanceFromCharacter(v.Hitbox11.Position) < 400 then
						UseSkillGun()
					end
				elseif t:DistanceFromCharacter(s.RootPart.Position) < 400 then
					AutoUseSkillSeabeast()
				end
			until not s
				or not s.Parent
				or s.Health.Value == 0
				or not Settings["Auto Attack Leviathan"]
				or s:FindFirstChild("Tinhdamage") and s.Tinhdamage.Value >= g
			return
		end
	end
	local b = DetectLeviathan(game.workspace.SeaBeasts, 2)
		or (DetectLeviathan(game.workspace.SeaBeasts, 3))
		or (DetectLeviathan(game.workspace.SeaBeasts, 4))
		or (DetectLeviathan(game.workspace.SeaBeasts))
	if b then
		repeat
			task.wait()
			if b.Name == "Leviathan" then
				getgenv().AimPos = b.Hitbox11.CFrame
				spawn(function()
					toTarget((CFrame.new(b.HumanoidRootPart.Position.X, 140, b.HumanoidRootPart.Position.Z)))
				end)
			else
				getgenv().AimPos = b.Hitbox11.CFrame
				spawn(function()
					toTarget((CFrame.new(b.HumanoidRootPart.Position.X, 142, b.HumanoidRootPart.Position.Z)))
				end)
			end
			if Settings["Use Click M1 Fruit Leviathan"] then
				equiptool(NameWeapon("Blox Fruit"))
				local X = NameWeapon("Blox Fruit")
				if t.Character:FindFirstChild(X) and (t.Character[X]:FindFirstChild("LeftClickRemote")) then
					getgenv().UseFruitM1(b, true)
				end
			elseif Settings["Use Click M1 Skull Guitar Leviathan"] then
				equiptool(NameWeapon("Gun"))
				SpamGunSkullGuitar(b.Hitbox11)
				if t:DistanceFromCharacter(b.Hitbox11.Position) < 400 then
					UseSkillGun()
				end
			elseif t:DistanceFromCharacter(b.Hitbox11.Position) < 400 then
				AutoUseSkillSeabeast()
			end
		until not b
			or not b.Parent
			or b.Health.Value == 0
			or not Settings["Auto Attack Leviathan"]
			or Settings["Attack Multi Segments Leviathan"] and s
	end
end
local function b(s, X)
	local g = s.PrimaryPart.CFrame
	local l, I = g.Position, (g.LookVector * Vector3.new(1, 0, 1)).Unit
	s = ((X - l) * Vector3.new(1, 0, 1)).Unit
	l = I:Dot(s)
	X, g = math.acos(math.clamp(l, -1, 1)), I:Cross(s)
	I = math.deg(X)
	return (function() if g.Y < 0 then return -I else return I end end)()
end
local function s(X, g)
	local l = X.PrimaryPart.Position
	local I = Vector3.new(g.X, l.Y, g.Z)
	X:SetPrimaryPartCFrame((CFrame.lookAt(l, I)))
end
game:GetService("VirtualInputManager")
local X, g =
	{
		Vector3.new(7415.83251953125, 24.0008487701416, -6664.6826171875),
		Vector3.new(-4703.16015625, 24.000019073486328, -7.822202682495117),
		Vector3.new(-8762.3310546875, 23.99974822998047, -452.2586669921875),
		Vector3.new(-15018.0634765625, 23.999053955078125, 199.0315399169922),
		Vector3.new(-16065.728515625, 23.9991512298584, 421.8982238769531),
	},
	{
		Vector3.new(7415.83251953125, 24.0008487701416, -6664.6826171875),
		Vector3.new(1162.8353271484375, 24.00018882751465, -1825.8121337890625),
		Vector3.new(2517.887451171875, 24.000118255615234, 5109.43115234375),
		Vector3.new(5172.72607421875, 23.999813079833984, 3893.62451171875),
		Vector3.new(5203.80908203125, 24.001039505004883, 2013.0904541015625),
	}
playerModule = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
function AutoMoveTo(l)
	playerModule:GetClickToMoveController():MoveTo(l, false, false)
end
function DriveBoatToTiki()
	for _i36, I in ipairs(X) do
		while _G.autoDrive and (task.wait()) do
			local X = checkboatFind()
			if not X then
				return
			end
			local l = b(X, I)
			if (X.PrimaryPart.Position - I).Magnitude < 10 then
				X.PrimaryPart.ThrottleFloat = 0
				X.PrimaryPart.Throttle = 0
				break
			end
			spawn(function()
				X.VehicleSeat.MaxSpeed = Settings["Speed Boat Auto Drive"] or 300
				NoclipBoat(X)
			end)
			if math.abs(l) > 5 then
				s(X, I)
				X.PrimaryPart.ThrottleFloat = 0
				X.PrimaryPart.Throttle = 0
			else
				X.PrimaryPart.ThrottleFloat = 1
				X.PrimaryPart.Throttle = 1
			end
		end
	end
end
function DriveBoatToHydra()
	for _i37, l in ipairs(g) do
		while _G.autoDrive and (task.wait(0.1)) do
			local g = checkboatFind()
			if not g then
				return
			end
			local X = b(g, l)
			if (g.PrimaryPart.Position - l).Magnitude < 10 then
				g.PrimaryPart.ThrottleFloat = 0
				g.PrimaryPart.Throttle = 0
				break
			end
			spawn(function()
				g.VehicleSeat.MaxSpeed = Settings["Speed Boat Auto Drive"] or 300
				NoclipBoat(g)
			end)
			if math.abs(X) > 5 then
				s(g, l)
				g.PrimaryPart.ThrottleFloat = 0
				g.PrimaryPart.Throttle = 0
			else
				g.PrimaryPart.ThrottleFloat = 1
				g.PrimaryPart.Throttle = 1
			end
		end
	end
end
LeviathanEventSection.CreateToggle(
	{ Title = "Auto Attack Leviathan", Desc = nil, Default = Settings["Auto Attack Leviathan"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Auto Attack Leviathan"] and (wait(0.1)) do
					local X, X = pcall(function()
						AutoAttackLeviathan()
					end)
					if X then
						print(X)
					end
				end
			end)
		end
		SaveSettings("Auto Attack Leviathan", b)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Use Click M1 Fruit Leviathan", Desc = nil, Default = Settings["Use Click M1 Fruit Leviathan"] or false },
	function(b)
		SaveSettings("Use Click M1 Fruit Leviathan", b)
	end
)
LeviathanEventSection.CreateToggle(
	{
		Title = "Use Click M1 Skull Guitar Leviathan",
		Desc = nil,
		Default = Settings["Use Click M1 Skull Guitar Leviathan"] or false,
	},
	function(b)
		SaveSettings("Use Click M1 Skull Guitar Leviathan", b)
	end
)
local b = LeviathanEventSection.CreateDropdown(
	{
		Title = "Select Owner Boat Beast Hunter Shoot Heart",
		List = DetectNamePlayer(),
		Search = true,
		Selected = false,
		Default = Settings["Select Owner Boat Beast Hunter"] or nil,
	},
	function(X)
		SaveSettings("Select Owner Boat Beast Hunter", X)
	end
)
LeviathanEventSection.CreateButton({ Title = "Refresh Player" }, function()
	b:GetNewList(DetectNamePlayer())
end)
LeviathanEventSection.CreateToggle(
	{ Title = "Use Your Boat Beast Hunter", Desc = nil, Default = Settings["Use Your Boat Beast Hunter"] or false },
	function(b)
		SaveSettings("Use Your Boat Beast Hunter", b)
	end
)
function checkboatBeastHunter()
	local b = Settings["Select Owner Boat Beast Hunter"]
	b = (function() if Settings["Use Your Boat Beast Hunter"] then return t.Name else return b end end)()
	local X, g, l = next, game:GetService("Workspace").Boats:GetChildren()
	for I, I in X, g, l do
		if I:IsA("Model") then
			if I:FindFirstChild("Owner") and tostring(I.Owner.Value) == b and I.Humanoid.Value > 0 then
				return I
			end
		end
	end
	return false
end
function ShootHeartLeviathan()
	if workspace.Map:FindFirstChild("FrozenHeart") then
		if not workspace.Map.FrozenHeart.Inside:GetAttribute("Harpooned") then
			local b = checkboatBeastHunter()
			NoclipBoat(b)
			local X, g, l, I =
				game:service("TweenService"),
				CFrame.new(
					workspace.Map:FindFirstChild("FrozenHeart").Cube.Position.X,
					b.WorldPivot.Y,
					workspace.Map:FindFirstChild("FrozenHeart").Cube.Position.Z
				) * CFrame.new(0, 0, 300),
				CFrame.Angles,
				math.rad
			local I = g * l(0, 6.283185307179586, 0)
			if (I.Position - b.VehicleSeat.Position).Magnitude > 5 then
				if t.Character.Humanoid.SeatPart and t.Character.Humanoid.SeatPart.Name == "VehicleSeat" then
					l = TweenInfo.new((I.Position - b.VehicleSeat.Position).Magnitude / 150, Enum.EasingStyle.Quad)
					g = X:Create(b.VehicleSeat, l, { CFrame = I })
					g:Play()
					g.Completed:wait()
					wait(1)
					s(b, workspace.Map:FindFirstChild("FrozenHeart").Inside.Position)
				else
					toTarget(b.VehicleSeat.CFrame)
				end
			elseif t.Character.Humanoid.SeatPart and t.Character.Humanoid.SeatPart.Parent.Name == "Harpoon" then
				local s = {
					[1] = "FireHarpoon",
					[2] = 0.7853981633974483,
					[3] = 4.4342573293783646E-4,
					[4] = b.Harpoon,
					[5] = workspace:GetServerTimeNow(),
				}
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(s))
			else
				toTarget(b.Harpoon.Seat.CFrame)
			end
		else
			A.CreateNoti({ Title = "Cafe hub", Desc = "Successfully Fire Shoot Heart Leviathan", ShowTime = 5 })
			wait(5)
		end
	end
end
LeviathanEventSection.CreateToggle(
	{
		Title = "Auto Fire Shoot Heart Leviathan",
		Desc = nil,
		Default = Settings["Auto Fire Shoot Heart Leviathan"] or false,
	},
	function(b)
		if b then
			spawn(function()
				while Settings["Auto Fire Shoot Heart Leviathan"] and (task.wait(0.1)) do
					local s, s = pcall(function()
						ShootHeartLeviathan()
					end)
					if s then
						print(s)
					end
				end
			end)
		end
		SaveSettings("Auto Fire Shoot Heart Leviathan", b)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Teleport Frozen Dimension", Desc = nil, Default = Settings["Teleport Frozen Dimension"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Teleport Frozen Dimension"] and (wait()) do
					pcall(function()
						if game.workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
							local s = DetectNpc("Frozen Watcher")
							if s then
								toTarget(s.HumanoidRootPart.CFrame)
								return
							end
						end
					end)
				end
			end)
		end
		SaveSettings("Teleport Frozen Dimension", b)
	end
)
LeviathanEventSection.CreateToggle(
	{
		Title = "Tween Boat To Frozen Dimension",
		Desc = nil,
		Default = Settings["Tween Boat To Frozen Dimension"] or false,
	},
	function(b)
		if b then
			spawn(function()
				while Settings["Tween Boat To Frozen Dimension"] and (wait()) do
					pcall(function()
						if game.workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
							AllNPCS = {}
							for s, s in pairs(game:GetService("Workspace").NPCs:GetChildren()) do
								table.insert(AllNPCS, s)
							end
							for s, s in pairs(game:GetService("ReplicatedStorage").NPCs:GetChildren()) do
								table.insert(AllNPCS, s)
							end
							for _i38, X in pairs(AllNPCS) do
								if X.Name == "Frozen Watcher" then
									local s = checkboatFind()
									repeat
										task.wait()
										local g = CFrame.new(
											X.HumanoidRootPart.Position.X,
											s.VehicleSeat.Position.Y,
											X.HumanoidRootPart.Position.Z
										)
										manageTween(s.VehicleSeat, g, 350, "TweenBoatToFrozen")
										NoclipBoat(s)
									until game:GetService("Workspace").NPCs:FindFirstChild("Frozen Watcher")
										or not Settings["Tween Boat To Frozen Dimension"]
									if getgenv().TweenBoatToFrozen then
										getgenv().TweenBoatToFrozen:Pause()
										getgenv().TweenBoatToFrozen:Cancel()
									end
								end
							end
						end
					end)
				end
			end)
		end
		SaveSettings("Tween Boat To Frozen Dimension", b)
	end
)
LeviathanEventSection.CreateSlider(
	{
		Title = "Speed Boat Auto Drive",
		Min = 0,
		Max = 500,
		Default = Settings["Speed Boat Auto Drive"] or 300,
		Precise = true,
	},
	function(b)
		SaveSettings("Speed Boat Auto Drive", b)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Drive Boat To Tiki", Desc = nil, Default = Settings["Drive Boat To Tiki"] or false },
	function(b)
		_G.autoDrive = b
		if b then
			spawn(function()
				local s, X = pcall(DriveBoatToTiki)
				if not s then
					warn("L\225\187\151i khi ch\225\186\161y DriveBoatToTiki:", X)
				end
			end)
		end
		SaveSettings("Drive Boat To Tiki", b)
	end
)
LeviathanEventSection.CreateToggle(
	{ Title = "Drive Boat To Hydra", Desc = nil, Default = Settings["Drive Boat To Hydra"] or false },
	function(b)
		_G.autoDrive = b
		if b then
			spawn(function()
				local s, X = pcall(DriveBoatToHydra)
				if not s then
					warn("L\225\187\151i khi ch\225\186\161y DriveBoatToHydra:", X)
				end
			end)
		end
		SaveSettings("Drive Boat To Hydra", b)
	end
)
BoatSettingSection = SeaEventTab.CreateSection("Boat Setting")
local b = table.find({ Enum.Platform.IOS, Enum.Platform.Android }, game:GetService("UserInputService"):GetPlatform())
FLYING = false
QEfly = true
iyflyspeed = 1
IYMouse = IYMouse or game:GetService("Players").LocalPlayer:GetMouse()
function getRoot(s)
	return s:FindFirstChild("HumanoidRootPart") or (s:FindFirstChild("Torso")) or (s:FindFirstChild("UpperTorso"))
end
function sFLY(s)
	repeat
		wait()
	until t and t.Character and (getRoot(t.Character)) and (t.Character:FindFirstChildOfClass("Humanoid"))
	repeat
		wait()
	until IYMouse
	if flyKeyDown or flyKeyUp then
		flyKeyDown:Disconnect()
		flyKeyUp:Disconnect()
	end
	local X, g, l, I =
		getRoot(t.Character),
		{ F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 },
		{ F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 },
		0
	local function _()
		FLYING = true
		local y = Instance.new("BodyVelocity")
		y.Parent = X
		y.velocity = Vector3.new(0, 0, 0)
		y.maxForce = Vector3.new(9000000000, 9000000000, 9000000000)
		task.spawn(function()
			repeat
				wait()
				if not s and (S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")) then
					S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").PlatformStand = true
				end
				local X = g.L + g.R ~= 0 or g.F + g.B ~= 0 or g.Q + g.E ~= 0
				if X then
					I = 50
				else
					local X = not (g.L + g.R ~= 0 or g.F + g.B ~= 0 or g.Q + g.E ~= 0) and I ~= 0
					if X then
						I = 0
					end
				end
				if g.L + g.R ~= 0 or g.F + g.B ~= 0 or g.Q + g.E ~= 0 then
					y.velocity = (
						workspace.CurrentCamera.CoordinateFrame.lookVector * (g.F + g.B)
						+ (
							workspace.CurrentCamera.CoordinateFrame
								* CFrame.new(g.L + g.R, (g.F + g.B + g.Q + g.E) * 0.2, 0).p
							- workspace.CurrentCamera.CoordinateFrame.p
						)
					) * I
					l = { F = g.F, B = g.B, L = g.L, R = g.R }
				elseif g.L + g.R == 0 and g.F + g.B == 0 and g.Q + g.E == 0 and I ~= 0 then
					y.velocity = (
						workspace.CurrentCamera.CoordinateFrame.lookVector * (l.F + l.B)
						+ (
							workspace.CurrentCamera.CoordinateFrame
								* CFrame.new(l.L + l.R, (l.F + l.B + g.Q + g.E) * 0.2, 0).p
							- workspace.CurrentCamera.CoordinateFrame.p
						)
					) * I
				else
					y.velocity = Vector3.new(0, 0, 0)
				end
			until not FLYING
			g, l, I = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 }, { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 }, 0
			y:Destroy()
			if S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
				S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").PlatformStand = false
			end
		end)
	end
	flyKeyDown = IYMouse.KeyDown:Connect(function(X)
		if X:lower() == "w" then
			g.F = s and vehicleflyspeed or iyflyspeed
		elseif X:lower() == "s" then
			g.B = -(s and vehicleflyspeed or iyflyspeed)
		elseif X:lower() == "a" then
			g.L = -(s and vehicleflyspeed or iyflyspeed)
		elseif X:lower() == "d" then
			g.R = s and vehicleflyspeed or iyflyspeed
		elseif QEfly and X:lower() == "e" then
			g.Q = (s and vehicleflyspeed or iyflyspeed) * 2
		elseif QEfly and X:lower() == "q" then
			g.E = -(s and vehicleflyspeed or iyflyspeed) * 2
		end
		pcall(function()
			workspace.CurrentCamera.CameraType = Enum.CameraType.Track
		end)
	end)
	flyKeyUp = IYMouse.KeyUp:Connect(function(s)
		if s:lower() == "w" then
			g.F = 0
		elseif s:lower() == "s" then
			g.B = 0
		elseif s:lower() == "a" then
			g.L = 0
		elseif s:lower() == "d" then
			g.R = 0
		elseif s:lower() == "e" then
			g.Q = 0
		elseif s:lower() == "q" then
			g.E = 0
		end
	end)
	_()
end
function randomStringfly()
	local s = {}
	for X = 1, math.random(10, 20), 1 do
		s[X] = string.char(math.random(32, 126))
	end
	return table.concat(s)
end
function NOFLY()
	FLYING = false
	if game.Players.LocalPlayer.PlayerGui:FindFirstChild("ScreenGuiFly") then
		game.Players.LocalPlayer.PlayerGui.ScreenGuiFly:Destroy()
	end
	if flyKeyDown or flyKeyUp then
		flyKeyDown:Disconnect()
		flyKeyUp:Disconnect()
	end
	if S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
		S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").PlatformStand = false
	end
	pcall(function()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end)
end
local s, X = randomStringfly(), randomStringfly()
local g, l
local function S(I)
	pcall(function()
		FLYING = false
		game.Players.LocalPlayer.PlayerGui.ScreenGuiFly:Destroy()
		local _ = getRoot(I.Character)
		_:FindFirstChild(s):Destroy()
		_:FindFirstChild(X):Destroy()
		I.Character:FindFirstChildWhichIsA("Humanoid").PlatformStand = false
		g:Disconnect()
		l:Disconnect()
	end)
end
local function X(I, _)
	S(I)
	FLYING = true
	local y, P, Y, H, Z, C, J =
		getRoot(I.Character),
		workspace.CurrentCamera,
		Vector3.new(),
		Vector3.new(0, 0, 0),
		Vector3.new(9000000000, 9000000000, 9000000000),
		require(I.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule")),
		Instance.new("BodyVelocity")
	J.Name = s
	J.Parent = y
	J.MaxForce = H
	J.Velocity = H
	g = I.CharacterAdded:Connect(function()
		local g = Instance.new("BodyVelocity")
		g.Name = s
		g.Parent = y
		g.MaxForce = H
		g.Velocity = H
	end)
	local g, H, J = Instance.new("ScreenGui"), Instance.new("TextButton"), Instance.new("TextButton")
	g.Name = "ScreenGuiFly"
	g.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.ResetOnSpawn = false
	H.Name = "FlyUp"
	H.Parent = g
	H.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	H.BackgroundTransparency = 1
	H.BorderColor3 = Color3.fromRGB(0, 0, 0)
	H.BorderSizePixel = 0
	H.Position = UDim2.new(0.158661261, 0, 0.82663101, 0)
	H.Size = UDim2.new(0.0538219661, 0, 0.0765434727, 0)
	H.Font = Enum.Font.SourceSans
	H.Text = "\226\134\145"
	H.TextColor3 = Color3.fromRGB(0, 0, 0)
	H.TextScaled = true
	H.TextSize = 14
	H.TextWrapped = true
	J.Name = "FlyDown"
	J.Parent = g
	J.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	J.BackgroundTransparency = 1
	J.BorderColor3 = Color3.fromRGB(0, 0, 0)
	J.BorderSizePixel = 0
	J.Position = UDim2.new(0.158661261, 0, 0.922887683, 0)
	J.Size = UDim2.new(0.0538219661, 0, 0.0765434727, 0)
	J.Font = Enum.Font.SourceSans
	J.Text = "\226\134\147"
	J.TextColor3 = Color3.fromRGB(0, 0, 0)
	J.TextScaled = true
	J.TextSize = 14
	J.TextWrapped = true
	l = game:GetService("RunService").RenderStepped:Connect(function()
		y = getRoot(I.Character)
		P = workspace.CurrentCamera
		if I.Character:FindFirstChildWhichIsA("Humanoid") and y and (y:FindFirstChild(s)) then
			local g, l = I.Character:FindFirstChildWhichIsA("Humanoid"), y:FindFirstChild(s)
			l.MaxForce = Z
			if not _ then
				g.PlatformStand = true
			end
			l.Velocity = Y
			g = C:GetMoveVector()
			if g.X > 0 then
				l.Velocity = l.Velocity + P.CFrame.RightVector * (g.X * ((_ and vehicleflyspeed or iyflyspeed) * 50))
			end
			if g.X < 0 then
				l.Velocity = l.Velocity + P.CFrame.RightVector * (g.X * ((_ and vehicleflyspeed or iyflyspeed) * 50))
			end
			if g.Z > 0 then
				l.Velocity = l.Velocity - P.CFrame.LookVector * (g.Z * ((_ and vehicleflyspeed or iyflyspeed) * 50))
			end
			if g.Z < 0 then
				l.Velocity = l.Velocity - P.CFrame.LookVector * (g.Z * ((_ and vehicleflyspeed or iyflyspeed) * 50))
			end
			J.MouseButton1Click:Connect(function()
				l.Velocity = Vector3.new(0, -20, 0)
			end)
			H.MouseButton1Click:Connect(function()
				l.Velocity = Vector3.new(0, 20, 0)
			end)
		end
	end)
end
BoatSettingSection.CreateToggle({ Title = "Fly Boat", Desc = nil, Default = Settings["Fly Boat"] or false }, function(s)
	if s then
		spawn(function()
			while Settings["Fly Boat"] and (wait(0.1)) do
				pcall(function()
					if t.Character.Humanoid.Sit then
						if not b then
							NOFLY()
							wait()
							sFLY(true)
						else
							X(t, true)
						end
						repeat
							wait()
						until not Settings["Fly Boat"] or not t.Character.Humanoid.Sit
						if not b then
							NOFLY()
						else
							S(t)
						end
					end
				end)
			end
		end)
	end
	SaveSettings("Fly Boat", s)
end)
R = Settings["Value Speed Fly Boat"]
BoatSettingSection.CreateSlider(
	{ Title = "Value Speed Boat", Min = 0, Max = 500, Default = Settings["Value Speed Boat"] or 200, Precise = true },
	function(b)
		SaveSettings("Value Speed Boat", b)
	end
)
BoatSettingSection.CreateSlider(
	{
		Title = "Value Speed Tween Boat",
		Min = 50,
		Max = 2000,
		Default = tonumber(Settings["Value Speed Tween Boat"]) or 350,
		Precise = true,
	},
	function(b)
		SaveSettings("Value Speed Tween Boat", b)
		local s = getgenv().TweenBoat
		if s and s.Speed then
			s.Speed = math.max(tonumber(b) or 350, 1)
		end
	end
)
BoatSettingSection.CreateSlider(
	{
		Title = "Value Speed Fly Boat",
		Min = 0,
		Max = 10,
		Default = Settings["Value Speed Fly Boat"] or 3,
		Precise = true,
	},
	function(b)
		SaveSettings("Value Speed Fly Boat", b)
	end
)
function checkSpeedboat()
	local b, s = tonumber(Settings["Value Speed Boat"]) or 200, checkboat()
	if s then
		local X = s:FindFirstChild("VehicleSeat")
		if X and X.MaxSpeed + 1 < b then
			return s
		end
	end
	return false
end
function ChangeSpeedBoat()
	local b, s = tonumber(Settings["Value Speed Boat"]) or 200, checkSpeedboat()
	if s then
		s.VehicleSeat.MaxSpeed = b
	end
end
BoatSettingSection.CreateToggle(
	{ Title = "Change Speed Boat", Desc = nil, Default = Settings["Change Speed Boat"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Change Speed Boat"] and (task.wait(0.3)) do
					local s, X = pcall(ChangeSpeedBoat)
					if not s then
						WarnOnce("ChangeSpeedBoat", "Change Speed Boat loi: " .. tostring(X))
					end
				end
			end)
		end
		SaveSettings("Change Speed Boat", b)
	end
)
RaceMain = Main.CreatePage({ Page_Name = "Upgrade Race", Page_Title = "Upgrade Race Tab" })
RaceDracoSection = RaceMain.CreateSection("Race Draco")
function DetectGearUp(b)
	local s = require(game:GetService("Players").LocalPlayer.PlayerGui.TempleGui.LocalScriptTemple.Buttons)
	b = b or (game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TempleClock", "Check"))
	if type(b) ~= "table" then
		return
	end
	local X, g = b.HadPoint == true, b.RaceLevel >= 2
	s.Gear1.GearType = "Default"
	s.Gear4.GearType = "Default"
	s.Gear5.GearType = "Default"
	s.Gear2.GearType = "Alpha"
	s.Gear2.CanSelect = false
	s.Gear3.CanSelect = false
	s.Gear2.GearType = b.RaceDetails.Gears[1] == "A" and "Alpha" or b.RaceDetails.Gears[1] == "B" and "Omega" or "Blank"
	s.Gear3.GearType = b.RaceDetails.Gears[2] == "A" and "Alpha" or b.RaceDetails.Gears[2] == "B" and "Omega" or "Blank"
	s.Gear4.GearType = b.RaceDetails.Gears[3] == "A" and "Alpha" or b.RaceDetails.Gears[3] == "B" and "Omega" or "Blank"
	s.Gear2.Unlocked = (function() if b.RaceDetails.A + b.RaceDetails.B >= 0 then return g else return false end end)()
	s.Gear3.Unlocked = (function() if b.RaceDetails.A + b.RaceDetails.B >= 1 then return g else return false end end)()
	s.Gear4.Unlocked = (function() if b.RaceDetails.A + b.RaceDetails.B >= 2 then return g else return false end end)()
	s.Gear5.CanSelect = false
	s.Gear5.Unlocked = false
	if b.RaceDetails.C >= 1 then
		s.Gear5.Unlocked = true
	end
	s.Gear1.Unlocked = true
	if not g then
		s.Gear1.CanSelect = true
		s.Gear1.GearType = "Blank"
		X = true
	else
		s.Gear1.CanSelect = false
		s.Gear1.GearType = "Default"
	end
	if not X then
		s.Gear2.CanSelect = false
		s.Gear3.CanSelect = false
		s.Gear4.CanSelect = false
	else
		s.Gear2.CanSelect = (function() if b.RaceDetails.A + b.RaceDetails.B == 0 then return g else return false end end)()
		s.Gear3.CanSelect = (function() if b.RaceDetails.A + b.RaceDetails.B == 1 then return g else return false end end)()
		s.Gear4.CanSelect = (function() if b.RaceDetails.A + b.RaceDetails.B >= 2 then return g else return false end end)()
		if b.RaceDetails.A + b.RaceDetails.B >= 3 then
			s.Gear2.CanSelect = true
			s.Gear3.CanSelect = true
			s.Gear4.CanSelect = true
			if s.Gear2.GearType == "Alpha" and s.Gear3.GearType == "Alpha" and s.Gear4.GearType == "Omega" then
				s.Gear4.CanSelect = false
			elseif s.Gear2.GearType == "Omega" and s.Gear3.GearType == "Omega" and s.Gear4.GearType == "Alpha" then
				s.Gear4.CanSelect = false
			elseif s.Gear2.GearType == "Alpha" and s.Gear3.GearType == "Omega" and s.Gear4.GearType == "Omega" then
				s.Gear4.CanSelect = false
				s.Gear2.CanSelect = false
			elseif s.Gear2.GearType == "Omega" and s.Gear3.GearType == "Alpha" and s.Gear4.GearType == "Omega" then
				s.Gear4.CanSelect = false
				s.Gear3.CanSelect = false
			elseif s.Gear2.GearType == "Omega" and s.Gear3.GearType == "Alpha" and s.Gear4.GearType == "Alpha" then
				s.Gear4.CanSelect = false
				s.Gear2.CanSelect = false
			elseif s.Gear2.GearType == "Alpha" and s.Gear3.GearType == "Omega" and s.Gear4.GearType == "Alpha" then
				s.Gear4.CanSelect = false
				s.Gear3.CanSelect = false
			end
		end
	end
	for X = 1, 5, 1 do
		b = s["Gear" .. X]
		if b and b.CanSelect then
			return "Gear" .. X
		end
	end
end
function ChooseGearV4()
	local b = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TempleClock", "Check")
	if not b or not b.HadPoint then
		return
	end
	local s = DetectGearUp(b)
	if not s then
		return
	end
	b = Settings["Select Gear V4"] == "Alpha" and "Alpha" or "Omega"
	game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TempleClock", "SpendPoint", s, b)
	local X = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("TempleClock", "Check")
	if X and X.HadPoint and DetectGearUp(X) == s then
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer(
			"TempleClock",
			"SpendPoint",
			s,
			b == "Alpha" and "Omega" or "Alpha"
		)
	end
end
function DetectFireFlower()
	local b, s, X = next, workspace.FireFlowers:GetChildren()
	for g, g in b, s, X do
		if g:IsA("Model") then
			return g
		end
	end
end
local b = { "V2InProgress", "V3InProgress", "V2TurnInReady", "V3TurnInReady" }
function AutoUpgradeRaceDraco()
	if game.Players.LocalPlayer.Data.Race.Value ~= "Draco" then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Change Race Draco plz", ShowTime = 5 })
		wait(5)
		return
	elseif DetectItemPlr("Primordial Reign") then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Done V3 Draco", ShowTime = 5 })
		wait(5)
		return
	end
	local s = workspace.NPCs:FindFirstChild("Dragon Wizard")
		or (game:GetService("ReplicatedStorage").NPCs:FindFirstChild("Dragon Wizard"))
		or NPCManager.getNPCsByName("Dragon Wizard")[1]._modelState._instance
	if not getgenv().QuestDraco or getgenv().QuestDraco and not table.find(b, getgenv().QuestDraco.AvailableVQuest) then
		if t:DistanceFromCharacter(s.HumanoidRootPart.Position) > 8 then
			toTarget(s.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
		else
			getgenv().QuestDraco = game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
				:InvokeServer({ NPC = "Dragon Wizard", Command = "Speak" })
			wait(1)
			if
				getgenv().QuestDraco and getgenv().QuestDraco.AvailableVQuest == "V2"
				or getgenv().QuestDraco.AvailableVQuest == "V3"
			then
				game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
					:InvokeServer({ NPC = "Dragon Wizard", Command = "Ascension", Action = "Begin" })
				getgenv().QuestDraco = game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
					:InvokeServer({ NPC = "Dragon Wizard", Command = "Speak" })
			end
		end
	elseif getgenv().QuestDraco.AvailableVQuest == "V2TurnInReady" then
		game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
			:InvokeServer({ NPC = "Dragon Wizard", Command = "Ascension", Action = "Complete" })
		getgenv().QuestDraco = nil
	elseif getgenv().QuestDraco.AvailableVQuest == "V3TurnInReady" then
		game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
			:InvokeServer({ NPC = "Dragon Wizard", Command = "Ascension", Action = "Complete" })
		getgenv().QuestDraco = nil
	elseif getgenv().QuestDraco.AvailableVQuest == "V2InProgress" then
		if not CheckCountItem("Fire Flower", 5) then
			local b = DetectFireFlower()
			if b then
				toTarget(b.PrimaryPart.CFrame)
				if t:DistanceFromCharacter(b.PrimaryPart.Position) < 8 then
					fireproximityprompt(b.ProximityPrompt, 1)
				end
			else
				local b = DetectMob("Forest Pirate")
				if not b then
					local X = DetectPartSpawnMob("Forest Pirate", true)
					if X then
						Instance.new("IntValue", X).Name = "Ignored"
						repeat
							wait()
							toTarget(X.CFrame * CFrame.new(0, 60, 0))
						until (X.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (DetectMob("Forest Pirate"))
							or not Settings["Auto Upgrade Race V2-V3 Draco"]
							or (wait(1))
					else
						DeleteIgnoredMobSpawn()
					end
				else
					repeat
						task.wait()
						sizepart(b)
						BringMob(b)
						UsedualFlock()
						ClickM1(b)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(b.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(b.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
					until not IsMobAlive(b) or not Settings["Auto Upgrade Race V2-V3 Draco"]
				end
			end
		elseif t:DistanceFromCharacter(s.HumanoidRootPart.Position) > 8 then
			toTarget(s.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
		else
			game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
				:InvokeServer({ NPC = "Dragon Wizard", Command = "Ascension", Action = "Complete" })
			getgenv().QuestDraco = nil
		end
	elseif getgenv().QuestDraco.AvailableVQuest == "V3InProgress" then
		SaveSettings("V3InProgress", true)
		if not getgenv().KilledTerroshark then
			local b, X = CheckNameBoss("Terrorshark"), checkboat()
			if not b then
				if not X then
					local g = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
					if (g.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
						toTarget(g)
					else
						game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade")
					end
				else
					local g = DecectPartRoughSea()
					if g then
						wait(1)
						V = (function() if V == 0 then return 7000 else return 0 end end)()
						Instance.new("IntValue", g).Name = "Ignored"
						wait(0.5)
					end
					getgenv().RoughSea = V
					g = CFrame.new(-32975.9921875, X.WorldPivot.Y, 25963.7109375)
						* CFrame.new(0, X.WorldPivot.Y, 0 + RoughSea)
					if not t.Character.Humanoid.Sit then
						toTarget(X.VehicleSeat.CFrame)
					else
						manageTween(X.VehicleSeat, g, 350, "TweenBoat")
					end
				end
			else
				repeat
					task.wait()
					TeleportSeaEvents(b)
					local X = b:FindFirstChild("HumanoidRootPart")
					getgenv().AimPos = CFrame.new(X.Position.X, 40, X.Position.Z)
					UsedualFlock()
					ClickM1(b, true)
				until not IsMobAlive(b) or not Settings["Auto Upgrade Race V2-V3 Draco"]
				getgenv().KilledTerroshark = true
			end
		elseif t:DistanceFromCharacter(s.HumanoidRootPart.Position) > 8 then
			toTarget(s.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
		else
			game:GetService("ReplicatedStorage").Modules.Net["RF/InteractDragonQuest"]
				:InvokeServer({ NPC = "Dragon Wizard", Command = "Ascension", Action = "Complete" })
			getgenv().QuestDraco = nil
			getgenv().KilledTerroshark = false
		end
	end
end
RaceDracoSection.CreateToggle(
	{ Title = "Auto Upgrade Race V2-V3 Draco", Desc = nil, Default = Settings["Auto Upgrade Race V2-V3 Draco"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Auto Upgrade Race V2-V3 Draco"] and (task.wait()) do
					local s, s = pcall(function()
						AutoUpgradeRaceDraco()
					end)
					if s then
						print(s)
					end
				end
			end)
		end
		SaveSettings("Auto Upgrade Race V2-V3 Draco", b)
	end
)
function CheckRelicChuaDat(b)
	for s, s in pairs(b:GetDescendants()) do
		if s:IsA("ParticleEmitter") and s.Enabled then
			return true
		end
	end
end
function GetRelicChuaDat(b)
	for s, X in next, b, nil do
		if string.find(s, "RelicModel") and (CheckRelicChuaDat(X)) then
			return X, s
		end
	end
end
function GetRelicChuanbiDat(b)
	for s, X in next, b, nil do
		if
			string.find(s, "RelicModel")
			and (X.PrimaryPart:FindFirstChild("AlignPosition"))
			and (CheckRelicChuaDat(X))
		then
			return X, s
		end
	end
end
function CheckModelTrialDraco()
	local b = {}
	v28 = workspace:WaitForChild("Map"):WaitForChild("DracoTrial")
	local s = {
		"Relic1",
		"Relic2",
		"Relic3",
		"EndRelic1",
		"EndRelic2",
		"EndRelic3",
		"Door1",
		"Door2",
		"Door3",
		"Brazier1",
		"Brazier2",
		"Brazier3",
		"Center",
		"EndPlatform",
		"TeleportOut",
	}
	for X, X in pairs(s) do
		b[X] = v28:FindFirstChild(X, true)
	end
	local X, g, R = next, workspace._WorldOrigin:GetChildren()
	for l, l in X, g, R do
		if l:IsA("Model") and l.Name == "Relic" then
			s = l:FindFirstChildWhichIsA("MeshPart")
			if s.Color == Color3.fromRGB(132, 203, 0) then
				b.RelicModel1 = l
			end
			if s.Color == Color3.fromRGB(232, 106, 110) then
				b.RelicModel2 = l
			end
			if s.Color == Color3.fromRGB(191, 153, 0) then
				b.RelicModel3 = l
			end
		end
	end
	return b
end
getgenv().StatusGearDraco = RaceDracoSection.CreateLabel({ Title = "Acient One Draco Status" })
ToggleAutoTrialDraco = RaceDracoSection.CreateToggle(
	{ Title = "Auto Trial Draco", Desc = nil, Default = Settings["Auto Trial Draco"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Auto Trial Draco"] and (task.wait(0.1)) do
					local s, s = pcall(function()
						if
							t:DistanceFromCharacter(workspace._WorldOrigin.Locations["Trial of Flames"].Position)
							<= 3000
						then
							if workspace.Map.DracoTrial.TrialDoor.DoorTouch:FindFirstChild("TouchInterest") then
								getgenv().DoneTrialDraco = true
								toTarget(workspace.Map.DracoTrial.TrialDoor.DoorTouch.CFrame)
								wait(2)
								return
							end
							if game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
								local X = CheckModelTrialDraco()
								local g, R = GetRelicChuaDat(X)
								local l, S = GetRelicChuanbiDat(X)
								if l then
									local l = X["EndRelic" .. S:split("RelicModel")[2]]
									local S = l:FindFirstChildWhichIsA("ProximityPrompt", true)
									if t:DistanceFromCharacter(l.WorldPivot.Position) > 8 then
										toTarget(l.WorldPivot)
									else
										wait(2)
										fireproximityprompt(S)
										wait(2)
									end
								elseif g then
									local g = X["Relic" .. R:split("RelicModel")[2]]
									local X = g:FindFirstChildWhichIsA("ProximityPrompt", true)
									if t:DistanceFromCharacter(g.WorldPivot.Position) > 8 then
										toTarget(g.WorldPivot)
									else
										wait(2)
										fireproximityprompt(X)
										wait(2)
									end
								end
							else
								game.ReplicatedStorage.Remotes.DracoTrial:InvokeServer()
								wait(3)
							end
						else
							if getgenv().DoneTrialDraco then
								A.CreateNoti({ Title = "Cafe hub", Desc = "Done Trial", ShowTime = 5 })
								getgenv().DoneTrialDraco = false
								ToggleAutoTrialDraco:SetStage(false)
								return
							end
							if game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland") then
								if workspace.Map.PrehistoricIsland:FindFirstChild("TrialTeleport") then
									toTarget(workspace.Map.PrehistoricIsland.TrialTeleport.CFrame)
								else
									local X = DetectNpc("Fossil Expert")
									if X then
										toTarget(X.HumanoidRootPart.CFrame)
										return
									end
								end
							else
								A.CreateNoti({
									Title = "Cafe hub",
									Desc = "Not have Prehistoric Island",
									ShowTime = 5,
								})
								wait(5)
							end
						end
					end)
					if s then
						print(s)
					end
				end
			end)
		end
		SaveSettings("Auto Trial Draco", b)
	end
)
function DetectRockVolcano()
	local b, s, X = next, workspace.Map.PrehistoricIsland.Core.VolcanoRocks:GetChildren()
	local g, R = 1 / 0
	for _i39, S in b, s, X do
		if
			S.Name == "Rock"
			and (S:FindFirstChild("VFXLayer"))
			and (S.VFXLayer:FindFirstChild("Specs"))
			and S.VFXLayer.Specs.Enabled
		then
			local l = t:DistanceFromCharacter(S.WorldPivot.Position)
			if g > l then
				g, R = l, S
			end
		end
	end
	return R
end
function AutoUseSkillFixLava(b)
	b = Settings["Select Weapons Fix Lava"] or {}
	local s, X, g, R, l =
		b.Melee and (NameWeapon("Melee", true)) or false,
		b.Sword and (NameWeapon("Sword", true)) or false,
		b["Blox Fruit"] and (NameWeapon("Blox Fruit", true)) or false,
		b.Gun and (NameWeapon("Gun", true)) or false,
		game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills
	if s and not l:FindFirstChild(s.Name) then
		equiptool(s.Name)
		return
	end
	if X and not l:FindFirstChild(X.Name) then
		equiptool(X.Name)
		return
	end
	if g and not l:FindFirstChild(g.Name) then
		equiptool(g.Name)
		return
	end
	if R and not l:FindFirstChild(R.Name) then
		equiptool(R.Name)
		return
	end
	l = (function() if s and (CheckCDSkillTransformation(s, Settings["Select Skills " .. s.ToolTip]))
		then return (CheckCDSkillTransformation(s, Settings["Select Skills " .. s.ToolTip]))
		else return (function() if X and (CheckCDSkillTransformation(X, Settings["Select Skills " .. X.ToolTip]))
			then return (CheckCDSkillTransformation(X, Settings["Select Skills " .. X.ToolTip]))
			else return (function() if R and (CheckCDSkillTransformation(R, Settings["Select Skills " .. R.ToolTip]))
				then return (CheckCDSkillTransformation(R, Settings["Select Skills " .. R.ToolTip]))
				else return (function() if g and (CheckCDSkillTransformation(g, Settings["Select Skills " .. g.ToolTip]))
					then return (CheckCDSkillTransformation(g, Settings["Select Skills " .. g.ToolTip]))
					else return nil end end)() end end)() end end)() end end)()
	if l then
		X = l.Parent.Name
		equiptool(X)
		if t.Character:FindFirstChild(X) then
			game:GetService("VirtualInputManager"):SendKeyEvent(true, l.Name, false, game)
			if Settings["Use skill fast dont hold"] then
				task.wait(0.05)
			else
				task.wait(HoldDelay(l.Name, X))
			end
			game:GetService("VirtualInputManager"):SendKeyEvent(false, l.Name, false, game)
		end
	end
end
function DetectLava()
	local b, s, X = next, workspace.Map.PrehistoricIsland:GetDescendants()
	for g, g in b, s, X do
		if g.Name == "TouchInterest" and g.Parent.Name ~= "TrialTeleport" then
			return true
		end
	end
end
function DetectGolem()
	for b, b in ipairs(game.workspace.Enemies:GetChildren()) do
		if
			b.Name == "Lava Golem"
			and (IsMobAlive(b))
			and t:DistanceFromCharacter(b.HumanoidRootPart.Position) <= 1500
		then
			return b
		end
	end
end
function DeleteLava()
	local b, s, X = next, workspace.Map.PrehistoricIsland.Core.InteriorLava:GetChildren()
	for g, g in b, s, X do
		g:Destroy()
	end
end
function DetectPositionVolcano()
	local b, s, X, g =
		{ [1] = workspace.Map.PrehistoricIsland.Core.PrehistoricRelic.Skull.Position },
		next,
		workspace.Map.PrehistoricIsland:GetDescendants()
	for R, R in s, X, g do
		if R:IsA("MeshPart") and R.MeshId == "rbxassetid://87519803677536" and math.floor(R.Position.Y) == 293 then
			b[2] = R.Position
		end
		if R:IsA("MeshPart") and R.MeshId == "rbxassetid://9664674474" and math.floor(R.Position.Y) == 234 then
			b[3] = R.Position
		end
		if R:IsA("MeshPart") and R.MeshId == "rbxassetid://14130842310" and math.floor(R.Position.Y) == 266 then
			b[4] = R.Position
		end
		if R:IsA("MeshPart") and R.MeshId == "rbxassetid://15672470777" and math.floor(R.Position.Y) == 86 then
			b[5] = R.Position
		end
		if R:IsA("MeshPart") and R.MeshId == "rbxassetid://5159878936" and math.floor(R.Position.Y) == 261 then
			b[6] = R.Position
		end
		if R:IsA("MeshPart") and R.MeshId == "rbxassetid://138849514693209" and math.floor(R.Position.Y) == 242 then
			b[7] = R.Position
		end
		if R:IsA("MeshPart") and R.MeshId == "rbxassetid://87519803677536" and math.floor(R.Position.Y) == 279 then
			b[8] = R.Position
		end
	end
	return b
end
function CheckPosnearRock(b, s)
	local X, g = 1 / 0
	local R = 0
	for l, S in next, b, nil do
		local b = Vector3.new(S.X, 0, S.Z)
		local I = (Vector3.new(s.Position.X, 0, s.Position.Z) - b).Magnitude
		if X > I then
			X, g, R = I, S, l
		end
	end
	return g, R
end
local b, s, X =
	false,
	1,
	{
		[273] = CFrame.new(40, 0, 0),
		[286] = CFrame.new(40, 0, 0),
		[246] = CFrame.new(0, -40, 0),
		[486] = CFrame.new(40, 0, 0),
		[364] = CFrame.new(40, 0, 0),
		[682] = CFrame.new(0, 0, -40),
		[490] = CFrame.new(0, 40, 0),
		[691] = CFrame.new(40, 0, 0),
		[502] = CFrame.new(-40, 0, 0),
		[256] = CFrame.new(-40, 0, 0),
		[290] = CFrame.new(0, 40, 0),
		[427] = CFrame.new(0, 40, 0),
		[692] = CFrame.new(0, 0, 40),
		[316] = CFrame.new(0, 40, 0),
		[481] = CFrame.new(0, 40, 0),
		[594] = CFrame.new(0, 40, 0),
		[649] = CFrame.new(40, 0, 0),
		[285] = CFrame.new(0, -40, 0),
		[250] = CFrame.new(0, 40, 0),
		[454] = CFrame.new(-40, 0, 0),
	}
function BuyGearDracoV4()
	if string.find(CheckAcientOneDracoStatus(), "Can Buy Gear") then
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
	end
end
function FullyDraco()
	if not Settings["Auto Turn On V4"] then
		m:SetStage(true)
	end
	if not Settings["Auto Choose Gears"] and getgenv().ToggleAutoChooseGears then
		getgenv().ToggleAutoChooseGears:SetStage(true)
	end
	if CheckAcientOneDracoStatus() == "Ready For Trial" then
		if getgenv().WaitingjoinTrial then
			wait(5)
			getgenv().WaitingjoinTrial = false
		end
		if t:DistanceFromCharacter(workspace._WorldOrigin.Locations["Trial of Flames"].Position) <= 3000 then
			if workspace.Map.DracoTrial.TrialDoor.DoorTouch:FindFirstChild("TouchInterest") then
				getgenv().DoneTrialDraco = true
				toTarget(workspace.Map.DracoTrial.TrialDoor.DoorTouch.CFrame)
				wait(2)
				return
			end
			if game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
				local g = CheckModelTrialDraco()
				local R, m = GetRelicChuaDat(g)
				local l, S = GetRelicChuanbiDat(g)
				if l then
					local l = g["EndRelic" .. S:split("RelicModel")[2]]
					local S = l:FindFirstChildWhichIsA("ProximityPrompt", true)
					if t:DistanceFromCharacter(l.WorldPivot.Position) > 8 then
						toTarget(l.WorldPivot)
					else
						wait(2)
						fireproximityprompt(S)
						wait(2)
					end
				elseif R then
					local R = g["Relic" .. m:split("RelicModel")[2]]
					local g = R:FindFirstChildWhichIsA("ProximityPrompt", true)
					if t:DistanceFromCharacter(R.WorldPivot.Position) > 8 then
						toTarget(R.WorldPivot)
					else
						wait(2)
						fireproximityprompt(g)
						wait(2)
					end
				end
			else
				game.ReplicatedStorage.Remotes.DracoTrial:InvokeServer()
				wait(3)
			end
		else
			if getgenv().DoneTrialDraco then
				wait(5)
				getgenv().DoneTrialDraco = false
				return
			end
			if not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland") then
				getgenv().RespawnVolcano = true
				getgenv().turnoffnoclipBoatt = true
				if not CheckItemInventory("Volcanic Magnet") and not Settings["Ignore Craft Volcanic Magnet Draco"] then
					if getgenv().dacoMagnet then
						local g = tick()
						repeat
							wait()
						until tick() - g >= 5 or (game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland"))
						getgenv().dacoMagnet = false
						return
					end
					if not CheckCountItem("Scrap Metal", 10) then
						local g = { "Jungle Pirate", "Musketeer Pirate" }
						local R = DetectMob(g)
						if not R then
							if typeof(g) == "table" then
								if #N >= #g then
									N = {}
									return
								end
								local m = DetectPartSpawnMob(DetectNameTablePart(g))
								if m then
									table.insert(N, DetectNameTablePart(g))
									repeat
										wait()
										toTarget(m.CFrame * CFrame.new(0, 60, 0))
									until (m.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
										or (DetectMob(g))
										or not Settings["Fully Trial Draco"]
									wait(1)
								end
							end
						else
							repeat
								task.wait()
								sizepart(R)
								BringMob(R)
								UsedualFlock()
								ClickM1(R)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
								end
							until not IsMobAlive(R) or not Settings["Fully Trial Draco"]
						end
						return
					elseif not CheckCountItem("Blaze Ember", 15) then
						local g = workspace.NPCs:FindFirstChild("Dragon Hunter")
							or (game:GetService("ReplicatedStorage").NPCs:FindFirstChild("Dragon Hunter"))
							or NPCManager.getNPCsByName("Dragon Hunter")[1]._modelState._instance
						if not getgenv().QuestHunterDragon then
							if t:DistanceFromCharacter(g.HumanoidRootPart.Position) > 8 then
								toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
							else
								local g = game:GetService("ReplicatedStorage")
									:WaitForChild("Modules")
									:WaitForChild("Net")
									:WaitForChild("RF/DragonHunter")
									:InvokeServer(unpack({ [1] = { Context = "Check" } }))
								if not g or g and not g.Text then
									getgenv().QuestHunterDragon = game:GetService("ReplicatedStorage")
										:WaitForChild("Modules")
										:WaitForChild("Net")
										:WaitForChild("RF/DragonHunter")
										:InvokeServer(unpack({ [1] = { Context = "RequestQuest" } })).Text
								else
									getgenv().QuestHunterDragon = g.Text
								end
							end
						else
							local g = DetectEmberTemplate()
							if g then
								Instance.new("IntValue", g).Name = "Ignored"
								repeat
									wait()
									toTarget(g.Part.CFrame)
								until not g or not g.Parent
								return
							end
							if string.find(getgenv().QuestHunterDragon, "Hydra Enforcers") then
								local R = DetectMob("Hydra Enforcer")
								if not R then
									local m = DetectPartSpawnMob("Hydra Enforcer", true)
									if m then
										Instance.new("IntValue", m).Name = "Ignored"
										repeat
											wait()
											toTarget(m.CFrame * CFrame.new(0, 60, 0))
										until (m.Position - t.Character.HumanoidRootPart.Position).Magnitude
												<= 100
											or (DetectMob("Hydra Enforcer"))
											or not Settings["Fully Trial Draco"]
											or g
										wait(1)
									else
										DeleteIgnoredMobSpawn()
									end
								else
									repeat
										task.wait()
										sizepart(R)
										BringMob(R)
										UsedualFlock()
										ClickM1(R)
										if Settings["Select Weapon"] == "Blox Fruit" then
											toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
										else
											toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
										end
									until not IsMobAlive(R) or not Settings["Fully Trial Draco"] or g
								end
							elseif string.find(getgenv().QuestHunterDragon, "Venomous Assailants") then
								local R = DetectMob("Venomous Assailant")
								if not R then
									local m = DetectPartSpawnMob("Venomous Assailant", true)
									if m then
										Instance.new("IntValue", m).Name = "Ignored"
										repeat
											wait()
											toTarget(m.CFrame * CFrame.new(0, 60, 0))
										until (m.Position - t.Character.HumanoidRootPart.Position).Magnitude
												<= 100
											or (DetectMob("Venomous Assailant"))
											or not Settings["Fully Trial Draco"]
											or g
										wait(1)
									else
										DeleteIgnoredMobSpawn()
									end
								else
									repeat
										task.wait()
										sizepart(R)
										BringMob(R)
										UsedualFlock()
										ClickM1(R)
										if Settings["Select Weapon"] == "Blox Fruit" then
											toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
										else
											toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
										end
									until not IsMobAlive(R) or not Settings["Fully Trial Draco"] or g
								end
							elseif string.find(getgenv().QuestHunterDragon, "trees") then
								local R, m = workspace.CurrentCamera, DetectTree()
								if m then
									Instance.new("IntValue", m).Name = "Ignored"
									local l = tick()
									repeat
										wait()
										local S = m.WorldPivot.Position
										if t:DistanceFromCharacter(S) < 50 then
											AutoAllSkill()
										end
										if m:FindFirstChild("Meshes/plant1_Icosphere", true) then
											toTarget(m.WorldPivot)
											getgenv().AimPos = m.WorldPivot
											G.Hit = CFrame.new(R.CFrame.Position, S)
											G.Target = m
										else
											local S, I =
												(m.WorldPivot * CFrame.new(5, -20, 0)).Position,
												(m.WorldPivot * CFrame.new(0, -20, 0)).Position
											toTarget(CFrame.new(S))
											getgenv().AimPos = CFrame.new(I)
											G.Hit = CFrame.new(R.CFrame.Position, I)
											G.Target = m
										end
									until not m
										or not m.Parent
										or not Settings["Fully Trial Draco"]
										or g
										or (m:GetAttribute("AlreadyDestroyedClient"))
										or tick() - l >= 15
								end
							end
						end
						return
					end
					if CheckCountItem("Scrap Metal", 10) and (CheckCountItem("Blaze Ember", 15)) then
						game:GetService("ReplicatedStorage").Modules.Net
							:FindFirstChild("RF/Craft")
							:InvokeServer(unpack({ [1] = "Craft", [2] = "Volcanic Magnet", [3] = 1, [4] = {} }))
						wait(2)
					end
				else
					getgenv().dacoMagnet = true
					if
						not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland")
						and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
						and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
					then
						local g = checkboat()
						if not g or g and t:DistanceFromCharacter(g.VehicleSeat.Position) >= 4000 then
							local R = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
							if (R.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
								if (R.Position - t.Character.HumanoidRootPart.Position).Magnitude > 1000 then
									if
										not t:GetAttribute("CurrentLocation")
										or t:GetAttribute("CurrentLocation") ~= "Tiki Outpost"
									then
										if
											game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value
												== "Tiki"
											or game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value
												== "Tiki2"
										then
											t.Character.Humanoid.Health = 0
											return
										end
									end
								end
								toTarget(R)
							else
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer("BuyBoat", "PirateBrigade")
								wait(3)
							end
						elseif t.Character.Humanoid.Sit then
							task.spawn(function()
								NoclipBoat(g)
							end)
							local R = CFrame.new(-118834.515625, g.WorldPivot.Y, -78.9505844116211)
								* CFrame.new(0, 0, 99999999)
							manageTween(g.VehicleSeat, R, 350, "TweenBoat")
						else
							if getgenv().TweenBoat then
								getgenv().TweenBoat:Pause()
								getgenv().TweenBoat:Cancel()
							end
							toTarget(g.VehicleSeat.CFrame)
						end
					end
				end
			else
				if getgenv().turnoffnoclipBoatt then
					getgenv().turnoffnoclipBoatt = false
					local g = checkboat()
					if g then
						TurnOffNoclipBoat(g)
					end
				end
				if getgenv().RespawnVolcano and Settings["Webhook Find Prehistoric Island"] then
					getgenv().RespawnVolcano = false
					WebhookFindVolcano()
				end
				if getgenv().TweenBoat then
					getgenv().TweenBoat:Pause()
					getgenv().TweenBoat:Cancel()
				end
				if
					not t:GetAttribute("CurrentLocation")
					or t:GetAttribute("CurrentLocation") ~= "Prehistoric Island"
				then
					local g = DetectNpc("Fossil Expert")
					if g then
						toTarget(g.HumanoidRootPart.CFrame)
						return
					end
				end
				if workspace.Map.PrehistoricIsland:FindFirstChild("TrialRock", true).Transparency == 1 then
					getgenv().WaitingjoinTrial = true
					toTarget(workspace.Map.PrehistoricIsland.TrialTeleport.CFrame)
					return
				end
				if DetectLava() then
					local g, R, m = next, workspace.Map.PrehistoricIsland:GetDescendants()
					for l, l in g, R, m do
						if l.Name == "TouchInterest" and l.Parent.Name ~= "TrialTeleport" then
							l:Destroy()
						end
					end
				end
				if #workspace.Map.PrehistoricIsland.Core.InteriorLava:GetChildren() > 0 then
					DeleteLava()
				end
				if
					not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
					and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
				then
					if
						workspace.Map.PrehistoricIsland.Core:FindFirstChild("ActivationPrompt")
						and (workspace.Map.PrehistoricIsland.Core.ActivationPrompt:FindFirstChild("ProximityPrompt"))
					then
						toTarget(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.CFrame)
						if
							t:DistanceFromCharacter(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.Position) < 8
						then
							fireproximityprompt(
								workspace.Map.PrehistoricIsland.Core.ActivationPrompt.ProximityPrompt,
								1
							)
							wait(3)
						end
						return
					elseif
						not workspace.Map.PrehistoricIsland.Core:FindFirstChild("ActivationPrompt")
						and not workspace.Map.PrehistoricIsland.Core:FindFirstChild("FossilExpertSpawn")
					then
						local g = DetectNpc("Fossil Expert")
						if g then
							toTarget(g.HumanoidRootPart.CFrame)
							return
						end
					end
				else
					if b then
						local g = workspace.Map.PrehistoricIsland.Core.PrehistoricRelic.Skull
						repeat
							task.wait()
							toTarget(g.Position, g.CFrame)
						until t:DistanceFromCharacter(g.Position) <= 200 or (DetectGolem()) or (DetectRockVolcano())
						b = false
						return
					end
					local g = DetectGolem()
					if g then
						repeat
							task.wait()
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 20, 7))
							if
								Settings["Select Method Kill Golem"] == "Instant Kill [ Risk and can bug no die mob ]"
							then
								if t:DistanceFromCharacter(g.HumanoidRootPart.Position) < 50 then
									KillRaidEnemy()
								end
							else
								equiptool(NameWeapon(Settings["Select Weapon Kill Golem"] or "Melee"))
								getgenv().ClickM1Volcano(g)
							end
							if not getgenv().KillMobRaid and Settings["Kill Aura Only Raid And Volcano"] then
								getgenv().KillMobRaid = true
								local R = Settings["Time Delay Kill"] or 5
								g.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
								delay(R, function()
									getgenv().KillMobRaid = false
								end)
							end
						until not IsMobAlive(g)
							or not Settings["Fully Trial Draco"]
							or not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland")
							or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
								and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
					end
					g = DetectRockVolcano()
					if g then
						if Settings["Fix Volcano Safe"] then
							local R = DetectPositionVolcano()
							local m, m = CheckPosnearRock(R, t.Character.HumanoidRootPart)
							if t:DistanceFromCharacter((CheckPosnearRock(R, g.WorldPivot))) >= 400 then
								s = m + 1
								if m >= 7 then
									s = 1
								end
								local m = R[s]
								toTarget(CFrame.new(m))
							else
								local R = X[math.floor(g.WorldPivot.Position.Y)]
								repeat
									task.wait()
									if t:DistanceFromCharacter((g.WorldPivot * R).Position) > 8 then
										toTarget(g.WorldPivot * R)
									end
									if t:DistanceFromCharacter(g.WorldPivot.Position) < 100 then
										AutoUseSkillFixLava()
									end
									getgenv().AimPos = g.WorldPivot
									local m = workspace.CurrentCamera
									G.Hit = g.WorldPivot
									G.Target = g
								until not g
									or not g.Parent
									or not Settings["Fully Trial Draco"]
									or not g.VFXLayer.Specs.Enabled
									or (DetectGolem())
									or not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland")
									or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
										and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
								R = DetectGolem()
								if not R then
									b = true
								end
								wait(1)
							end
						else
							local R = X[math.floor(g.WorldPivot.Position.Y)]
							repeat
								task.wait()
								if t:DistanceFromCharacter((g.WorldPivot * R).Position) > 8 then
									toTarget(g.WorldPivot * R)
								end
								if t:DistanceFromCharacter(g.WorldPivot.Position) < 100 then
									AutoUseSkillFixLava()
								end
								getgenv().AimPos = g.WorldPivot
								local m = workspace.CurrentCamera
								G.Hit = g.WorldPivot
								G.Target = g
							until not g
								or not g.Parent
								or not Settings["Fully Trial Draco"]
								or not g.VFXLayer.Specs.Enabled
								or (DetectGolem())
								or not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland")
								or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
									and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
							R = DetectGolem()
							if not R then
								b = true
							end
						end
					end
				end
			end
		end
	elseif string.find(CheckAcientOneDracoStatus(), "Can Buy Gear") then
		BuyGearDracoV4()
	else
		local g = DetectMob(e)
		if g then
			repeat
				task.wait()
				sizepart(g)
				BringMob(g)
				UsedualFlock()
				ClickM1(g)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(g) or not Settings["Fully Trial Draco"]
		elseif typeof(e) == "table" then
			if #N >= #e then
				N = {}
				return
			end
			local g = DetectPartSpawnMob(DetectNameTablePart(e))
			if g then
				table.insert(N, DetectNameTablePart(e))
				repeat
					wait()
					toTarget(g.CFrame * CFrame.new(0, 60, 0))
				until (g.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
					or (DetectMob(e))
					or not Settings["Fully Trial Draco"]
				wait(1)
			end
		else
			local g = DetectPartSpawnMob(e, true)
			if g then
				Instance.new("IntValue", g).Name = "Ignored"
				repeat
					wait()
					toTarget(g.CFrame * CFrame.new(0, 60, 0))
				until (g.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
					or (DetectMob(e))
					or not Settings["Fully Trial Draco"]
				wait(1)
			else
				DeleteIgnoredMobSpawn()
			end
		end
	end
end
RaceDracoSection.CreateToggle(
	{
		Title = "Fully Trial Draco",
		Desc = "Auto Craft and Auto Find and Auto Attack and Fix\10 Auto Trial and auto Train Race and Buy Gear and Choose Gear",
		Default = Settings["Fully Trial Draco"] or false,
	},
	function(g)
		if g then
			spawn(function()
				while Settings["Fully Trial Draco"] and (task.wait(0.1)) do
					local R, R = pcall(function()
						FullyDraco()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Fully Trial Draco", g)
	end
)
RaceDracoSection.CreateToggle(
	{
		Title = "Ignore Craft Volcanic Magnet [ Fully Draco ]",
		Desc = nil,
		Default = Settings["Ignore Craft Volcanic Magnet Draco"] or false,
	},
	function(g)
		SaveSettings("Ignore Craft Volcanic Magnet Draco", g)
	end
)
RaceDracoSection.CreateToggle(
	{ Title = "Auto Buy Gear Draco", Desc = nil, Default = Settings["Auto Buy Gear Draco"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Buy Gear Draco"] and (wait(0.3)) do
					pcall(function()
						BuyGearDracoV4()
					end)
				end
			end)
		end
		SaveSettings("Auto Buy Gear Draco", g)
	end
)
RaceDracoSection.CreateToggle(
	{ Title = "Auto Finish Train Draco Quest", Desc = nil, Default = Settings["Auto Finish Train Draco Quest"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Finish Train Draco Quest"] and (wait(0.1)) do
					pcall(function()
						if string.find(CheckAcientOneDracoStatus(), "Can Buy Gear") then
							BuyGearDracoV4()
						else
							local R = DetectMob(e)
							if R then
								repeat
									task.wait()
									sizepart(R)
									BringMob(R)
									UsedualFlock()
									ClickM1(R)
									if Settings["Select Weapon"] == "Blox Fruit" then
										toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
									else
										toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
									end
								until not IsMobAlive(R) or not Settings["Auto Finish Train Draco Quest"]
							elseif typeof(e) == "table" then
								if #N >= #e then
									N = {}
									return
								end
								local R = DetectPartSpawnMob(DetectNameTablePart(e))
								if R then
									table.insert(N, DetectNameTablePart(e))
									repeat
										wait()
										toTarget(R.CFrame * CFrame.new(0, 60, 0))
									until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
										or (DetectMob(e))
										or not Settings["Auto Finish Train Draco Quest"]
									wait(1)
								end
							else
								local R = DetectPartSpawnMob(e, true)
								if R then
									Instance.new("IntValue", R).Name = "Ignored"
									repeat
										wait()
										toTarget(R.CFrame * CFrame.new(0, 60, 0))
									until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
										or (DetectMob(e))
										or not Settings["Auto Finish Train Draco Quest"]
									wait(1)
								else
									DeleteIgnoredMobSpawn()
								end
							end
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Finish Train Draco Quest", g)
	end
)
RaceNormalSection = RaceMain.CreateSection("Race Normal")
function AutoMinkV2()
	local g = GetNearestChest()
	if g then
		local R
		repeat
			task.wait()
			if (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - g.Position).Magnitude <= 5 then
				if not R then
					R = (tick())
				elseif tick() - R >= 5 then
					Instance.new("IntValue", g).Name = "Ignored"
					wait(0.5)
				end
				game:GetService("VirtualInputManager"):SendKeyEvent(true, "Space", false, game)
				wait()
				game:GetService("VirtualInputManager"):SendKeyEvent(false, "Space", false, game)
				TweenManager.CancelCurrent()
			end
			toTarget(g.CFrame, true)
		until not g
			or not g.Parent
			or not Settings["Auto Upgrade Race V2-V3"]
			or (g:GetAttribute("IsDisabled"))
			or (g:FindFirstChild("Ignored"))
			or not g:FindFirstChild("TouchInterest")
	else
		local g = PathFindChest()
		if g then
			toTarget(g.Part.CFrame)
			if (g.Part.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100 or (GetNearestChest()) then
				Instance.new("IntValue", g).Name = "Ignored"
			end
		else
			for g, g in pairs(game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
				if g:FindFirstChild("Ignored") then
					g:FindFirstChild("Ignored"):Destroy()
				end
			end
		end
	end
end
function DetectSeabeast()
	local g, R, m = next, game:GetService("Workspace").SeaBeasts:GetChildren()
	for l, l in g, R, m do
		if l.Name == "SeaBeast1" then
			local g, R = l.HealthBBG.Frame.TextLabel.Text:gsub("/%d+,%d+", ""), l.HealthBBG.Frame.TextLabel.Text
			if
				tonumber(
					(((function() if string.find(g, ",") then return (R:gsub("%d+,%d+/", "")) else return (R:gsub("%d+/", "")) end end)()):gsub(",", ""))
				) >= 90000
			then
				return l
			end
		end
	end
	return false
end
function AutoFishV2()
	local g, R = DetectSeabeast(), checkboat()
	if not g then
		if not R then
			local m = CFrame.new(-11.94833755493164, 10.293913841247559, 2957.010498046875)
			if (m.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
				toTarget(m)
			else
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade")
			end
		else
			local m = CFrame.new(753.0653686523438, R.WorldPivot.Y, 6994.5146484375)
			if (R.VehicleSeat.Position - m.Position).Magnitude > 50 then
				R.VehicleSeat.CFrame = m
			elseif not t.Character.Humanoid.Sit then
				toTarget(R.VehicleSeat.CFrame)
			end
		end
	else
		repeat
			task.wait()
			TeleportSeaEvents(g)
			local R = g:FindFirstChild("HumanoidRootPart")
			getgenv().AimPos = CFrame.new(R.Position.X, 40, R.Position.Z)
			if t:DistanceFromCharacter(R.Position) < 400 then
				AutoAllSkill()
			end
		until not g or not g.Parent or g.Health.Value <= 0 or not Settings["Auto Upgrade Race V2-V3"]
	end
end
function CheckRace()
	local g, R =
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Wenlocktoad", "1"),
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "1")
	if game.Players.LocalPlayer.Character:FindFirstChild("RaceTransformed") then
		return " V4"
	end
	if g == -2 then
		return " V3"
	end
	if R == -2 then
		return " V2"
	end
	return " V1"
end
getgenv().Chests = {}
getgenv().BlBossHuman = {}
local g, R = {}, {}
function DetectPlayerAngel()
	for m, m in pairs(game:GetService("Players"):GetChildren()) do
		if
			m.Name ~= t.Name
			and (game:GetService("Workspace").Characters:FindFirstChild(m.Name))
			and m.Data.Race.Value == "Skypiea"
			and not table.find(g, m.Name)
			and (m.Character:FindFirstChild("Humanoid"))
			and m.Character.Humanoid.Health > 0
		then
			return m
		end
	end
end
function DetectPlayerGhoul()
	for m, m in pairs(game:GetService("Players"):GetChildren()) do
		if
			m.Name ~= t.Name
			and (game:GetService("Workspace").Characters:FindFirstChild(m.Name))
			and not table.find(R, m.Name)
			and (m.Character:FindFirstChild("Humanoid"))
			and m.Character.Humanoid.Health > 0
		then
			return m
		end
	end
end
function CheckSafezone(m)
	for l, l in pairs(game:GetService("Workspace")._WorldOrigin.SafeZones:GetChildren()) do
		if l:IsA("Part") then
			if
				(l.Position - m.HumanoidRootPart.Position).magnitude <= 400
				and m.Humanoid.Health / m.Humanoid.MaxHealth >= 0.9
			then
				return true
			end
		end
	end
	return false
end
function CheckPlayercantAttack(m)
	for _i40, S in pairs(game.Players.LocalPlayer.PlayerGui.Notifications:GetDescendants()) do
		if S:IsA("TextLabel") then
			if string.find(S.Text, "attack") and not S:FindFirstChild(m.Name) then
				local l = Instance.new("TextBox")
				l.Parent = S.Parent
				l.Name = m.Name
				S:Destroy()
				return true
			end
		end
	end
end
function UpgradeRaceV2AndV3()
	local m = CheckRace()
	if m == " V3" then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Done V3", ShowTime = 5 })
		wait(5)
		return
	end
	if game.PlaceId ~= getgenv().CheckPlaceId2 then
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ [1] = "TravelDressrosa" }))
		return
	end
	if m == " V1" then
		if t.Data.Beli.Value < 500000 then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Beli >= 500k", ShowTime = 5 })
			wait(5)
			return
		end
		if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "1") == 0 then
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "2")
		elseif game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "1") == 1 then
			if not DetectItemPlr("Flower 1") then
				toTarget(game:GetService("Workspace").Flower1.CFrame)
			elseif not DetectItemPlr("Flower 2") then
				toTarget(game:GetService("Workspace").Flower2.CFrame)
			elseif not DetectItemPlr("Flower 3") then
				local l = DetectMob("Swan Pirate")
				if not l then
					local S = "Swan Pirate"
					if typeof(S) == "table" then
						if #N >= 11 then
							N = {}
							return
						end
						local I = DetectPartSpawnMob(DetectNameTablePart(S))
						if I then
							table.insert(N, DetectNameTablePart(S))
							repeat
								wait()
								toTarget(I.CFrame * CFrame.new(0, 60, 0))
							until (I.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
								or (DetectMob(S))
								or not Settings["Auto Upgrade Race V2-V3"]
							wait(1)
						end
					else
						local I = DetectPartSpawnMob(S, true)
						if I then
							Instance.new("IntValue", I).Name = "Ignored"
							repeat
								wait()
								toTarget(I.CFrame * CFrame.new(0, 60, 0))
							until (I.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
								or (DetectMob(S))
								or not Settings["Auto Upgrade Race V2-V3"]
							wait(1)
						else
							DeleteIgnoredMobSpawn()
						end
					end
				else
					repeat
						task.wait()
						sizepart(l)
						BringMob(l)
						UsedualFlock()
						ClickM1(l)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(l.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(l.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
					until not IsMobAlive(l) or not Settings["Auto Upgrade Race V2-V3"]
				end
			end
		elseif game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "1") == 2 then
			if
				(CFrame.new(-2777.6001, 72.9661407, -3571.42285).Position - t.Character.HumanoidRootPart.Position).Magnitude
				< 8
			then
				toTarget(CFrame.new(-2777.6001, 72.9661407, -3571.42285))
			else
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Alchemist", "3")
			end
		else
			AutoQuestBarito()
		end
	else
		local l = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Wenlocktoad", "1")
		if l == 0 then
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Wenlocktoad", "2")
			return
		elseif l == 2 then
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Wenlocktoad", "3")
			return
		elseif l == -1 then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Beli >= 2m", ShowTime = 5 })
			wait(5)
			return
		end
		l = game:GetService("Players").LocalPlayer.Data.Race.Value .. m
		if l == "Human V2" then
			local m = not table.find(BlBossHuman, "Jeremy") and (CheckNameBoss("Jeremy"))
				or not table.find(BlBossHuman, "Orbitus") and (CheckNameBoss("Orbitus"))
				or not table.find(BlBossHuman, "Diamond") and (CheckNameBoss("Diamond"))
			if m then
				local S = CheckNameBoss(m.Name)
				if S then
					repeat
						task.wait()
						sizepart(S)
						UsedualFlock()
						ClickM1(S)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(S.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(S.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
					until not IsMobAlive(S)
					if not table.find(BlBossHuman, m.Name) then
						table.insert(BlBossHuman, m.Name)
					end
				end
			else
				A.CreateNoti({ Title = "Cafe hub", Desc = "Waiting Boss Spawn", ShowTime = 5 })
				wait(5)
			end
		elseif l == "Mink V2" then
			AutoMinkV2()
		elseif l == "Cyborg V2" then
			if not CheckFruitplr() then
				if TakeFruitInventory(true) then
					game:GetService("ReplicatedStorage").Remotes.CommF_
						:InvokeServer("LoadFruit", TakeFruitInventory(true))
				end
			end
		elseif l == "Fishman V2" then
			AutoFishV2()
		elseif l == "Skypiea V2" then
			local m = DetectPlayerAngel()
			if m then
				table.insert(g, m.Name)
				local g = tick()
				repeat
					wait()
					spawn(function()
						if game:GetService("Players").LocalPlayer.PlayerGui.Main.BottomHUDList.PvpDisabled.Visible then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EnablePvp")
						end
					end)
					spawn(function()
						getgenv().AimPos = CFrame.new(
							m.Character.HumanoidRootPart.CFrame.p,
							m.Character.HumanoidRootPart.Position + m.Character.HumanoidRootPart.Velocity / 1.2
						)
						if t:DistanceFromCharacter(m.Character.HumanoidRootPart.Position) < 50 then
							t.Character.HumanoidRootPart.CFrame = m.Character.HumanoidRootPart.CFrame
								* CFrame.new(0, 0, 3)
						else
							toTarget(m.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
						end
					end)
					spawn(function()
						if t:DistanceFromCharacter(m.Character.HumanoidRootPart.Position) < 50 then
							AutoAllSkill(true)
						end
					end)
				until tick() - g >= 70
					or not m.Character
					or not m.Character.Parent
					or m.Character.Humanoid.Health == 0
					or (CheckSafezone(m.Character))
					or (CheckPlayercantAttack(m.Character))
					or not Settings["Auto Upgrade Race V2-V3"]
			else
				HopServer()
				wait(5)
			end
		elseif l == "Ghoul V2" then
			local g = DetectPlayerGhoul()
			if g then
				table.insert(R, g.Name)
				local R = tick()
				repeat
					wait()
					spawn(function()
						if game:GetService("Players").LocalPlayer.PlayerGui.Main.BottomHUDList.PvpDisabled.Visible then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EnablePvp")
						end
					end)
					spawn(function()
						getgenv().AimPos = CFrame.new(
							g.Character.HumanoidRootPart.CFrame.p,
							g.Character.HumanoidRootPart.Position + g.Character.HumanoidRootPart.Velocity / 1.2
						)
						if t:DistanceFromCharacter(g.Character.HumanoidRootPart.Position) < 50 then
							t.Character.HumanoidRootPart.CFrame = g.Character.HumanoidRootPart.CFrame
								* CFrame.new(0, 0, 3)
						else
							toTarget(g.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
						end
					end)
					spawn(function()
						if t:DistanceFromCharacter(g.Character.HumanoidRootPart.Position) < 50 then
							AutoAllSkill(true)
						end
					end)
				until tick() - R >= 70
					or not g.Character
					or not g.Character.Parent
					or g.Character.Humanoid.Health == 0
					or (CheckSafezone(g.Character))
					or (CheckPlayercantAttack(g.Character))
					or not Settings["Auto Upgrade Race V2-V3"]
			else
				HopServer()
				wait(5)
			end
		end
	end
end
RaceNormalSection.CreateToggle(
	{ Title = "Auto Upgrade Race V2-V3", Desc = nil, Default = Settings["Auto Upgrade Race V2-V3"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Upgrade Race V2-V3"] and (wait(0.1)) do
					local R, R = pcall(function()
						UpgradeRaceV2AndV3()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Upgrade Race V2-V3", g)
	end
)
function BuyChipLaw()
	v354 = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2")
	if v354 == 1 then
		return true
	end
	if v354 == 0 then
		return false
	end
	if v354 == 2 then
		return true
	end
end
local g, R, m = 0, false, false
function DetectkeyCyborg(l)
	local S, I, _ = next, game:GetService("Players").LocalPlayer.PlayerGui.Notifications:GetChildren()
	for V, V in S, I, _ do
		if V.Name == "NotificationTemplate" and V.TranslateMe.Text == l then
			return true
		end
	end
end
ToggleAutoGetFullyCyborg = RaceNormalSection.CreateToggle(
	{ Title = "Auto Get Fully Cyborg", Desc = nil, Default = Settings["Auto Get Fully Cyborg"] or false },
	function(l)
		SaveSettings("Auto Get Fully Cyborg", l)
		if l and not Settings["Auto Get Cyborg"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Turn On Auto Get Cyborg plz", ShowTime = 5 })
		end
	end
)
RaceNormalSection.CreateToggle(
	{
		Title = "Auto Get Cyborg Hop Collect Chest",
		Desc = nil,
		Default = Settings["Auto Get Cyborg Hop Collect Chest"] or false,
	},
	function(l)
		SaveSettings("Auto Get Cyborg Hop Collect Chest", l)
	end
)
function GetCyborg()
	if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CyborgTrainer", "Check") == 2 then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Plz Turn Off", ShowTime = 5 })
		wait(5)
		return
	end
	if game.PlaceId ~= getgenv().CheckPlaceId2 then
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ [1] = "TravelDressrosa" }))
		return
	end
	if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CyborgTrainer", "Check") then
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CyborgTrainer", "Buy")
		return
	end
	if not m and not DetectItemPlr("Core Brain") then
		repeat
			wait(1)
			fireclickdetector(game:GetService("Workspace").Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
		until DetectkeyCyborg("{color1_Green}Please supply a {item1} to continue.{color1_/}")
			or (DetectkeyCyborg("{color1_Red}Microchip not found.{color1_/}"))
		local l = DetectkeyCyborg
		if l("{color1_Red}Microchip not found.{color1_/}") then
			R = false
		else
			local l = DetectkeyCyborg
			if l("{color1_Green}Please supply a {item1} to continue.{color1_/}") then
				R = true
			end
		end
		m = true
	end
	if Settings["Auto Get Fully Cyborg"] and not CheckNameBoss("Order") and not R then
		if not DetectItemPlr("Fist of Darkness") then
			if g >= 20 and Settings["Auto Get Cyborg Hop Collect Chest"] then
				if not getgenv().DelayHop then
					task.delay(5, function()
						getgenv().DelayHop = true
						spawn(function()
							HopLessAll()
						end)
						spawn(function()
							HopServer()
						end)
						getgenv().DelayHop = false
					end)
				end
				return
			end
			local m = GetNearestChest()
			if m then
				g = g + ( 1)
				local g
				repeat
					task.wait()
					if (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - m.Position).Magnitude <= 5 then
						if not g then
							g = (tick())
						elseif tick() - g >= 5 then
							Instance.new("IntValue", m).Name = "Ignored"
							wait(0.5)
						end
						game:GetService("VirtualInputManager"):SendKeyEvent(true, "Space", false, game)
						wait()
						game:GetService("VirtualInputManager"):SendKeyEvent(false, "Space", false, game)
						TweenManager.CancelCurrent()
					end
					toTarget(m.CFrame, true)
				until not m
					or not m.Parent
					or not Settings["Auto Get Cyborg"]
					or (m:GetAttribute("IsDisabled"))
					or (m:FindFirstChild("Ignored"))
					or not m:FindFirstChild("TouchInterest")
			else
				local g = PathFindChest()
				if g then
					toTarget(g.Part.CFrame)
					if
						(g.Part.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (GetNearestChest())
					then
						Instance.new("IntValue", g).Name = "Ignored"
					end
				else
					print("delete")
					for g, g in pairs(game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
						if g:FindFirstChild("Ignored") then
							g:FindFirstChild("Ignored"):Destroy()
						end
					end
				end
			end
		else
			wait(1)
			repeat
				wait()
				fireclickdetector(game:GetService("Workspace").Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
			until not DetectItemPlr("Fist of Darkness")
			wait(0.5)
			ToggleAutoGetFullyCyborg:SetStage(false)
			R = true
		end
		return
	end
	if R then
		if DetectItemPlr("Core Brain") then
			fireclickdetector(game:GetService("Workspace").Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
			return
		end
		local g = CheckNameBoss("Order")
		if g then
			repeat
				task.wait()
				sizepart(g)
				UsedualFlock()
				ClickM1(g)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(g) or not Settings["Auto Get Cyborg"]
		elseif not DetectItemPlr("Microchip") and game.Players.LocalPlayer.Data.Fragments.Value >= 1000 then
			BuyChipLaw()
			wait(2)
		elseif DetectItemPlr("Microchip") then
			fireclickdetector(game:GetService("Workspace").Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
		end
	end
end
RaceNormalSection.CreateToggle(
	{ Title = "Auto Get Cyborg", Desc = nil, Default = Settings["Auto Get Cyborg"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Get Cyborg"] and (wait(0.1)) do
					local R, R = pcall(function()
						GetCyborg()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Get Cyborg", g)
	end
)
function GetRaceGhoul()
	if game.PlaceId ~= getgenv().CheckPlaceId2 then
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ [1] = "TravelDressrosa" }))
		return
	end
	if
		game:GetService("Players").LocalPlayer.Data.Race.Value == "Ghoul"
		or game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "BuyCheck", 4, true) == 2
		or game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "Change", 4, true) == 1
	then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Plz Turn Off", ShowTime = 5 })
		wait(5)
		return
	end
	if not CheckCountItem("Ectoplasm", 100) then
		local g = { "Ship Deckhand", "Ship Steward", "Ship Officer", "Ship Engineer" }
		local R = DetectMob(g)
		if R then
			repeat
				task.wait()
				sizepart(R)
				BringMob(R)
				UsedualFlock()
				ClickM1(R)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(R) or not Settings["Auto Get Ghoul"]
		elseif typeof(g) == "table" then
			if #N >= #g then
				N = {}
				return
			end
			local R = DetectPartSpawnMob(DetectNameTablePart(g))
			if R then
				table.insert(N, DetectNameTablePart(g))
				repeat
					wait()
					toTarget(R.CFrame * CFrame.new(0, 60, 0))
				until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
					or (DetectMob(g))
					or not Settings["Auto Get Ghoul"]
				wait(1)
			end
		else
			local R = DetectPartSpawnMob(g, true)
			if R then
				Instance.new("IntValue", R).Name = "Ignored"
				repeat
					wait()
					toTarget(R.CFrame * CFrame.new(0, 60, 0))
				until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
					or (DetectMob(g))
					or not Settings["Auto Get Ghoul"]
				wait(1)
			else
				DeleteIgnoredMobSpawn()
			end
		end
		return
	end
	if DetectItemPlr("Hellfire Torch") then
		if
			(CFrame.new(
				918.615234,
				122.202454,
				33454.3789,
				-0.999998808,
				0,
				0.00172644004,
				0,
				1,
				0,
				-0.00172644004,
				0,
				-0.999998808
			).Position - t.Character.HumanoidRootPart.Position).Magnitude <= 8
		then
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer(unpack({ [1] = "Ectoplasm", [2] = "BuyCheck", [3] = 4 }))
			v352 = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 4)
		else
			toTarget(
				CFrame.new(
					918.615234,
					122.202454,
					33454.3789,
					-0.999998808,
					0,
					0.00172644004,
					0,
					1,
					0,
					-0.00172644004,
					0,
					-0.999998808
				)
			)
		end
	else
		local g = CheckNameBoss("Cursed Captain")
		if g then
			repeat
				task.wait()
				sizepart(g)
				UsedualFlock()
				ClickM1(g)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(g) or not Settings["Auto Get Ghoul"]
			wait(5)
		else
			if Settings["Hop Server Get Ghoul"] then
				SpecialHop("Cursed Captain")
			end
			A.CreateNoti({ Title = "Cafe hub", Desc = "Wating Boss Spawn", ShowTime = 5 })
			wait(5)
		end
	end
end
RaceNormalSection.CreateToggle(
	{ Title = "Hop Server Find Boss Cursed Captain", Desc = nil, Default = Settings["Hop Server Get Ghoul"] or false },
	function(g)
		SaveSettings("Hop Server Get Ghoul", g)
	end
)
RaceNormalSection.CreateToggle(
	{ Title = "Auto Get Ghoul", Desc = nil, Default = Settings["Auto Get Ghoul"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Get Ghoul"] and (wait(0.1)) do
					local R, R = pcall(function()
						GetRaceGhoul()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Get Ghoul", g)
	end
)
RaceV4Section = RaceMain.CreateSection("Race V4")
RaceV4Section.CreateToggle({ Title = "No Frog", Desc = nil, Default = Settings["No Frog"] or false }, function(g)
	if g then
		local R = game.Lighting
		R.FogEnd = 100000
		for m, m in pairs(R:GetDescendants()) do
			if m:IsA("Atmosphere") then
				m:Destroy()
			end
		end
	end
	SaveSettings("No Frog", g)
end)
RaceV4Section.CreateToggle(
	{ Title = "Teleport Acient Clock", Desc = nil, Default = Settings["Teleport Acient Clock"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Teleport Acient Clock"] and (wait()) do
					local R = game:GetService("Workspace").Map["Temple of Time"]:FindFirstChild("Prompt")
					if R then
						toTarget(R.CFrame)
					end
				end
			end)
		end
		SaveSettings("Teleport Acient Clock", g)
	end
)
function BuyGearV4()
	if string.find(CheckAcientOneStatus(), "Can Buy Gear") then
		game.ReplicatedStorage.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy")
		ResetRaceStatus()
	end
end
local g, R =
	CFrame.new(
		28576.4688,
		14935.9512,
		75.469101,
		-1,
		-4.22219593E-8,
		1.13133396E-8,
		0,
		-0.258819044,
		-0.965925813,
		4.37113883E-8,
		-0.965925813,
		0.258819044
	),
	0.2
function getBlueGear()
	if game.workspace.Map:FindFirstChild("MysticIsland") then
		for m, m in pairs(game.workspace.Map.MysticIsland:GetChildren()) do
			if m:IsA("MeshPart") and m.MeshId == "rbxassetid://10153114969" then
				return m
			end
		end
	end
end
function getHighestPoint()
	if not game.workspace.Map:FindFirstChild("MysticIsland") then
		return nil
	end
	for m, m in pairs(game:GetService("Workspace").Map.MysticIsland:GetDescendants()) do
		if m:IsA("MeshPart") then
			if m.MeshId == "rbxassetid://6745037796" then
				return m
			end
		end
	end
end
local m = { "Last Resort", "Agility", "Water Body", "Heavenly Blood", "Energy Core", "Heightened Senses" }
function CheckAbility()
	local l, S, I = next, game.Players.LocalPlayer.Backpack:GetChildren()
	for _, _ in l, S, I do
		if table.find(m, _.Name) then
			return true
		end
	end
	l, S, I = next, game.Players.LocalPlayer.Character:GetChildren()
	for _, _ in l, S, I do
		if table.find(m, _.Name) then
			return true
		end
	end
end
function CollectBlueGear()
	if not getHighestPoint() then
		local l = DetectNpc("Advanced Fruit Dealer")
		if l then
			toTarget(l.HumanoidRootPart.CFrame)
			return
		end
	end
	local l = getBlueGear()
	if l and not l.CanCollide and l.Transparency ~= 1 then
		if game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("Agility") then
			game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("Agility"):Destroy()
		end
		toTarget(getBlueGear().CFrame)
	elseif l and l.Transparency == 1 then
		if
			getHighestPoint()
			and (
					getHighestPoint().CFrame * CFrame.new(0, 211.88, 0).Position - t.Character.HumanoidRootPart.Position
				).Magnitude
				> 10
		then
			toTarget(getHighestPoint().CFrame * CFrame.new(0, 211.88, 0))
		else
			game.Players.LocalPlayer.CameraMode = "LockFirstPerson"
			game.Players.LocalPlayer.CameraMode = "Classic"
			local l = tick()
			repeat
				wait()
				game:GetService("Workspace").CurrentCamera.CFrame = CFrame.new(
					game:GetService("Workspace").CurrentCamera.CFrame.Position,
					game:GetService("Lighting"):GetMoonDirection()
						+ game:GetService("Workspace").CurrentCamera.CFrame.Position
				)
			until tick() - l >= 3
			game:GetService("VirtualInputManager"):SendKeyEvent(true, "T", false, game)
			task.wait(0.5)
			game:GetService("VirtualInputManager"):SendKeyEvent(false, "T", false, game)
			if
				not CheckAbility() and not game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("Agility")
			then
				l = game:GetService("ReplicatedStorage").FX.Agility:Clone()
				l.Parent = game.Players.LocalPlayer.Character.HumanoidRootPart
				l.Enabled = false
			end
			task.wait(1.5)
		end
	end
end
function PullLeverV4()
	if not CheckItemInventory("Valkyrie Helm") or not CheckItemInventory("Mirror Fractal") then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Not Valkyrie Helm or not Mirror Fractal", ShowTime = 5 })
		wait(5)
		return
	end
	if
		not game:GetService("ReplicatedStorage")
			:WaitForChild("Remotes")
			:WaitForChild("CommF_")
			:InvokeServer("CheckTempleDoor")
	then
		local l = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("RaceV4Progress", "Check")
		if l == 1 then
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("RaceV4Progress", "Begin")
			return
		elseif l == 2 then
			toTarget(CFrame.new(3032.780029296875, 2280.85107421875, -7325.47802734375))
			if
				(
					CFrame.new(3032.780029296875, 2280.85107421875, -7325.47802734375).Position
					- t.Character.HumanoidRootPart.Position
				).Magnitude < 8
			then
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("RaceV4Progress", "Teleport")
			end
			return
		elseif l == 3 then
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("RaceV4Progress", "Continue")
			return
		end
		if game:GetService("Workspace").Map:FindFirstChild("MysticIsland") and CheckClockTime() == "Night" then
			CollectBlueGear()
		elseif game:GetService("Workspace").Map:FindFirstChild("MysticIsland") and CheckClockTime() ~= "Night" then
			if not getHighestPoint() then
				l = DetectNpc("Advanced Fruit Dealer")
				if l then
					toTarget(l.HumanoidRootPart.CFrame)
					return
				end
			end
			if
				getHighestPoint()
				and (
						getHighestPoint().CFrame * CFrame.new(0, 211.88, 0).Position
						- t.Character.HumanoidRootPart.Position
					).Magnitude
					> 10
			then
				toTarget(getHighestPoint().CFrame * CFrame.new(0, 211.88, 0))
			end
		elseif
			not game:GetService("Workspace").Map:FindFirstChild("MysticIsland")
			and Settings["Hop Server [Trial Or Pull Lever]"]
		then
			SpecialHop("Mirage")
		end
	else
		local l = GetTempleOfTime()
		if not l then
			toTarget(CFrame.new(28282.5703125, 14896.8505859375, 105.1042709350586))
			return
		end
		if l.Lever.Lever.CFrame.Z > g.Z + R or l.Lever.Lever.CFrame.Z < g.Z - R then
			if (t.Character.HumanoidRootPart.Position - l.Lever.Part.Position).Magnitude > 10 then
				toTarget(l.Lever.Part.CFrame)
			else
				fireproximityprompt(l.Lever.Prompt.ProximityPrompt, 1)
			end
		else
			A.CreateNoti({ Title = "Cafe hub", Desc = "Done Pull Lever", ShowTime = 5 })
			wait(5)
		end
	end
end
RaceV4Section.CreateToggle(
	{ Title = "Auto Buy Gear", Desc = nil, Default = Settings["Auto Buy Gear"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Buy Gear"] and (wait(0.2)) do
					pcall(function()
						BuyGearV4()
					end)
				end
			end)
		end
		SaveSettings("Auto Buy Gear", g)
	end
)
RaceV4Section.CreateDropdown(
	{
		Title = "Select Gear V4",
		List = { "Alpha", "Omega" },
		Search = false,
		Selected = false,
		Default = Settings["Select Gear V4"] or "Omega",
	},
	function(g)
		SaveSettings("Select Gear V4", g)
	end
)
getgenv().ToggleAutoChooseGears = RaceV4Section.CreateToggle(
	{ Title = "Auto Choose Gears", Desc = nil, Default = Settings["Auto Choose Gears"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Choose Gears"] and (wait(0.3)) do
					local R, R = pcall(function()
						ChooseGearV4()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Choose Gears", g)
	end
)
RaceV4Section.CreateToggle(
	{ Title = "Auto Finish Train Quest", Desc = nil, Default = Settings["Auto Finish Train Quest"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Finish Train Quest"] and (task.wait()) do
					local R, R = pcall(function()
						if Settings["Stack Train With Trial Race"] and not CheckGoTrain() then
							return
						end
						TurnOnV4()
						BuyGearV4()
						local l = DetectMob(e)
						if l then
							repeat
								task.wait()
								sizepart(l)
								BringMob(l)
								UsedualFlock()
								ClickM1(l)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(l.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(l.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
								end
							until not IsMobAlive(l) or not Settings["Auto Finish Train Quest"] or not CheckGoTrain()
						elseif typeof(e) == "table" then
							if #N >= #e then
								N = {}
								return
							end
							local l = DetectPartSpawnMob(DetectNameTablePart(e))
							if l then
								table.insert(N, DetectNameTablePart(e))
								repeat
									wait()
									toTarget(l.CFrame * CFrame.new(0, 60, 0))
								until (l.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
									or (DetectMob(e))
									or not Settings["Auto Finish Train Quest"]
									or not CheckGoTrain()
								wait(1)
							end
						else
							local l = DetectPartSpawnMob(e, true)
							if l then
								Instance.new("IntValue", l).Name = "Ignored"
								repeat
									wait()
									toTarget(l.CFrame * CFrame.new(0, 60, 0))
								until (l.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
									or (DetectMob(e))
									or not Settings["Auto Finish Train Quest"]
									or not CheckGoTrain()
								wait(1)
							else
								DeleteIgnoredMobSpawn()
							end
						end
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Finish Train Quest", g)
	end
)
RaceV4Section.CreateToggle(
	{ Title = "Stack Train With Trial Race", Desc = nil, Default = Settings["Stack Train With Trial Race"] or false },
	function(g)
		SaveSettings("Stack Train With Trial Race", g)
	end
)
getgenv().TurnOffHOPSVPullAndTrial = RaceV4Section.CreateToggle(
	{
		Title = "Hop Server [Trial Or Pull Lever]",
		Desc = nil,
		Default = Settings["Hop Server [Trial Or Pull Lever]"] or false,
	},
	function(g)
		SaveSettings("Hop Server [Trial Or Pull Lever]", g)
	end
)
RaceV4Section.CreateToggle(
	{ Title = "Auto Pull Lever", Desc = nil, Default = Settings["Auto Pull Lever"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Pull Lever"] and (wait(0.1)) do
					pcall(function()
						PullLeverV4()
					end)
				end
			end)
		end
		SaveSettings("Auto Pull Lever", g)
	end
)
function DetectNameMulti(g)
	local R = {}
	if Settings["Select Players Multi"] and not g then
		for g, l in next, Settings["Select Players Multi"], nil do
			if l then
				R[g] = true
			end
		end
	end
	for g, g in pairs(game:GetService("Players"):GetChildren()) do
		if g.Name ~= t.Name and not table.find(R, g.Name) then
			R[g.Name] = false
		end
	end
	return R
end
DropdownSelectPlayerMulti = RaceV4Section.CreateDropdown(
	{
		Title = "Select Players Multi",
		List = PrepareMultiSelectList(DetectNameMulti(), Settings["Select Players Multi"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Players Multi"] or nil,
	},
	function(g, R)
		SaveSettings("Select Players Multi", g, R)
	end
)
RaceV4Section.CreateButton({ Title = "Refresh Player" }, function()
	DropdownSelectPlayerMulti:GetNewList(DetectNameMulti(true))
end)
RaceV4Section.CreateToggle(
	{ Title = "Multi Trial", Desc = nil, Default = Settings["Multi Trial"] or false },
	function(g)
		SaveSettings("Multi Trial", g)
	end
)
RaceV4Section.CreateToggle(
	{ Title = "Auto Reset Character", Desc = nil, Default = Settings["Auto Reset Character"] or false },
	function(g)
		SaveSettings("Auto Reset Character", g)
	end
)
ToggleAutoTrial = RaceV4Section.CreateToggle(
	{ Title = "Auto Trial", Desc = nil, Default = Settings["Auto Trial"] or false },
	function(g)
		SaveSettings("Auto Trial", g)
	end
)
RaceV4Section.CreateToggle(
	{
		Title = "Auto Turn On V3 Near Door",
		Desc = "will auto turn on race \10if have players near door",
		Default = Settings["Auto Turn On V3 Near Door"] or false,
	},
	function(g)
		SaveSettings("Auto Turn On V3 Near Door", g)
	end
)
KillTrialSection = RaceMain.CreateSection("Kill Trial")
KillTrialSection.CreateDropdown(
	{
		Title = "Select Weapon Attack Trial",
		List = { "Melee", "Sword", "Blox Fruit" },
		Search = true,
		Selected = false,
		Default = Settings["Select Weapon Attack Trial"] or nil,
	},
	function(g)
		SaveSettings("Select Weapon Attack Trial", g)
	end
)
KillTrialSection.CreateToggle(
	{
		Title = "Kill players When complete Trial",
		Desc = "Turn on before Start Attack and Turn on Auto Trial",
		Default = Settings["Kill players When complete Trial"] or false,
	},
	function(g)
		SaveSettings("Kill players When complete Trial", g)
	end
)
KillTrialSection.CreateToggle(
	{ Title = "Use Skill when Kill Player", Desc = nil, Default = Settings["Use Skill when Kill Player"] or false },
	function(g)
		SaveSettings("Use Skill when Kill Player", g)
	end
)
KillTrialSection.CreateToggle(
	{
		Title = "Just Use Skill when Player Active Ken",
		Desc = nil,
		Default = Settings["Just Use Skill when Player Active Ken"] or false,
	},
	function(g)
		SaveSettings("Just Use Skill when Player Active Ken", g)
	end
)
function DetectNameAbility(g)
	local R, l, S = next, g:GetChildren()
	for g, g in R, l, S do
		if table.find(m, g.Name) then
			return true
		end
	end
end
function GetOtherPlayerRaces()
	local g = {}
	for R, R in pairs(game:GetService("Players"):GetChildren()) do
		if R.Name ~= t.Name then
			g[R.Name] = R.Data.Race.Value
		end
	end
	return g
end
function CheckMultiPlayerNearDoor()
	local g, R, m = next, game.Workspace.Characters:GetChildren()
	local l = 0
	for _i41, I in g, R, m do
		local S = GetOtherPlayerRaces()[I.Name]
		l = (function() if S
				and (DetectNameAbility(I.HumanoidRootPart))
				and (
						I.HumanoidRootPart.Position
						- game:GetService("Workspace").Map["Temple of Time"][S .. "Corridor"].Door.Door.RightDoor.Union.Position
					).Magnitude
					< 100
			then return l + 1
			else return l end end)()
	end
	if l >= 2 then
		return true
	end
end
function CheckMultiAccount()
	local g = {}
	for R, R in pairs(game:GetService("Players"):GetChildren()) do
		if Settings["Select Players Multi"] and Settings["Select Players Multi"][R.Name] then
			g[R.Name] = R.Data.Race.Value
		end
	end
	return g
end
function CheckMultiTeleDoor()
	local g, R, m = next, game.Workspace.Characters:GetChildren()
	local l = 0
	for _i42, I in g, R, m do
		local S = CheckMultiAccount()[I.Name]
		l = (function() if S
				and (
						I.HumanoidRootPart.Position
						- game:GetService("Workspace").Map["Temple of Time"][S .. "Corridor"].Door.Door.RightDoor.Union.Position
					).Magnitude
					< 100
			then return l + 1
			else return l end end)()
	end
	if l >= 2 then
		return true
	end
end
function TrialHuman()
	if game:GetService("Workspace")._WorldOrigin.Locations:FindFirstChild("Trial of Strength") then
		StrengthPart = game:GetService("Workspace")._WorldOrigin.Locations["Trial of Strength"]
		if (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - StrengthPart.Position).Magnitude <= 1000 then
			for g, g in pairs(game.Workspace.Enemies:GetChildren()) do
				if IsMobAlive(g) and (g.HumanoidRootPart.Position - StrengthPart.Position).Magnitude <= 1000 then
					return g
				end
			end
		end
	end
end
function TrialGhoul()
	if game:GetService("Workspace")._WorldOrigin.Locations:FindFirstChild("Trial of Carnage") then
		if
			(
				game.Players.LocalPlayer.Character.HumanoidRootPart.Position
				- game:GetService("Workspace")._WorldOrigin.Locations["Trial of Carnage"].Position
			).Magnitude <= 1000
		then
			for g, g in pairs(game.Workspace.Enemies:GetChildren()) do
				if
					IsMobAlive(g)
					and (
							g.HumanoidRootPart.Position
							- game:GetService("Workspace")._WorldOrigin.Locations["Trial of Carnage"].Position
						).Magnitude
						<= 1000
				then
					return g
				end
			end
		end
	end
end
function GetSeaBeastTrial()
	if not game.Workspace.Map:FindFirstChild("FishmanTrial") then
		return
	end
	local g = (function() if game:GetService("Workspace")._WorldOrigin.Locations:FindFirstChild("Trial of Water")
		then return (game:GetService("Workspace")._WorldOrigin.Locations:FindFirstChild("Trial of Water"))
		else return nil end end)()
	if g then
		local R, m, l = next, game:GetService("Workspace").SeaBeasts:GetChildren()
		for S, S in R, m, l do
			if
				string.find(S.Name, "SeaBeast")
				and (S:FindFirstChild("HumanoidRootPart"))
				and (S.HumanoidRootPart.Position - g.Position).Magnitude <= 1500
			then
				if S.Health.Value > 0 then
					return S
				end
			end
		end
	end
end
getgenv().TrialDone = false
getgenv().KillAuraDone = false
function TeleportSeabeast2(g)
	if
		(Vector3.new(0, g:FindFirstChild("HumanoidRootPart").Position.Y, 0) - Vector3.new(0, -60, 0)).Magnitude <= 175
	then
		toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 200, 50))
	else
		toTarget(CFrame.new(g.HumanoidRootPart.Position.X, 140, g.HumanoidRootPart.Position.Z))
	end
end
function DetectPlayerKillName()
	local g, R, m, l = {}, next, game.Workspace.Characters:GetChildren()
	for S, S in R, m, l do
		if
			S:IsA("Model")
			and S.Name ~= game.Players.LocalPlayer.Name
			and (S:FindFirstChild("HumanoidRootPart"))
			and (S:FindFirstChild("Humanoid"))
			and S.Humanoid.Health > 0
			and (S.HumanoidRootPart.Position - Vector3.new(28718.068359375, 14887.5625, -60.5482177734375)).Magnitude
				<= 400
		then
			table.insert(g, S.Name)
		end
	end
	return g
end
getgenv().PlayerKillTrial = {}
getgenv().BlackListPlayerTrial = {}
function NameAttackTrial()
	for g, R in next, getgenv().PlayerKillTrial, nil do
		if not table.find(getgenv().BlackListPlayerTrial, R) then
			return R, g
		end
	end
end
function CheckCDSkill(g)
	if not game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills:FindFirstChild(g) then
		equiptool(g)
		return
	end
	local R, m, l = next, game:GetService("Players").LocalPlayer.PlayerGui.Main.Skills[g]:GetChildren()
	for g, g in R, m, l do
		if g:IsA("Frame") then
			if
				g.Name ~= "Template"
					and g.Title.TextColor3 == Color3.new(1, 1, 1)
					and g.Cooldown.Size == UDim2.new(0, 0, 1, -1)
				or g.Cooldown.Size == UDim2.new(1, 0, 1, -1)
			then
				return g
			end
		end
	end
end
function VerifyNearbyTrial()
	local g, R, m, l =
		{
			"Trial of the Machine",
			"Trial of Speed",
			"Trial of Strength",
			"Trial of Water",
			"Trial of the King",
			"Trial of Carnage",
			"Trial of Flames",
		},
		next,
		workspace._WorldOrigin.Locations:GetChildren()
	for S, S in R, m, l do
		if table.find(g, S.Name) and t:DistanceFromCharacter(S.Position) < 1500 then
			return true
		end
	end
end
function AutoTrialV4()
	if Settings["Auto Finish Train Quest"] and Settings["Stack Train With Trial Race"] and (CheckGoTrain()) then
		return
	end
	local g = game.Lighting.ClockTime
	if
		(CheckMoon() == "Full Moon" and not (g > 5 and g < 12) or CheckMoon() == "Next Night")
		and Settings["Hop Server [Trial Or Pull Lever]"]
	then
		if getgenv().TurnOffHOPSVPullAndTrial then
			getgenv().TurnOffHOPSVPullAndTrial:SetStage(false)
		end
		task.wait(3)
	elseif Settings["Hop Server [Trial Or Pull Lever]"] then
		HopServer()
		return
	end
	g = GetTempleOfTime()
	if not g and not VerifyNearbyTrial() then
		toTarget(CFrame.new(28282.5703125, 14896.8505859375, 105.1042709350586))
		return
	end
	if
		g and (g.FFABorder:FindFirstChild("Forcefield")) and g.FFABorder.Forcefield.Transparency == 1
		or (VerifyNearbyTrial())
	then
		if game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
			if VerifyNearbyTrial() and not getgenv().VerifyTrial then
				getgenv().VerifyTrial = true
			end
			repeat
				wait()
			until VerifyNearbyTrial()
				or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
			local R = game.Players.LocalPlayer.Data.Race.Value
			if R == "Human" then
				repeat
					task.wait()
					local m = TrialHuman()
					if m then
						repeat
							task.wait()
							sizepart(m)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(m.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
							else
								toTarget(m.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
							ClickM1(m)
							UsedualFlock()
						until not IsMobAlive(m)
							or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
							or (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - game:GetService(
									"Workspace"
								)._WorldOrigin.Locations["Trial of Strength"].Position).Magnitude
								> 1000
					end
				until not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
					or (
							game.Players.LocalPlayer.Character.HumanoidRootPart.Position
							- game:GetService("Workspace")._WorldOrigin.Locations["Trial of Strength"].Position
						).Magnitude
						> 1000
			elseif R == "Skypiea" then
				repeat
					task.wait()
					if
						game:GetService("Workspace")._WorldOrigin.Locations["Trial of the King"]
						and (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - game:GetService(
								"Workspace"
							)._WorldOrigin.Locations["Trial of the King"].CFrame.Position).Magnitude
							<= 1000
					then
						toTarget(game:GetService("Workspace").Map.SkyTrial.Model.FinishPart.CFrame)
						task.wait(3)
					end
				until not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
					or workspace.Map:FindFirstChild("Temple of Time") and workspace.Map["Temple of Time"].FFABorder.Forcefield.Transparency == 0
					or t:DistanceFromCharacter(game:GetService("Workspace").Map.SkyTrial.Model.FinishPart.Position)
						> 1000
			elseif R == "Fishman" then
				local m = (function() if game:GetService("Workspace")._WorldOrigin.Locations:FindFirstChild("Trial of Water")
					then return (game:GetService("Workspace")._WorldOrigin.Locations:FindFirstChild("Trial of Water"))
					else return nil end end)()
				if m and (m.Position - t.Character.HumanoidRootPart.Position).Magnitude < 1500 then
					local m = GetSeaBeastTrial()
					repeat
						task.wait()
						if m then
							local l = m:FindFirstChild("HumanoidRootPart")
							getgenv().AimPos = CFrame.new(l.Position.X, 40, l.Position.Z)
							TeleportSeabeast2(m)
							if t:DistanceFromCharacter(l.Position) < 400 then
								AutoAllSkill()
							end
						end
					until not m
						or not m.Parent
						or m.Health.Value == 0
						or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
						or workspace.Map:FindFirstChild("Temple of Time") and workspace.Map["Temple of Time"].FFABorder.Forcefield.Transparency == 0
						or t:DistanceFromCharacter(
								game:GetService("Workspace")._WorldOrigin.Locations
									:FindFirstChild("Trial of Water").Position
							)
							> 1000
				end
			elseif R == "Mink" then
				repeat
					task.wait()
					if
						(
							game.Players.LocalPlayer.Character.HumanoidRootPart.Position
							- game:GetService("Workspace")._WorldOrigin.Locations["Trial of Speed"].Position
						).Magnitude <= 1000
					then
						toTarget(game:GetService("Workspace").StartPoint.CFrame * CFrame.new(0, 2, 0))
					end
				until not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
					or t:DistanceFromCharacter(
							game:GetService("Workspace")._WorldOrigin.Locations
								:FindFirstChild("Trial of Speed").Position
						)
						> 1000
			elseif R == "Ghoul" then
				repeat
					task.wait()
					local m = TrialGhoul()
					if m then
						repeat
							task.wait()
							sizepart(m)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(m.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
							else
								toTarget(m.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
							UsedualFlock()
							ClickM1(m)
						until not IsMobAlive(m)
							or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
							or t:DistanceFromCharacter(
									game:GetService("Workspace")._WorldOrigin.Locations
										:FindFirstChild("Trial of Carnage").Position
								)
								> 1000
					end
				until not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
					or t:DistanceFromCharacter(
							game:GetService("Workspace")._WorldOrigin.Locations
								:FindFirstChild("Trial of Carnage").Position
						)
						> 1000
			elseif R == "Cyborg" then
				repeat
					task.wait()
					toTarget(CFrame.new(28282.5703125, 14896.8505859375, 105.1042709350586))
				until not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
			end
		else
			if not g then
				return
			end
			local R = g[t.Data.Race.Value .. "Corridor"].Door.Door.RightDoor.Union
			if t:DistanceFromCharacter(R.Position) > 8 then
				toTarget(R.CFrame)
			end
			if Settings["Multi Trial"] and (CheckMultiTeleDoor()) and t:DistanceFromCharacter(R.Position) <= 8 then
				game:service("VirtualInputManager"):SendKeyEvent(true, "T", false, game)
				task.wait()
				game:service("VirtualInputManager"):SendKeyEvent(false, "T", false, game)
				return
			end
			if Settings["Auto Turn On V3 Near Door"] and (CheckMultiPlayerNearDoor()) then
				game:service("VirtualInputManager"):SendKeyEvent(true, "T", false, game)
				task.wait()
				game:service("VirtualInputManager"):SendKeyEvent(false, "T", false, game)
			end
		end
	elseif getgenv().VerifyTrial then
		if not Settings["Multi Trial"] and not Settings["Auto Reset Character"] then
			Settings["Auto Trial"] = false
			ToggleAutoTrial:SetStage(false)
		end
		getgenv().VerifyTrial = false
	end
end
function PlayerTrial()
	local g = workspace.Map["Temple of Time"].FFABorder.Forcefield
	local R, m = g.Position, g.Size
	for _i43, S in pairs((workspace:FindPartsInRegion3(Region3.new(R - m / 2, R + m / 2), nil, 1 / 0))) do
		local l = S.Parent
		if l and (l:FindFirstChild("Humanoid")) then
			g = game.Players:GetPlayerFromCharacter(l)
			if g and g.Name ~= t.Name and g.Character.Humanoid.Health > 0 then
				return g.Character
			end
		end
	end
end
local g
function hasCooldownChanged(R)
	local m, l = R:GetAttributes(), g
	if not l then
		g = R:GetAttributes()
	end
	for R, l in next, m, nil do
		if
			(
				string.find(R, "GunCooldown")
				or (string.find(R, "MeleeCooldown"))
				or (string.find(R, "SwordCooldown"))
				or (string.find(R, "BloxFruitCooldown"))
			) and l > 0
		then
			if g[R] ~= l then
				g = m
				return true
			end
		end
	end
	return false
end
spawn(function()
	while task.wait(0.1) do
		pcall(function()
			if Settings["Kill players When complete Trial"] then
				if
					workspace.Map:FindFirstChild("Temple of Time")
					and workspace.Map["Temple of Time"].FFABorder.Forcefield.Transparency ~= 1
				then
					if game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
						local g, R = PlayerTrial(), false
						if g then
							repeat
								task.wait()
								task.spawn(function()
									if not game:GetService("Lighting").Blur.Enabled then
										game:GetService("VirtualInputManager"):SendKeyEvent(true, "E", false, game)
										task.wait()
										game:GetService("VirtualInputManager"):SendKeyEvent(false, "E", false, game)
										task.wait(3)
									end
									getgenv().AimPos = g.HumanoidRootPart.CFrame
								end)
								if hasCooldownChanged(g) then
									local m = tick()
									repeat
										task.wait()
										task.spawn(getgenv().AttackFunctionnhungSuperTrial)
										t.Character.HumanoidRootPart.CFrame = g.HumanoidRootPart.CFrame
											* CFrame.new(0, 50, 0)
									until tick() - m >= 0.75
									R = false
								else
									if R then
										return
									end
									t.Character.HumanoidRootPart.CFrame = g.HumanoidRootPart.CFrame
										* CFrame.new(0, 0, 4)
								end
								task.spawn(getgenv().AttackFunctionnhungSuperTrial)
								equiptool(NameWeapon(Settings["Select Weapon Attack Trial"]))
								if
									Settings["Use Skill when Kill Player"]
									or Settings["Just Use Skill when Player Active Ken"]
								then
									if
										Settings["Just Use Skill when Player Active Ken"]
											and (game.Players[g.Name]:GetAttribute("KenActive"))
										or not Settings["Just Use Skill when Player Active Ken"]
									then
										task.spawn(function()
											local R = CheckCDSkill(NameWeapon(Settings["Select Weapon Attack Trial"]))
											if R then
												game:GetService("VirtualInputManager")
													:SendKeyEvent(true, R.Name, false, game)
												task.wait(0.05)
												game:GetService("VirtualInputManager")
													:SendKeyEvent(false, R.Name, false, game)
											end
										end)
									end
								end
							until not g
								or not g.Parent
								or g.Humanoid.Health <= 0
								or not Settings["Kill players When complete Trial"]
								or not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
								or t.Character.Humanoid.Health <= 0
						end
					end
				end
			end
		end)
	end
end)
spawn(function()
	while task.wait(0.1) do
		if Settings["Auto Trial"] then
			local g, R = pcall(function()
				AutoTrialV4()
			end)
			if R then
				print(g, R)
			end
		end
		pcall(function()
			if
				workspace.Map:FindFirstChild("Temple of Time")
				and workspace.Map["Temple of Time"].FFABorder.Forcefield.Transparency ~= 1
			then
				if Settings["Auto Reset Character"] then
					t.Character.Humanoid.Health = 0
				end
			end
		end)
	end
end)
GetItemsMain = Main.CreatePage({ Page_Name = "Get and Upgrade Items", Page_Title = "Get and Upgrade Items Tab" })
GetItemsSection = GetItemsMain.CreateSection("Get Items")
GetItemsSection.CreateToggle(
	{ Title = "Auto Trade Bone", Desc = nil, Default = Settings["Auto Trade Bone"] or false },
	function(g)
		SaveSettings("Auto Trade Bone", g)
	end
)
GetItemsSection.CreateToggle(
	{ Title = "Auto Buy Legendary Sword", Desc = nil, Default = Settings["Auto Buy Legendary Sword"] or false },
	function(g)
		SaveSettings("Auto Buy Legendary Sword", g)
	end
)
GetItemsSection.CreateToggle(
	{ Title = "Auto Buy Haki Color", Desc = nil, Default = Settings["Auto Buy Haki Color"] or false },
	function(g)
		SaveSettings("Auto Buy Haki Color", g)
	end
)
GetItemsSection.CreateToggle(
	{
		Title = "Hop Server [ Haki color or Legendary Sword]",
		Desc = nil,
		Default = Settings["Hop Server [ Haki color or Legendary Sword]"] or false,
	},
	function(g)
		SaveSettings("Hop Server [ Haki color or Legendary Sword]", g)
	end
)
local g = { "Stone", "Hydra Leader", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate" }
function DetectQuestRainBowHaki(R)
	if not R then
		for R, R in next, g, nil do
			if
				HasQuest()
				and (QuestHas(R))
			then
				return false
			end
		end
		for R, R in next, g, nil do
			if
				not QuestHas(R)
				or not HasQuest()
			then
				return true
			end
		end
	else
		for R, R in next, g, nil do
			if QuestHas(R) then
				return R
			end
		end
	end
end
function GetRainBowHaki()
	if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("HornedMan") == 1 then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Done Get Rainbow Haki", ShowTime = 5 })
		wait(5)
		return
	end
	local g = workspace.NPCs:FindFirstChild("Horned Man")
		or (game:GetService("ReplicatedStorage").NPCs:FindFirstChild("Horned Man"))
		or NPCManager.getNPCsByName("Horned Man")[1]._modelState._instance
	if DetectQuestRainBowHaki() then
		if t:DistanceFromCharacter(g.HumanoidRootPart.Position) > 8 then
			toTarget(g.HumanoidRootPart.CFrame)
		else
			wait(2)
			game.ReplicatedStorage.Remotes.CommF_:InvokeServer("HornedMan", "Bet")
		end
	else
		local g = CheckNameBoss(DetectQuestRainBowHaki(true))
		if g then
			repeat
				task.wait()
				sizepart(g)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
				ClickM1(g)
				UsedualFlock()
			until not IsMobAlive(g) or not Settings["Auto Get Rainbow Haki"]
		else
			A.CreateNoti({ Title = "Cafe hub", Desc = "Waiting Boss Spawn", ShowTime = 5 })
			wait(5)
		end
	end
end
GetItemsSection.CreateToggle(
	{ Title = "Auto Get Rainbow Haki", Desc = nil, Default = Settings["Auto Get Rainbow Haki"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Get Rainbow Haki"] and (task.wait(0.1)) do
					local R, R = pcall(function()
						GetRainBowHaki()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Get Rainbow Haki", g)
	end
)
function CountZombie(g)
	local R = 0
	for m, m in pairs(game.workspace.Enemies:GetChildren()) do
		R = (function() if m.Name == "Living Zombie" and m.Humanoid.Health > 0 then return (function() if not g then return R + 1 else return R end end)() else return R end end)()
	end
	return R
end
BlankTablets = { "Segment6", "Segment2", "Segment8", "Segment9", "Segment5" }
Trophy =
	{ Segment1 = "Trophy1", Segment3 = "Trophy2", Segment4 = "Trophy3", Segment7 = "Trophy4", Segment10 = "Trophy5" }
Pipes = {
	Part1 = "Really black",
	Part2 = "Really black",
	Part3 = "Dusty Rose",
	Part4 = "Storm blue",
	Part5 = "Really black",
	Part6 = "Parsley green",
	Part7 = "Really black",
	Part8 = "Dusty Rose",
	Part9 = "Really black",
	Part10 = "Storm blue",
}
function DetectHighHealthMob(g)
	local R, m = 0
	for _i44, S in pairs(game.Workspace.Enemies:GetChildren()) do
		if (typeof(g) == "table" and (table.find(g, S.Name)) or S.Name == g) and (IsMobAlive(S)) then
			local l = S.Humanoid.Health
			if l > R then
				R, m = l, S
			end
		end
	end
	return m
end
function GuitarPuzzleProgress()
	if not CommF:InvokeServer("GuitarPuzzleProgress", "Check") then
		if
			game.Lighting.Sky.MoonTextureId == "http://www.roblox.com/asset/?id=9709149431"
			and (game.Lighting.ClockTime > 16 or game.Lighting.ClockTime < 5)
		then
			if t:DistanceFromCharacter(Vector3.new(-8654.314453125, 140.9499053955078, 6167.5283203125)) > 50 then
				toTarget(CFrame.new(-8654.314453125, 140.9499053955078, 6167.5283203125))
			end
			CommF:InvokeServer("gravestoneEvent", 2)
			CommF:InvokeServer("gravestoneEvent", 2, true)
			task.wait(1)
		else
			A.CreateNoti({ Title = "Cafe hub", Desc = "Hop Full Moon", ShowTime = 5 })
			SpecialHop("FullMoon")
		end
	else
		if t.PlayerGui.Main.Dialogue.Visible then
			game:GetService("VirtualUser"):Button1Down(Vector2.new(0, 0))
			game:GetService("VirtualUser"):Button1Down(Vector2.new(0, 0))
		end
		if not CommF:InvokeServer("GuitarPuzzleProgress", "Check").Swamp then
			if
				(
					CFrame.new(-10171.7607421875, 138.62667846679688, 6008.0654296875).Position
					- t.Character.HumanoidRootPart.Position
				).Magnitude > 100
			then
				toTarget(CFrame.new(-10171.7607421875, 158.62667846679688, 6008.0654296875))
			elseif CountZombie() == 6 then
				repeat
					task.wait()
					local g = (DetectHighHealthMob("Living Zombie"))
					repeat
						task.wait()
						g = DetectHighHealthMob("Living Zombie")
						sizepart(g)
						UsedualFlock()
						ClickM1(g)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
					until not IsMobAlive(g)
				until CountZombie() == 0
			end
			return
		elseif not CommF:InvokeServer("GuitarPuzzleProgress", "Check").Gravestones then
			if t:DistanceFromCharacter(Vector3.new(-8761.4765625, 142.10487365722656, 6086.07861328125)) > 50 then
				toTarget(CFrame.new(-8761.4765625, 142.10487365722656, 6086.07861328125))
			else
				local g = {
					game.workspace.Map["Haunted Castle"].Placard1.Right.ClickDetector,
					game.workspace.Map["Haunted Castle"].Placard2.Right.ClickDetector,
					game.workspace.Map["Haunted Castle"].Placard3.Left.ClickDetector,
					game.workspace.Map["Haunted Castle"].Placard4.Right.ClickDetector,
					game.workspace.Map["Haunted Castle"].Placard5.Left.ClickDetector,
					game.workspace.Map["Haunted Castle"].Placard6.Left.ClickDetector,
					game.workspace.Map["Haunted Castle"].Placard7.Left.ClickDetector,
				}
				for R, R in pairs(g) do
					fireclickdetector(R)
				end
			end
		elseif not CommF:InvokeServer("GuitarPuzzleProgress", "Check").Ghost then
			if t:DistanceFromCharacter(Vector3.new(-9755.6591796875, 271.0661315917969, 6290.61474609375)) > 50 then
				toTarget(CFrame.new(-9755.6591796875, 271.0661315917969, 6290.61474609375))
			end
			CommF:InvokeServer("GuitarPuzzleProgress", "Ghost")
			task.wait(3)
		elseif not CommF:InvokeServer("GuitarPuzzleProgress", "Check").Trophies then
			if t:DistanceFromCharacter(Vector3.new(-9530.0126953125, 6.104853630065918, 6054.83349609375)) > 50 then
				toTarget(CFrame.new(-9530.0126953125, 6.104853630065918, 6054.83349609375))
			end
			local g = game.workspace.Map["Haunted Castle"].Tablet
			for _i45, m in pairs(BlankTablets) do
				local R = g[m]
				if R.Line.Position.X ~= -9707.86328125 then
					repeat
						task.wait()
						fireclickdetector(R.ClickDetector)
					until R.Line.Position.X == -9707.86328125
				end
			end
			for R, mv in pairs(Trophy) do
				local l = tostring(game.workspace.Map["Haunted Castle"].Trophies.Quest[mv].Handle.CFrame):split(", ")[4]
				local m = (function() if l == "1" or l == "-1" then return "90" else return "180" end end)()
				if not string.find(tostring(g[R].Line.Rotation.Z), m) then
					repeat
						task.wait()
						fireclickdetector(g[R].ClickDetector)
					until string.find(tostring(g[R].Line.Rotation.Z), m)
					print(R, m)
				end
			end
		elseif not CommF:InvokeServer("GuitarPuzzleProgress", "Check").Pipes then
			for g, R in pairs(Pipes) do
				local m = game.workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model[g]
				if m.BrickColor.Name ~= R then
					repeat
						task.wait()
						fireclickdetector(m.ClickDetector)
					until m.BrickColor.Name == R
				end
			end
		end
	end
end
function DetectRequestSoulGuitar()
	local g, R, m = {}
	if not CheckCountItem("Ectoplasm", 250) then
		m, g, R =
			"TravelDressrosa",
			{ "Ship Deckhand", "Ship Steward", "Ship Officer", "Ship Engineer" },
			getgenv().CheckPlaceId2
	elseif not CheckCountItem("Bones", 500) then
		m, g, R =
			"TravelZou",
			{ "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" },
			getgenv().CheckPlaceId
	end
	return g, R, m
end
function AutoSoulGuitar()
	if
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("soulGuitarBuy", true)
		== "[You already own this item.]"
	then
		A.CreateNoti({ Title = "Cafe hub", Desc = "[You already own this item.]", ShowTime = 5 })
		task.wait(5)
		return
	end
	if t.Data.Fragments.Value < 5000 then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Frag >= 5k", ShowTime = 5 })
		wait(5)
		return
	end
	if CheckCountItem("Dark Fragment", 1) and (CheckCountItem("Ectoplasm", 250)) and (CheckCountItem("Bones", 500)) then
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("soulGuitarBuy", true)
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("soulGuitarBuy")
		if game.PlaceId == getgenv().CheckPlaceId then
			GuitarPuzzleProgress()
		else
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelZou")
		end
		return
	end
	if not CheckCountItem("Dark Fragment", 1) then
		if game.PlaceId == getgenv().CheckPlaceId2 then
			if CheckNameBoss("Darkbeard") then
				local g = CheckNameBoss("Darkbeard")
				if g then
					repeat
						task.wait()
						sizepart(g)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
						UsedualFlock()
						ClickM1(g)
					until not IsMobAlive(g) or not Settings["Auto Soul Guitar"]
				end
			elseif
				t.Character:FindFirstChild("Fist of Darkness") or (t.Backpack:FindFirstChild("Fist of Darkness"))
			then
				if
					(
						game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection.Position
						- t.Character.HumanoidRootPart.Position
					).Magnitude <= 5
				then
					equiptool("Fist of Darkness")
					firetouchinterest(
						game.Players.LocalPlayer.Character["Fist of Darkness"].Handle,
						game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
						0
					)
					firetouchinterest(
						game.Players.LocalPlayer.Character["Fist of Darkness"].Handle,
						game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
						1
					)
					firetouchinterest(
						t.Character.HumanoidRootPart,
						game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
						0
					)
					firetouchinterest(
						t.Character.HumanoidRootPart,
						game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection,
						1
					)
				else
					toTarget(game:GetService("Workspace").Map.DarkbeardArena.Summoner.Detection.CFrame)
				end
			else
				local g = GetNearestChest()
				if g then
					local R
					repeat
						task.wait()
						if
							(game.Players.LocalPlayer.Character.HumanoidRootPart.Position - g.Position).Magnitude <= 5
						then
							if not R then
								R = (tick())
							elseif tick() - R >= 5 then
								Instance.new("IntValue", g).Name = "Ignored"
								wait(0.5)
							end
							game:GetService("VirtualInputManager"):SendKeyEvent(true, "Space", false, game)
							wait()
							game:GetService("VirtualInputManager"):SendKeyEvent(false, "Space", false, game)
							TweenManager.CancelCurrent()
						end
						toTarget(g.CFrame, true)
					until not g
						or not g.Parent
						or not Settings["Auto Soul Guitar"]
						or (t.Character:FindFirstChild("Fist of Darkness"))
						or (t.Backpack:FindFirstChild("Fist of Darkness"))
						or (g:GetAttribute("IsDisabled"))
						or (g:FindFirstChild("Ignored"))
						or not g:FindFirstChild("TouchInterest")
				else
					local g = PathFindChest()
					if g then
						toTarget(g.Part.CFrame)
						if
							(g.Part.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (GetNearestChest())
						then
							Instance.new("IntValue", g).Name = "Ignored"
						end
					else
						print("delete")
						for g, g in pairs(game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
							if g:FindFirstChild("Ignored") then
								g:FindFirstChild("Ignored"):Destroy()
							end
						end
					end
				end
			end
		else
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelDressrosa")
		end
	else
		local g, R, m = DetectRequestSoulGuitar()
		if game.PlaceId == R then
			local R = DetectMob(g)
			if R then
				repeat
					task.wait()
					sizepart(R)
					BringMob(R)
					UsedualFlock()
					ClickM1(R)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(R) or not Settings["Auto Soul Guitar"]
			elseif typeof(g) == "table" then
				if #N >= #g then
					N = {}
					return
				end
				local R = DetectPartSpawnMob(DetectNameTablePart(g))
				if R then
					table.insert(N, DetectNameTablePart(g))
					repeat
						wait()
						toTarget(R.CFrame * CFrame.new(0, 60, 0))
					until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob(g))
						or not Settings["Auto Soul Guitar"]
					wait(1)
				end
			else
				local R = DetectPartSpawnMob(g, true)
				if R then
					Instance.new("IntValue", R).Name = "Ignored"
					repeat
						wait()
						toTarget(R.CFrame * CFrame.new(0, 60, 0))
					until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob(g))
						or not Settings["Auto Soul Guitar"]
					wait(1)
				else
					DeleteIgnoredMobSpawn()
				end
			end
		else
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(m)
		end
	end
end
GetItemsSection.CreateToggle(
	{ Title = "Auto Soul Guitar", Desc = nil, Default = Settings["Auto Soul Guitar"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Soul Guitar"] and (task.wait(0.1)) do
					local R, R = pcall(function()
						AutoSoulGuitar()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Soul Guitar", g)
	end
)
StartGood = true
function QuestGood3()
	AllNPCS = {}
	for g, g in pairs(game:GetService("Workspace").NPCs:GetChildren()) do
		table.insert(AllNPCS, g)
	end
	for g, g in pairs(game:GetService("ReplicatedStorage").NPCs:GetChildren()) do
		table.insert(AllNPCS, g)
	end
	for g, g in pairs(AllNPCS) do
		if g.Name:match("Luxury Boat Dealer") then
			t.Character.HumanoidRootPart.CFrame = g.HumanoidRootPart.CFrame
			game:GetService("ReplicatedStorage").Remotes.CommF_
				:InvokeServer(unpack({ [1] = "CDKQuest", [2] = "BoatQuest", [3] = g }))
		end
	end
end
function QuestGood4()
	if
		(game.Players.LocalPlayer.Character.HumanoidRootPart.Position - Vector3.new(
			-5543.5327148438,
			313.80062866211,
			-2964.2585449219
		)).magnitude > 1000
	then
		toTarget(CFrame.new(-5543.5327148438, 313.80062866211, -2964.2585449219))
	else
		local g = GetPirateRaid() or (GetPirateRaid(true))
		if g then
			repeat
				task.wait()
				equiptool(NameWeapon("Sword"))
				sizepart(g)
				ClickM1(g)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(g)
		else
			if
				(Settings["Select Method Hop CDK1"] or {})["Hop Raid Castle [ Delay 20s Hop Because check Raids Castle ]"]
			then
				A.CreateNoti({
					Title = "Cafe hub",
					Desc = "Waiting 20s for check raid castle if dont have will Server",
					ShowTime = 5,
				})
				local g = tick()
				repeat
					wait()
				until GetPirateRaid() or (GetPirateRaid(true)) or tick() - g >= 20
				if not (GetPirateRaid() or (GetPirateRaid(true))) then
					SpecialHop("Raid Castle")
				end
			else
				A.CreateNoti({ Title = "Cafe hub", Desc = "Waint Raid Castle", ShowTime = 5 })
			end
			wait(5)
		end
	end
end
function TourchGood5()
	return (function() if game:GetService("Workspace").Map.HeavenlyDimension.Torch1.ProximityPrompt.Enabled
		then return "1"
		else return (function() if game:GetService("Workspace").Map.HeavenlyDimension.Torch2.ProximityPrompt.Enabled
			then return "2"
			else return (function() if game:GetService("Workspace").Map.HeavenlyDimension.Torch3.ProximityPrompt.Enabled
				then return "3"
				else return nil end end)() end end)() end end)()
end
function DetectMobCDK()
	for g, g in pairs(game.Workspace.Enemies:GetChildren()) do
		if
			g:IsA("Model")
			and (g:FindFirstChild("Humanoid"))
			and g.Humanoid.Health > 0
			and t:DistanceFromCharacter(g.HumanoidRootPart.Position) < 300
		then
			return g
		end
	end
end
function DetectMobHell()
	local g, R, m = next, game.Workspace.Enemies:GetChildren()
	for l, l in g, R, m do
		if
			l:IsA("Model")
			and (l:FindFirstChild("Humanoid"))
			and l.Humanoid.Health > 0
			and t:DistanceFromCharacter(l.HumanoidRootPart.Position) < 300
		then
			return l
		end
	end
end
function Questgood5()
	if
		(
			game:GetService("Workspace")._WorldOrigin.Locations["Heavenly Dimension"].Position
			- t.Character.HumanoidRootPart.Position
		).Magnitude < 1000
	then
		if game:GetService("Workspace").Map.HeavenlyDimension.Exit.BrickColor == BrickColor.new("Cloudy grey") then
			game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame =
				game:GetService("Workspace").Map.HeavenlyDimension.Exit.CFrame
			toTarget(game:GetService("Workspace").Map.HeavenlyDimension.Exit.CFrame)
			return
		end
		if DetectMobCDK() then
			repeat
				task.wait()
				local g = DetectMobHell()
				sizepart(g)
				equiptool(NameWeapon("Sword"))
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				getgenv().ClickM1(g)
			until not DetectMobCDK()
		else
			local g = TourchGood5()
			if g then
				repeat
					task.wait()
					if
						(
							t.Character.HumanoidRootPart.Position
							- game:GetService("Workspace").Map.HeavenlyDimension["Torch" .. g].Position
						).Magnitude > 5
					then
						toTarget(game:GetService("Workspace").Map.HeavenlyDimension["Torch" .. g].CFrame)
					else
						fireproximityprompt(
							game:GetService("Workspace").Map.HeavenlyDimension["Torch" .. g].ProximityPrompt,
							0
						)
						fireproximityprompt(
							game:GetService("Workspace").Map.HeavenlyDimension["Torch" .. g].ProximityPrompt,
							1
						)
					end
				until DetectMobCDK()
				t.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame * CFrame.new(0, 50, 0)
			end
		end
	elseif CheckNameBoss("Cake Queen") then
		local g = CheckNameBoss("Cake Queen")
		repeat
			task.wait()
			sizepart(g)
			equiptool(NameWeapon("Sword"))
			ClickM1(g)
			if Settings["Select Weapon"] == "Blox Fruit" then
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
			else
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
			end
		until not IsMobAlive(g) or not Settings["Auto CDK"]
		TweenManager.CancelCurrent()
	else
		if Settings["Select Method Hop CDK1"] and Settings["Select Method Hop CDK1"]["Find Cake Queen"] then
			A.CreateNoti({ Title = "Cafe hub", Desc = 'Hop Server Find Cake Queen"', ShowTime = 5 })
			HopServer()
		else
			A.CreateNoti({ Title = "Cafe hub", Desc = 'Wating Cake Queen"', ShowTime = 5 })
		end
		wait(5)
	end
end
function QuestEvil3()
	local g, R, m = next, game.workspace.Enemies:GetChildren()
	local l
	for S, S in g, R, m do
		l = (function() if S:IsA("Model")
				and S.Name == "Marine Commodore"
				and (S:FindFirstChild("HumanoidRootPart"))
				and S.Humanoid.Health > 0
			then return S
			else return l end end)()
	end
	if not l then
		GetPart = DetectPartSpawnMob("Marine Commodore")
		toTarget(GetPart.CFrame * CFrame.new(0, 60, 0))
	else
		repeat
			task.wait()
			toTarget(l.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
		until t.Character.Humanoid.Health <= 0
	end
end
function DetectMobPhaze()
	local g, R, m = next, game.workspace.Enemies:GetChildren()
	local l
	for S, S in g, R, m do
		l = (function() if S:IsA("Model")
				and (S:FindFirstChild("HumanoidRootPart"))
				and (S:FindFirstChild("HazeESP"))
				and (S:FindFirstChild("Humanoid"))
				and S.Humanoid.Health > 0
			then return S
			else return l end end)()
	end
	return l
end
function checknearstpartmobspawn()
	local g, R, m = next, game:GetService("Players").LocalPlayer.QuestHaze:GetChildren()
	for l, l in g, R, m do
		if l.Value > 0 then
			return l.Name
		end
	end
end
function QuestEvil4()
	if DetectMob(checknearstpartmobspawn()) then
		local g = DetectMob(checknearstpartmobspawn())
		repeat
			task.wait()
			sizepart(g)
			BringMob(g)
			equiptool(NameWeapon("Sword"))
			ClickM1(g)
			if Settings["Select Weapon"] == "Blox Fruit" then
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
			else
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
			end
		until not g or not g.Parent or g.Humanoid.Health == 0
	else
		GetPart = DetectPartSpawnMob(checknearstpartmobspawn())
		toTarget(GetPart.CFrame * CFrame.new(0, 15, 0))
	end
end
function TourchEvil5()
	return (function() if game:GetService("Workspace").Map.HellDimension.Torch1.ProximityPrompt.Enabled
		then return "1"
		else return (function() if game:GetService("Workspace").Map.HellDimension.Torch2.ProximityPrompt.Enabled
			then return "2"
			else return (function() if game:GetService("Workspace").Map.HellDimension.Torch3.ProximityPrompt.Enabled then return "3" else return nil end end)() end end)() end end)()
end
function QuestEvil5()
	if
		(
			game:GetService("Workspace")._WorldOrigin.Locations["Hell Dimension"].Position
			- t.Character.HumanoidRootPart.Position
		).Magnitude > 1000
	then
		if not CheckNameBoss("Soul Reaper") then
			if not t.Character:FindFirstChild("Hallow Essence") and not t.Backpack:FindFirstChild("Hallow Essence") then
				local g = DetectMob(e)
				if g then
					repeat
						task.wait()
						sizepart(g)
						BringMob(g)
						equiptool(NameWeapon("Sword"))
						ClickM1(g)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
					until not IsMobAlive(g) or not Settings["Auto CDK"]
				elseif typeof(e) == "table" then
					if #N >= #e then
						N = {}
						return
					end
					local g = DetectPartSpawnMob(DetectNameTablePart(e))
					if g then
						table.insert(N, DetectNameTablePart(e))
						repeat
							wait()
							toTarget(g.CFrame * CFrame.new(0, 60, 0))
						until (g.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (DetectMob(e))
							or not Settings["Auto CDK"]
						wait(1)
					end
				else
					local g = DetectPartSpawnMob(e, true)
					if g then
						Instance.new("IntValue", g).Name = "Ignored"
						repeat
							wait()
							toTarget(g.CFrame * CFrame.new(0, 60, 0))
						until (g.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (DetectMob(e))
							or not Settings["Auto CDK"]
						wait(1)
					else
						DeleteIgnoredMobSpawn()
					end
				end
			elseif
				(
					t.Character.HumanoidRootPart.Position
					- game:GetService("Workspace").Map["Haunted Castle"].Summoner.Detection.Position
				).Magnitude > 8
			then
				toTarget(game:GetService("Workspace").Map["Haunted Castle"].Summoner.Detection.CFrame)
			else
				equiptool("Hallow Essence", true)
			end
		else
			local g = CheckNameBoss("Soul Reaper")
			repeat
				task.wait()
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
			until t.Character.Humanoid.Health <= 0
				or (
						game:GetService("Workspace")._WorldOrigin.Locations["Hell Dimension"].Position
						- t.Character.HumanoidRootPart.Position
					).Magnitude
					< 1000
			TweenManager.CancelCurrent()
			g = tick()
			repeat
				task.wait()
			until tick() - g >= 5
				or (
						game:GetService("Workspace")._WorldOrigin.Locations["Hell Dimension"].Position
						- t.Character.HumanoidRootPart.Position
					).Magnitude
					< 1000
		end
	else
		if game:GetService("Workspace").Map.HellDimension.Exit.BrickColor == BrickColor.new("Olivine") then
			game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame =
				game:GetService("Workspace").Map.HellDimension.Exit.CFrame
			toTarget(game:GetService("Workspace").Map.HellDimension.Exit.CFrame)
			return
		end
		if DetectMobCDK() then
			repeat
				task.wait()
				local g = DetectMobHell()
				sizepart(g)
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				equiptool(NameWeapon("Sword"))
				getgenv().ClickM1(g)
			until not DetectMobCDK()
		else
			local g = TourchEvil5()
			if g then
				repeat
					task.wait()
					if
						(
							t.Character.HumanoidRootPart.Position
							- game:GetService("Workspace").Map.HellDimension["Torch" .. g].Position
						).Magnitude > 5
					then
						toTarget(game:GetService("Workspace").Map.HellDimension["Torch" .. g].CFrame)
					else
						fireproximityprompt(
							game:GetService("Workspace").Map.HellDimension["Torch" .. g].ProximityPrompt,
							0
						)
						fireproximityprompt(
							game:GetService("Workspace").Map.HellDimension["Torch" .. g].ProximityPrompt,
							1
						)
					end
				until DetectMobCDK()
				t.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame * CFrame.new(0, 50, 0)
			end
		end
	end
end
function CheckMasterSword(g, R)
	local m, l, S = next, B()
	for I, I in m, l, S do
		if I.Type == "Sword" and I.Name == g and I.Mastery >= R then
			return true
		end
	end
	return false
end
function GetCDK()
	if not CheckItemInventory("Tushita") or not CheckItemInventory("Yama") then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Get Tushita and Yama", ShowTime = 5 })
		wait(5)
		return
	end
	if CheckItemInventory("Tushita") and (CheckItemInventory("Yama")) then
		if not CheckMasterSword("Yama", 350) or not CheckMasterSword("Tushita", 350) then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Mastery >= 350", ShowTime = 5 })
			wait(5)
			return
		end
		if
			not t.Character:FindFirstChild("Tushita")
			and not t.Backpack:FindFirstChild("Tushita")
			and not t.Character:FindFirstChild("Yama")
			and not t.Backpack:FindFirstChild("Yama")
		then
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadItem", "Tushita")
			return
		end
		getgenv().Good = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CDKQuest", "Progress", "Good").Good
		getgenv().Evil = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CDKQuest", "Progress", "Good").Evil
		local g = (function() if getgenv().Good == 4 and getgenv().Evil == 3
			then return "Pedestal2"
			else return (function() if getgenv().Good == 3 and getgenv().Evil == 4 then return "Pedestal1" else return nil end end)() end end)()
		if g then
			if
				(game:GetService("Workspace").Map.Turtle.Cursed[g].Position - t.Character.HumanoidRootPart.Position).Magnitude
				< 10
			then
				fireproximityprompt(game:GetService("Workspace").Map.Turtle.Cursed[g].ProximityPrompt)
			else
				toTarget(game:GetService("Workspace").Map.Turtle.Cursed[g].CFrame)
			end
		end
		if t.PlayerGui.Main.Dialogue.Visible then
			game:GetService("VirtualUser"):Button1Down(Vector2.new(0, 0))
			game:GetService("VirtualUser"):Button1Down(Vector2.new(0, 0))
		end
		if getgenv().Good == 4 and getgenv().Evil == 4 then
			if
				(
					game:GetService("Workspace").Map.Turtle.Cursed.Pedestal3.Position
					- t.Character.HumanoidRootPart.Position
				).Magnitude > 10
			then
				toTarget(game:GetService("Workspace").Map.Turtle.Cursed.Pedestal3.CFrame)
			elseif game:GetService("Workspace").Map.Turtle.Cursed.PlacedGem.Transparency == 0 then
				if not game.Workspace.Enemies:FindFirstChild("Cursed Skeleton Boss") then
					toTarget(CFrame.new(-12341.66796875, 603.3455810546875, -6550.6064453125))
				else
					local g, R, m = next, game.Workspace.Enemies:GetChildren()
					for l, l in g, R, m do
						if l:IsA("Model") and l.Name == "Cursed Skeleton Boss" and l.Humanoid.Health > 0 then
							repeat
								task.wait()
								sizepart(l)
								equiptool(NameWeapon("Sword"))
								ClickM1(l)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(l.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(l.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
								end
							until not l or not l.Parent or l.Humanoid.Health <= 0
						end
					end
				end
			else
				fireproximityprompt(game:GetService("Workspace").Map.Turtle.Cursed.Pedestal3.ProximityPrompt)
			end
		end
		if getgenv().Good ~= 4 and getgenv().Good ~= -2 then
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CDKQuest", "StartTrial", "Good")
			if getgenv().Good == -3 then
				QuestGood3()
			elseif getgenv().Good == -4 then
				QuestGood4()
			elseif getgenv().Good == -5 then
				Questgood5()
			end
		else
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CDKQuest", "StartTrial", "Evil")
			if getgenv().Evil == -3 then
				QuestEvil3()
			elseif getgenv().Evil == -4 then
				QuestEvil4()
			elseif getgenv().Evil == -5 then
				spawn(function()
					game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
				end)
				QuestEvil5()
			end
		end
	end
end
MethodHopCDk = { ["Find Cake Queen"] = false, ["Hop Raid Castle [ Delay 20s Hop Because check Raids Castle ]"] = false }
GetItemsSection.CreateDropdown(
	{
		Title = "Select Method Hop CDK",
		List = PrepareMultiSelectList(MethodHopCDk, Settings["Select Method Hop CDK1"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Method Hop CDK1"] or nil,
	},
	function(g, R)
		SaveSettings("Select Method Hop CDK1", g, R)
	end
)
GetItemsSection.CreateToggle({ Title = "Auto CDK", Desc = nil, Default = Settings["Auto CDK"] or false }, function(g)
	if g then
		spawn(function()
			while Settings["Auto CDK"] and (task.wait(0.1)) do
				local R, R = pcall(function()
					GetCDK()
				end)
				if R then
					print(R)
				end
			end
		end)
	end
	SaveSettings("Auto CDK", g)
end)
function GetYama()
	if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("EliteHunter", "Progress") < 30 then
		local g = DetectEliteHunter()
		if not EnsureEliteQuest(g.Name) then
			task.wait()
		else
			repeat
				task.wait()
				sizepart(g)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
				UsedualFlock()
				ClickM1(g)
			until not IsMobAlive(g) or not Settings["Auto Yama"]
		end
	else
		if
			not game.Workspace.Map:FindFirstChild("Waterfall")
			or not game.Workspace.Map.Waterfall:FindFirstChild("SealedKatana")
		then
			toTarget((CFrame.new(5251.900390625, 17.18115234375, 453.6025390625)))
			return
		end
		if
			(game.Workspace.Map.Waterfall.SealedKatana.WorldPivot.Position - t.Character.HumanoidRootPart.Position).Magnitude
			> 50
		then
			toTarget(game.Workspace.Map.Waterfall.SealedKatana.WorldPivot)
		elseif game.Workspace.Enemies:FindFirstChild("Ghost") then
			local g = DetectMob("Ghost")
			if g then
				repeat
					task.wait()
					sizepart(g)
					BringMob(g)
					UsedualFlock()
					ClickM1(g)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(g) or not Settings["Auto Yama"]
			end
		else
			fireclickdetector(workspace.Map.Waterfall.SealedKatana.Hitbox.ClickDetector)
		end
	end
end
GetItemsSection.CreateToggle({ Title = "Auto Yama", Desc = nil, Default = Settings["Auto Yama"] or false }, function(g)
	if g then
		spawn(function()
			while Settings["Auto Yama"] and (task.wait(0.1)) do
				local R, R = pcall(function()
					GetYama()
				end)
				if R then
					print(R)
				end
			end
		end)
	end
	SaveSettings("Auto Yama", g)
end)
function checkTorch()
	local g, R, m, l =
		(function() if not game:GetService("Workspace").Map.Turtle.QuestTorches.Torch1.Particles.Main.Enabled
			then return "1"
			else return (function() if not game:GetService("Workspace").Map.Turtle.QuestTorches.Torch2.Particles.Main.Enabled
				then return "2"
				else return (function() if not game:GetService("Workspace").Map.Turtle.QuestTorches.Torch3.Particles.Main.Enabled
					then return "3"
					else return (function() if not game:GetService("Workspace").Map.Turtle.QuestTorches.Torch4.Particles.Main.Enabled
						then return "4"
						else return (function() if not game:GetService("Workspace").Map.Turtle.QuestTorches.Torch5.Particles.Main.Enabled
							then return "5"
							else return nil end end)() end end)() end end)() end end)() end end)(),
		next,
		game:GetService("Workspace").Map.Turtle.QuestTorches:GetChildren()
	for S, S in R, m, l do
		if S:IsA("MeshPart") and (string.find(S.Name, g)) and not S.Particles.Main.Enabled then
			return S
		end
	end
end
function GetHitBoxTouch()
	local g = workspace.Map:FindFirstChild("Waterfall")
		and (game.Workspace.Map.Waterfall:FindFirstChild("IslandModel"))
		and (workspace.Map.Waterfall.IslandModel:FindFirstChild("Hitbox", true))
	if g then
		return g
	end
	local g, R, m = next, getnilinstances()
	for l, l in g, R, m do
		if l.Name == "Hitbox" then
			if (l.Position - Vector3.new(5713.53759765625, 38.38311767578125, 255.2017059326172)).Magnitude == 0 then
				return l
			end
		end
	end
end
function GetTushita()
	local g = game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
	if g:InvokeServer("TushitaProgress").OpenedDoor then
		if CheckNameBoss("Longma") then
			local R = CheckNameBoss("Longma")
			if R then
				repeat
					task.wait()
					sizepart(R)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
					UsedualFlock()
					ClickM1(R)
				until not IsMobAlive(R) or not Settings["Auto Tushita"]
			end
		end
	else
		local R = GetHitBoxTouch()
		if not R then
			toTarget((CFrame.new(5677.541015625, 28.533447265625, 357.9483642578125)))
			return
		end
		if R:FindFirstChild("TouchInterest") then
			if not t.Character:FindFirstChild("Holy Torch") and not t.Backpack:FindFirstChild("Holy Torch") then
				toTarget(R.CFrame)
			else
				equiptool("Holy Torch")
				if checkTorch() then
					for R = 1, 5, 1 do
						g:InvokeServer("TushitaProgress", "Torch", R)
					end
					wait(2)
				end
			end
		else
			A.CreateNoti({ Title = "Cafe hub", Desc = "Rip Indra Dont Spawn", ShowTime = 5 })
			wait(5)
		end
	end
end
GetItemsSection.CreateToggle(
	{ Title = "Auto Tushita", Desc = nil, Default = Settings["Auto Tushita"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Tushita"] and (task.wait()) do
					local R, R = pcall(function()
						GetTushita()
					end)
					if R then
						print(R)
					end
				end
			end)
		end
		SaveSettings("Auto Tushita", g)
	end
)
GetItemsSection.CreateToggle({ Title = "Auto TTK", Desc = nil, Default = Settings["Auto TTK"] or false }, function(g)
	if g then
		spawn(function()
			while Settings["Auto TTK"] and (task.wait(0.1)) do
				pcall(function()
					if not CheckMasterSword("Oroshi", 300) then
						if not DetectItemPlr("Oroshi") then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadItem", "Oroshi")
						end
					elseif not CheckMasterSword("Saishi", 300) then
						if not DetectItemPlr("Saishi") then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadItem", "Saishi")
						end
					elseif not CheckMasterSword("Shizu", 300) then
						if not DetectItemPlr("Shizu") then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadItem", "Shizu")
						end
					elseif not DetectItemPlr("True Triple Katana") then
						game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("MysteriousMan", "2")
						game:GetService("ReplicatedStorage").Remotes.CommF_
							:InvokeServer("LoadItem", "True Triple Katana")
					end
					local R = DetectMob(e)
					if R then
						repeat
							task.wait()
							sizepart(R)
							BringMob(R)
							equiptool(NameWeapon("Sword"))
							ClickM1(R)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(R.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
							else
								toTarget(R.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
						until not IsMobAlive(R) or not Settings["Auto TTK"]
					elseif typeof(e) == "table" then
						if #N >= #e then
							N = {}
							return
						end
						local R = DetectPartSpawnMob(DetectNameTablePart(e))
						if R then
							table.insert(N, DetectNameTablePart(e))
							repeat
								wait()
								toTarget(R.CFrame * CFrame.new(0, 60, 0))
							until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
								or (DetectMob(e))
								or not Settings["Auto TTK"]
							wait(1)
						end
					else
						local R = DetectPartSpawnMob(e, true)
						if R then
							Instance.new("IntValue", R).Name = "Ignored"
							repeat
								wait()
								toTarget(R.CFrame * CFrame.new(0, 60, 0))
							until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
								or (DetectMob(e))
								or not Settings["Auto TTK"]
							wait(1)
						else
							DeleteIgnoredMobSpawn()
						end
					end
				end)
			end
		end)
	end
	SaveSettings("Auto TTK", g)
end)
function doorcup()
	local g, R, m = next, game:GetService("Workspace").Map.Desert.Burn:GetChildren()
	for l, l in g, R, m do
		if l:IsA("Part") and not l.CanCollide then
			return true
		end
	end
	return false
end
function doorsaber()
	local g, R, m = next, game:GetService("Workspace").Map.Jungle.Final:GetChildren()
	for l, l in g, R, m do
		if l:IsA("Part") and not l.CanCollide then
			return true
		end
	end
	return false
end
function doortourch()
	local g, R, m = next, game:GetService("Workspace").Map.Jungle.QuestPlates:GetChildren()
	for l, l in g, R, m do
		if l:IsA("Model") then
			if l.Button:FindFirstChild("TouchInterest") then
				return l
			end
		end
	end
end
function SaberSword()
	if t.Data.Level.Value >= 200 then
		if not doorsaber() then
			if game:GetService("Workspace").Map.Jungle.QuestPlates.Door.CanCollide then
				toTarget(doortourch().Button.CFrame)
			elseif doorcup() then
				if
					game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon") ~= 0
					and game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon") ~= 1
				then
					if not t.Character:FindFirstChild("Cup") and not t.Backpack:FindFirstChild("Cup") then
						if
							(t.Character.HumanoidRootPart.Position - CFrame.new(
								1112.46521,
								4.92147732,
								4364.55469,
								-0.743286014,
								-4.82822775E-11,
								-0.668973804,
								4.62103383E-10,
								1,
								-5.85609283E-10,
								0.668973804,
								-7.444102E-10,
								-0.743286014
							).Position).Magnitude < 5
						then
							toTarget(
								CFrame.new(
									1113.66992,
									7.5484705,
									4365.27832,
									-0.78613919,
									-2.19578524E-8,
									-0.618049502,
									1.02977182E-9,
									1,
									-3.68374984E-8,
									0.618049502,
									-2.95958493E-8,
									-0.78613919
								)
							)
							firetouchinterest(
								game:GetService("Workspace").Map.Desert.Cup,
								game.Players.LocalPlayer.Character.HumanoidRootPart,
								0
							)
							firetouchinterest(
								game:GetService("Workspace").Map.Desert.Cup,
								game.Players.LocalPlayer.Character.HumanoidRootPart,
								1
							)
							return
						end
						toTarget(
							CFrame.new(
								1112.46521,
								4.92147732,
								4364.55469,
								-0.743286014,
								-4.82822775E-11,
								-0.668973804,
								4.62103383E-10,
								1,
								-5.85609283E-10,
								0.668973804,
								-7.444102E-10,
								-0.743286014
							)
						)
					else
						equiptool("Cup")
						if
							t.Backpack:FindFirstChild("Cup")
								and (t.Backpack.Cup.Handle:FindFirstChild("TouchInterest"))
							or t.Character:FindFirstChild("Cup")
								and (t.Character.Cup.Handle:FindFirstChild("TouchInterest"))
						then
							toTarget(
								CFrame.new(
									1395.77307,
									37.4733238,
									-1324.34631,
									-0.999978602,
									-6.53588605E-9,
									0.00654155109,
									-6.57083277E-9,
									1,
									-5.32077493E-9,
									-0.00654155109,
									-5.3636442E-9,
									-0.999978602
								)
							)
						elseif
							t.Backpack:FindFirstChild("Cup")
								and not t.Backpack.Cup.Handle:FindFirstChild("TouchInterest")
							or t.Character:FindFirstChild("Cup")
								and not t.Character.Cup.Handle:FindFirstChild("TouchInterest")
						then
							if
								(t.Character.HumanoidRootPart.Position - Vector3.new(
									1457.8768310547,
									88.377502441406,
									-1390.6892089844
								)).Magnitude > 8
							then
								toTarget(CFrame.new(1457.8768310547, 88.377502441406, -1390.6892089844))
							else
								game:GetService("ReplicatedStorage").Remotes.CommF_
									:InvokeServer("ProQuestProgress", "SickMan")
							end
						end
					end
				elseif game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon") == 0 then
					local g = CheckNameBoss("Mob Leader")
					if g then
						repeat
							task.wait()
							sizepart(g)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
							else
								toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
							UsedualFlock()
							ClickM1(g)
						until not IsMobAlive(g) or not Settings["Auto Saber"]
					end
				elseif game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon") == 1 then
					if not t.Character:FindFirstChild("Relic") and not t.Backpack:FindFirstChild("Relic") then
						if
							(t.Character.HumanoidRootPart.Position - CFrame.new(
								-1404.07996,
								29.8520069,
								5.26677656,
								0.888123989,
								-4.0340602E-9,
								0.459603906,
								7.5884703E-9,
								1,
								-5.8864642E-9,
								-0.459603906,
								8.71560069E-9,
								0.888123989
							)).Magnitude > 8
						then
							toTarget(
								CFrame.new(
									-1404.07996,
									29.8520069,
									5.26677656,
									0.888123989,
									-4.0340602E-9,
									0.459603906,
									7.5884703E-9,
									1,
									-5.8864642E-9,
									-0.459603906,
									8.71560069E-9,
									0.888123989
								)
							)
						else
							game.ReplicatedStorage.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon")
						end
					else
						equiptool("Relic")
						toTarget(CFrame.new(-1405.3677978516, 29.977333068848, 4.5685839653015))
					end
				end
			elseif not t.Character:FindFirstChild("Torch") and not t.Backpack:FindFirstChild("Torch") then
				toTarget(game:GetService("Workspace").Map.Jungle.Torch.CFrame)
			else
				equiptool("Torch")
				if
					(t.Character.HumanoidRootPart.Position - CFrame.new(
						1115.23499,
						4.92147732,
						4349.36963,
						-0.670654476,
						-2.18307523E-8,
						0.74176991,
						-9.06980624E-9,
						1,
						2.1230365E-8,
						-0.74176991,
						7.51052998E-9,
						-0.670654476
					).Position).Magnitude < 5
				then
					toTarget(
						CFrame.new(
							1114.59863,
							4.92147732,
							4350.64258,
							-0.508235395,
							1.00975717E-9,
							0.861218214,
							7.77848985E-9,
							1,
							3.41788708E-9,
							-0.861218214,
							8.43606784E-9,
							-0.508235395
						)
					)
					firetouchinterest(
						game.Players.LocalPlayer.Character.Torch.Handle,
						game:GetService("Workspace").Map.Desert.Burn.Fire,
						0
					)
					firetouchinterest(
						game.Players.LocalPlayer.Character.Torch.Handle,
						game:GetService("Workspace").Map.Desert.Burn.Fire,
						1
					)
					return
				end
				toTarget(
					CFrame.new(
						1115.23499,
						4.92147732,
						4349.36963,
						-0.670654476,
						-2.18307523E-8,
						0.74176991,
						-9.06980624E-9,
						1,
						2.1230365E-8,
						-0.74176991,
						7.51052998E-9,
						-0.670654476
					)
				)
			end
		else
			local g = CheckNameBoss("Saber Expert")
			if g then
				repeat
					task.wait()
					sizepart(g)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
					UsedualFlock()
					ClickM1(g)
				until not IsMobAlive(g) or not Settings["Auto Saber"]
			end
		end
	end
end
GetItemsSection.CreateToggle(
	{ Title = "Auto Saber", Desc = nil, Default = Settings["Auto Saber"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Saber"] and (task.wait(0.1)) do
					pcall(function()
						SaberSword()
					end)
				end
			end)
		end
		SaveSettings("Auto Saber", g)
	end
)
function autoCraftSharkAnchor()
	if CheckItemInventory("Shark Anchor") then
		A.CreateNoti({ Title = "Cafe hub", Desc = "Done Shark Anchor", ShowTime = 5 })
		wait(5)
		return
	end
	if not CheckItemInventory("Monster Magnet") then
		if
			not CheckItemInventory("Shark Tooth Necklace")
			and (CheckCountItem("Mutant Tooth", 1))
			and (CheckCountItem("Shark Tooth", 5))
		then
			game:GetService("ReplicatedStorage").Modules.Net
				:FindFirstChild("RF/Craft")
				:InvokeServer(unpack({ [1] = "Craft", [2] = "ToothNecklace", [3] = 1, [4] = {} }))
		elseif
			not CheckItemInventory("Terror Jaw")
			and (CheckCountItem("Mutant Tooth", 2))
			and (CheckCountItem("Shark Tooth", 5))
			and (CheckCountItem("Terror Eyes", 1))
			and (CheckCountItem("Fool's Gold", 10))
		then
			game:GetService("ReplicatedStorage").Modules.Net
				:FindFirstChild("RF/Craft")
				:InvokeServer(unpack({ [1] = "Craft", [2] = "TerrorJaw", [3] = 1, [4] = {} }))
		elseif
			CheckItemInventory("Shark Tooth Necklace")
			and (CheckItemInventory("Terror Jaw"))
			and (CheckCountItem("Terror Eyes", 2))
			and (CheckCountItem("Shark Tooth", 10))
			and (CheckCountItem("Electric Wing", 10))
			and (CheckCountItem("Fool's Gold", 20))
		then
			game:GetService("ReplicatedStorage").Modules.Net
				:FindFirstChild("RF/Craft")
				:InvokeServer(unpack({ [1] = "Craft", [2] = "SharkAnchor", [3] = 1, [4] = {} }))
		end
	end
end
GetItemsSection.CreateToggle(
	{ Title = "Auto Craft Item Shark Anchor", Desc = nil, Default = Settings["Auto Craft Item Shark Anchor"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Craft Item Shark Anchor"] and (wait(0.1)) do
					pcall(function()
						autoCraftSharkAnchor()
					end)
				end
			end)
		end
		SaveSettings("Auto Craft Item Shark Anchor", g)
	end
)
function AutoYorumini()
	if CheckItemInventory("Dark Dagger") then
		A.CreateNoti({ Title = "Cafe hub", Desc = "u haved Yoru Mini", ShowTime = 5 })
		return
	end
	local g = CheckNameBoss("rip_indra True Form")
	if g then
		repeat
			task.wait()
			sizepart(g)
			if Settings["Select Weapon"] == "Blox Fruit" then
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
			else
				toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
			end
			UsedualFlock()
			ClickM1(g)
		until not IsMobAlive(g) or not Settings["Auto Yoru Mini"]
	elseif not DetectItemPlr("God's Chalice") then
		elitehunter = DetectEliteHunter()
		if elitehunter then
			local g = elitehunter
			if g then
				if not EnsureEliteQuest(g.Name) then
					task.wait()
				else
					repeat
						task.wait()
						sizepart(g)
						if Settings["Select Weapon"] == "Blox Fruit" then
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
						else
							toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
						end
						UsedualFlock()
						ClickM1(g)
					until not IsMobAlive(g) or not Settings["Auto Yoru Mini"]
				end
			end
		else
			local g = Settings["Value Collect Chest to Hop"] or 20
			if f and f >= g and Settings["Auto Yoru Mini (Hop Server)"] then
				HopServer()
				return
			end
			g = GetNearestChest()
			if g then
				f = f + ( 1)
				local R
				repeat
					task.wait()
					if (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - g.Position).Magnitude <= 5 then
						if not R then
							R = (tick())
						elseif tick() - R >= 5 then
							Instance.new("IntValue", g).Name = "Ignored"
							wait(0.5)
						end
						game:GetService("VirtualInputManager"):SendKeyEvent(true, "Space", false, game)
						wait()
						game:GetService("VirtualInputManager"):SendKeyEvent(false, "Space", false, game)
						TweenManager.CancelCurrent()
					end
					toTarget(g.CFrame, true)
				until not g
					or not g.Parent
					or not Settings["Auto Yoru Mini"]
					or (g:GetAttribute("IsDisabled"))
					or (g:FindFirstChild("Ignored"))
					or not g:FindFirstChild("TouchInterest")
			else
				local g = PathFindChest()
				if g then
					toTarget(g.Part.CFrame)
					if
						(g.Part.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (GetNearestChest())
					then
						Instance.new("IntValue", g).Name = "Ignored"
					end
				else
					print("delete")
					for g, g in pairs(game:GetService("Workspace")._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
						if g:FindFirstChild("Ignored") then
							g:FindFirstChild("Ignored"):Destroy()
						end
					end
				end
			end
		end
	else
		f = Settings["Value Collect Chest to Hop"] or 20
		if not IsMisisngLegHaki() and (DetectButtons()) then
			TouchPadHaki()
		elseif not DetectButtons() then
			equiptool("God's Chalice")
			toTarget(game:GetService("Workspace").Map["Boat Castle"].Summoner.Detection.CFrame)
		end
	end
end
GetItemsSection.CreateToggle(
	{
		Title = "Auto Yoru Mini",
		Desc = "u need have 3 haki legendary,\10it will auto chest, kill Elite Hunter Find Chalice,\10Summon And Kill Rip Indra",
		Default = Settings["Auto Yoru Mini"] or false,
	},
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Yoru Mini"] and (wait(0.1)) do
					pcall(function()
						AutoYorumini()
					end)
				end
			end)
		end
		SaveSettings("Auto Yoru Mini", g)
	end
)
GetItemsSection.CreateToggle(
	{
		Title = "Auto Yoru Mini (Hop Server)",
		Desc = "u can change value hop chest in Tab Farming Other",
		Default = Settings["Auto Yoru Mini"] or false,
	},
	function(g)
		SaveSettings("Auto Yoru Mini (Hop Server)", g)
	end
)
MasteryWeaponSection = GetItemsMain.CreateSection("Mastery Weapon")
BlMeleeFarmMastery = {}
TableMelees = {
	Superhuman = 1,
	["Death Step"] = 2,
	["Sharkman Karate"] = 3,
	["Electric Claw"] = 4,
	["Dragon Talon"] = 5,
	["Black Leg"] = 6,
	["Fishman Karate"] = 7,
	Electro = 8,
	["Dragon Claw"] = 9,
}
function DetectMeleeFarmMastery()
	local g, f = 1 / 0
	for R, m in next, TableMelees, nil do
		if not table.find(BlMeleeFarmMastery, R) then
			if g > m then
				g, f = m, R
			end
		end
	end
	return f
end
function CheckMasteryMelee(g)
	for f, f in pairs(game.Players.LocalPlayer.Character:GetChildren()) do
		if f:IsA("Tool") and (g and f.Name == g or not g and f.ToolTip == "Melee") then
			return f.Level.Value
		end
	end
	for f, f in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
		if f:IsA("Tool") and (g and f.Name == g or not g and f.ToolTip == "Melee") then
			return f.Level.Value
		end
	end
end
MasteryWeaponSection.CreateToggle(
	{ Title = "Auto Farm Mastery 600 Melees", Desc = nil, Default = Settings["Auto Farm Mastery 600 Melees"] or false },
	function(g)
		if g then
			Q = true
			o:SetStage(true)
			d:SetValue("Melee")
		elseif not g and Q then
			o:SetStage(false)
			Q = false
		end
		if g then
			spawn(function()
				while Settings["Auto Farm Mastery 600 Melees"] and (task.wait()) do
					local f, f = pcall(function()
						local R = DetectMeleeFarmMastery()
						if
							not game.Players.LocalPlayer.Character:FindFirstChild(R)
							and not game.Players.LocalPlayer.Backpack:FindFirstChild(R)
						then
							if R == "Dragon Claw" then
								game.ReplicatedStorage.Remotes.CommF_:InvokeServer(
									"BlackbeardReward",
									"DragonClaw",
									"1"
								)
								game.ReplicatedStorage.Remotes.CommF_:InvokeServer(
									"BlackbeardReward",
									"DragonClaw",
									"2"
								)
								return
							end
							local m = string.gsub(R, " ", "")
							game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Buy" .. m)
						elseif CheckMasteryMelee(R) >= 600 then
							table.insert(BlMeleeFarmMastery, R)
						end
					end)
					if f then
						print(f)
					end
				end
			end)
		end
		SaveSettings("Auto Farm Mastery 600 Melees", g)
	end
)
function DetectSwordUnlock()
	local g, f, R = next, B()
	local m, l = 0
	for S, S in g, f, R do
		if S.Type == "Sword" and 600 > S.Mastery then
			if m < S.Rarity then
				m, l = S.Rarity, S.Name
			end
		end
	end
	return l
end
MasteryWeaponSection.CreateToggle(
	{
		Title = "Auto Farm Mastery 600 Sword In Inventory",
		Desc = nil,
		Default = Settings["Auto Farm Mastery 600 Sword In Inventory"] or false,
	},
	function(g)
		if g then
			Q = true
			o:SetStage(true)
			d:SetValue("Sword")
		elseif not g and Q then
			o:SetStage(false)
			Q = false
		end
		if g then
			spawn(function()
				while Settings["Auto Farm Mastery 600 Sword In Inventory"] and (task.wait()) do
					pcall(function()
						local f = DetectSwordUnlock()
						if f and not t.Backpack:FindFirstChild(f) and not t.Character:FindFirstChild(f) then
							game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadItem", f)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Farm Mastery 600 Sword In Inventory", g)
	end
)
UpgradeWeaponSection = GetItemsMain.CreateSection("Upgrade Weapon")
getgenv().StatusUpgradeWP = UpgradeWeaponSection.CreateLabel({ Title = "" })
function DetectGunUnlock()
	local g, f, R = next, B()
	local m, l = 0
	for Q, Q in g, f, R do
		if Q.Type == "Gun" and 600 > Q.Mastery then
			if m < Q.Rarity then
				m, l = Q.Rarity, Q.Name
			end
		end
	end
	return l
end
function DetectItemUpgrade(g)
	local f, R =
		{},
		{
			[1] = "UpgradeItem",
			[2] = "Check",
			[3] = game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(NameWeapon(g))
				or (game:GetService("Players").LocalPlayer.Character:FindFirstChild(NameWeapon(g))),
		}
	for g, g in next, game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(R)).Required, nil do
		f[g.Name] = g.Required
	end
	f.NameWp = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(R)).Result.Name
	f.Physical = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(R)).Result.Physical
	return f
end
function DetectNameWpUpgrade(g)
	local f, R, m = next, B()
	local l, Q = 0
	for S, S in f, R, m do
		if S.Type == g and S.Upgrades == 0 then
			if l < S.Rarity then
				l, Q = S.Rarity, S.Name
			else
				Q = (function() if l == S.Rarity then return S.Name else return Q end end)()
			end
		end
	end
	return Q
end
local g, f
function DetectMaterialsUpgrade()
	for R, m in next, f, nil do
		if
			R ~= "NameWp"
			and R ~= "Physical"
			and not CheckCountItem(R, m)
			and R ~= "Dark Fragment"
			and NameWorldMaterials[R][game.PlaceId]
		then
			return R
		end
	end
	for R, m in next, f, nil do
		if R ~= "NameWp" and R ~= "Physical" and not CheckCountItem(R, m) then
			return R
		end
	end
end
function AutoUpgradeWeapon(R)
	if NameWeapon(R) ~= DetectNameWpUpgrade(R) then
		if getgenv().StatusUpgradeWP then
			StatusUpgradeWP.SetText("Change Weapon" .. DetectNameWpUpgrade(R))
		end
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadItem", DetectNameWpUpgrade(R))
		return
	end
	if not f or f.NameWp ~= DetectNameWpUpgrade(R) then
		if not g then
			for _i46, l in pairs(game.Workspace.NPCs:GetDescendants()) do
				local m = l:IsA("Model") and l.Name == "Blacksmith" and (l:FindFirstChild("Head"))
				if m then
					g = l.Head.CFrame * CFrame.new(0, -2, 2)
				end
			end
			for _i47, l in pairs(game:GetService("ReplicatedStorage").NPCs:GetDescendants()) do
				local m = l:IsA("Model") and l.Name == "Blacksmith" and (l:FindFirstChild("Head")) and not g
				if m then
					g = l.Head.CFrame * CFrame.new(0, -2, 2)
				end
			end
		else
			if getgenv().StatusUpgradeWP then
				StatusUpgradeWP.SetText("Get info Upgrade WP")
			end
			if t:DistanceFromCharacter(g.Position) > 10 then
				toTarget(g, true)
			else
				f = DetectItemUpgrade(R)
			end
		end
		return
	end
	local m = (function() if f then return (DetectMaterialsUpgrade()) else return nil end end)()
	if f and not m then
		if getgenv().StatusUpgradeWP then
			StatusUpgradeWP.SetText("Go Upgrade Weapon")
		end
		toTarget(g, true)
		if t:DistanceFromCharacter(g.Position) < 10 then
			if game:GetService("Players").LocalPlayer.PlayerGui.Main.Craft.Visible then
				wait(1)
				for g, g in
					pairs(
						getconnections(
							game:GetService("Players").LocalPlayer.PlayerGui.Main.Craft.Main.Bottom.Confirm.Activated
						)
					)
				do
					g.Function()
				end
				if not game:GetService("Players").LocalPlayer.PlayerGui.Main.Craft.Main.Bottom.Confirm.Visible then
					for g, g in
						pairs(
							getconnections(
								game:GetService("Players").LocalPlayer.PlayerGui.Main.Craft.Main.Bottom.Close.Activated
							)
						)
					do
						g.Function()
					end
				end
			else
				local g = {
					[1] = "UpgradeItem",
					[2] = "Check",
					[3] = game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(NameWeapon(R))
						or (game:GetService("Players").LocalPlayer.Character:FindFirstChild(NameWeapon(R))),
				}
				local f = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(g))
				require(game.Players.LocalPlayer.PlayerGui.Main.UIController.Craft)(f.Required, f.Result, f.ResultStats)
				wait(1)
			end
		end
	end
	if m then
		R = NameMaterials[m]
		if not R then
			A.CreateNoti({ Title = "Cafe hub", Desc = "Not Support Material" .. m .. "Sorry", ShowTime = 5 })
			wait(5)
			return
		end
		if not NameWorldMaterials[m][game.PlaceId] then
			local g = NameWorldMaterials[m][getgenv().CheckPlaceId2]
				or NameWorldMaterials[m][getgenv().CheckPlaceId3]
				or NameWorldMaterials[m][getgenv().CheckPlaceId]
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(g)
			return
		end
		if getgenv().StatusUpgradeWP then
			StatusUpgradeWP.SetText("Farm Material " .. m)
		end
		local g = DetectMob(R)
		if not g then
			if typeof(R) == "table" then
				if #N >= #R then
					N = {}
					return
				end
				local f = DetectPartSpawnMob(DetectNameTablePart(R))
				if f then
					table.insert(N, DetectNameTablePart(R))
					repeat
						wait()
						toTarget(f.CFrame * CFrame.new(0, 60, 0))
					until (f.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob(R))
						or not Settings["Auto Upgrade Sword Inventory"]
							and not Settings["Auto Upgrade Gun Inventory"]
					wait(1)
				end
			else
				local f = DetectPartSpawnMob(R, true)
				if f then
					Instance.new("IntValue", f).Name = "Ignored"
					repeat
						wait()
						toTarget(f.CFrame * CFrame.new(0, 60, 0))
					until (f.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
						or (DetectMob(R))
						or not Settings["Auto Upgrade Sword Inventory"]
							and not Settings["Auto Upgrade Gun Inventory"]
					wait(1)
				else
					DeleteIgnoredMobSpawn()
				end
			end
		else
			repeat
				task.wait()
				sizepart(g)
				BringMob(g)
				UsedualFlock()
				ClickM1(g)
				if Settings["Select Weapon"] == "Blox Fruit" then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
				else
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
				end
			until not IsMobAlive(g)
				or not Settings["Auto Upgrade Sword Inventory"] and not Settings["Auto Upgrade Gun Inventory"]
		end
	end
end
UpgradeWeaponSection.CreateToggle(
	{ Title = "Auto Upgrade Sword Inventory", Desc = nil, Default = Settings["Auto Upgrade Sword Inventory"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Upgrade Sword Inventory"] and (task.wait(0.1)) do
					local f, f = pcall(function()
						AutoUpgradeWeapon("Sword")
					end)
					if f then
						print(f)
					end
				end
			end)
		end
		SaveSettings("Auto Upgrade Sword Inventory", g)
	end
)
UpgradeWeaponSection.CreateToggle(
	{ Title = "Auto Upgrade Gun Inventory", Desc = nil, Default = Settings["Auto Upgrade Gun Inventory"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Upgrade Gun Inventory"] and (task.wait(0.1)) do
					local f, f = pcall(function()
						AutoUpgradeWeapon("Gun")
					end)
					if f then
						print(f)
					end
				end
			end)
		end
		SaveSettings("Auto Upgrade Gun Inventory", g)
	end
)
VolcanoTab = Main.CreatePage({ Page_Name = "Volcano Event", Page_Title = "Volcano Event Tab" })
SettingsVolcanoSection = VolcanoTab.CreateSection("Settings Volcano")
SettingsVolcanoSection.CreateDropdown(
	{
		Title = "Select Weapon Kill Golem",
		List = { "Melee", "Sword", "Blox Fruit" },
		Search = true,
		Selected = false,
		Default = Settings["Select Weapon Kill Golem"] or nil,
	},
	function(g)
		SaveSettings("Select Weapon Kill Golem", g)
	end
)
SettingsVolcanoSection.CreateDropdown(
	{
		Title = "Select Weapons Fix Lava",
		List = PrepareMultiSelectList(E, Settings["Select Weapons Fix Lava"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Weapons Fix Lava"] or nil,
	},
	function(g, f)
		SaveSettings("Select Weapons Fix Lava", g, f)
	end
)
SettingsVolcanoSection.CreateDropdown(
	{
		Title = "Select Method Kill Golem",
		List = { "Click M1", "Instant Kill [ Risk and can bug no die mob ]" },
		Search = true,
		Selected = false,
		Default = Settings["Select Method Kill Golem"] or nil,
	},
	function(g)
		SaveSettings("Select Method Kill Golem", g)
	end
)
FarmingVolcanoSection = VolcanoTab.CreateSection("Farming Volcano")
function AutoCraftinMagnetVol()
	if not CheckItemInventory("Volcanic Magnet") then
		if not CheckCountItem("Scrap Metal", 10) then
			local g = { "Jungle Pirate" }
			local f = DetectMob(g)
			if not f then
				if typeof(g) == "table" then
					if #N >= #g then
						N = {}
						return
					end
					local R = DetectPartSpawnMob(DetectNameTablePart(g))
					if R then
						table.insert(N, DetectNameTablePart(g))
						repeat
							wait()
							toTarget(R.CFrame * CFrame.new(0, 60, 0))
						until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
							or (DetectMob(g))
							or not Settings["Auto Crafting Volcanic Magnet"]
						wait(1)
					end
				end
			else
				repeat
					task.wait()
					sizepart(f)
					BringMob(f)
					UsedualFlock()
					ClickM1(f)
					if Settings["Select Weapon"] == "Blox Fruit" then
						toTarget(f.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
					else
						toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					end
				until not IsMobAlive(f) or not Settings["Auto Crafting Volcanic Magnet"]
			end
			return
		elseif not CheckCountItem("Blaze Ember", 15) then
			local g = workspace.NPCs:FindFirstChild("Dragon Hunter")
				or (game:GetService("ReplicatedStorage").NPCs:FindFirstChild("Dragon Hunter"))
				or NPCManager.getNPCsByName("Dragon Hunter")[1]._modelState._instance
			if not getgenv().QuestHunterDragon then
				if t:DistanceFromCharacter(g.HumanoidRootPart.Position) > 8 then
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
				else
					local g = game:GetService("ReplicatedStorage")
						:WaitForChild("Modules")
						:WaitForChild("Net")
						:WaitForChild("RF/DragonHunter")
						:InvokeServer(unpack({ [1] = { Context = "Check" } }))
					if not g or g and not g.Text then
						getgenv().QuestHunterDragon = game:GetService("ReplicatedStorage")
							:WaitForChild("Modules")
							:WaitForChild("Net")
							:WaitForChild("RF/DragonHunter")
							:InvokeServer(unpack({ [1] = { Context = "RequestQuest" } })).Text
					else
						getgenv().QuestHunterDragon = g.Text
					end
				end
			else
				local g = DetectEmberTemplate()
				if g then
					Instance.new("IntValue", g).Name = "Ignored"
					repeat
						wait()
						toTarget(g.Part.CFrame)
					until not g or not g.Parent
					return
				end
				if string.find(getgenv().QuestHunterDragon, "Hydra Enforcers") then
					local f = DetectMob("Hydra Enforcer")
					if not f then
						local R = DetectPartSpawnMob("Hydra Enforcer", true)
						if R then
							Instance.new("IntValue", R).Name = "Ignored"
							repeat
								wait()
								toTarget(R.CFrame * CFrame.new(0, 60, 0))
							until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
								or (DetectMob("Hydra Enforcer"))
								or not Settings["Auto Quest Dragon Hunter"]
								or g
							wait(1)
						else
							DeleteIgnoredMobSpawn()
						end
					else
						repeat
							task.wait()
							sizepart(f)
							BringMob(f)
							UsedualFlock()
							ClickM1(f)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(f.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
							else
								toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
						until not IsMobAlive(f) or not Settings["Auto Crafting Volcanic Magnet"] or g
					end
				elseif string.find(getgenv().QuestHunterDragon, "Venomous Assailants") then
					local f = DetectMob("Venomous Assailant")
					if not f then
						local R = DetectPartSpawnMob("Venomous Assailant", true)
						if R then
							Instance.new("IntValue", R).Name = "Ignored"
							repeat
								wait()
								toTarget(R.CFrame * CFrame.new(0, 60, 0))
							until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
								or (DetectMob("Venomous Assailant"))
								or not Settings["Auto Crafting Volcanic Magnet"]
								or g
							wait(1)
						else
							DeleteIgnoredMobSpawn()
						end
					else
						repeat
							task.wait()
							sizepart(f)
							BringMob(f)
							UsedualFlock()
							ClickM1(f)
							if Settings["Select Weapon"] == "Blox Fruit" then
								toTarget(f.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
							else
								toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							end
						until not IsMobAlive(f) or not Settings["Auto Crafting Volcanic Magnet"] or g
					end
				elseif string.find(getgenv().QuestHunterDragon, "trees") then
					local f, R = DetectTree(), workspace.CurrentCamera
					if f then
						Instance.new("IntValue", f).Name = "Ignored"
						local m = tick()
						repeat
							wait()
							local E = f.WorldPivot.Position
							if t:DistanceFromCharacter(E) < 50 then
								AutoAllSkill()
							end
							if f:FindFirstChild("Meshes/plant1_Icosphere", true) then
								toTarget(f.WorldPivot)
								getgenv().AimPos = f.WorldPivot
								G.Hit = CFrame.new(R.CFrame.Position, E)
								G.Target = f
							else
								local E, l =
									(f.WorldPivot * CFrame.new(5, -20, 0)).Position,
									(f.WorldPivot * CFrame.new(0, -20, 0)).Position
								toTarget(CFrame.new(E))
								getgenv().AimPos = CFrame.new(l)
								G.Hit = CFrame.new(R.CFrame.Position, l)
								G.Target = f
							end
						until not f
							or not f.Parent
							or not Settings["Auto Crafting Volcanic Magnet"]
							or g
							or (f:GetAttribute("AlreadyDestroyedClient"))
							or tick() - m >= 15
					end
				end
			end
			return
		end
		if CheckCountItem("Scrap Metal", 10) and (CheckCountItem("Blaze Ember", 15)) then
			game:GetService("ReplicatedStorage").Modules.Net
				:FindFirstChild("RF/Craft")
				:InvokeServer(unpack({ [1] = "Craft", [2] = "Volcanic Magnet", [3] = 1, [4] = {} }))
			wait(2)
		end
	else
		A.CreateNoti({ Title = "Cafe hub", Desc = "Done Craft Volcanic Magnet", ShowTime = 5 })
		ToggleAutoCraftingVolcanicMagnet:SetStage(false)
	end
end
ToggleAutoCraftingVolcanicMagnet = FarmingVolcanoSection.CreateToggle(
	{ Title = "Auto Crafting Volcanic Magnet", Desc = nil, Default = Settings["Auto Crafting Volcanic Magnet"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Crafting Volcanic Magnet"] and (wait(0.1)) do
					pcall(function()
						AutoCraftinMagnetVol()
					end)
				end
			end)
		end
		SaveSettings("Auto Crafting Volcanic Magnet", g)
	end
)
function AutoFindPrehistoric()
	if
		not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland")
		and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
		and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
	then
		getgenv().RespawnVolcano = true
		local g = checkboat()
		if not g or g and t:DistanceFromCharacter(g.VehicleSeat.Position) >= 4000 then
			local f = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
			if (f.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
				if (f.Position - t.Character.HumanoidRootPart.Position).Magnitude > 1000 then
					if game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value == "Tiki" then
						t.Character.Humanoid.Health = 0
						return
					end
				end
				toTarget(f)
			else
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade")
				wait(3)
			end
		elseif t.Character.Humanoid.Sit then
			local f, R, m =
				CFrame.new(-118834.515625, 160, -78.9505844116211) * CFrame.new(0, 0, 99999999),
				CFrame.new(-32975.9921875, 160, 25963.7109375),
				(function() if Settings["Will Back When over 10km"]
					then return (function() if DistanceFindLeviathan() >= 12000
						then return true
						else return (function() if DistanceFindLeviathan() <= 4800 then return false else return false end end)() end end)()
					else return false end end)()
			repeat
				task.wait(0.5)
				NoclipBoat(g)
				if Settings["Will Back When over 10km"] then
					m = (function() if DistanceFindLeviathan() >= 10000
						then return true
						else return (function() if DistanceFindLeviathan() <= 4800 then return false else return m end end)() end end)()
					if m then
						manageTween(g.VehicleSeat, R, 350, "TweenBoatBack")
					end
				end
				if not m or not Settings["Will Back When over 10km"] then
					manageTween(g.VehicleSeat, f, 350, "TweenBoat")
				end
			until not Settings["Auto Find Prehistoric Island"]
				or not t.Character.Humanoid.Sit
				or (game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland"))
			if getgenv().TweenBoat then
				getgenv().TweenBoat:Pause()
				getgenv().TweenBoat:Cancel()
			end
			if getgenv().TweenBoatBack then
				getgenv().TweenBoatBack:Pause()
				getgenv().TweenBoatBack:Cancel()
			end
		else
			if getgenv().TweenBoat then
				getgenv().TweenBoat:Pause()
				getgenv().TweenBoat:Cancel()
			end
			if getgenv().TweenBoatBack then
				getgenv().TweenBoatBack:Pause()
				getgenv().TweenBoatBack:Cancel()
			end
			toTarget(g.VehicleSeat.CFrame)
		end
	else
		if getgenv().RespawnVolcano and Settings["Webhook Find Prehistoric Island"] then
			getgenv().RespawnVolcano = false
			WebhookFindVolcano()
		end
		if getgenv().TweenBoat then
			getgenv().TweenBoat:Pause()
			getgenv().TweenBoat:Cancel()
		end
		A.CreateNoti({ Title = "Cafe hub", Desc = "Prehistoric Island Spawned", ShowTime = 5 })
		ToggleAutoFindPrehistoricIsland:SetStage(false)
		wait(5)
	end
end
ToggleAutoFindPrehistoricIsland = FarmingVolcanoSection.CreateToggle(
	{ Title = "Auto Find Prehistoric Island", Desc = nil, Default = Settings["Auto Find Prehistoric Island"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Find Prehistoric Island"] and (wait(0.1)) do
					pcall(function()
						AutoFindPrehistoric()
					end)
				end
			end)
		end
		SaveSettings("Auto Find Prehistoric Island", g)
	end
)
function AutoAttackVolcano()
	if game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland") then
		if not t:GetAttribute("CurrentLocation") or t:GetAttribute("CurrentLocation") ~= "Prehistoric Island" then
			local g = DetectNpc("Fossil Expert")
			if g then
				toTarget(g.HumanoidRootPart.CFrame)
				return
			end
		end
		if DetectLava() then
			local g, f, R = next, workspace.Map.PrehistoricIsland:GetDescendants()
			for m, m in g, f, R do
				if m.Name == "TouchInterest" and m.Parent.Name ~= "TrialTeleport" then
					m:Destroy()
				end
			end
		end
		if #workspace.Map.PrehistoricIsland.Core.InteriorLava:GetChildren() > 0 then
			DeleteLava()
		end
		if
			not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
			and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
		then
			if
				workspace.Map.PrehistoricIsland.Core:FindFirstChild("ActivationPrompt")
				and (workspace.Map.PrehistoricIsland.Core.ActivationPrompt:FindFirstChild("ProximityPrompt"))
			then
				toTarget(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.CFrame)
				if t:DistanceFromCharacter(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.Position) < 8 then
					fireproximityprompt(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.ProximityPrompt, 1)
					wait(3)
				end
				return
			elseif
				not workspace.Map.PrehistoricIsland.Core:FindFirstChild("ActivationPrompt")
				and not workspace.Map.PrehistoricIsland.Core:FindFirstChild("FossilExpertSpawn")
			then
				local g = DetectNpc("Fossil Expert")
				if g then
					toTarget(g.HumanoidRootPart.CFrame)
					return
				end
			end
		else
			if b then
				local g = workspace.Map.PrehistoricIsland.Core.PrehistoricRelic.Skull
				repeat
					task.wait()
					toTarget(g.CFrame)
				until t:DistanceFromCharacter(g.Position) <= 200 or (DetectGolem()) or (DetectRockVolcano())
				b = false
				return
			end
			local g = DetectGolem()
			if g then
				repeat
					task.wait()
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 20, 7))
					if Settings["Select Method Kill Golem"] == "Instant Kill [ Risk and can bug no die mob ]" then
						if t:DistanceFromCharacter(g.HumanoidRootPart.Position) < 50 then
							KillRaidEnemy()
						end
					else
						equiptool(NameWeapon(Settings["Select Weapon Kill Golem"] or "Melee"))
						getgenv().ClickM1Volcano(g)
					end
					if not getgenv().KillMobRaid and Settings["Kill Aura Only Raid And Volcano"] then
						getgenv().KillMobRaid = true
						local f = Settings["Time Delay Kill"] or 5
						g.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
						delay(f, function()
							getgenv().KillMobRaid = false
						end)
					end
				until not IsMobAlive(g) or not Settings["Auto Event Prehistoric Island"]
			end
			g = DetectRockVolcano()
			if g then
				if Settings["Fix Volcano Safe"] then
					local f = DetectPositionVolcano()
					local R, R = CheckPosnearRock(f, t.Character.HumanoidRootPart)
					if t:DistanceFromCharacter((CheckPosnearRock(f, g.WorldPivot))) >= 400 then
						s = R + 1
						if R >= 7 then
							s = 1
						end
						local R = f[s]
						toTarget(CFrame.new(R))
					else
						local f = X[math.floor(g.WorldPivot.Position.Y)]
						repeat
							task.wait()
							if t:DistanceFromCharacter((g.WorldPivot * f).Position) > 8 then
								toTarget(g.WorldPivot * f)
							end
							if t:DistanceFromCharacter(g.WorldPivot.Position) < 100 then
								AutoUseSkillFixLava()
							end
							getgenv().AimPos = g.WorldPivot
							local R = workspace.CurrentCamera
							G.Hit = g.WorldPivot
							G.Target = g
						until not g
							or not g.Parent
							or not Settings["Auto Event Prehistoric Island"]
							or not g.VFXLayer.Specs.Enabled
							or (DetectGolem())
						f = DetectGolem()
						if not f then
							b = true
						end
						wait(1)
					end
				else
					local f = X[math.floor(g.WorldPivot.Position.Y)]
					repeat
						task.wait()
						if t:DistanceFromCharacter((g.WorldPivot * f).Position) > 8 then
							toTarget(g.WorldPivot * f)
						end
						if t:DistanceFromCharacter(g.WorldPivot.Position) < 100 then
							AutoUseSkillFixLava()
						end
						getgenv().AimPos = g.WorldPivot
						local R = workspace.CurrentCamera
						G.Hit = g.WorldPivot
						G.Target = g
					until not g
						or not g.Parent
						or not Settings["Auto Event Prehistoric Island"]
						or not g.VFXLayer.Specs.Enabled
						or (DetectGolem())
					f = DetectGolem()
					if not f then
						b = true
					end
				end
			end
		end
	end
end
FarmingVolcanoSection.CreateToggle(
	{
		Title = "Auto Event Prehistoric Island",
		Desc = "auto Start Event and Auto kill golem, Auto Fix Volcano",
		Default = Settings["Auto Event Prehistoric Island"] or false,
	},
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Event Prehistoric Island"] and (wait(0.1)) do
					local f, f = pcall(function()
						AutoAttackVolcano()
					end)
					if f then
						print(f)
					end
				end
			end)
		end
		SaveSettings("Auto Event Prehistoric Island", g)
	end
)
function DetectBone()
	for g, g in game.workspace:GetChildren() do
		if g.Name == "DinoBone" then
			return g
		end
	end
end
FarmingVolcanoSection.CreateToggle(
	{ Title = "Auto Collect Bone", Desc = nil, Default = Settings["Auto Collect Bone"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Collect Bone"] and (wait()) do
					pcall(function()
						local f = DetectBone()
						if
							f
							and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
							and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
						then
							toTarget(f.CFrame)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Collect Bone", g)
	end
)
function DetectDragonEggs()
	if #workspace.Map.PrehistoricIsland.Core.SpawnedDragonEggs:GetChildren() > 0 then
		for g, g in workspace.Map.PrehistoricIsland.Core.SpawnedDragonEggs:GetChildren() do
			if
				g.Name == "DragonEgg"
				and (g:FindFirstChild("Molten"))
				and (g.Molten:FindFirstChild("ProximityPrompt"))
			then
				return g
			end
		end
	end
end
FarmingVolcanoSection.CreateToggle(
	{ Title = "Auto Collect Egg", Desc = nil, Default = Settings["Auto Collect Egg"] or false },
	function(g)
		if g then
			spawn(function()
				while Settings["Auto Collect Egg"] and (wait()) do
					pcall(function()
						local f = DetectDragonEggs()
						if f then
							if DetectBone() and Settings["Auto Collect Bone"] then
								return
							end
							toTarget(f.Molten.CFrame)
							if t:DistanceFromCharacter(f.Molten.Position) < 8 then
								fireproximityprompt(f.Molten.ProximityPrompt)
							end
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Collect Egg", g)
	end
)
function FullyEventVolcano()
	if not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland") then
		getgenv().RespawnVolcano = true
		getgenv().turnoffnoclipBoatt = true
		if not CheckItemInventory("Volcanic Magnet") and not Settings["Ignore Craft Volcanic Magnet"] then
			if getgenv().dacoMagnet then
				local g = tick()
				repeat
					wait()
				until tick() - g >= 5 or (game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland"))
				getgenv().dacoMagnet = false
				return
			end
			if not CheckCountItem("Scrap Metal", 10) then
				local g = { "Jungle Pirate", "Musketeer Pirate" }
				local f = DetectMob(g)
				if not f then
					if typeof(g) == "table" then
						if #N >= #g then
							N = {}
							return
						end
						local R = DetectPartSpawnMob(DetectNameTablePart(g))
						if R then
							table.insert(N, DetectNameTablePart(g))
							repeat
								wait()
								toTarget(R.CFrame * CFrame.new(0, 60, 0))
							until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
								or (DetectMob(g))
								or not Settings["Fully Event Prehistoric Island"]
							wait(1)
						end
					end
				else
					repeat
						task.wait()
						sizepart(f)
						BringMob(f)
						UsedualFlock()
						ClickM1(f)
						toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
					until not IsMobAlive(f) or not Settings["Fully Event Prehistoric Island"]
				end
				return
			elseif not CheckCountItem("Blaze Ember", 15) then
				local g = workspace.NPCs:FindFirstChild("Dragon Hunter")
					or (game:GetService("ReplicatedStorage").NPCs:FindFirstChild("Dragon Hunter"))
					or NPCManager.getNPCsByName("Dragon Hunter")[1]._modelState._instance
				if not getgenv().QuestHunterDragon then
					if t:DistanceFromCharacter(g.HumanoidRootPart.Position) > 8 then
						toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
					else
						local g = game:GetService("ReplicatedStorage")
							:WaitForChild("Modules")
							:WaitForChild("Net")
							:WaitForChild("RF/DragonHunter")
							:InvokeServer(unpack({ [1] = { Context = "Check" } }))
						if not g or g and not g.Text then
							getgenv().QuestHunterDragon = game:GetService("ReplicatedStorage")
								:WaitForChild("Modules")
								:WaitForChild("Net")
								:WaitForChild("RF/DragonHunter")
								:InvokeServer(unpack({ [1] = { Context = "RequestQuest" } })).Text
						else
							getgenv().QuestHunterDragon = g.Text
						end
					end
				else
					local g = DetectEmberTemplate()
					if g then
						Instance.new("IntValue", g).Name = "Ignored"
						repeat
							wait()
							toTarget(g.Part.CFrame)
						until not g or not g.Parent
						return
					end
					if string.find(getgenv().QuestHunterDragon, "Hydra Enforcers") then
						local f = DetectMob("Hydra Enforcer")
						if not f then
							local R = DetectPartSpawnMob("Hydra Enforcer", true)
							if R then
								Instance.new("IntValue", R).Name = "Ignored"
								repeat
									wait()
									toTarget(R.CFrame * CFrame.new(0, 60, 0))
								until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
									or (DetectMob("Hydra Enforcer"))
									or not Settings["Fully Event Prehistoric Island"]
									or g
								wait(1)
							else
								DeleteIgnoredMobSpawn()
							end
						else
							repeat
								task.wait()
								sizepart(f)
								BringMob(f)
								UsedualFlock()
								ClickM1(f)
								if Settings["Select Weapon"] == "Blox Fruit" then
									toTarget(f.HumanoidRootPart.CFrame * CFrame.new(-7, 20, 0))
								else
									toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
								end
							until not IsMobAlive(f) or not Settings["Fully Event Prehistoric Island"] or g
						end
					elseif string.find(getgenv().QuestHunterDragon, "Venomous Assailants") then
						local f = DetectMob("Venomous Assailant")
						if not f then
							local R = DetectPartSpawnMob("Venomous Assailant", true)
							if R then
								Instance.new("IntValue", R).Name = "Ignored"
								repeat
									wait()
									toTarget(R.CFrame * CFrame.new(0, 60, 0))
								until (R.Position - t.Character.HumanoidRootPart.Position).Magnitude <= 100
									or (DetectMob("Venomous Assailant"))
									or not Settings["Fully Event Prehistoric Island"]
									or g
								wait(1)
							else
								DeleteIgnoredMobSpawn()
							end
						else
							repeat
								task.wait()
								sizepart(f)
								BringMob(f)
								UsedualFlock()
								ClickM1(f)
								toTarget(f.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
							until not IsMobAlive(f) or not Settings["Fully Event Prehistoric Island"] or g
						end
					elseif string.find(getgenv().QuestHunterDragon, "trees") then
						local f, R = workspace.CurrentCamera, DetectTree()
						if R then
							Instance.new("IntValue", R).Name = "Ignored"
							local m = tick()
							repeat
								wait()
								local E = R.WorldPivot.Position
								if t:DistanceFromCharacter(E) < 50 then
									AutoAllSkill()
								end
								if R:FindFirstChild("Meshes/plant1_Icosphere", true) then
									toTarget(R.WorldPivot)
									getgenv().AimPos = R.WorldPivot
									G.Hit = CFrame.new(f.CFrame.Position, E)
									G.Target = R
								else
									local E, l =
										(R.WorldPivot * CFrame.new(5, -20, 0)).Position,
										(R.WorldPivot * CFrame.new(0, -20, 0)).Position
									toTarget(CFrame.new(E))
									getgenv().AimPos = CFrame.new(l)
									G.Hit = CFrame.new(f.CFrame.Position, l)
									G.Target = R
								end
							until not R
								or not R.Parent
								or not Settings["Fully Event Prehistoric Island"]
								or g
								or (R:GetAttribute("AlreadyDestroyedClient"))
								or tick() - m >= 15
						end
					end
				end
				return
			end
			if CheckCountItem("Scrap Metal", 10) and (CheckCountItem("Blaze Ember", 15)) then
				game:GetService("ReplicatedStorage").Modules.Net
					:FindFirstChild("RF/Craft")
					:InvokeServer(unpack({ [1] = "Craft", [2] = "Volcanic Magnet", [3] = 1, [4] = {} }))
				wait(2)
			end
		else
			getgenv().dacoMagnet = true
			if
				not game:GetService("Workspace").Map:FindFirstChild("PrehistoricIsland")
				and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
				and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
			then
				local g = checkboat()
				if not g or g and t:DistanceFromCharacter(g.VehicleSeat.Position) >= 4000 then
					local f = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
					if (f.Position - t.Character.HumanoidRootPart.Position).Magnitude > 8 then
						if (f.Position - t.Character.HumanoidRootPart.Position).Magnitude > 1000 then
							if
								not t:GetAttribute("CurrentLocation")
								or t:GetAttribute("CurrentLocation") ~= "Tiki Outpost"
							then
								if
									game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value == "Tiki"
									or game:GetService("Players").LocalPlayer.Data.LastSpawnPoint.Value == "Tiki2"
								then
									t.Character.Humanoid.Health = 0
									return
								end
							end
						end
						toTarget(f)
					else
						game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade")
						wait(3)
					end
				elseif t.Character.Humanoid.Sit then
					task.spawn(function()
						NoclipBoat(g)
					end)
					local f = CFrame.new(-118834.515625, g.WorldPivot.Y, -78.9505844116211) * CFrame.new(0, 0, 99999999)
					manageTween(g.VehicleSeat, f, 350, "TweenBoat")
				else
					if getgenv().TweenBoat then
						getgenv().TweenBoat:Pause()
						getgenv().TweenBoat:Cancel()
					end
					toTarget(g.VehicleSeat.CFrame)
				end
			end
		end
	else
		if getgenv().turnoffnoclipBoatt then
			getgenv().turnoffnoclipBoatt = false
			local g = checkboat()
			if g then
				TurnOffNoclipBoat(g)
			end
		end
		if getgenv().RespawnVolcano and Settings["Webhook Find Prehistoric Island"] then
			getgenv().RespawnVolcano = false
			WebhookFindVolcano()
		end
		if getgenv().TweenBoat then
			getgenv().TweenBoat:Pause()
			getgenv().TweenBoat:Cancel()
		end
		if not t:GetAttribute("CurrentLocation") or t:GetAttribute("CurrentLocation") ~= "Prehistoric Island" then
			local g = DetectNpc("Fossil Expert")
			if g then
				toTarget(g.HumanoidRootPart.CFrame)
				return
			end
		end
		local g = DetectDragonEggs()
		if g then
			toTarget(g.Molten.CFrame)
			if t:DistanceFromCharacter(g.Molten.Position) < 8 then
				fireproximityprompt(g.Molten.ProximityPrompt)
			end
			return
		end
		if not Settings["Ignore Collect Bone"] then
			g = DetectBone()
			if
				g
				and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
				and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
			then
				toTarget(g.CFrame)
				return
			end
		end
		if
			t:GetAttribute("CurrentLocation") == "Prehistoric Island"
			and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
			and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
			and getgenv().CanReset
		then
			g = tick()
			repeat
				wait()
			until tick() - g >= 10
				or not Settings["Fully Event Prehistoric Island"]
				or DetectBone() and not Settings["Ignore Collect Bone"]
				or (DetectDragonEggs())
			if
				Settings["Fully Event Prehistoric Island"]
				and not DetectDragonEggs()
				and (not DetectBone() and not Settings["Ignore Collect Bone"] or Settings["Ignore Collect Bone"])
			then
				t.Character.Humanoid.Health = 0
				getgenv().CanReset = false
			end
		end
		if DetectLava() then
			local f, R, m = next, workspace.Map.PrehistoricIsland:GetDescendants()
			for E, E in f, R, m do
				if E.Name == "TouchInterest" and E.Parent.Name ~= "TrialTeleport" then
					E:Destroy()
				end
			end
		end
		if #workspace.Map.PrehistoricIsland.Core.InteriorLava:GetChildren() > 0 then
			DeleteLava()
		end
		if
			not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.PrehistoricRaidTimer.Visible
			and not game:GetService("Players").LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
		then
			if
				workspace.Map.PrehistoricIsland.Core:FindFirstChild("ActivationPrompt")
				and (workspace.Map.PrehistoricIsland.Core.ActivationPrompt:FindFirstChild("ProximityPrompt"))
			then
				toTarget(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.CFrame)
				if t:DistanceFromCharacter(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.Position) < 8 then
					fireproximityprompt(workspace.Map.PrehistoricIsland.Core.ActivationPrompt.ProximityPrompt, 1)
					wait(3)
				end
				return
			elseif
				not workspace.Map.PrehistoricIsland.Core:FindFirstChild("ActivationPrompt")
				and not workspace.Map.PrehistoricIsland.Core:FindFirstChild("FossilExpertSpawn")
			then
				g = DetectNpc("Fossil Expert")
				if g then
					toTarget(g.HumanoidRootPart.CFrame)
					return
				end
			end
		else
			getgenv().CanReset = true
			if b then
				local g = workspace.Map.PrehistoricIsland.Core.PrehistoricRelic.Skull
				repeat
					task.wait()
					toTarget(g.CFrame)
				until t:DistanceFromCharacter(g.Position) <= 200 or (DetectGolem()) or (DetectRockVolcano())
				b = false
				return
			end
			local g = DetectGolem()
			if g then
				repeat
					task.wait()
					toTarget(g.HumanoidRootPart.CFrame * CFrame.new(0, 20, 7))
					if Settings["Select Method Kill Golem"] == "Instant Kill [ Risk and can bug no die mob ]" then
						if t:DistanceFromCharacter(g.HumanoidRootPart.Position) < 50 then
							KillRaidEnemy()
						end
					else
						equiptool(NameWeapon(Settings["Select Weapon Kill Golem"] or "Melee"))
						getgenv().ClickM1Volcano(g)
					end
					if not getgenv().KillMobRaid and Settings["Kill Aura Only Raid And Volcano"] then
						getgenv().KillMobRaid = true
						local f = Settings["Time Delay Kill"] or 5
						g.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
						delay(f, function()
							getgenv().KillMobRaid = false
						end)
					end
				until not IsMobAlive(g) or not Settings["Fully Event Prehistoric Island"]
			end
			g = DetectRockVolcano()
			if g then
				if Settings["Fix Volcano Safe"] then
					local f = DetectPositionVolcano()
					local R, R = CheckPosnearRock(f, t.Character.HumanoidRootPart)
					if t:DistanceFromCharacter((CheckPosnearRock(f, g.WorldPivot))) >= 400 then
						s = R + 1
						if R >= 7 then
							s = 1
						end
						local R = f[s]
						toTarget(CFrame.new(R))
					else
						local s = X[math.floor(g.WorldPivot.Position.Y)]
						repeat
							task.wait()
							if t:DistanceFromCharacter((g.WorldPivot * s).Position) > 8 then
								toTarget(g.WorldPivot * s)
							end
							if t:DistanceFromCharacter(g.WorldPivot.Position) < 100 then
								AutoUseSkillFixLava()
							end
							getgenv().AimPos = g.WorldPivot
							local f = workspace.CurrentCamera
							G.Hit = g.WorldPivot
							G.Target = g
						until not g
							or not g.Parent
							or not Settings["Fully Event Prehistoric Island"]
							or not g.VFXLayer.Specs.Enabled
							or (DetectGolem())
						s = DetectGolem()
						if not s then
							b = true
						end
						wait(1)
					end
				else
					local s = X[math.floor(g.WorldPivot.Position.Y)]
					repeat
						task.wait()
						if t:DistanceFromCharacter((g.WorldPivot * s).Position) > 8 then
							toTarget(g.WorldPivot * s)
						end
						if t:DistanceFromCharacter(g.WorldPivot.Position) < 100 then
							AutoUseSkillFixLava()
						end
						getgenv().AimPos = g.WorldPivot
						local X = workspace.CurrentCamera
						G.Hit = g.WorldPivot
						G.Target = g
					until not g
						or not g.Parent
						or not Settings["Fully Event Prehistoric Island"]
						or not g.VFXLayer.Specs.Enabled
						or (DetectGolem())
					s = DetectGolem()
					if not s then
						b = true
					end
				end
			end
		end
	end
end
FullyVolcanoSection = VolcanoTab.CreateSection("Fully Volcano")
FullyVolcanoSection.CreateToggle(
	{
		Title = "Ignore Craft Volcanic Magnet [ Fully ]",
		Desc = nil,
		Default = Settings["Ignore Craft Volcanic Magnet"] or false,
	},
	function(b)
		SaveSettings("Ignore Craft Volcanic Magnet", b)
	end
)
FullyVolcanoSection.CreateToggle(
	{ Title = "Ignore Collect Bone [ Fully ]", Desc = nil, Default = Settings["Ignore Collect Bone"] or false },
	function(b)
		SaveSettings("Ignore Collect Bone", b)
	end
)
FullyVolcanoSection.CreateToggle(
	{
		Title = "Fully Event Prehistoric Island",
		Desc = nil,
		Default = Settings["Fully Event Prehistoric Island"] or false,
	},
	function(b)
		if b then
			spawn(function()
				while Settings["Fully Event Prehistoric Island"] and (task.wait()) do
					local s, s = pcall(function()
						FullyEventVolcano()
					end)
					if s then
						print(s)
					end
				end
			end)
		end
		SaveSettings("Fully Event Prehistoric Island", b)
	end
)
ESPTab = Main.CreatePage({ Page_Name = "ESP", Page_Title = "ESP Tab" })
ESPSection = ESPTab.CreateSection("ESP")
function EspSpawnBerry()
	local b, s = DetectBerryESP()
	if b then
		local X = Instance.new("IntValue", b.Parent)
		X.Name = "Ignored"
		local g = Drawing.new("Text")
		g.Visible = false
		g.Transparency = 1
		g.Text = b.Name
		g.Color = Color3.fromRGB(255, 255, 255)
		g.Size = 20
		g.Outline = true
		g.OutlineColor = Color3.fromRGB(0, 0, 0)
		g.Center = true
		g.Font = 1
		spawn(function()
			repeat
				task.wait()
				local f, R = game.workspace.CurrentCamera:WorldToViewportPoint(b.Parent.WorldPivot.Position)
				if R then
					g.Text = s .. " (" .. math.round(t:DistanceFromCharacter(b.Parent.WorldPivot.Position)) .. ")"
					g.Position = Vector2.new(f.X, f.Y - 20)
					g.Visible = true
				else
					g.Visible = false
				end
			until not b or not b.Parent or not Settings["ESP Berry"] or not DetectBerryCFrame(b:GetAttributes())
			g:Remove()
			if b.Parent then
				X:Destroy()
			end
		end)
	end
end
ESPSection.CreateToggle({ Title = "ESP Berry", Desc = nil, Default = Settings["ESP Berry"] or false }, function(b)
	if b then
		spawn(function()
			while Settings["ESP Berry"] and (wait(0.2)) do
				pcall(function()
					EspSpawnBerry()
				end)
			end
		end)
	end
	SaveSettings("ESP Berry", b)
end)
function DetectIsland()
	local b, s, X = next, workspace._WorldOrigin.Locations:GetChildren()
	for g, g in b, s, X do
		if g and (g:GetAttribute("CFrame")) and not g:FindFirstChild("Ignored") then
			return g
		end
	end
end
function EspIsland()
	local b = DetectIsland()
	if b then
		local s = Instance.new("IntValue", b)
		s.Name = "Ignored"
		local X = Drawing.new("Text")
		X.Visible = false
		X.Transparency = 1
		X.Text = b.Name
		X.Color = Color3.fromRGB(255, 255, 255)
		X.Size = 20
		X.Outline = true
		X.OutlineColor = Color3.fromRGB(0, 0, 0)
		X.Center = true
		X.Font = 1
		spawn(function()
			repeat
				task.wait()
				local g, f = game.workspace.CurrentCamera:WorldToViewportPoint(b:GetAttribute("CFrame").Position)
				if f then
					X.Text = b.Name
						.. " ("
						.. math.round(t:DistanceFromCharacter(b:GetAttribute("CFrame").Position))
						.. ")"
					X.Position = Vector2.new(g.X, g.Y - 20)
					X.Visible = true
				else
					X.Visible = false
				end
			until not b or not b.Parent or not Settings["ESP Island"]
			X:Remove()
			if b.Parent then
				s:Destroy()
			end
		end)
	end
end
ESPSection.CreateToggle({ Title = "ESP Island", Desc = nil, Default = Settings["ESP Island"] or false }, function(b)
	if b then
		spawn(function()
			while Settings["ESP Island"] and (wait(0.2)) do
				pcall(function()
					EspIsland()
				end)
			end
		end)
	end
	SaveSettings("ESP Island", b)
end)
function GetEspFruit()
	local b, s, X = next, game.Workspace:GetChildren()
	for g, g in b, s, X do
		if
			(g:IsA("Tool") or (g:IsA("Model")))
			and (string.find(g.Name, "Fruit"))
			and not g.Handle:FindFirstChild("Ignored")
		then
			return g
		end
	end
end
local b = {
	["rbxassetid://15100283484"] = "Light Fruit",
	["rbxassetid://15116730102"] = "Love Fruit",
	["rbxassetid://15100273645"] = "Dough Fruit",
	["rbxassetid://15116967784"] = "Spider Fruit",
	["rbxassetid://15112263502"] = "Shadow Fruit",
	["rbxassetid://15104782377"] = "Blade Fruit",
	["rbxassetid://15060012861"] = "Rocket Fruit",
	["rbxassetid://15106768588"] = "Leopard Fruit",
	["rbxassetid://15112469964"] = "Falcon Fruit",
	["rbxassetid://15708895165"] = "T-Rex Fruit",
	["rbxassetid://19001642259"] = "Dragon (East) Fruit",
	["rbxassetid://86024571204851"] = "Gas Fruit",
	["rbxassetid://15100246632"] = "Phoenix Fruit",
	["rbxassetid://14661873358"] = "Sound Fruit",
	["rbxassetid://15111584216"] = "Flame Fruit",
	["rbxassetid://15105281957"] = "Spring Fruit",
	["rbxassetid://15116740364"] = "Bomb Fruit",
	["rbxassetid://15104817760"] = "Rubber Fruit",
	["rbxassetid://15057683975"] = "Spin Fruit",
	["rbxassetid://15105350415"] = "Magma Fruit",
	["rbxassetid://15482881956"] = "Kitsune Fruit",
	["rbxassetid://15100485671"] = "Barrier Fruit",
	["rbxassetid://18955022385"] = "Dragon (West) Fruit",
	["rbxassetid://101378450824208"] = "Yeti Fruit",
	["rbxassetid://15116721173"] = "Pain Fruit",
	["https://assetdelivery.roblox.com/v1/asset/?id=10395893751"] = "Venom Fruit",
	["rbxassetid://11908375285"] = "Spirit Fruit",
	["rbxassetid://15100433167"] = "Ice Fruit",
	["rbxassetid://15100299740"] = "Gravity Fruit",
	["rbxassetid://15107005807"] = "Spike Fruit",
	["rbxassetid://15116696973"] = "Smoke Fruit",
	["rbxassetid://15112600534"] = "Diamond Fruit",
	["rbxassetid://15112333093"] = "Ghost Fruit",
	["rbxassetid://15057718441"] = "Quake Fruit",
	["rbxassetid://15111517529"] = "Sand Fruit",
	["rbxassetid://15100313696"] = "Buddha Fruit",
	["rbxassetid://15116747420"] = "Rumble Fruit",
	["rbxassetid://15100384816"] = "Blizzard Fruit",
	["rbxassetid://15111553409"] = "Dark Fruit",
	["rbxassetid://14661837634"] = "Mammoth Fruit",
	["rbxassetid://15100184583"] = "Control Fruit",
}
function GetFruitName(s, X)
	if s.ClassName == "Tool" then
		return s.Name
	end
	local g, f = "Fruit", {}
	for R, R in pairs(s:GetDescendants()) do
		if R:IsA("MeshPart") then
			table.insert(f, R.MeshId)
		end
	end
	if f then
		for R, m in pairs(b) do
			g = (function() if table.find(f, R) then return m else return g end end)()
		end
	end
	if g == "Fruit " then
		f = s:FindFirstChild("Fruit")
		g = (function() if f
			then return (function() if f:FindFirstChild("Retopo_Cube.001")
				then return "Spirit Fruit"
				else return (function() if f:FindFirstChild("Gravity cube.026")
					then return (function() if f:FindFirstChild("Gravity cube.001") then return "Blizzard Fruit" else return "Portal Fruit" end end)()
					else return (function() if f:FindFirstChild("Cube.011") then return "Rubber Fruit" else return g end end)() end end)() end end)()
			else return g end end)()
	end
	return (function() if X then return "[Natural Spawn]\10" .. g else return g end end)()
end
function EspFruit()
	local b = GetEspFruit()
	if not b then
		return
	end
	local s, X = GetFruitName(b), b:FindFirstChild("Handle")
	if not X then
		return
	end
	local g = Instance.new("IntValue")
	g.Name = "Ignored"
	g.Parent = X
	local g, f =
		({
			["Leopard Fruit"] = Color3.fromRGB(255, 170, 0),
			["Dragon (East) Fruit"] = Color3.fromRGB(255, 0, 0),
			["Dragon (West) Fruit"] = Color3.fromRGB(255, 80, 80),
			["Kitsune Fruit"] = Color3.fromRGB(200, 100, 255),
			["Spirit Fruit"] = Color3.fromRGB(120, 200, 255),
			["Venom Fruit"] = Color3.fromRGB(180, 60, 200),
			["Dough Fruit"] = Color3.fromRGB(255, 220, 180),
			["Light Fruit"] = Color3.fromRGB(255, 255, 150),
		})[s] or (Color3.fromRGB(255, 255, 255)),
		Drawing.new("Text")
	f.Visible = false
	f.Transparency = 1
	f.Text = s
	f.Color = g
	f.Size = 20
	f.Outline = true
	f.OutlineColor = Color3.fromRGB(0, 0, 0)
	f.Center = true
	f.Font = 2
	local R = Drawing.new("Square")
	R.Visible = false
	R.Filled = true
	R.Color = Color3.fromRGB(0, 0, 0)
	R.Transparency = 0.4
	spawn(function()
		repeat
			task.wait()
			if X then
				local m, E = workspace.CurrentCamera:WorldToViewportPoint(X.Position)
				if E then
					f.Text = s .. " [" .. math.round(t:DistanceFromCharacter(X.Position)) .. "m]"
					f.Position = Vector2.new(m.X, m.Y - 20)
					f.Color = g
					f.Visible = true
					local s = f.TextBounds
					R.Position = Vector2.new(f.Position.X - s.X / 2 - 4, f.Position.Y - 2)
					R.Size = Vector2.new(s.X + 8, s.Y + 4)
					R.Visible = true
				else
					f.Visible = false
					R.Visible = false
				end
			end
		until not b or not b.Parent or not X.Parent or not Settings["ESP Fruit"]
		f:Remove()
		R:Remove()
		if X:FindFirstChild("Ignored") then
			X.Ignored:Destroy()
		end
	end)
end
ESPSection.CreateToggle({ Title = "ESP Fruit", Desc = nil, Default = Settings["ESP Fruit"] or false }, function(b)
	if b then
		spawn(function()
			while Settings["ESP Fruit"] and (wait()) do
				local s, s = pcall(function()
					EspFruit()
				end)
				if s then
					print(s)
				end
			end
		end)
	end
	SaveSettings("ESP Fruit", b)
end)
function DetectPlayerESP()
	for b, b in pairs(game.Workspace.Characters:GetChildren()) do
		if b.Name ~= t.Name and not b:FindFirstChild("Ignored") then
			return b
		end
	end
end
function ESPPlayer()
	local b = DetectPlayerESP()
	if b then
		local s = Instance.new("IntValue", b)
		s.Name = "Ignored"
		local X = Drawing.new("Text")
		X.Visible = false
		X.Transparency = 1
		X.Text = b.Name
		X.Color = Color3.fromRGB(255, 255, 255)
		X.Size = 20
		X.Outline = true
		X.OutlineColor = Color3.fromRGB(0, 0, 0)
		X.Center = true
		X.Font = 1
		spawn(function()
			repeat
				task.wait()
				local g, f = game.workspace.CurrentCamera:WorldToViewportPoint(b.HumanoidRootPart.Position)
				if f then
					X.Text = b.Name
						.. " ("
						.. math.round(t:DistanceFromCharacter(b.HumanoidRootPart.Position))
						.. ")"
						.. "\10"
						.. b.Humanoid.Health
						.. " / "
						.. b.Humanoid.MaxHealth
					X.Position = Vector2.new(g.X, g.Y - 20)
					X.Visible = true
				else
					X.Visible = false
				end
			until not b or not b.Parent or not Settings["ESP Player"]
			X:Remove()
			if b.Parent then
				s:Destroy()
			end
		end)
	end
end
ESPSection.CreateToggle({ Title = "ESP Player", Desc = nil, Default = Settings["ESP Player"] or false }, function(b)
	if b then
		spawn(function()
			while Settings["ESP Player"] and (wait()) do
				pcall(function()
					ESPPlayer()
				end)
			end
		end)
	end
	SaveSettings("ESP Player", b)
end)

-- ===================== [Cafe hub FIX] ESP Player + ESP Island (viet lai) =====================
-- Loi cu: Detect* chi tra ve 1 muc tieu DAU TIEN chua co "Ignored", roi gan IntValue "Ignored" vinh vien.
-- Neu thread ESP cua muc tieu do loi (chet/respawn, mat HumanoidRootPart, _WorldOrigin chua load)
-- thi "Ignored" khong bao gio duoc xoa -> muc tieu do mat ESP vinh vien, va cang bat cang it thay.
-- Ban moi: 1 Drawing cho MOI nguoi / MOI dao, khong dung "Ignored", tu don dep khi muc tieu mat/di.
do
    local Players = game:GetService("Players")
    local lp = Players.LocalPlayer
    local function hrpOf(char)
        return char and char:FindFirstChild("HumanoidRootPart")
    end
    local function humOf(char)
        return char and char:FindFirstChildOfClass("Humanoid")
    end
    local function distTo(pos)
        local c = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not c then return 0 end
        return math.round((c.Position - pos).Magnitude)
    end

    -- ----- ESP Player: hien TAT CA nguoi choi (tru minh) -----
    local playerDraws = {}
    local function removePlayerDraw(name)
        local d = playerDraws[name]
        if d then pcall(function() d:Remove() end) playerDraws[name] = nil end
    end
    function ESPPlayer()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp then
                local char = plr.Character
                local hrp, hum = hrpOf(char), humOf(char)
                if hrp and hum and hum.Health > 0 then
                    local d = playerDraws[plr.Name]
                    if not d then
                        d = Drawing.new("Text")
                        d.Visible = false d.Transparency = 1 d.Size = 20
                        d.Color = Color3.fromRGB(255, 255, 255)
                        d.Outline = true d.OutlineColor = Color3.fromRGB(0, 0, 0)
                        d.Center = true d.Font = 1
                        playerDraws[plr.Name] = d
                    end
                    local ok, scr, onScreen = pcall(function()
                        return workspace.CurrentCamera:WorldToViewportPoint(hrp.Position)
                    end)
                    if ok and onScreen then
                        d.Text = plr.Name .. " (" .. distTo(hrp.Position) .. ")\n" .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
                        d.Position = Vector2.new(scr.X, scr.Y - 20)
                        d.Visible = true
                    else
                        d.Visible = false
                    end
                else
                    removePlayerDraw(plr.Name)
                end
            end
        end
        -- don dep nguoi da roi game
        for name in pairs(playerDraws) do
            if not Players:FindFirstChild(name) then removePlayerDraw(name) end
        end
    end
    function DetectPlayerESP() return nil end -- giu ten cu cho code khac goi, khong dung nua
    -- Vong lap ESP Player: 1 loop duy nhat, khong spawn chong chenh moi frame
    if not getgenv().CafeESPPlayerRunning then
        getgenv().CafeESPPlayerRunning = true
        task.spawn(function()
            while true do
                if Settings["ESP Player"] then pcall(ESPPlayer) else
                    for n in pairs(playerDraws) do removePlayerDraw(n) end
                end
                task.wait(0.1)
            end
        end)
    end

    -- ----- ESP Island: hien TAT CA dao -----
    local islandDraws = {}
    local function getLocations()
        local wo = workspace:FindFirstChild("_WorldOrigin")
        return wo and wo:FindFirstChild("Locations")
    end
    function EspIsland()
        local locs = getLocations()
        if not locs then return end
        local seen = {}
        for _, isl in ipairs(locs:GetChildren()) do
            local cf = isl:GetAttribute("CFrame")
            if cf then
                seen[isl] = true
                local d = islandDraws[isl]
                if not d then
                    d = Drawing.new("Text")
                    d.Visible = false d.Transparency = 1 d.Size = 20
                    d.Color = Color3.fromRGB(255, 255, 255)
                    d.Outline = true d.OutlineColor = Color3.fromRGB(0, 0, 0)
                    d.Center = true d.Font = 1
                    islandDraws[isl] = d
                end
                local ok, scr, onScreen = pcall(function()
                    return workspace.CurrentCamera:WorldToViewportPoint(cf.Position)
                end)
                if ok and onScreen then
                    d.Text = isl.Name .. " (" .. distTo(cf.Position) .. ")"
                    d.Position = Vector2.new(scr.X, scr.Y - 20)
                    d.Visible = true
                else
                    d.Visible = false
                end
            end
        end
        for isl, d in pairs(islandDraws) do
            if not seen[isl] or not isl.Parent then
                pcall(function() d:Remove() end) islandDraws[isl] = nil
            end
        end
    end
    function DetectIsland() return nil end
    if not getgenv().CafeESPIslandRunning then
        getgenv().CafeESPIslandRunning = true
        task.spawn(function()
            while true do
                if Settings["ESP Island"] then pcall(EspIsland) else
                    for isl, d in pairs(islandDraws) do pcall(function() d:Remove() end) islandDraws[isl] = nil end
                end
                task.wait(0.2)
            end
        end)
    end
end
-- ===================== end [Cafe hub FIX] ESP =====================

PvpTab = Main.CreatePage({ Page_Name = "PVP", Page_Title = "PVP Tab" })
SettingsAimbotSection = PvpTab.CreateSection("PVP")
local b = SettingsAimbotSection.CreateDropdown(
	{
		Title = "Select Player PVP",
		List = DetectNamePlayer(),
		Search = true,
		Selected = false,
		Default = Settings["Select Player PVP"] or nil,
	},
	function(s)
		SaveSettings("Select Player PVP", s)
	end
)
SettingsAimbotSection.CreateDropdown(
	{
		Title = "Select Method Aimbot",
		List = { "Select Player", "Target nearest Player" },
		Search = true,
		Selected = false,
		Default = Settings["Select Method Aimbot"] or nil,
	},
	function(s)
		SaveSettings("Select Method Aimbot", s)
	end
)
SettingsAimbotSection.CreateButton({ Title = "Refresh Player" }, function()
	b:GetNewList(DetectNamePlayer())
end)
function TeleportPlayer()
	for b, b in pairs(game:GetService("Players"):GetChildren()) do
		if b.Name == Settings["Select Player PVP"] then
			return b
		end
	end
end
SettingsAimbotSection.CreateToggle(
	{ Title = "Teleport Player", Desc = nil, Default = Settings["Teleport Player"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Teleport Player"] and (wait()) do
					pcall(function()
						toTarget(TeleportPlayer().Character.HumanoidRootPart.CFrame)
					end)
				end
			end)
		end
		SaveSettings("Teleport Player", b)
	end
)
function ClosestPartaimbot()
	local b, s = 1 / 0
	for _i48, g in pairs(game.Workspace.Characters:GetChildren()) do
		if g:IsA("Model") then
			if
				g.Name ~= t.Name
				and (
					game.Players.LocalPlayer.Team == game.Teams.Marines
						and game.Players[g.Name].Team ~= game.Teams.Marines
					or game.Players.LocalPlayer.Team ~= game.Teams.Marines
				)
			then
				local X = (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - g.HumanoidRootPart.Position).Magnitude
				if X < b then
					b, s = X, g
				end
			end
		end
	end
	return s
end
SettingsAimbotSection.CreateToggle(
	{ Title = "Auto Aimbot", Desc = nil, Default = Settings["Auto Aimbot"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Auto Aimbot"] and (task.wait()) do
					pcall(function()
						if Settings["Select Method Aimbot"] == "Select Player" then
							local s, s =
								workspace.CurrentCamera, game.Workspace.Characters[Settings["Select Player PVP"]]
							G.Hit = s.HumanoidRootPart.CFrame
							G.Target = s
							getgenv().AimPos = CFrame.new(
								s.HumanoidRootPart.CFrame.p,
								s.HumanoidRootPart.Position + s.HumanoidRootPart.Velocity / 0.5
							)
						else
							local s, s = workspace.CurrentCamera, ClosestPartaimbot()
							G.Hit = s.HumanoidRootPart.CFrame
							G.Target = s
							getgenv().AimPos = CFrame.new(
								s.HumanoidRootPart.CFrame.p,
								s.HumanoidRootPart.Position + s.HumanoidRootPart.Velocity / 0.5
							)
						end
					end)
				end
			end)
		end
		SaveSettings("Auto Aimbot", b)
	end
)
SettingsAimbotSection.CreateToggle(
	{ Title = "Auto Aimbot Gun", Desc = nil, Default = Settings["Auto Aimbot Gun"] or false },
	function(b)
		SaveSettings("Auto Aimbot Gun", b)
	end
)
local b = require(game:GetService("ReplicatedStorage").Modules.CombatUtil).GetTargetPosition
require(game:GetService("ReplicatedStorage").Modules.CombatUtil).GetTargetPosition = function(s, X, g, f, R)
	if Settings["Auto Aimbot Gun"] then
		local m = (function() if Settings["Select Method Aimbot"] == "Select Player"
			then return game.Workspace.Characters[Settings["Select Player PVP"]]
			else return (ClosestPartaimbot()) end end)()
		if m and (m:FindFirstChild("HumanoidRootPart")) then
			return m.HumanoidRootPart.Position
		end
	end
	return b(s, X, g, f, R)
end
-- ===================== Auto PVP (kaitun PVP) =====================
-- Tu tim nguoi choi gan nhat, chon vu khi theo chi so cong diem cao nhat (Melee / Sword / Gun),
-- bay toi, tu ngam (dung lai Auto Aimbot + Auto Aimbot Gun co san) va danh.
-- Gun uu tien Dragonstorm (neu co). Chua test trong game.
local PVPSection = PvpTab.CreateSection("Auto PVP")
local function PvpStat(name)
	local d = t:FindFirstChild("Data")
	local st = d and d:FindFirstChild("Stats")
	local x = st and st:FindFirstChild(name)
	local lv = x and x:FindFirstChild("Level")
	return lv and lv.Value or 0
end
-- Tra ve "Melee" | "Sword" | "Gun": theo Settings["PVP Weapon"] hoac tu chon chi so cao nhat
function PvpPickWeapon()
	local w = Settings["PVP Weapon"]
	local want = (w == "Melee" or w == "Sword" or w == "Gun") and w or nil
	if not want then
		local best, bv = "Melee", PvpStat("Melee")
		for _, n in ipairs({ "Sword", "Gun" }) do
			local v = PvpStat(n)
			if v > bv then
				best, bv = n, v
			end
		end
		want = best
	end
	-- khong co vu khi loai do trong tui/tren nguoi thi quay ve Melee
	if want ~= "Melee" and not NameWeapon(want) then
		want = "Melee"
	end
	return want
end
-- Chon muc tieu: nguoi choi NGAU NHIEN dang o NGOAI vung an toan (dung CheckSafezone co san),
-- giu muc tieu cho den khi chet / vao vung an toan / roi game / qua 45 giay roi doi nguoi khac.
local pvpCur, pvpCurAt = nil, 0
local function PvpValid(ch)
	if not ch or not ch.Parent then
		return false
	end
	local hum, hrp = ch:FindFirstChild("Humanoid"), ch:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 or ch.Name == t.Name then
		return false
	end
	-- cung quy tac phe voi ClosestPartaimbot: Marines khong danh Marines
	local pl = game.Players:FindFirstChild(ch.Name)
	if not pl then
		return false
	end
	if game.Players.LocalPlayer.Team == game.Teams.Marines and pl.Team == game.Teams.Marines then
		return false
	end
	if Settings["PVP Avoid Safe Zone"] ~= false then
		local okS, inSafe = pcall(CheckSafezone, ch)
		if okS and inSafe then
			return false
		end
	end
	return true
end
function PvpPickTarget()
	if pvpCur and PvpValid(pvpCur) and tick() - pvpCurAt < 45 then
		return pvpCur
	end
	local list = {}
	for _, ch in ipairs(workspace.Characters:GetChildren()) do
		if ch:IsA("Model") and PvpValid(ch) then
			table.insert(list, ch)
		end
	end
	if #list == 0 then
		pvpCur = nil
		return nil
	end
	if Settings["PVP Random Target"] ~= false then
		pvpCur = list[math.random(1, #list)]
	else
		local best, bd = nil, math.huge
		local me = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
		for _, ch in ipairs(list) do
			local d = me and (me.Position - ch.HumanoidRootPart.Position).Magnitude or 0
			if d < bd then
				best, bd = ch, d
			end
		end
		pvpCur = best
	end
	pvpCurAt = tick()
	if pvpCur then
		SaveSettings("Select Player PVP", pvpCur.Name) -- cho Auto Aimbot / Aimbot Gun co san ngam dung nguoi nay
	end
	return pvpCur
end
PVPSection.CreateToggle(
	{ Title = "PVP Random Target", Desc = "Chon ngau nhien (tat = gan nhat)", Default = Settings["PVP Random Target"] ~= false },
	function(v)
		SaveSettings("PVP Random Target", v)
	end
)
PVPSection.CreateToggle(
	{ Title = "PVP Avoid Safe Zone", Desc = "Bo qua nguoi dang o vung an toan", Default = Settings["PVP Avoid Safe Zone"] ~= false },
	function(v)
		SaveSettings("PVP Avoid Safe Zone", v)
	end
)
PVPSection.CreateDropdown(
	{
		Title = "PVP Weapon",
		List = { "Auto", "Melee", "Sword", "Gun" },
		Search = false,
		Selected = false,
		Default = Settings["PVP Weapon"] or "Auto",
	},
	function(v)
		SaveSettings("PVP Weapon", v)
	end
)
PVPSection.CreateToggle(
	{ Title = "PVP Prefer Dragonstorm", Desc = "Gun: uu tien Dragonstorm neu co", Default = Settings["PVP Prefer Dragonstorm"] ~= false },
	function(v)
		SaveSettings("PVP Prefer Dragonstorm", v)
	end
)
PVPSection.CreateToggle(
	{ Title = "Auto PVP", Desc = "Tu danh nguoi choi gan nhat (chon vu khi theo chi so)", Default = Settings["Auto PVP"] or false },
	function(on)
		SaveSettings("Auto PVP", on)
		if not on then
			return
		end
		-- dung co san: ngam muc tieu gan nhat bang Auto Aimbot / Auto Aimbot Gun
		SaveSettings("Select Method Aimbot", "Select Player")
		local function want(key, v)
			local rec = Options and Options[key]
			if rec and rec.FunctionCreate and rec.FunctionCreate.SetValue and rec.value ~= v then
				rec.FunctionCreate.SetValue(v)
			else
				SaveSettings(key, v)
			end
		end
		want("Auto Aimbot", true)
		want("Auto Aimbot Gun", true)
		spawn(function()
			local lastHit = 0
			while Settings["Auto PVP"] and task.wait(0.05) do
				pcall(function()
					local char = t.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					if not hrp or char.Humanoid.Health <= 0 then
						return
					end
					local target = PvpPickTarget()
					local thrp = target and target:FindFirstChild("HumanoidRootPart")
					if not thrp or not target:FindFirstChild("Humanoid") or target.Humanoid.Health <= 0 then
						getgenv().WPipelineText = "PVP: dang tim nguoi choi"
						return
					end
					local kind = PvpPickWeapon()
					local tool = kind
					getgenv().WPipelineText = "PVP: " .. kind .. " -> " .. target.Name
					-- chon dung vu khi
					local nm
					if kind == "Gun" and Settings["PVP Prefer Dragonstorm"] ~= false and (t.Backpack:FindFirstChild("Dragonstorm") or char:FindFirstChild("Dragonstorm")) then
						nm = "Dragonstorm"
					else
						nm = NameWeapon(kind)
					end
					if nm and not char:FindFirstChild(nm) then
						equiptool(nm)
					end
					-- bay toi: danh can chiem sat, sung dung xa
					if kind == "Gun" then
						toTarget(thrp.CFrame * CFrame.new(0, 12, 30))
					else
						toTarget(thrp.CFrame * CFrame.new(0, 0, 3))
					end
					-- danh (nhip theo Attack Interval)
					if tick() - lastHit < WAttackInterval() then
						return
					end
					lastHit = tick()
					if kind == "Gun" then
						if nm == "Dragonstorm" and getgenv().SpamGunDragonStorm then
							SpamGunDragonStorm(thrp)
						else
							local tl = char:FindFirstChildOfClass("Tool")
							if tl then
								tl:Activate()
							end
						end
					elseif getgenv().AttackFunctionnhungSuper then
						getgenv().AttackFunctionnhungSuper() -- AttackAOE(80, true): co danh nguoi choi
					end
				end)
			end
		end)
	end
)
-- ===================== end Auto PVP =====================
MISCPVPSection = PvpTab.CreateSection("MISC PVP")
MISCPVPSection.CreateSlider(
	{ Title = "Input WalkSpeed", Min = 0, Max = 500, Default = Settings["Input WalkSpeed"] or 200, Precise = true },
	function(b)
		SaveSettings("Input WalkSpeed", b)
	end
)
MISCPVPSection.CreateSlider(
	{ Title = "Input JumpPower", Min = 0, Max = 500, Default = Settings["Input JumpPower"] or 200, Precise = true },
	function(b)
		SaveSettings("Input JumpPower", b)
	end
)
MISCPVPSection.CreateToggle(
	{ Title = "Change JumpPower", Desc = nil, Default = Settings["Change JumpPower"] or false },
	function(b)
		SaveSettings("Change JumpPower", b)
	end
)
MISCPVPSection.CreateToggle(
	{ Title = "Change WalkSpeed", Desc = nil, Default = Settings["Change WalkSpeed"] or false },
	function(b)
		SaveSettings("Change WalkSpeed", b)
	end
)
MISCPVPSection.CreateToggle(
	{ Title = "Walk On Water", Desc = nil, Default = Settings["Walk On Water "] or true },
	function(b)
		if b then
			if not game.Workspace:FindFirstChild("WaterWalk") then
				platform = Instance.new("Part")
				platform.Name = "WaterWalk"
				platform.Size = Vector3.new(1 / 0, 1, 1 / 0)
				platform.Transparency = 1
				platform.Anchored = true
				platform.Parent = game.workspace
			end
			spawn(function()
				while Settings["Walk On Water "] and (task.wait()) do
					pcall(function()
						if t.Character.Humanoid.Sit then
							platform.CanCollide = false
							return
						end
						if
							(Vector3.new(
								0,
								game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart").Position.Y,
								0
							) - Vector3.new(0, -60, 0)).Magnitude > 60
						then
							platform.CanCollide = false
							return
						end
						platform.CanCollide = true
						platform.Position = Vector3.new(
							game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position.X,
							game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position.Y * 0 - 5,
							game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position.Z
						)
					end)
				end
			end)
		end
		SaveSettings("Walk On Water ", b)
	end
)
TabWebhook = Main.CreatePage({ Page_Name = "Tab Webhook", Page_Title = "Tab Webhook" })
SectionWebhook = TabWebhook.CreateSection("Webhook")
SectionWebhook.CreateBox(
	{
		Title = "Input Url Webhook",
		Placeholder = "Type here",
		Number = false,
		Default = Settings["Input Url Webhook"] or nil,
	},
	function(b)
		SaveSettings("Input Url Webhook", b)
	end
)
SectionWebhook.CreateBox(
	{
		Title = "Input Discord Ping (Everyone/ID)",
		Placeholder = "Type here",
		Number = false,
		Default = Settings["Input Discord Ping"] or nil,
	},
	function(b)
		SaveSettings("Input Discord Ping", b)
	end
)
SectionWebhook.CreateToggle(
	{ Title = "Ping Everyone/Id Discord", Desc = nil, Default = Settings["Ping Discord"] or false },
	function(b)
		SaveSettings("Ping Discord", b)
	end
)
local b = {
	Username = "Binini Hub",
	AvatarURL = "https://images-ext-1.discordapp.net/external/9LSZu__Uvs7I0N8MWag-JmwF2iT-pHCHSe2UdixGEXQ/%3Fsize%3D4096/https/cdn.discordapp.com/avatars/1262364141968949308/a_0c5fb64e2cbb35d029d73b44576c6a60.gif",
	BannerURL = "https://cdn.discordapp.com/attachments/1017024488665264218/1262729537578471504/banner_server.jpg",
	Title = "Banana Hub Notification",
	FooterText = "Binini Hub",
	Color = 16776960,
}
function safe_str(s)
	local X, g = pcall(function()
		return tostring(s)
	end)
	return X and g or "nil"
end
function get_ping_tag()
	local s, X, g = "", pcall(function()
		return Settings["Ping Discord"]
	end)
	if X and g then
		local X, g = pcall(function()
			return Settings["Input Discord Ping"]
		end)
		s = (function() if X and (tonumber(g)) then return "<@" .. g .. ">" else return "@everyone" end end)()
	end
	return s
end
function get_webhook_url()
	local s, X = pcall(function()
		return Settings["Input Url Webhook"]
	end)
	return s and X or nil
end
function iso8601_utc_now()
	return os.date("!%Y-%m-%dT%H:%M:%SZ")
end
function base_fields(s, X)
	return {
		{ name = "Event", value = "`" .. safe_str(s) .. "`", inline = true },
		{ name = "Detail", value = "`" .. safe_str(X) .. "`", inline = true },
		{ name = "Username", value = "||" .. safe_str(t and t.Name or "Unknown") .. "||", inline = true },
		{ name = "PlaceId", value = "`" .. safe_str(game.PlaceId) .. "`", inline = true },
		{ name = "JobId", value = "`" .. safe_str(game.JobId) .. "`", inline = true },
	}
end
local function s(X, g, f)
	local R = get_webhook_url()
	if not R or R == "" then
		return
	end
	local m = (function() if f
		then return {
			{ name = "Stored Fruit", value = "```" .. safe_str(g) .. "```", inline = false },
			{ name = "Username", value = "||" .. safe_str(t and t.Name or "Unknown") .. "||", inline = true },
			{ name = "Time", value = os.date("%Y-%m-%d %H:%M:%S"), inline = true },
			{ name = "PlaceId", value = "`" .. safe_str(game.PlaceId) .. "`", inline = true },
		}
		else return (base_fields(X, g)) end end)()
	local X = {
		content = get_ping_tag(),
		username = b.Username,
		avatar_url = b.AvatarURL,
		embeds = {
			{
				title = b.Title,
				description = "**Main Status**\10Username : ||" .. safe_str(t and t.Name or "Unknown") .. "||",
				color = b.Color,
				footer = { text = b.FooterText },
				fields = m,
				thumbnail = { url = b.BannerURL },
				timestamp = iso8601_utc_now(),
			},
		},
	}
	pcall(function()
		ExploitReq({
			Url = R,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(X),
		})
	end)
end
getgenv().WebhookStoreFruit = function(b)
	s("Store Fruit", b, true)
end
getgenv().WebhookFindVolcano = function()
	s("Prehistoric Island", "Spawned", false)
end
getgenv().WebhookFindLeviathan = function()
	s("Frozen Dimension", "Spawned", false)
end
getgenv().WebhookFindMirage = function()
	s("Mirage", "Spawned", false)
end
getgenv().WebhookDestroyIdk = function()
	s("Status", "Can Find Leviathan", false)
end
function Webhookprofile()
	local b, s, X, g =
		{
			Color = 16776960,
			BannerURL = "https://cdn.discordapp.com/attachments/1017024488665264218/1262729537578471504/banner_server.jpg",
			AvatarURL = "https://images-ext-1.discordapp.net/external/9LSZu__Uvs7I0N8MWag-JmwF2iT-pHCHSe2UdixGEXQ/%3Fsize%3D4096/https/cdn.discordapp.com/avatars/1262364141968949308/a_0c5fb64e2cbb35d029d73b44576c6a60.gif",
			Username = "Binini Hub",
			Title = "<:bananacon:1261744974534541352> Banana Hub Notification <:bananacon:1261744974534541352>",
			FooterText = "Binini Hub",
			FruitMinValue = 1000000,
			ItemMinRarity = 3,
			MaxFieldLen = 1024,
			MaxDescLen = 3800,
		},
		game:GetService("Players"),
		game:GetService("HttpService"),
		game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
	local f = s.LocalPlayer
	local function s(R)
		local m, E = pcall(function()
			return tostring(R)
		end)
		return m and E or "nil"
	end
	local function R(m, E)
		m = s(m or "")
		if #m > E then
			return m:sub(1, E - 3) .. "..."
		end
		return m
	end
	local function m(E, l)
		return "```\10" .. R(E or "", l - 8) .. "\10```"
	end
	local function E(l)
		local Q = {}
		for S, S in ipairs(l or {}) do
			Q[#Q + 1] = s(S.Name or S)
		end
		return table.concat(Q, ",\10")
	end
	local function l(Q)
		local S = {}
		for d, d in ipairs(Q or {}) do
			S[#S + 1] = s(d)
		end
		return table.concat(S, ",\10")
	end
	local function Q(...)
		local S = { ... }
		local d, I = pcall(function()
			return g:InvokeServer(unpack(S))
		end)
		if d then
			return I
		end
		return nil
	end
	local function g()
		return os.date("!%Y-%m-%dT%H:%M:%SZ")
	end
	local function S()
		local d = f.Data and f.Data.DevilFruit and f.Data.DevilFruit.Value or ""
		local I, _ = d ~= "" and d or "None", 0
		if I ~= "None" then
			d = f.Backpack:FindFirstChild(I) or f.Character and (f.Character:FindFirstChild(I))
			_ = (function() if d and (d:FindFirstChild("Level")) then return tonumber(d.Level.Value) or 0 else return _ end end)()
		end
		return I, _
	end
	local function d()
		if not Q("AwakeningChanger", "Check") then
			return {}
		end
		local I, _ = Q("getAwakenedAbilities"), {}
		if type(I) == "table" then
			for o, V in pairs(I) do
				if type(V) == "table" and V.Awakened then
					table.insert(_, s(o))
				end
			end
		end
		table.sort(_)
		return _
	end
	local function I()
		local _, o =
			{
				"Death Step",
				"Sharkman Karate",
				"Electric Claw",
				"Dragon Talon",
				"Superhuman",
				"Godhuman",
				"Sanguine Art",
			},
			{}
		for V, V in ipairs(_) do
			if Q("Buy" .. V:gsub(" ", ""), true) == 1 then
				table.insert(o, V)
			end
		end
		table.sort(o)
		return o
	end
	local function _()
		local o, V = {}, {}
		for N, N in ipairs(B() or {}) do
			if type(N) == "table" then
				local y, P, e = tonumber(N.Value), tonumber(N.Rarity), s(N.Name or "")
				e = (function() if e ~= "" and (e:find("-", 1, true)) then return e:split("-")[1] else return e end end)()
				if y and y >= b.FruitMinValue then
					table.insert(o, { Name = e, Value = y })
				elseif P and P >= b.ItemMinRarity then
					table.insert(V, { Name = e, Rarity = P })
				end
			end
		end
		table.sort(o, function(N, y)
			return (N.Value or 0) > (y.Value or 0)
		end)
		table.sort(V, function(N, y)
			return (N.Rarity or 0) > (y.Rarity or 0)
		end)
		return o, V
	end
	local o, V, N =
		{
			Name = s(f and f.Name or "Unknown"),
			Level = f.Data and f.Data.Level and (tonumber(f.Data.Level.Value)) or 0,
			Race = f.Data and f.Data.Race and (s(f.Data.Race.Value)) or "Unknown",
			RaceVer = "[" .. (function()
				if f.Character and (f.Character:FindFirstChild("RaceTransformed")) then
					return "V4"
				end
				if Q("Wenlocktoad", "1") == -2 then
					return "V3"
				end
				if Q("Alchemist", "1") == -2 then
					return "V2"
				end
				return "V1"
			end)() .. "]",
		},
		S()
	o.Fruit = V
	o.FruitShort = V ~= "None" and V:split("-")[1] or "None"
	o.FruitMastery = N
	S = d()
	d = #S > 0 and " " .. table.concat(S, " ") or ""
	o.FruitText = V == "None" and "None" or o.FruitShort .. " [" .. tostring(N) .. d .. "]"
	o.Melees = I()
	N, I = _()
	o.InventoryFruit = N
	o.Inventory = I
	_, N, d, V =
		R(l(o.Melees), b.MaxFieldLen - 10),
		R(E(o.InventoryFruit), b.MaxFieldLen - 10),
		R(E(o.Inventory), b.MaxFieldLen - 10),
		m(
			R(
				" Username : "
					.. o.Name
					.. ",\10 Level : "
					.. tostring(o.Level)
					.. ",\10 Race : "
					.. o.Race
					.. " "
					.. o.RaceVer
					.. ",\10 Fruits : "
					.. o.FruitText
					.. " ",
				b.MaxDescLen
			),
			b.MaxDescLen
		)
	local s, f, R =
		{
			username = b.Username,
			avatar_url = b.AvatarURL,
			embeds = {
				{
					title = b.Title,
					description = V,
					color = tonumber(b.Color),
					footer = { text = b.FooterText },
					fields = {
						{ name = "**Melee**", value = m(_, b.MaxFieldLen), inline = true },
						{ name = "**Inventory Fruit**", value = m(N, b.MaxFieldLen), inline = true },
						{ name = "**Inventory**", value = m(d, b.MaxFieldLen), inline = false },
					},
					thumbnail = { url = b.BannerURL },
					timestamp = g(),
				},
			},
		},
		pcall(function()
			return Settings["Input Url Webhook"]
		end)
	if not f or not R or R == "" then
		return
	end
	pcall(function()
		ExploitReq({
			Url = R,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = X:JSONEncode(s),
		})
	end)
end
SectionWebhook.CreateToggle(
	{ Title = "Noti Profile", Desc = nil, Default = Settings["Noti Profile"] or false },
	function(b)
		if b then
			spawn(function()
				while Settings["Noti Profile"] and (wait()) do
					pcall(function()
						Webhookprofile()
						wait(300)
					end)
				end
			end)
		end
		SaveSettings("Noti Profile", b)
	end
)
TableRarityFruit = { Mythical = false, Legendary = false, Rare = false, Uncommon = false, Common = false }
SectionWebhook.CreateDropdown(
	{
		Title = "Select Rarity Fruit",
		List = PrepareMultiSelectList(TableRarityFruit, Settings["Select Rarity Fruit"]),
		Search = true,
		Selected = true,
		Default = Settings["Select Rarity Fruit"] or nil,
	},
	function(b, s)
		SaveSettings("Select Rarity Fruit", b, s)
	end
)
SectionWebhook.CreateToggle(
	{ Title = "Webhook Store Fruit", Desc = nil, Default = Settings["Webhook Store Fruit"] or false },
	function(b)
		SaveSettings("Webhook Store Fruit", b)
	end
)
SectionWebhook.CreateToggle(
	{
		Title = "Webhook Find Prehistoric Island",
		Desc = nil,
		Default = Settings["Webhook Find Prehistoric Island"] or false,
	},
	function(b)
		SaveSettings("Webhook Find Prehistoric Island", b)
	end
)
SectionWebhook.CreateToggle(
	{ Title = "Webhook Find Leviathan", Desc = nil, Default = Settings["Webhook Find Leviathan"] or false },
	function(b)
		SaveSettings("Webhook Find Leviathan", b)
	end
)
SectionWebhook.CreateToggle(
	{ Title = "Webhook Destroy IDK", Desc = nil, Default = Settings["Webhook Destroy IDK"] or false },
	function(b)
		SaveSettings("Webhook Destroy IDK", b)
	end
)
SectionWebhook.CreateToggle(
	{ Title = "Webhook Find Mirage", Desc = nil, Default = Settings["Webhook Find Mirage"] or false },
	function(b)
		SaveSettings("Webhook Find Mirage", b)
	end
)
SettingPage = Main.CreatePage({ Page_Name = "Setting", Page_Title = "Setting Tab" })
a = SettingPage.CreateSection("Settings")
a.CreateDropdown({
	Title = "Language",
	List = { "English", "Tiếng Việt" },
	Default = (Settings["Language"] == "en") and "English" or "Tiếng Việt",
}, function(b)
	local code = (b == "English") and "en" or "vi"
	A.SetLanguage(code)
	SaveSettings("Language", code)
end)
a.CreateToggle({ Title = "White Screen", Desc = nil, Default = Settings["White Screen"] or false }, function(b)
	if not b then
		game:GetService("RunService"):Set3dRenderingEnabled(true)
	else
		game:GetService("RunService"):Set3dRenderingEnabled(false)
	end
	SaveSettings("White Screen", b)
end)
a.CreateToggle({ Title = "Black Screen", Desc = nil, Default = Settings["Black Screen"] or false }, function(b)
	spawn(function()
		repeat
			wait()
		until K
		if not b then
			K.Visible = false
			game:GetService("RunService"):Set3dRenderingEnabled(true)
			SetRobloxGUI(true)
		else
			K.Visible = true
			game:GetService("RunService"):Set3dRenderingEnabled(false)
			SetRobloxGUI(false)
		end
	end)
	SaveSettings("Black Screen", b)
end)
local function b(s)
	if type(s) ~= "table" then
		return s
	end
	local function key(k)
		if type(k) == "number" or type(k) == "boolean" then
			return "[" .. tostring(k) .. "]"
		end
		return string.format("[%q]", tostring(k))
	end
	local function ser(v, depth)
		local pad = string.rep("\t", depth)
		local out = {}
		for k, val in pairs(v) do
			local rhs
			if type(val) == "table" then
				rhs = ser(val, depth + 1)
			elseif type(val) == "number" or type(val) == "boolean" then
				rhs = tostring(val)
			else
				rhs = string.format("%q", tostring(val))
			end
			table.insert(out, pad .. "\t" .. key(k) .. " = " .. rhs)
		end
		if #out == 0 then
			return "{}"
		end
		return "{\n" .. table.concat(out, ",\n") .. "\n" .. pad .. "}"
	end
	return "getgenv().Config = " .. ser(s, 0)
end
a.CreateToggle(
	{ Title = "Remove Notifications", Desc = nil, Default = Settings["Remove Notifications"] or false },
	function(T)
		SaveSettings("Remove Notifications", T)
	end
)
DisplayNoti = getupvalues(require(game:GetService("ReplicatedStorage").Notification).Display)[1]
spawn(function()
	repeat
		wait(1)
	until Settings["Remove Notifications"]
	require(game:GetService("ReplicatedStorage").Notification).Dead = function(T)
		if Settings["Remove Notifications"] then
			return true
		else
			return tick() - T.CreationTime > T.Duration
		end
	end
	require(game:GetService("ReplicatedStorage").Notification).Display = function(T)
		if Settings["Remove Notifications"] then
			return true
		elseif T.Displayed then
			return false
		else
			T.Displayed = true
			T.CreationTime = tick()
			T.Label.Visible = true
			DisplayNoti:Add(T)
			return true
		end
	end
end)
a.CreateToggle(
	{ Title = "Auto rejoin Disconnect", Desc = nil, Default = Settings["Auto rejoin Disconnect"] or false },
	function(T)
		SaveSettings("Auto rejoin Disconnect", T)
	end
)
a.CreateToggle({ Title = "Auto Load Script", Desc = nil, Default = Settings["Auto Load Script"] or false }, function(T)
	SaveSettings("Auto Load Script", T)
end)
-- ===================== Fix Lag Level (tuy chinh cap do) =====================
-- Off | 1 - Nhe | 2 - Vua | 3 - Cuc manh (tat render 3D, man hinh den, game van chay).
-- Khong Destroy map vi farm/tween/bay can map + mat dat (xoa se rot xuong va hong script).
FIXLAG_LEVELS = { "Off", "1 - Light", "2 - Medium", "3 - Extreme (3D off)" }
local fixLagApplied = nil
local function ApplyFixLag(name)
	local lvl = 0
	for i, v in ipairs(FIXLAG_LEVELS) do
		if v == name then
			lvl = i - 1
		end
	end
	if fixLagApplied == lvl then
		return
	end
	fixLagApplied = lvl
	pcall(function()
		game:GetService("RunService"):Set3dRenderingEnabled(lvl < 3)
	end)
	if lvl == 0 then
		return
	end
	task.spawn(function()
		pcall(function()
			local L = game:GetService("Lighting")
			L.GlobalShadows = false
			L.FogEnd = 9e9
			for _, e in ipairs(L:GetChildren()) do
				if e:IsA("PostEffect") or e:IsA("Atmosphere") or e:IsA("Sky") then
					pcall(function()
						e.Enabled = false
					end)
				end
			end
			pcall(function()
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
			local T = workspace:FindFirstChildOfClass("Terrain")
			if T then
				T.WaterWaveSize, T.WaterWaveSpeed, T.WaterReflectance, T.WaterTransparency = 0, 0, 0, 0
			end
		end)
		local n = 0
		for _, o in ipairs(workspace:GetDescendants()) do
			pcall(function()
				if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Fire") or o:IsA("Smoke") or o:IsA("Sparkles") then
					o.Enabled = false
				elseif lvl >= 2 then
					if o:IsA("Decal") or o:IsA("Texture") then
						o.Transparency = 1
					elseif o:IsA("MeshPart") then
						o.Material = Enum.Material.SmoothPlastic
						o.Reflectance = 0
					elseif o:IsA("BasePart") and not o:IsDescendantOf(game.Players.LocalPlayer.Character or workspace) then
						o.Material = Enum.Material.SmoothPlastic
						o.Reflectance = 0
					end
				end
			end)
			n = n + 1
			if n % 300 == 0 then
				task.wait()
			end
		end
	end)
end
a.CreateDropdown(
	{
		Title = "Fix Lag Level",
		List = FIXLAG_LEVELS,
		Search = false,
		Selected = false,
		Default = Settings["Fix Lag Level"] or "Off",
	},
	function(v)
		SaveSettings("Fix Lag Level", v)
		ApplyFixLag(v)
	end
)
task.delay(6, function()
	ApplyFixLag(Settings["Fix Lag Level"] or "Off")
end)
-- ===================== end Fix Lag Level =====================
a.CreateToggle({ Title = "Boost Fps", Desc = nil, Default = Settings["Boost Fps"] or false }, function(T)
	if T then
		local s, X = true, game
		local g, f = X.Workspace, X.Lighting
		local K = g.Terrain
		K.WaterWaveSize = 0
		K.WaterWaveSpeed = 0
		K.WaterReflectance = 0
		K.WaterTransparency = 0
		f.GlobalShadows = false
		f.FogEnd = 9000000000
		f.Brightness = 0
		settings().Rendering.QualityLevel = "Level01"
		for R, R in pairs(X:GetDescendants()) do
			if R:IsA("Part") or (R:IsA("Union")) or (R:IsA("CornerWedgePart")) or (R:IsA("TrussPart")) then
				R.Material = "Plastic"
				R.Reflectance = 0
			elseif R:IsA("Decal") or R:IsA("Texture") and s then
				R.Transparency = 1
			elseif R:IsA("ParticleEmitter") or R:IsA("Trail") then
				if R.Parent and R.Parent.Name ~= "RelicFire" then
					R.Lifetime = R:IsA("Trail") and 0 or NumberRange.new(0)
				end
			elseif R:IsA("Explosion") then
				R.BlastPressure = 1
				R.BlastRadius = 1
			elseif R:IsA("Fire") or (R:IsA("SpotLight")) or (R:IsA("Smoke")) or (R:IsA("Sparkles")) then
				R.Enabled = false
			elseif R:IsA("MeshPart") then
				R.Material = "Plastic"
				R.Reflectance = 0
				R.TextureID = "rbxassetid://10385902758728956"
			end
		end
		for R, R in pairs(f:GetChildren()) do
			if
				R:IsA("BlurEffect")
				or (R:IsA("SunRaysEffect"))
				or (R:IsA("ColorCorrectionEffect"))
				or (R:IsA("BloomEffect"))
				or (R:IsA("DepthOfFieldEffect"))
			then
				R.Enabled = false
			end
		end
		wait(1)
		s, g, X =
			workspace:WaitForChild("Map"), game.ReplicatedStorage:WaitForChild("Unloaded"), Enum.Material.SmoothPlastic
		f = s:GetDescendants()
		wait(0.5)
		K = g:GetDescendants()
		wait(0.5)
		local R, m, E = os.clock, task.wait, g.IsA
		local l, Q, S = R(), tick(), 0
		s = l
		for d, d in next, f, nil do
			if E(d, "BasePart") then
				d.Material = X
				S = S + ( 1)
				if R() - l > 0.008333333333333333 then
					g = "Working.. " .. S
					m()
					m()
					l = (R())
				end
			elseif d:IsA("Texture") and not d:GetAttribute("Offset") then
				d:Destroy()
			end
		end
		for _i49, f in next, K, nil do
			if E(f, "BasePart") then
				f.Material = X
				S = S + ( 1)
				if R() - l > 0.008333333333333333 then
					g = "Working.. " .. S
					m()
					m()
					l = (R())
				end
			elseif f:IsA("Texture") and not f:GetAttribute("Offset") then
				f:Destroy()
			end
		end
		pcall(function()
			game.Players.LocalPlayer.PlayerScripts.OptimizerClientActor:SendMessage("Optimize", true)
		end)
		print("Time taken to Fast Mode: ", tick() - Q, R() - s)
	end
	SaveSettings("Boost Fps", T)
end)
spawn(function()
	repeat
		wait()
	until Settings["Boost Fps"] and (game.Workspace:FindFirstChild("_WorldOrigin"))
	workspace._WorldOrigin.DescendantAdded:Connect(function(T)
		if T:IsA("Part") or (T:IsA("Union")) or (T:IsA("CornerWedgePart")) or (T:IsA("TrussPart")) then
			T.Transparency = 1
			T.Material = "Plastic"
			T.Reflectance = 0
		end
		if T:IsA("Decal") or T:IsA("Texture") and decalsyeeted then
			T.Transparency = 1
		end
		if T:IsA("ParticleEmitter") or (T:IsA("Trail")) then
			if T.Parent and T.Parent.Name ~= "RelicFire" then
				T.Enabled = false
				if T:IsA("ParticleEmitter") then
					T.Lifetime = NumberRange.new(0)
				end
			end
		end
		if T:IsA("Explosion") then
			T.Visible = false
			T.BlastPressure = 1
			T.BlastRadius = 1
		end
		if T:IsA("Fire") or (T:IsA("SpotLight")) or (T:IsA("Smoke")) or (T:IsA("Sparkles")) then
			T.Enabled = false
		end
		if T:IsA("MeshPart") then
			T.Transparency = 1
			T.Material = "Plastic"
			T.Reflectance = 0
			T.TextureID = "rbxassetid://10385902758728956"
		end
	end)
end)
a.CreateButton({ Title = "Copy Config" }, function()
	setclipboard(b((HttpService:JSONDecode(readfile(FolderName .. "/" .. SaveFileName)))))
	A.CreateNoti({ Title = "Cafe hub", Desc = "Successfully Copy Config", ShowTime = 5 })
end)
a.CreateBind({ Title = "Toggle GUI", Key = Enum.KeyCode.LeftControl }, function()
	if type(getgenv().Configs) == "table" and getgenv().Configs.LockMenu == true then
		return
	end
	if getgenv().UIToggled == nil then
		getgenv().UIToggled = true
	end
	getgenv().UIToggled = not getgenv().UIToggled
	if game.CoreGui:FindFirstChild("Nousigi Hub GUI") then
		for T, T in ipairs(game.CoreGui:GetChildren()) do
			if T.Name == "Nousigi Hub GUI" then
				T.Enabled = getgenv().UIToggled
			end
		end
	end
end)
spawn(function()
	pcall(function()
		-- Re-runs THIS script after every teleport from a local copy (workspace file W/win.lua),
		-- instead of the hub's remote loader. No key needed.
		if not Settings["Auto Load Script"] then
			repeat
				wait()
			until Settings["Auto Load Script"]
		end
		local T = (function() if syn then return syn.queue_on_teleport else return queue_on_teleport end end)()
		if not T then
			return
		end
		-- Loader source (same text as loader.lua): fetch W_SOURCE from git, cache it in W/win.lua, run it;
		-- falls back to the cached copy. W_SOURCE unset = cache only.
		local LOADER = [==[
repeat task.wait() until game:IsLoaded()
local SOURCE = getgenv().W_SOURCE
local CACHE = "W/win.lua"

local function compile(src)
	if type(src) ~= "string" or src == "" then
		return nil
	end
	return (loadstring(src))
end

local fn, from
if type(SOURCE) == "string" and SOURCE ~= "" then
	local ok, body = pcall(game.HttpGet, game, SOURCE)
	if ok then
		fn = compile(body)
		if fn then
			from = "git"
			pcall(function()
				if not isfolder("W") then
					makefolder("W")
				end
				writefile(CACHE, body)
			end)
		else
			warn("[win] downloaded file did not compile (wrong URL, 404, or private repo?), trying the cached copy")
		end
	else
		warn("[win] download failed: " .. tostring(body) .. ", trying the cached copy")
	end
end
if not fn then
	local ok, body = pcall(readfile, CACHE)
	if ok then
		fn = compile(body)
		from = "cache"
	end
end
if not fn then
	warn("[win] nothing to run: set getgenv().W_SOURCE to your raw git URL, or put win.lua at " .. CACHE)
	return
end
print("[win] running script from " .. from)
return fn()
]==]
		local DEFAULT_SOURCE = "https://raw.githubusercontent.com/hoaibao411/win/refs/heads/main/iloveVN"
		local src = type(getgenv().W_SOURCE) == "string" and getgenv().W_SOURCE ~= "" and getgenv().W_SOURCE or DEFAULT_SOURCE
		-- AutoExecute = true: dua ca getgenv().Configs (dang JSON) + co AutoExecute sang server moi,
		-- de sau khi hop script chay lai DUNG cau hinh cu (Kaitun, Pipeline, FixLag...).
		local prefix = ""
		if getgenv().AutoExecute == true and type(getgenv().Configs) == "table" then
			local okJ, json = pcall(function()
				return game:GetService("HttpService"):JSONEncode(getgenv().Configs)
			end)
			if okJ and type(json) == "string" then
				prefix = "getgenv().AutoExecute = true\n"
					.. "getgenv().Configs = game:GetService('HttpService'):JSONDecode("
					.. string.format("%q", json)
					.. ")\n"
			end
		end
		T(prefix .. "getgenv().W_SOURCE = " .. string.format("%q", src) .. "\n" .. LOADER)
	end)
end)
loadstring(
	'local MT = getrawmetatable(game)\10local OldNameCall = MT.__namecall\10setreadonly(MT, false)\10MT.__namecall = newcclosure(function(self, ...)\10 local Method = getnamecallmethod()\10 local Args = { ... }\10 if\10 Method == "FireServer"\10 and self.Name == "RemoteEvent"\10 and AimPos\10 and tostring(AimPos.X) ~= "nan"\10 and (\10 Settings["Auto Event Prehistoric Island"]\10 or Settings["Kill players When complete Trial"]\10 or Settings["Auto Quest Dragon Hunter"]\10 or Settings["Auto Quest Dojo Trainer"]\10 or Settings["Farm Mastery"]\10 or Settings["Auto Attack Leviathan"]\10 or Settings["Auto Sea Event"]\10 or Settings["Auto Upgrade Race V2-V3"]\10 or Settings["Auto Trial"]\10 or Settings["Auto Aimbot"]\10 or Settings["Auto Shipwright"]\10 )\10 then\10 if #Args == 1 and typeof(Args[1]) == "Vector3" then\10 Args[1] = AimPos.Position\10 end\10 if #Args == 1 and typeof(Args[1]) == "CFrame" then\10 Args[1] = AimPos\10 end\10 end\10 return OldNameCall(self, unpack(Args))\10end)\10setreadonly(MT, true)\10'
)()
x = game:GetService("RunService")

-- NOCLIP chay tren Stepped (truoc physics), doc lap voi phan con lai cua script
if not getgenv().__NOCLIP_STEPPED then
	getgenv().__NOCLIP_STEPPED = x.Stepped:Connect(function()
		local char = t.Character
		if not char then
			return
		end
		local ok, on = pcall(function()
			return Settings.Noclip or TweenManager.currentTween or ToggleNoclip()
		end)
		if ok and on then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then
					p.CanCollide = false
				end
			end
		end
	end)
end

-- require an toan: module nao game xoa/doi ten thi bo qua, khong lam chet script
local function safeRequire(getModule)
	local ok, res = pcall(function()
		return require(getModule())
	end)
	return ok and res or nil
end
local RS = game:GetService("ReplicatedStorage")
runAsync = safeRequire(function() return RS.Util.runAsync end)
Spinner = safeRequire(function() return RS.Controllers.UI.Spinner end)
SharedGachaUtil = safeRequire(function() return RS.Modules.Gacha.SharedGachaUtil end)
TextUtil = safeRequire(function() return RS.Modules.Util.TextUtil end)
if not getgenv().WMainLoop then
	getgenv().WMainLoop = true
	lastHopTick = tick()
	lastFruitTick = tick()
	x.RenderStepped:Connect(function()
		pcall(function()
			sethiddenproperty(t, "SimulationRadius", 5000)
		end)
		if tick() - lastHopTick >= 500 then
			lastHopTick = tick()
			pcall(function()
				writefile("W/Jobid.json", HttpService:JSONEncode({}))
			end)
		end
		pcall(function()
			if Settings["Auto Aimbot"] then
				local T = (function() if Settings["Select Method Aimbot"] == "Select Player"
					then return workspace.Characters[Settings["Select Player PVP"]]
					else return (ClosestPartaimbot()) end end)()
				if T and (T:FindFirstChild("HumanoidRootPart")) then
					local b = workspace.CurrentCamera
					G.Hit = T.HumanoidRootPart.CFrame
					G.Target = T
					getgenv().AimPos = CFrame.new(
						T.HumanoidRootPart.Position,
						T.HumanoidRootPart.Position + T.HumanoidRootPart.Velocity / 0.5
					)
				end
			end
			local T = t.Character:FindFirstChild("HumanoidRootPart")
			if T and (T:FindFirstChild("FloatForce")) and not TweenManager.currentTween then
				if not ToggleNoclip() or tick() - k.LastCall > 2 then
					TweenManager.CancelCurrent()
				end
			end
			if ToggleNoclip() or Settings.Noclip then
				local T, b, a = next, t.Character:GetDescendants()
				for s, s in T, b, a do
					if (s:IsA("MeshPart") or (s:IsA("Part"))) and s.CanCollide then
						s.CanCollide = false
					end
				end
			end
		end)
		task.spawn(function()
			if Settings["Change WalkSpeed"] then
				t.Character.Humanoid.WalkSpeed = Settings["Input WalkSpeed"] or 16
			end
			if Settings["Change JumpPower"] then
				t.Character.Humanoid.JumpPower = Settings["Input JumpPower"] or 50
			end
		end)
		if tick() - lastFruitTick >= 0.5 then
			lastFruitTick = tick()
			local T, T = pcall(function()
				if Settings["Random Devil Fruit"] then
					if getgenv().DebugGacha then
						local sw = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("SpinnerWindow")
						print("[Gacha] vòng lặp: toggle bật, SpinnerWindow =", sw ~= nil, sw and sw.Enabled)
					end
					if
						not game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("SpinnerWindow")
						or not game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("SpinnerWindow").Enabled
					then
						RandomFruit()
					elseif
						game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("SpinnerWindow").Enabled
						and game:GetService("Players").LocalPlayer.PlayerGui.SpinnerWindow.AboveSpinner.Navigation.CloseButton.Visible
					then
						Spinner:Close()
					end
				end
				if Settings["Auto Trade Bone"] then
					L.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
				end
				if Settings["Buy Blox Fruit Sniper Shop"] then
					BuyFruitShop()
				end
				if Settings["Auto Store Fruit"] then
					StoreFruit(t.Backpack)
					StoreFruit(t.Character)
				end
				if Settings["Auto Awake Fruit"] then
					L.Remotes.CommF_:InvokeServer("Awakener", "Check")
					L.Remotes.CommF_:InvokeServer("Awakener", "Awaken")
				end
				if Settings["Auto Buy Legendary Sword"] then
					L.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2")
					if Settings["Hop Server [ Haki color or Legendary Sword]"] and CheckSwordLegendary then
						local b = CheckSwordLegendary()
						if b then
							SpecialHop(b)
						else
							A.CreateNoti({ Title = "Cafe hub", Desc = "Full Sword Legendary", ShowTime = 5 })
						end
					end
				end
				if Settings["Auto Buy Haki Color"] then
					L.Remotes.CommF_:InvokeServer("ColorsDealer", "2")
					if Settings["Hop Server [ Haki color or Legendary Sword]"] then
						HopServer()
					end
				end
			end)
			if T then
				print(T)
			end
		end
	end)
end
pcall(A.FlushDefaults)
getgenv().__BF_LOADED = true