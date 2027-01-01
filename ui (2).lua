	["https://cdnrealkidhub.pages.dev/UINIU.LUA"] = function()
		-- ============================================================
		-- RealKid Hub - giao dien kieu Fluent mau tim, ve truc tiep
		-- trong file, khong con tai thu vien UI tu ben ngoai.
		-- ============================================================
		local CoreGui = game:GetService("CoreGui")
		local Players = game:GetService("Players")
		local UserInputService = game:GetService("UserInputService")

		-- CO THE CHINH O DAY -------------------------------------------
		local TITLE_TEXT = "Realkid : blox fruit"
		local SUBTITLE_TEXT = "Blox Fruit"
		local VIET_TAB_NAMES = true -- false = giu ten tab tieng Anh
		local WINDOW_TRANSPARENCY = 0.2 -- 0 = khong trong suot
		-- ---------------------------------------------------------------

		local SCRIPT_NAME = "RealKid Hub"
		local GUI_NAME = "RealKidHubUI"
		local LOGO_URL = "https://raw.githubusercontent.com/realA7x/A7xsitink/main/realkid_toggle_logo.png"
		local BASE_W, BASE_H = 580, 420

		local rgb = Color3.fromRGB
		local C = {
			Window = rgb(32, 29, 44),
			Accent = rgb(140, 92, 234),
			Text = rgb(240, 240, 240),
			Sub = rgb(165, 165, 172),
			Element = rgb(140, 120, 160),
			Border = rgb(60, 50, 74),
			Popup = rgb(60, 45, 80),
			White = rgb(255, 255, 255),
		}

		-- [ten goc] = { ten hien thi, icon Lucide, thu tu }
		local TAB_STYLE = {
			["Discord"] = { "Trang Chủ", 10734964441, 1 },
			["Farm"] = { "Chính", 10723407389, 2 },
			["Stack Farming"] = { "Cày Stack", 10723424505, 3 },
			["Fruits / Raid"] = { "Raid/Trái", 10709790875, 4 },
			["Fishing/Slap Fish"] = { "Cá", 10709761530, 5 },
			["Sea Event"] = { "Sự Kiện Biển", 10747376931, 6 },
			["Teleport Island"] = { "Các Đảo", 10734897665, 7 },
			["Hop Farm"] = { "Cày Hop", 10734933222, 8 },
			["Priority"] = { "Ưu Tiên", 10723427199, 9 },
			["Auto Level 3000"] = { "Level 3000", 10747363465, 10 },
			["Quest And Item"] = { "Nhiệm Vụ & Đồ", 10734943448, 11 },
			["Combat Settings"] = { "Chiến Đấu", 10734975486, 12 },
			["PVP"] = { "PVP", 10734975692, 13 },
			["Esp"] = { "ESP", 10723346959, 14 },
			["Stats"] = { "Chỉ Số", 10709770317, 15 },
			["Upgrade Race"] = { "Nâng Tộc", 10709768432, 16 },
			["Draco/Prehistoric"] = { "Draco/Tiền Sử", 10723376114, 17 },
			["Christmas Event"] = { "Giáng Sinh", 10734964600, 18 },
			["Shop"] = { "Cửa Hàng", 10734952479, 19 },
			["Server"] = { "Máy Chủ", 10734949856, 20 },
			["Discord Webhook"] = { "Webhook", 10734943902, 21 },
			["Settings"] = { "Cài Đặt", 10734950309, 22 },
			["UI Settings"] = { "Giao Diện", 10734963400, 23 },
		}
		local ICON = {
			search = 10734943674, settings = 10734950309, minus = 10734896206,
			square = 10734965702, close = 10747384394, down = 10709790948,
			right = 10709791437, home = 10723407389,
		}

		local Library = {
			Controls = {},
			Flags = {},
			Windows = {},
			Version = "RealKidUI",
			ThemeNames = { "Violet", "Rose", "Emerald", "Sunset", "Ice" },
			EffectNames = { "None", "Snow", "Rain", "Sakura", "Stars", "Embers", "Bubbles", "Fireflies" },
		}
		Library.IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

		local function elevateIdentity()
			pcall(function()
				local f = setthreadidentity or setidentity or set_thread_identity
					or (syn and syn.set_thread_identity) or setthreadcontext
				if f then
					f(8)
				end
			end)
		end

		local RENAMES = {
			{ "[Bb][Aa][Nn][Aa][Nn][Aa]%s*[Cc][Aa][Tt]%s*[Hh][Uu][Bb]", SCRIPT_NAME },
			{ "[Bb][Aa][Nn][Aa][Nn][Aa]%s*[Hh][Uu][Bb]", SCRIPT_NAME },
			{ "[Nn][Oo][Uu][Ss][Ii][Gg][Ii]%s*[Hh][Uu][Bb]", SCRIPT_NAME },
			{ "[Kk][Aa][Ss][Uu][Mm][Ii]%s*[Hh][Uu][Bb]", SCRIPT_NAME },
			{ "[Kk][Aa][Ii][Ss][Uu][Mm][Ii]%s*[Hh][Uu][Bb]", SCRIPT_NAME },
			{ "[Kk][Aa][Ss][Uu][Mm][Ii]", "RealKid" },
			{ "[Kk][Aa][Ii][Ss][Uu][Mm][Ii]", "RealKid" },
			{ "[Nn][Oo][Uu][Ss][Ii][Gg][Ii]", "RealKid" },
			{ "[Bb][Aa][Nn][Aa][Nn][Aa]%s*[Cc][Aa][Tt]", SCRIPT_NAME },
		}
		local function renameText(value)
			local result = tostring(value or "")
			for _, rule in ipairs(RENAMES) do
				result = string.gsub(result, rule[1], rule[2])
			end
			return result
		end

		---------------------------------------------------------------- ham ve
		local function new(class, props)
			local obj = Instance.new(class)
			for key, value in pairs(props) do
				if key ~= "Parent" then
					obj[key] = value
				end
			end
			obj.Parent = props.Parent
			return obj
		end
		local function corner(obj, radius)
			new("UICorner", { CornerRadius = UDim.new(0, radius), Parent = obj })
		end
		local function stroke(obj, color, transparency)
			return new("UIStroke", {
				Color = color, Transparency = transparency,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = obj,
			})
		end
		local function frame(props)
			props.BorderSizePixel = 0
			if props.BackgroundColor3 == nil then
				props.BackgroundTransparency = 1
			end
			return new("Frame", props)
		end
		local function textDefaults(props)
			props.BorderSizePixel = 0
			props.BackgroundTransparency = props.BackgroundTransparency or 1
			props.Font = props.Font or Enum.Font.Gotham
			props.TextColor3 = props.TextColor3 or C.Text
			props.TextSize = props.TextSize or 13
			return props
		end
		local function label(props)
			props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
			return new("TextLabel", textDefaults(props))
		end
		local function button(props)
			props.AutoButtonColor = false
			props.Text = props.Text or ""
			return new("TextButton", textDefaults(props))
		end
		local function textbox(props)
			props.ClearTextOnFocus = false
			props.ClipsDescendants = true
			props.PlaceholderColor3 = C.Sub
			return new("TextBox", textDefaults(props))
		end
		local function icon(parent, id, size, position, color)
			return new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = "rbxassetid://" .. tostring(id),
				ImageColor3 = color or C.Text,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = position,
				Size = UDim2.fromOffset(size, size),
				Parent = parent,
			})
		end
		local function scroller(props)
			props.BackgroundTransparency = 1
			props.BorderSizePixel = 0
			props.CanvasSize = UDim2.new(0, 0, 0, 0)
			props.AutomaticCanvasSize = Enum.AutomaticSize.Y
			props.ScrollingDirection = Enum.ScrollingDirection.Y
			return new("ScrollingFrame", props)
		end
		local function list(parent, padding)
			return new("UIListLayout", {
				Padding = UDim.new(0, padding),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = parent,
			})
		end
		local function padding(parent, top, right, bottom, left)
			new("UIPadding", {
				PaddingTop = UDim.new(0, top), PaddingRight = UDim.new(0, right),
				PaddingBottom = UDim.new(0, bottom), PaddingLeft = UDim.new(0, left),
				Parent = parent,
			})
		end

		---------------------------------------------------------------- tien ich
		local function spawnCallback(callback, ...)
			if type(callback) ~= "function" then
				return
			end
			local args = table.pack(...)
			task.spawn(function()
				local ok, err = pcall(callback, table.unpack(args, 1, args.n))
				if not ok then
					warn("[RealKidHub] Callback loi: " .. tostring(err))
				end
			end)
		end
		local function normalizeOpts(arg)
			if type(arg) == "string" then
				return { Name = arg }
			end
			if type(arg) == "table" then
				return arg
			end
			return {}
		end
		local function optName(o, fallback)
			return o.Name or o.Text or o.Title or fallback
		end
		local function optDesc(o)
			local desc = o.Desc or o.Description
			if desc == "" then
				return nil
			end
			return desc
		end
		-- nhan ca 2 kieu goi control:Set(v, silent) va control.Set(v, silent)
		local function parseSelf(control, a, b, c)
			if a == control then
				return b, c
			end
			return a, b
		end
		local function toKey(value, fallback)
			if type(value) == "string" then
				local ok, key = pcall(function() return Enum.KeyCode[value] end)
				return ok and key or fallback
			end
			return value or fallback
		end
		local function isPress(input)
			return input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
		end

		local function loadLogo(image, fallback)
			task.spawn(function()
				pcall(function()
					elevateIdentity()
					local assetFn = getcustomasset or getsynasset or (syn and syn.getcustomasset)
					if not (assetFn and writefile) then
						return
					end
					local file = "realkid_toggle_logo.png"
					if not (isfile and isfile(file)) then
						local data = game:HttpGet(LOGO_URL)
						if type(data) ~= "string" or #data < 100 then
							return
						end
						writefile(file, data)
					end
					image.Image = assetFn(file)
					fallback.Text = ""
				end)
			end)
		end

		---------------------------------------------------------------- cua so
		function Library.CreateWindow(a, b)
			local opts = normalizeOpts(a == Library and b or a)
			elevateIdentity()

			pcall(function()
				local old = getgenv().__kasumiBananaWindow
				if old and old.Destroy then
					old:Destroy()
				end
			end)
			local holder = nil
			pcall(function() holder = gethui() end)
			holder = holder or CoreGui
			for _, name in ipairs({ GUI_NAME, "RealKidToggleGui", "Nousigi Hub GUI", "KasumiLogoButton" }) do
				pcall(function()
					local stale = holder:FindFirstChild(name) or CoreGui:FindFirstChild(name)
					if stale then
						stale:Destroy()
					end
				end)
			end

			local gui = new("ScreenGui", {
				Name = GUI_NAME, ResetOnSpawn = false, IgnoreGuiInset = true,
				DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			})
			if not pcall(function() gui.Parent = holder end) then
				gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
			end

			local window = {
				Name = SCRIPT_NAME,
				Tabs = {},
				Alive = true,
				Open = true,
				Busy = false,
				ThemeName = opts.Theme or "Ice",
				ToggleKey = opts.ToggleKey or Enum.KeyCode.LeftControl,
				Gui = gui,
			}

			local connections = {}
			local function connect(signal, fn)
				table.insert(connections, signal:Connect(fn))
			end

			local main = frame({
				Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(BASE_W, BASE_H), BackgroundColor3 = C.Window,
				BackgroundTransparency = WINDOW_TRANSPARENCY, Active = true, ClipsDescendants = true,
				ZIndex = 1, Parent = gui,
			})
			corner(main, 8)
			stroke(main, C.Accent, 0.65)
			local mainScale = new("UIScale", { Parent = main })

			-- thu nho vua man hinh dien thoai
			local camera = workspace.CurrentCamera
			local function fit()
				local vp = camera and camera.ViewportSize
				if vp and vp.X > 0 and vp.Y > 0 then
					mainScale.Scale = math.min(1, (vp.X - 16) / main.Size.X.Offset, (vp.Y - 16) / main.Size.Y.Offset)
				end
			end
			fit()
			if camera then
				connect(camera:GetPropertyChangedSignal("ViewportSize"), fit)
			end

			------------------------------------------------------------ keo tha
			local dragInput, dragMove, dragEnd = nil, nil, nil
			local function startDrag(input, onMove, onEnd)
				dragInput, dragMove, dragEnd = input, onMove, onEnd
			end
			connect(UserInputService.InputChanged, function(input)
				if not dragInput then
					return
				end
				if input == dragInput or (input.UserInputType == Enum.UserInputType.MouseMovement
					and dragInput.UserInputType == Enum.UserInputType.MouseButton1) then
					dragMove(input.Position)
				end
			end)
			connect(UserInputService.InputEnded, function(input)
				if dragInput and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
					local finish = dragEnd
					dragInput, dragMove, dragEnd = nil, nil, nil
					if finish then
						finish()
					end
				end
			end)
			local function draggable(handle, target, onTap)
				handle.InputBegan:Connect(function(input)
					if not isPress(input) then
						return
					end
					local from, origin, moved = input.Position, target.Position, false
					startDrag(input, function(position)
						local d = position - from
						if moved or d.Magnitude > 6 then
							moved = true
							target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
						end
					end, function()
						if onTap and not moved then
							onTap()
						end
					end)
				end)
			end

			------------------------------------------------------------ thanh tren
			local top = frame({ Name = "TopBar", Size = UDim2.new(1, 0, 0, 42), Active = true, Parent = main })
			draggable(top, main)
			label({
				Text = TITLE_TEXT, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Accent,
				Position = UDim2.fromOffset(17, 6), Size = UDim2.fromOffset(165, 17), Parent = top,
			})
			label({
				Text = SUBTITLE_TEXT, TextSize = 12, TextColor3 = C.Sub,
				Position = UDim2.fromOffset(17, 23), Size = UDim2.fromOffset(165, 14), Parent = top,
			})
			frame({
				Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = C.Accent, BackgroundTransparency = 0.75, Parent = main,
			})

			------------------------------------------------------------ cot trai
			local me = Players.LocalPlayer
			local userCard = frame({
				Position = UDim2.fromOffset(11, 49), Size = UDim2.fromOffset(161, 50),
				BackgroundColor3 = C.White, BackgroundTransparency = 0.94, Parent = main,
			})
			corner(userCard, 8)
			stroke(userCard, C.Border, 0.4)
			local avatar = new("ImageLabel", {
				Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(34, 34),
				BackgroundColor3 = C.Element, BorderSizePixel = 0,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(me.UserId) .. "&w=150&h=150",
				Parent = userCard,
			})
			corner(avatar, 17)
			label({
				Text = me.DisplayName, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(49, 9), Size = UDim2.fromOffset(106, 16), Parent = userCard,
			})
			label({
				Text = me.Name, TextSize = 11, TextColor3 = C.Sub, TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(49, 26), Size = UDim2.fromOffset(106, 14), Parent = userCard,
			})
			local tabList = scroller({
				Name = "TabList", Position = UDim2.fromOffset(11, 106), Size = UDim2.new(0, 161, 1, -114),
				ScrollBarThickness = 0, Parent = main,
			})
			list(tabList, 4)

			------------------------------------------------------------ noi dung
			local header = label({
				Font = Enum.Font.GothamBold, TextSize = 27,
				Position = UDim2.fromOffset(187, 54), Size = UDim2.new(1, -195, 0, 32), Parent = main,
			})
			local pages = frame({
				Name = "Pages", Position = UDim2.fromOffset(187, 92), Size = UDim2.new(1, -195, 1, -96), Parent = main,
			})
			local searchBox = textbox({
				Visible = false, Text = "", PlaceholderText = "Tìm kiếm...", ZIndex = 3,
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 56), Size = UDim2.fromOffset(180, 28),
				BackgroundColor3 = C.Popup, BackgroundTransparency = 0.05, Parent = main,
			})
			corner(searchBox, 6)
			stroke(searchBox, C.Accent, 0.5)

			local activeTab, userPicked = nil, false
			local function applySearch()
				if not activeTab then
					return
				end
				local query = string.lower(searchBox.Text)
				for _, item in ipairs(activeTab._cards) do
					local haystack = string.lower(item.title.Text .. " " .. (item.desc and item.desc.Text or ""))
					item.card.Visible = query == "" or string.find(haystack, query, 1, true) ~= nil
				end
			end
			searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)

			------------------------------------------------------------ danh sach chon
			local overlay = button({
				Name = "Overlay", Visible = false, Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = gui,
			})
			local popup = button({
				BackgroundColor3 = C.Popup, BackgroundTransparency = 0.03, ClipsDescendants = true, Parent = overlay,
			})
			corner(popup, 8)
			stroke(popup, C.Accent, 0.7)
			local popupScale = new("UIScale", { Parent = popup })
			local choices = scroller({
				Position = UDim2.fromOffset(6, 5), Size = UDim2.new(1, -12, 1, -10),
				ScrollBarThickness = 2, Parent = popup,
			})
			list(choices, 3)

			local openData = nil
			local function closePopup()
				overlay.Visible = false
				openData = nil
			end
			overlay.Activated:Connect(closePopup)

			local function renderChoices(data)
				for _, child in ipairs(choices:GetChildren()) do
					if child:IsA("TextButton") then
						child:Destroy()
					end
				end
				for index, option in ipairs(data.options()) do
					local selected = data.isSelected(option)
					local item = button({
						Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.White,
						BackgroundTransparency = selected and 0.92 or 1, LayoutOrder = index, Parent = choices,
					})
					corner(item, 6)
					local mark = frame({
						Position = UDim2.fromOffset(0, 9), Size = UDim2.fromOffset(4, 14),
						BackgroundColor3 = C.Accent, Visible = selected, Parent = item,
					})
					corner(mark, 2)
					label({
						Text = renameText(option), TextTruncate = Enum.TextTruncate.AtEnd,
						Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -15, 1, 0), Parent = item,
					})
					item.Activated:Connect(function()
						data.pick(option)
					end)
				end
			end

			local function openPopup(data, anchor)
				elevateIdentity()
				openData = data
				renderChoices(data)
				overlay.Visible = true
				local scale = mainScale.Scale
				local width, height = 170, math.max(1, math.min(#data.options(), 6)) * 35 + 7
				local at = anchor.AbsolutePosition - overlay.AbsolutePosition
				local x = at.X + anchor.AbsoluteSize.X - width * scale
				local y = math.max(8, math.min(at.Y, overlay.AbsoluteSize.Y - height * scale - 8))
				popupScale.Scale = scale
				popup.Position = UDim2.fromOffset(x, y)
				popup.Size = UDim2.fromOffset(width, height)
				choices.CanvasPosition = Vector2.new(0, 0)
			end

			------------------------------------------------------------ phim tat
			local binds, waitingBind = {}, nil
			connect(UserInputService.InputBegan, function(input, processed)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then
					return
				end
				if waitingBind then
					local bind = waitingBind
					waitingBind = nil
					bind.assign(input.KeyCode)
					return
				end
				if processed then
					return
				end
				for _, bind in ipairs(binds) do
					if bind.key() == input.KeyCode then
						bind.fire()
					end
				end
			end)

			------------------------------------------------------------ thong bao
			local toasts = frame({
				AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12),
				Size = UDim2.new(0, 260, 1, -24), ZIndex = 20, Parent = gui,
			})
			list(toasts, 8).VerticalAlignment = Enum.VerticalAlignment.Bottom

			local startTime, lastKey, lastTime, toastOrder = os.clock(), nil, 0, 0
			function window.Notify(x, y)
				local o = normalizeOpts(x == window and y or x)
				local title = renameText(o.Title or SCRIPT_NAME)
				local desc = renameText(o.Text or o.Content or o.Desc or "")
				local lowTitle, lowDesc = string.lower(title), string.lower(desc)
				local function has(text, part)
					return string.find(text, part, 1, true) ~= nil
				end
				-- bo qua thong bao "tai xong script" nhu ban cu
				if has(lowTitle, "tải xong") or has(lowTitle, "tai xong")
					or (has(lowTitle, "script") and has(lowTitle, "xong"))
					or has(lowDesc, "thank for used") or has(lowDesc, "thank you for using")
					or has(lowTitle, "script loaded") or has(lowDesc, "script loaded") then
					return
				end
				if not window.Alive or os.clock() - startTime < 12 then
					return
				end
				local key = title .. "|" .. desc
				if key == lastKey and os.clock() - lastTime < 2 then
					return
				end
				lastKey, lastTime = key, os.clock()
				elevateIdentity()
				toastOrder = toastOrder + 1
				local toast = frame({
					Size = UDim2.new(1, 0, 0, 54), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = C.Window, BackgroundTransparency = 0.08,
					LayoutOrder = toastOrder, Parent = toasts,
				})
				corner(toast, 8)
				stroke(toast, C.Accent, 0.5)
				list(toast, 4)
				padding(toast, 10, 12, 10, 12)
				label({
					Text = title, Font = Enum.Font.GothamBold, TextWrapped = true, LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, Parent = toast,
				})
				label({
					Text = desc, TextSize = 12, TextColor3 = C.Sub, TextWrapped = true, LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, Parent = toast,
				})
				task.delay(tonumber(o.Duration) or 5, function()
					toast:Destroy()
				end)
			end

			------------------------------------------------------------ nut dieu khien
			local dialog = button({
				Visible = false, Size = UDim2.fromScale(1, 1), ZIndex = 8,
				BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.5, Parent = main,
			})
			local panel = frame({
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(260, 108), BackgroundColor3 = C.Popup, Parent = dialog,
			})
			corner(panel, 8)
			label({
				Text = "Tắt giao diện RealKid?", Font = Enum.Font.GothamBold, TextSize = 15,
				TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 20), Parent = panel,
			})
			local function dialogButton(x, text, color, onClick)
				local item = button({
					Text = text, Position = UDim2.fromOffset(x, 60), Size = UDim2.fromOffset(110, 32),
					BackgroundColor3 = color, BackgroundTransparency = 0.2, Parent = panel,
				})
				corner(item, 6)
				item.Activated:Connect(onClick)
			end
			dialogButton(14, "Tắt", C.Accent, function() window:Destroy() end)
			dialogButton(136, "Huỷ", C.Element, function() dialog.Visible = false end)

			local function topButton(position, id, color, onClick)
				local item = button({
					AnchorPoint = Vector2.new(0.5, 0.5), Position = position,
					Size = UDim2.fromOffset(30, 30), Parent = top,
				})
				icon(item, id, 16, UDim2.fromScale(0.5, 0.5), color)
				item.Activated:Connect(onClick)
				return item
			end

			local selectTab
			local maximized = false
			topButton(UDim2.new(1, -22, 0, 21), ICON.close, C.Text, function()
				closePopup()
				dialog.Visible = true
			end)
			topButton(UDim2.new(1, -58, 0, 21), ICON.square, C.Text, function()
				maximized = not maximized
				main.Size = maximized and UDim2.fromOffset(720, 460) or UDim2.fromOffset(BASE_W, BASE_H)
				closePopup()
				fit()
			end)
			topButton(UDim2.new(1, -98, 0, 21), ICON.minus, C.Text, function()
				window:Toggle()
			end)
			topButton(UDim2.new(1, -137, 0, 21), ICON.settings, C.Accent, function()
				for _, wanted in ipairs({ "Settings", "UI Settings" }) do
					for _, tab in ipairs(window.Tabs) do
						if tab.Name == wanted then
							userPicked = true
							selectTab(tab)
							return
						end
					end
				end
			end)
			local searchButton = topButton(UDim2.fromOffset(201, 21), ICON.search, C.Text, function()
				searchBox.Visible = not searchBox.Visible
				if searchBox.Visible then
					pcall(function() searchBox:CaptureFocus() end)
				else
					searchBox.Text = ""
				end
			end)
			searchButton.BackgroundColor3 = C.White
			searchButton.BackgroundTransparency = 0.93
			corner(searchButton, 15)

			-- nut logo noi de an/hien menu, keo duoc
			local openButton = button({
				Name = "RealKidToggleButton", Text = "RK", Font = Enum.Font.GothamBold, TextSize = 15,
				AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(46, 46),
				BackgroundColor3 = rgb(30, 30, 46), BackgroundTransparency = 0.15, ZIndex = 5, Parent = gui,
			})
			corner(openButton, 10)
			stroke(openButton, rgb(100, 125, 165), 0.3)
			local logo = new("ImageLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -8, 1, -8), ScaleType = Enum.ScaleType.Fit, Parent = openButton,
			})
			corner(logo, 8)
			loadLogo(logo, openButton)
			draggable(openButton, openButton, function()
				window:Toggle()
			end)

			function window.Toggle()
				if not window.Alive then
					return
				end
				window.Open = not window.Open
				main.Visible = window.Open
				closePopup()
			end

			function window.Destroy()
				window.Alive = false
				window.Open = false
				for _, connection in ipairs(connections) do
					pcall(function() connection:Disconnect() end)
				end
				pcall(function() gui:Destroy() end)
			end

			------------------------------------------------------------ tab
			selectTab = function(tab)
				if activeTab == tab then
					return
				end
				closePopup()
				searchBox.Text = ""
				if activeTab then
					activeTab._page.Visible = false
					activeTab._button.BackgroundTransparency = 1
					activeTab._mark.Visible = false
				end
				activeTab = tab
				tab._page.Visible = true
				tab._button.BackgroundTransparency = 0.94
				tab._mark.Visible = true
				header.Text = tab._title
			end

			function window.AddTab(x, y)
				local tabOpts = normalizeOpts(x == window and y or x)
				local tabName = tabOpts.Name or tabOpts.Title or "Tab"
				elevateIdentity()

				local style = TAB_STYLE[tabName]
				local english = false
				pcall(function() english = getgenv().Flags.InterfaceLanguage == "English" end)
				local shown = tabName
				if style and VIET_TAB_NAMES and not english then
					shown = style[1]
				end
				shown = renameText(shown)

				local tab = { Name = tabName, Index = #window.Tabs + 1, _cards = {}, _title = shown }
				local tabButton = button({
					Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.White,
					LayoutOrder = style and style[3] or (100 + tab.Index), Parent = tabList,
				})
				corner(tabButton, 6)
				local mark = frame({
					Position = UDim2.fromOffset(2, 9), Size = UDim2.fromOffset(4, 16),
					BackgroundColor3 = C.Accent, Visible = false, Parent = tabButton,
				})
				corner(mark, 2)
				local iconId = (style and style[2]) or string.match(tostring(tabOpts.Icon), "%d+") or ICON.home
				icon(tabButton, iconId, 16, UDim2.fromOffset(17, 17), C.Text)
				label({
					Text = shown, TextTruncate = Enum.TextTruncate.AtEnd,
					Position = UDim2.fromOffset(31, 0), Size = UDim2.new(1, -33, 1, 0), Parent = tabButton,
				})
				local page = scroller({
					Visible = false, Size = UDim2.fromScale(1, 1), ScrollBarThickness = 3,
					ScrollBarImageColor3 = C.Element, Parent = pages,
				})
				list(page, 6)
				padding(page, 0, 8, 8, 0)
				tab._page, tab._button, tab._mark = page, tabButton, mark
				tabButton.Activated:Connect(function()
					userPicked = true
					selectTab(tab)
				end)

				local sectionCount = 0
				local function newSection(title)
					sectionCount = sectionCount + 1
					local box = frame({
						Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
						LayoutOrder = sectionCount, Parent = page,
					})
					list(box, 5)
					if title then
						label({
							Text = renameText(title), Font = Enum.Font.GothamBold, TextSize = 17,
							Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 0, Parent = box,
						})
					end
					return { box = box, count = 0 }
				end

				local function makeElements(getSection)
					local elements = {}

					local function makeCard(title, desc, controlWidth, clickable, descName)
						elevateIdentity()
						local section = getSection()
						section.count = section.count + 1
						local props = {
							Size = UDim2.new(1, 0, 0, 54), AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundColor3 = C.Element, BackgroundTransparency = 0.9,
							LayoutOrder = section.count, Parent = section.box,
						}
						local card = clickable and button(props) or frame(props)
						corner(card, 6)
						stroke(card, C.Border, 0.5)
						local column = frame({
							Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -(controlWidth + 26), 0, 54),
							AutomaticSize = Enum.AutomaticSize.Y, Parent = card,
						})
						list(column, 2).VerticalAlignment = Enum.VerticalAlignment.Center
						padding(column, 9, 0, 9, 0)
						local titleLabel = label({
							Name = "Title", Text = renameText(title), Font = Enum.Font.GothamMedium,
							Visible = tostring(title) ~= "", TextWrapped = true, LayoutOrder = 1,
							Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, Parent = column,
						})
						local descLabel = nil
						if desc then
							descLabel = label({
								Name = descName or "Description", Text = renameText(desc), TextSize = 12,
								TextColor3 = C.Sub, TextWrapped = true, LayoutOrder = 2,
								Size = UDim2.new(1, 0, 0, 13), AutomaticSize = Enum.AutomaticSize.Y, Parent = column,
							})
						end
						table.insert(tab._cards, { card = card, title = titleLabel, desc = descLabel })
						return card, titleLabel, descLabel
					end

					local function register(o, control)
						if o.Flag then
							Library.Controls[o.Flag] = control
						end
						return control
					end

					function elements.AddParagraph(_, arg)
						local o = normalizeOpts(arg)
						local content = tostring(o.Text or o.Content or "")
						local _, _, body = makeCard(o.Title or o.Name or "", content, 0, false, "Body")
						local instance = Instance.new("Frame")
						instance.Name = "KasumiParagraph"
						instance:SetAttribute("KasumiParagraphText", content)
						local paragraph = { Instance = instance }
						local shownText = content
						function paragraph.Set(x, y)
							local value = tostring((parseSelf(paragraph, x, y)) or "")
							if value == shownText then
								return
							end
							shownText = value
							body.Text = renameText(value)
						end
						function paragraph.Get()
							return shownText
						end
						return paragraph
					end

					function elements.Label(_, arg)
						local value = tostring(optName(normalizeOpts(arg), ""))
						local _, titleLabel = makeCard(value, nil, 0, false)
						local control = {}
						function control.Set(x, y)
							value = tostring((parseSelf(control, x, y)) or "")
							titleLabel.Text = renameText(value)
							titleLabel.Visible = value ~= ""
						end
						function control.Get()
							return value
						end
						return control
					end

					function elements.Button(_, arg)
						local o = normalizeOpts(arg)
						local card, titleLabel = makeCard(optName(o, "Button"), optDesc(o), 18, true)
						icon(card, ICON.right, 16, UDim2.new(1, -18, 0, 27), C.Text)
						local control = {}
						function control.Fire()
							spawnCallback(o.Callback)
						end
						function control.SetText(x, y)
							titleLabel.Text = renameText((parseSelf(control, x, y)))
						end
						card.Activated:Connect(function()
							control.Fire()
						end)
						return control
					end

					function elements.Toggle(_, arg)
						local o = normalizeOpts(arg)
						local control = { Value = o.Default == true }
						local card = makeCard(optName(o, "Toggle"), optDesc(o), 36, true)
						local pill = frame({
							AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 27),
							Size = UDim2.fromOffset(36, 18), BackgroundColor3 = C.Accent, Parent = card,
						})
						corner(pill, 9)
						local pillStroke = stroke(pill, C.Element, 0.3)
						local knob = frame({
							AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(14, 14),
							BackgroundColor3 = C.Element, Parent = pill,
						})
						corner(knob, 7)
						local function paint()
							local on = control.Value
							pill.BackgroundTransparency = on and 0 or 1
							pillStroke.Color = on and C.Accent or C.Element
							knob.Position = UDim2.new(0, on and 20 or 2, 0.5, 0)
							knob.BackgroundColor3 = on and C.White or C.Element
						end
						paint()
						card.Activated:Connect(function()
							control.Value = not control.Value
							paint()
							spawnCallback(o.Callback, control.Value)
						end)
						function control.Set(x, y, z)
							local value, silent = parseSelf(control, x, y, z)
							control.Value = value == true
							paint()
							if not silent then
								spawnCallback(o.Callback, control.Value)
							end
						end
						function control.Get()
							return control.Value
						end
						return register(o, control)
					end

					function elements.Dropdown(_, arg)
						local o = normalizeOpts(arg)
						local options = o.Options or o.Values or {}
						local multi = o.MultiSelect == true
						local value = o.Default
						local selected = {}
						local control = {}

						local function setSelectedFrom(input)
							selected = {}
							if type(input) == "table" then
								for k, v in pairs(input) do
									if type(k) == "number" and type(v) ~= "boolean" then
										selected[v] = true
									elseif v == true then
										selected[k] = true
									end
								end
							elseif input ~= nil and input ~= "" then
								selected[input] = true
							end
						end
						local function selectedArray()
							local result, listed = {}, {}
							for _, option in ipairs(options) do
								if selected[option] then
									table.insert(result, option)
									listed[option] = true
								end
							end
							for option in pairs(selected) do
								if not listed[option] then
									table.insert(result, option)
								end
							end
							return result
						end
						if multi then
							setSelectedFrom(o.Default)
							control.Value = selectedArray()
						else
							control.Value = value
						end

						local card = makeCard(optName(o, "Dropdown"), optDesc(o), 150, true)
						local box = frame({
							AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 27),
							Size = UDim2.fromOffset(150, 28), BackgroundColor3 = rgb(170, 160, 200),
							BackgroundTransparency = 0.9, Parent = card,
						})
						corner(box, 5)
						stroke(box, C.Border, 0.3)
						local current = label({
							TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
							Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -28, 1, 0), Parent = box,
						})
						icon(box, ICON.down, 14, UDim2.new(1, -12, 0.5, 0), C.Sub)

						local function paint()
							local text = ""
							if multi then
								local names = {}
								for _, option in ipairs(selectedArray()) do
									table.insert(names, tostring(option))
								end
								text = table.concat(names, ", ")
							elseif value ~= nil then
								text = tostring(value)
							end
							current.Text = text ~= "" and renameText(text) or "..."
						end
						paint()

						local data = {
							options = function()
								return options
							end,
							isSelected = function(option)
								if multi then
									return selected[option] == true
								end
								return option == value
							end,
						}
						function data.pick(option)
							if multi then
								selected[option] = (not selected[option]) or nil
								control.Value = selectedArray()
								paint()
								renderChoices(data)
								spawnCallback(o.Callback, control.Value)
								return
							end
							closePopup()
							if option == value then
								return
							end
							value = option
							control.Value = option
							paint()
							spawnCallback(o.Callback, option)
						end
						card.Activated:Connect(function()
							openPopup(data, box)
						end)

						function control.Set(x, y, z)
							local new_, silent = parseSelf(control, x, y, z)
							if multi then
								setSelectedFrom(new_)
								control.Value = selectedArray()
							else
								value = new_
								control.Value = new_
							end
							paint()
							if not silent then
								spawnCallback(o.Callback, control.Value)
							end
						end
						function control.Get()
							if multi then
								return selectedArray()
							end
							return value
						end
						function control.Refresh(x, y)
							local items = parseSelf(control, x, y)
							options = type(items) == "table" and items or {}
							if openData == data then
								renderChoices(data)
							end
							paint()
						end
						return register(o, control)
					end

					function elements.Slider(_, arg)
						local o = normalizeOpts(arg)
						local min = tonumber(o.Min) or 0
						local max = math.max(tonumber(o.Max) or 100, min)
						local step = tonumber(o.Increment or o.Increase or o.Rounding) or 1
						if step <= 0 then
							step = 1
						end
						local function snap(v, fallback)
							v = tonumber(v)
							if not v then
								return fallback
							end
							v = min + math.floor((v - min) / step + 0.5) * step
							v = math.floor(v * 10000 + 0.5) / 10000
							return math.clamp(v, min, max)
						end
						local control = { Value = snap(o.Default, min) }
						local card = makeCard(optName(o, "Slider"), optDesc(o), 155, false)
						local number = label({
							AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -118, 0, 27),
							Size = UDim2.fromOffset(46, 16), TextSize = 12, TextColor3 = C.Sub,
							TextXAlignment = Enum.TextXAlignment.Right, Parent = card,
						})
						local hit = button({
							AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0, 27),
							Size = UDim2.fromOffset(100, 26), Parent = card,
						})
						local rail = frame({
							AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
							Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = C.Element,
							BackgroundTransparency = 0.4, Parent = hit,
						})
						corner(rail, 2)
						local fill = frame({ Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Accent, Parent = rail })
						corner(fill, 2)
						local knob = frame({
							AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12),
							BackgroundColor3 = C.Accent, Parent = rail,
						})
						corner(knob, 6)
						local function paint()
							local rel = max > min and (control.Value - min) / (max - min) or 0
							fill.Size = UDim2.fromScale(rel, 1)
							knob.Position = UDim2.fromScale(rel, 0.5)
							number.Text = tostring(control.Value)
						end
						paint()
						local function fromX(px)
							local width = rail.AbsoluteSize.X
							if width <= 0 then
								return
							end
							local rel = math.clamp((px - rail.AbsolutePosition.X) / width, 0, 1)
							local v = snap(min + rel * (max - min), control.Value)
							if v ~= control.Value then
								control.Value = v
								paint()
								spawnCallback(o.Callback, v)
							end
						end
						hit.InputBegan:Connect(function(input)
							if not isPress(input) then
								return
							end
							page.ScrollingEnabled = false
							fromX(input.Position.X)
							startDrag(input, function(position)
								fromX(position.X)
							end, function()
								page.ScrollingEnabled = true
							end)
						end)
						function control.Set(x, y, z)
							local value, silent = parseSelf(control, x, y, z)
							value = snap(value, control.Value)
							local changed = value ~= control.Value
							control.Value = value
							paint()
							if changed and not silent then
								spawnCallback(o.Callback, value)
							end
						end
						function control.Get()
							return control.Value
						end
						return register(o, control)
					end

					function elements.Textbox(_, arg)
						local o = normalizeOpts(arg)
						local control = { Value = tostring(o.Default or "") }
						local card = makeCard(optName(o, "Textbox"), optDesc(o), 150, false)
						local input = textbox({
							AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 27),
							Size = UDim2.fromOffset(150, 28), TextSize = 12, Text = control.Value,
							PlaceholderText = tostring(o.Placeholder or "Nhập..."),
							BackgroundColor3 = C.Element, BackgroundTransparency = 0.85, Parent = card,
						})
						corner(input, 5)
						stroke(input, C.Border, 0.3)
						input.FocusLost:Connect(function()
							if input.Text == control.Value then
								return
							end
							control.Value = input.Text
							spawnCallback(o.Callback, control.Value)
						end)
						function control.Set(x, y)
							control.Value = tostring((parseSelf(control, x, y)) or "")
							input.Text = control.Value
						end
						function control.Get()
							return control.Value
						end
						return register(o, control)
					end

					function elements.Keybind(_, arg)
						local o = normalizeOpts(arg)
						local control = { Value = toKey(o.Default, Enum.KeyCode.E) }
						local card = makeCard(optName(o, "Keybind"), optDesc(o), 90, true)
						local box = button({
							AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 27),
							Size = UDim2.fromOffset(90, 26), TextSize = 12,
							BackgroundColor3 = C.Element, BackgroundTransparency = 0.8, Parent = card,
						})
						corner(box, 5)
						local function paint()
							box.Text = control.Value.Name
						end
						paint()
						local bind = {
							key = function()
								return control.Value
							end,
							fire = function()
								spawnCallback(o.Callback, control.Value)
							end,
							assign = function(key)
								control.Value = key
								paint()
							end,
						}
						table.insert(binds, bind)
						local function listen()
							waitingBind = bind
							box.Text = "..."
						end
						box.Activated:Connect(listen)
						card.Activated:Connect(listen)
						function control.Set(x, y)
							control.Value = toKey((parseSelf(control, x, y)), control.Value)
							paint()
						end
						function control.Get()
							return control.Value
						end
						return register(o, control)
					end

					function elements.ColorPicker(_, arg)
						local o = normalizeOpts(arg)
						local control = { Value = o.Default or Color3.new(1, 1, 1) }
						makeCard(optName(o, "Color"), nil, 0, false)
						function control.Set(x, y)
							control.Value = (parseSelf(control, x, y))
						end
						function control.Get()
							return control.Value
						end
						return control
					end

					return elements
				end

				local function currentSection()
					if not tab._section then
						tab._section = newSection(nil)
					end
					return tab._section
				end
				for name, method in pairs(makeElements(currentSection)) do
					tab[name] = method
				end

				function tab.Section(_, arg)
					local o = normalizeOpts(arg)
					elevateIdentity()
					local title = o.Name or o.Title or "Section"
					local section = newSection(title)
					tab._section = section
					local proxy = makeElements(function()
						return section
					end)
					proxy.Name = title
					proxy.Section = tab.Section
					return proxy
				end

				table.insert(window.Tabs, tab)
				-- mo san tab "Chinh" nhu trong anh
				if not activeTab or (tabName == "Farm" and not userPicked) then
					selectTab(tab)
				end
				return tab
			end

			function window.AddSettingsTab(x, y)
				local o = normalizeOpts(x == window and y or x)
				local settingsName = o.Name or "UI Settings"
				window.EffectsHint = settingsName .. " > Interface"
				local tab = window:AddTab({ Name = settingsName, Icon = o.Icon })
				local interface = tab:Section("Interface")
				interface:AddParagraph({
					Title = "RealKid Hub",
					Text = "Bấm nút logo hoặc phím LeftControl để ẩn/hiện menu.",
				})
				interface:Keybind({
					Name = "Toggle GUI",
					Default = window.ToggleKey,
					Callback = function()
						window:Toggle()
					end,
				})
				tab:Section("Menu"):Button({
					Name = "Unload UI",
					Desc = "Tắt giao diện",
					Callback = function()
						window:Destroy()
					end,
				})
				return tab
			end

			window.SetTheme = function() end
			window.SetOpacity = function() end
			window.SetEffect = function() end
			window.SetEffectOption = function() end

			table.insert(Library.Windows, window)
			pcall(function()
				getgenv().__kasumiBananaWindow = window
				getgenv().__kasumiHub = window
			end)
			return window
		end

		return Library
	end,
