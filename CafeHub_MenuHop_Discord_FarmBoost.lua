-- Cafe Hub - Menu Hop
-- Lay danh sach server tu https://raw.banana-hub.xyz/api/data/recent
-- Moi ban ghi: { jobid, originalJobid, name, placeid, Players, createdAt }
-- Bam vao mot server de nhay toi do. Tab "Auto Hop" tu nhay lan luot.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local API = "https://raw.banana-hub.xyz/api/data/recent"
local MAX_AGE_AUTO = 90 -- giay: chi auto hop vao server moi hon muc nay
local LIMIT = 100
local MAX_PLAYERS = 12

local env = (getgenv and getgenv()) or _G
if env.RyzenHopMenu and env.RyzenHopMenu.Destroy then
	pcall(env.RyzenHopMenu.Destroy)
end

-- Ten (name) co that trong API -> cac tab trong menu.
local GROUPS = {
	{ title = "Server 4 Hours", names = { "Near4Hours" } },
	{ title = "Pirate Raid", names = { "Raid Castle" } },
	{ title = "Haki Colors", names = { "Snow White", "Pure Red", "Winter Sky" } },
	{ title = "Rip Indra", names = { "Rip Indra" } },
	{ title = "Dough King", names = { "Dough King" } },
	{ title = "Cake Queen", names = { "Cake Queen" } },
	{ title = "Cake Prince", names = { "Cake Prince" } },
	{ title = "Darkbeard", names = { "Darkbeard" } },
	{ title = "Cursed Captain", names = { "Cursed Captain" } },
	{ title = "Tyrant of Skies", names = { "Tyrant of the Skies" } },
	{ title = "Soul Reaper", names = { "Soul Reaper" } },
	{ title = "Mirage Island", names = { "Mirage" } },
	{ title = "Full Moon", names = { "FullMoon" } },
	{ title = "Legendary Swords", names = { "Oroshi", "Saishi", "Shizu" } },
}
local KEY_TITLE = "Key / Chen Thanh"
local FLOWER_TITLE = "Hoa Race V2"
local REALKID = "https://realkidapi.online/api.php"
-- Fist of Darkness nam o Sea 2, God's Chalice o Sea 3
local KEY_TARGETS = {
	{ target = "Fist of Darkness", placeId = 4442272183 },
	{ target = "God's Chalice", placeId = 7449423635 },
}

local knownNames = {}
for _, g in ipairs(GROUPS) do
	for _, n in ipairs(g.names) do
		knownNames[n] = true
	end
end

-- ===== Du lieu =====
local function urlEncode(s)
	return (string.gsub(s, "[^%w%-_%.~]", function(c)
		return string.format("%%%02X", string.byte(c))
	end))
end

local function parseTime(iso)
	local ok, dt = pcall(function()
		return DateTime.fromIsoDate(iso)
	end)
	if ok and dt then
		return dt.UnixTimestamp
	end
	return nil
end

local function httpRaw(url)
	-- thu lan luot: request/http_request/syn.request roi moi toi HttpGet; moi cach co timeout 12 giay
	local reqs = {}
	if type(request) == "function" then table.insert(reqs, request) end
	if type(http_request) == "function" then table.insert(reqs, http_request) end
	if type(syn) == "table" and type(syn.request) == "function" then table.insert(reqs, syn.request) end
	local lastErr = "khong co ham HTTP"
	for _, fn in ipairs(reqs) do
		local done, okc, res = false, nil, nil
		task.spawn(function()
			okc, res = pcall(fn, { Url = url, Method = "GET" })
			done = true
		end)
		local waited = 0
		while not done and waited < 12 do
			task.wait(0.25)
			waited += 0.25
		end
		if done and okc and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
			return res.Body
		end
		lastErr = done and (okc and ("HTTP " .. tostring(res and res.StatusCode)) or tostring(res)) or "het gio (12s)"
	end
	local done, okc, res = false, nil, nil
	task.spawn(function()
		okc, res = pcall(function() return game:HttpGet(url) end)
		done = true
	end)
	local waited = 0
	while not done and waited < 12 do
		task.wait(0.25)
		waited += 0.25
	end
	if done and okc and type(res) == "string" and #res > 0 then
		return res
	end
	return nil, done and tostring(res) or ("het gio (12s); " .. lastErr)
end

local function fetch(query)
	local body, herr = httpRaw(API .. "?" .. query)
	if not body then
		return nil, "khong goi duoc API: " .. tostring(herr)
	end
	local ok2, decoded = pcall(function()
		return HttpService:JSONDecode(body)
	end)
	if not ok2 or type(decoded) ~= "table" or decoded.success ~= true or type(decoded.data) ~= "table" then
		return nil, "API tra ve du lieu khong hop le: " .. string.sub(tostring(body), 1, 80)
	end
	return decoded.data
end

-- Map placeid -> Sea (lay tu teleportSmart cua win: moi Sea co 2 placeid, cu va moi)
local SEA_OF = {
	[2753915549] = 1, [85211729168715] = 1,
	[4442272183] = 2, [79091703265657] = 2,
	[7449423635] = 3, [100117331123089] = 3,
}
local TRAVEL = { [1] = "TravelMain", [2] = "TravelDressrosa", [3] = "TravelZou" }
local function seaOf(pid)
	return SEA_OF[tonumber(pid) or 0]
end
local function sameSea(pid)
	if not pid or pid == game.PlaceId then
		return true
	end
	local a, b = seaOf(pid), seaOf(game.PlaceId)
	return a ~= nil and a == b
end

-- Key / Chen Thanh: lay tu realkidapi. jobId cua API duoc ma hoa (REALKID_...), chi nhay duoc khi
-- getgenv().RealKidDecodeJobId(chuoi) tra ve jobId that. Khong co ham do thi chi hien danh sach, khong nhay.
local function loadKey()
	local dec = env.RealKidDecodeJobId
	local records, errs = {}, {}
	for _, kt in ipairs(KEY_TARGETS) do
		local body, herr = httpRaw(REALKID .. "?placeId=" .. kt.placeId .. "&target=" .. urlEncode(kt.target))
		if not body then
			table.insert(errs, kt.target .. ": " .. tostring(herr))
		else
			local ok2, data = pcall(function()
				return HttpService:JSONDecode(body)
			end)
			if ok2 and type(data) == "table" then
				for _, r in ipairs(data) do
					if type(r) == "table" and type(r.jobId) == "string" then
						local jid
						if type(dec) == "function" then
							local okd, v = pcall(dec, r.jobId)
							if okd and type(v) == "string" and #v > 0 then
								jid = v
							end
						end
						local t = parseTime(tostring(r.updated_at))
						table.insert(records, {
							name = tostring(r.name or kt.target),
							jobid = jid,
							encoded = r.jobId,
							placeid = tonumber(r.placeId) or kt.placeId,
							players = tonumber(r.player_count) or 0,
							age = t and math.max(0, os.time() - t) or 0,
						})
					end
				end
			else
				table.insert(errs, kt.target .. ": du lieu khong hop le")
			end
		end
	end
	if #records == 0 and #errs > 0 then
		return nil, table.concat(errs, "; ")
	end
	table.sort(records, function(a, b)
		local sa = sameSea(a.placeid) and 0 or 1
		local sb = sameSea(b.placeid) and 0 or 1
		if sa ~= sb then
			return sa < sb
		end
		return a.age < b.age
	end)
	return records
end

-- Tra ve danh sach {name, jobid, placeid, players, age} da sap xep (cung place truoc, moi nhat truoc)
local function loadGroup(title)
	if title == KEY_TITLE then
		return loadKey()
	end
	local records = {}
	local seen = {}
	local function add(r)
		if type(r) ~= "table" or type(r.jobid) ~= "string" or seen[r.jobid] then
			return
		end
		local t = parseTime(tostring(r.createdAt))
		if not t then
			return
		end
		seen[r.jobid] = true
		table.insert(records, {
			name = tostring(r.name),
			jobid = r.jobid,
			placeid = tonumber(r.placeid),
			players = tonumber(r.Players) or 0,
			age = math.max(0, os.time() - t),
		})
	end
	local group
	for _, g in ipairs(GROUPS) do
		if g.title == title then
			group = g
		end
	end
	if not group then
		return nil, "khong co nhom nay"
	end
	for _, n in ipairs(group.names) do
		local data, err = fetch("name=" .. urlEncode(n) .. "&limit=" .. LIMIT)
		if not data then
			return nil, err
		end
		for _, r in ipairs(data) do
			add(r)
		end
	end
	table.sort(records, function(a, b)
		local sa = sameSea(a.placeid) and 0 or 1
		local sb = sameSea(b.placeid) and 0 or 1
		if sa ~= sb then
			return sa < sb
		end
		return a.age < b.age
	end)
	return records
end

-- Vao server bang remote cua chinh game (giong win), neu loi moi dung TeleportService
local function remoteJoin(jobid)
	local ok, err = pcall(function()
		local RS = game:GetService("ReplicatedStorage")
		local sb = RS:FindFirstChild("__ServerBrowser") or RS:WaitForChild("__ServerBrowser", 3)
		return sb:InvokeServer("teleport", jobid)
	end)
	if ok then
		return true
	end
	return pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, jobid, LocalPlayer)
	end)
end

local lastFail = nil
local lastFailAt, lastTpAt = 0, 0
pcall(function()
	TeleportService.TeleportInitFailed:Connect(function(_, result, msg)
		lastFail = tostring(result) .. ": " .. tostring(msg)
		lastFailAt = os.clock()
		warn("[RyzenHop] Teleport that bai: " .. lastFail)
		local st = env.RyzenHopStatus
		if st and st.Parent then
			st.Text = "Nhay that bai: " .. lastFail
		end
	end)
end)

-- Link tai lai script nay (de tiep tuc sau khi sang map khac). Dat getgenv().RyzenHopURL = "..." truoc khi chay, hoac sua dong nay.
local SELF_URL = env.RyzenHopURL or ""

local function joinServer(rec)
	if rec.jobid == game.JobId then
		return false, "dang o server nay"
	end
	lastFail = nil
	lastTpAt = os.clock()
	if sameSea(rec.placeid) then
		task.spawn(remoteJoin, rec.jobid)
		return true
	end
	-- Khac Sea: doi Sea bang lenh cua game, tai lai script, roi vao dung server
	local sea = seaOf(rec.placeid)
	if not sea then
		return false, "placeid " .. tostring(rec.placeid) .. " khong nam trong bang Sea cua win"
	end
	if SELF_URL == "" or type(queue_on_teleport) ~= "function" then
		return false, "server o Sea " .. sea .. ": can getgenv().RyzenHopURL va queue_on_teleport de tu doi Sea"
	end
	local code = string.format(
		'getgenv().RyzenHopPending = { jobid = %q, sea = %d }; loadstring(game:HttpGet(%q))()',
		rec.jobid,
		sea,
		SELF_URL
	)
	local okq, eq = pcall(queue_on_teleport, code)
	if not okq then
		return false, "queue_on_teleport loi: " .. tostring(eq)
	end
	task.spawn(function()
		pcall(function()
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(TRAVEL[sea])
		end)
	end)
	return true
end

-- Vua doi Sea theo yeu cau truoc do: vao dung server da chon
do
	local pend = env.RyzenHopPending
	env.RyzenHopPending = nil
	if type(pend) == "table" and pend.sea == seaOf(game.PlaceId) and type(pend.jobid) == "string" then
		task.spawn(function()
			task.wait(5)
			if pend.jobid ~= game.JobId then
				remoteJoin(pend.jobid)
			end
		end)
	end
end

local function ageText(s)
	if s < 60 then
		return s .. " giay truoc"
	elseif s < 3600 then
		return math.floor(s / 60) .. " phut truoc"
	end
	return math.floor(s / 3600) .. " gio truoc"
end

-- ===== Giao dien =====
local COL = {
	bg = Color3.fromRGB(14, 14, 18),
	panel = Color3.fromRGB(22, 22, 28),
	row = Color3.fromRGB(30, 30, 38),
	rowHover = Color3.fromRGB(42, 42, 54),
	accent = Color3.fromRGB(139, 115, 255),
	text = Color3.fromRGB(235, 235, 240),
	dim = Color3.fromRGB(150, 150, 165),
}

local function parentGui()
	if gethui then
		local ok, h = pcall(gethui)
		if ok and h then
			return h
		end
	end
	local ok, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function new(class, props, children)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	for _, c in ipairs(children or {}) do
		c.Parent = o
	end
	return o
end

local function corner(r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 6) })
end

local gui = new("ScreenGui", {
	Name = "RyzenHopMenu",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 50,
})
gui.Parent = parentGui()

local main = new("Frame", {
	Size = UDim2.fromOffset(640, 380),
	Position = UDim2.new(0.5, -320, 0.5, -190),
	BackgroundColor3 = COL.bg,
	BorderSizePixel = 0,
	Parent = gui,
}, { corner(10) })

local titleBar = new("Frame", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundTransparency = 1,
	Parent = main,
})
new("TextLabel", {
	Size = UDim2.new(1, -90, 1, 0),
	Position = UDim2.fromOffset(14, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = COL.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Cafe Hub  -  Menu Hop",
	Parent = titleBar,
})
local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(28, 24),
	Position = UDim2.new(1, -34, 0, 5),
	BackgroundColor3 = COL.row,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = COL.text,
	Text = "X",
	AutoButtonColor = true,
	Parent = titleBar,
}, { corner(5) })
local minBtn = new("TextButton", {
	Size = UDim2.fromOffset(28, 24),
	Position = UDim2.new(1, -68, 0, 5),
	BackgroundColor3 = COL.row,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = COL.text,
	Text = "-",
	AutoButtonColor = true,
	Parent = titleBar,
}, { corner(5) })

local sidebar = new("ScrollingFrame", {
	Size = UDim2.new(0, 170, 1, -44),
	Position = UDim2.fromOffset(8, 36),
	BackgroundColor3 = COL.panel,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = main,
}, {
	corner(8),
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
	new("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	}),
})

local content = new("Frame", {
	Size = UDim2.new(1, -196, 1, -44),
	Position = UDim2.fromOffset(186, 36),
	BackgroundColor3 = COL.panel,
	BorderSizePixel = 0,
	Parent = main,
}, { corner(8) })

local pageTitle = new("TextLabel", {
	Size = UDim2.new(1, -20, 0, 28),
	Position = UDim2.fromOffset(12, 6),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = COL.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "",
	Parent = content,
})

local body = new("Frame", {
	Size = UDim2.new(1, -20, 1, -44),
	Position = UDim2.fromOffset(10, 38),
	BackgroundTransparency = 1,
	Parent = content,
})

-- Keo cua so
do
	local dragging, startPos, startInput
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = main.Position
			startInput = input.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			dragging
			and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
		then
			local d = input.Position - startInput
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	sidebar.Visible = not minimized
	content.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(640, 34) or UDim2.fromOffset(640, 380)
end)

-- ===== Trang =====
local autoOn = false
local autoTitle = GROUPS[1].title
local tried = {}
local current = nil -- tab dang mo
local pageToken = 0 -- huy cac lan tai cu khi doi tab

local function clearBody()
	for _, c in ipairs(body:GetChildren()) do
		c:Destroy()
	end
end

local function makeButton(parent, text, pos, size)
	return new("TextButton", {
		Size = size,
		Position = pos,
		BackgroundColor3 = COL.row,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = COL.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "  " .. text,
		AutoButtonColor = false,
		Parent = parent,
	}, { corner(6) })
end

local function hoverEffect(btn)
	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3 = COL.rowHover
	end)
	btn.MouseLeave:Connect(function()
		btn.BackgroundColor3 = COL.row
	end)
end

local function showServerPage(title)
	clearBody()
	pageTitle.Text = title
	pageToken += 1
	local token = pageToken

	local refresh = makeButton(body, "Lam moi danh sach", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 30))
	hoverEffect(refresh)
	local result = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		Position = UDim2.fromOffset(2, 36),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = COL.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "Dang tai du lieu...",
		Parent = body,
	})
	local list = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -62),
		Position = UDim2.fromOffset(0, 60),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = body,
	}, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })

	local busy = false
	local function load()
		if busy then
			return
		end
		busy = true
		result.Text = "Dang tai du lieu..."
		task.spawn(function()
			local okL, records, err = pcall(loadGroup, title)
			if not okL then
				err, records = records, nil
			end
			busy = false
			if token ~= pageToken or not gui.Parent then
				return
			end
			for _, c in ipairs(list:GetChildren()) do
				if c:IsA("TextButton") then
					c:Destroy()
				end
			end
			if not records then
				result.Text = "Loi: " .. tostring(err)
				return
			end
			local same = 0
			for _, r in ipairs(records) do
				if sameSea(r.placeid) then
					same += 1
				end
			end
			result.Text = string.format("Tim thay %d server (%d cung map voi ban)", #records, same)
			for i, r in ipairs(records) do
				local mark = sameSea(r.placeid) and "* " or "  "
				local row = makeButton(
					list,
					string.format(
						"%s%s | %d/%d | %s",
						mark,
						r.name,
						r.players,
						MAX_PLAYERS,
						ageText(r.age)
					),
					UDim2.new(),
					UDim2.new(1, -6, 0, 28)
				)
				row.LayoutOrder = i
				hoverEffect(row)
				row.MouseButton1Click:Connect(function()
					if not r.jobid then
						result.Text = "Chua giai ma duoc jobId (can getgenv().RealKidDecodeJobId)"
						return
					end
					local ok, e = joinServer(r)
					result.Text = ok and ("Dang nhay toi server " .. string.sub(r.jobid, 1, 8) .. "...")
						or ("Khong nhay duoc: " .. tostring(e))
				end)
			end
		end)
	end
	refresh.MouseButton1Click:Connect(load)
	load()
end

local function showAutoPage()
	clearBody()
	pageTitle.Text = "Auto Hop"
	pageToken += 1

	local sel = makeButton(body, "Select Event: " .. autoTitle, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 30))
	hoverEffect(sel)
	local status = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		Position = UDim2.fromOffset(2, 74),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = COL.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = autoOn and "Dang chay" or "Dang tat",
		Parent = body,
	})
	local toggle = makeButton(
		body,
		"Auto Hop Selected Event: " .. (autoOn and "BAT" or "TAT"),
		UDim2.fromOffset(0, 36),
		UDim2.new(1, 0, 0, 30)
	)
	hoverEffect(toggle)
	env.RyzenHopStatus = status

	local all = {}
	for _, g in ipairs(GROUPS) do
		table.insert(all, g.title)
	end
	sel.MouseButton1Click:Connect(function()
		local idx = table.find(all, autoTitle) or 0
		autoTitle = all[(idx % #all) + 1]
		sel.Text = "  Select Event: " .. autoTitle
		tried = {}
	end)

	toggle.MouseButton1Click:Connect(function()
		autoOn = not autoOn
		toggle.Text = "  Auto Hop Selected Event: " .. (autoOn and "BAT" or "TAT")
		status.Text = autoOn and "Dang chay" or "Dang tat"
		if not autoOn then
			return
		end
		tried = {}
		tried[game.JobId] = true
		task.spawn(function()
			while autoOn and gui.Parent do
				local okA, records, err = pcall(loadGroup, autoTitle)
				if not okA then
					err, records = records, nil
				end
				if not records then
					if env.RyzenHopStatus and env.RyzenHopStatus.Parent then
						env.RyzenHopStatus.Text = "Loi: " .. tostring(err)
					end
				else
					local target
					for _, r in ipairs(records) do
						if r.age <= MAX_AGE_AUTO and not tried[r.jobid] and r.players < MAX_PLAYERS then
							target = r
							break
						end
					end
					if target then
						tried[target.jobid] = true
						if env.RyzenHopStatus and env.RyzenHopStatus.Parent then
							env.RyzenHopStatus.Text = string.format(
								"Dang nhay: %s | %d/%d | %s",
								target.name,
								target.players,
								MAX_PLAYERS,
								ageText(target.age)
							)
						end
						joinServer(target)
						task.wait(8)
					elseif env.RyzenHopStatus and env.RyzenHopStatus.Parent then
						env.RyzenHopStatus.Text = "Chua co server moi, dang doi..."
					end
				end
				task.wait(4)
			end
		end)
	end)
end

-- Hoa Race V2: bat/tat va chinh thoi gian doi server khi nhat hoa that bai. Win doc getgenv().RyzenFlowerHopOn / RyzenFlowerHopSec.
local FLOWER_STEPS = { 20, 40, 60, 90, 120, 180 }
local function showFlowerPage()
	clearBody()
	pageTitle.Text = FLOWER_TITLE
	pageToken += 1
	local on = env.RyzenFlowerHopOn ~= false
	local sec = tonumber(env.RyzenFlowerHopSec) or 40
	local toggle = makeButton(body, "", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 30))
	local secBtn = makeButton(body, "", UDim2.fromOffset(0, 36), UDim2.new(1, 0, 0, 30))
	local note = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 60),
		Position = UDim2.fromOffset(2, 74),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = COL.dim,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "Ap dung cho Auto Upgrade Race V2-V3 trong Cafe Hub (buoc Alchemist). Khong doi server khi dang giu Hoa 1 hoac Hoa 2, vi roi server la mat hoa.",
		Parent = body,
	})
	hoverEffect(toggle)
	hoverEffect(secBtn)
	local function refresh()
		toggle.Text = "  Doi server khi nhat hoa that bai: " .. (on and "BAT" or "TAT")
		secBtn.Text = "  Thoi gian cho: " .. sec .. " giay (bam de doi)"
		env.RyzenFlowerHopOn = on
		env.RyzenFlowerHopSec = sec
	end
	toggle.MouseButton1Click:Connect(function()
		on = not on
		refresh()
	end)
	secBtn.MouseButton1Click:Connect(function()
		local idx = table.find(FLOWER_STEPS, sec) or 0
		sec = FLOWER_STEPS[(idx % #FLOWER_STEPS) + 1]
		refresh()
	end)
	refresh()
end

-- An bang loi do cua Roblox khi nhay server that bai (do script vua goi nhay)
task.spawn(function()
	pcall(function()
		local CoreGui = game:GetService("CoreGui")
		local pg = CoreGui:WaitForChild("RobloxPromptGui", 15)
		local overlay = pg and pg:WaitForChild("promptOverlay", 15)
		if not overlay then
			return
		end
		overlay.ChildAdded:Connect(function(c)
			if c.Name ~= "ErrorPrompt" then
				return
			end
			task.wait()
			if os.clock() - lastFailAt < 8 or os.clock() - lastTpAt < 20 then
				pcall(function()
					c:Destroy()
				end)
			end
		end)
	end)
end)


-- ===== Discord + Farm Boost (Melee/Sword) =====
local DISCORD_LINK = "https://discord.gg/Qnu2N8kwt"
local farmBoostOn = false
local farmBoostConn = nil

local function copyDiscord(btn)
    local ok = false
    if setclipboard then ok = pcall(setclipboard, DISCORD_LINK) end
    if not ok and toclipboard then ok = pcall(toclipboard, DISCORD_LINK) end
    if btn then
        local old = btn.Text
        btn.Text = ok and "  Da copy Discord!" or ("  " .. DISCORD_LINK)
        task.delay(1.5, function() if btn.Parent then btn.Text = old end end)
    end
end

local function getWeapon()
    local char = LocalPlayer.Character
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then return tool end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword" or t:FindFirstChild("LeftClickRemote") or t:FindFirstChild("RemoteFunction")) then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then hum:EquipTool(t) return t end
            end
        end
    end
    return nil
end

local function startFarmBoost(status)
    if farmBoostConn then farmBoostConn:Disconnect() end
    local RunService = game:GetService("RunService")
    local VirtualUser = game:GetService("VirtualUser")
    local lastBring, lastHit = 0, 0
    farmBoostConn = RunService.Heartbeat:Connect(function()
        if not farmBoostOn then return end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end
        local enemies = workspace:FindFirstChild("Enemies")
        if not enemies then return end
        -- Chon quai gan nhat lam tam gom
        local target, targetRoot, best = nil, nil, 90
        for _, m in ipairs(enemies:GetChildren()) do
            local mh = m:FindFirstChildOfClass("Humanoid")
            local mr = m:FindFirstChild("HumanoidRootPart")
            if mh and mr and mh.Health > 0 then
                local d = (mr.Position - hrp.Position).Magnitude
                if d < best then best, target, targetRoot = d, m, mr end
            end
        end
        if not target then if status then status.Text = "Farm Boost: chua thay quai gan" end return end
        local now = os.clock()
        -- Gom ca bay ve 1 diem truoc mat, lien tuc giu chung o do
        if now - lastBring >= 0.12 then
            lastBring = now
            local gatherPos = hrp.Position + hrp.CFrame.LookVector * 4
            local count = 0
            for _, m in ipairs(enemies:GetChildren()) do
                local mh = m:FindFirstChildOfClass("Humanoid")
                local mr = m:FindFirstChild("HumanoidRootPart")
                if mh and mr and mh.Health > 0 and (mr.Position - targetRoot.Position).Magnitude <= 65 then
                    count += 1
                    pcall(function()
                        mr.CanCollide = false
                        mr.AssemblyLinearVelocity = Vector3.zero
                        mr.CFrame = CFrame.new(gatherPos + Vector3.new(0, (count % 3) * 0.4, 0))
                    end)
                end
            end
            if status then status.Text = "Farm Boost: dang gom " .. count .. " quai - " .. target.Name end
        end
        -- Quay mat thang vao tam bay quai de danh trung
        pcall(function()
            local look = Vector3.new(targetRoot.Position.X, hrp.Position.Y, targetRoot.Position.Z)
            hrp.CFrame = CFrame.lookAt(hrp.Position, look)
        end)
        -- Danh nhanh hon: kich hoat vu khi + click ao xen ke
        if now - lastHit >= 0.045 then
            lastHit = now
            local tool = getWeapon()
            if tool then pcall(function() tool:Activate() end) end
            pcall(function() VirtualUser:CaptureController() VirtualUser:Button1Down(Vector2.new(0,0)) end)
            task.delay(0.02, function() pcall(function() VirtualUser:Button1Up(Vector2.new(0,0)) end) end)
        end
    end)
end

local function showDiscordPage()
    clearBody(); pageTitle.Text = "Server"; pageToken += 1
    local btn = makeButton(body, "Discord: discord.gg/Qnu2N8kwt (bam de copy)", UDim2.fromOffset(0,0), UDim2.new(1,0,0,34))
    hoverEffect(btn)
    btn.MouseButton1Click:Connect(function() copyDiscord(btn) end)
    local status = new("TextLabel",{Size=UDim2.new(1,0,0,20),Position=UDim2.fromOffset(2,108),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=COL.dim,TextXAlignment=Enum.TextXAlignment.Left,Text=farmBoostOn and "Farm Boost: dang BAT" or "Farm Boost: dang TAT",Parent=body})
    local toggle = makeButton(body, "Farm Boost Melee/Sword (gom quai + danh nhanh): "..(farmBoostOn and "BAT" or "TAT"), UDim2.fromOffset(0,70), UDim2.new(1,0,0,30))
    hoverEffect(toggle)
    toggle.MouseButton1Click:Connect(function()
        farmBoostOn = not farmBoostOn
        toggle.Text = "  Farm Boost Melee/Sword (gom quai + danh nhanh): "..(farmBoostOn and "BAT" or "TAT")
        status.Text = farmBoostOn and "Farm Boost: dang BAT" or "Farm Boost: dang TAT"
        if farmBoostOn then startFarmBoost(status) elseif farmBoostConn then farmBoostConn:Disconnect() farmBoostConn=nil end
    end)
end

-- ===== Sidebar =====
local tabButtons = {}
local function selectTab(title)
	current = title
	for t, b in pairs(tabButtons) do
		b.BackgroundColor3 = (t == title) and COL.rowHover or COL.panel
		b.TextColor3 = (t == title) and COL.text or COL.dim
	end
	if title == "Server" then
		showDiscordPage()
	elseif title == "Auto Hop" then
		showAutoPage()
	elseif title == FLOWER_TITLE then
		showFlowerPage()
	else
		showServerPage(title)
	end
end

local function addTab(title, order)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = COL.panel,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = COL.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "  " .. title,
		AutoButtonColor = false,
		LayoutOrder = order,
		Parent = sidebar,
	}, { corner(6) })
	tabButtons[title] = b
	b.MouseButton1Click:Connect(function()
		selectTab(title)
	end)
end

addTab("Server", -1)
addTab("Auto Hop", 0)
for i, g in ipairs(GROUPS) do
	addTab(g.title, i)
end
addTab(KEY_TITLE, #GROUPS + 1)
addTab(FLOWER_TITLE, #GROUPS + 2)

local function destroy()
	autoOn = false
	farmBoostOn = false
	if farmBoostConn then farmBoostConn:Disconnect() end
	if gui then
		gui:Destroy()
	end
	env.RyzenHopMenu = nil
end
closeBtn.MouseButton1Click:Connect(destroy)
env.RyzenHopMenu = { Destroy = destroy }

selectTab("Auto Hop")
