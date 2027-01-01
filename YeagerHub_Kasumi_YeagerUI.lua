--[[
    Yeager Hub [ V2 ] - Blox Fruit
    Ban dung lai giao dien theo anh mau:
    - Nen den tim trong suot
    - Tieu de tim o goc trai tren
    - The profile trong sidebar
    - Tab tieng Viet co icon, tab dang chon co vien tim ben trai
    - Trang Chinh / He Thong Cay
    - Dropdown tim mo san: Farm Level, Farm Bone, Farm Katakuri, Farm Tyrant
    - Nut vuong den vien trang o ngoai de an/hien

    Giao dien Yeager theo anh mau.
    Chuc nang Kasumi viet lai va ghep vao cac tab.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Library = {}
Library.Flags = {}

local Theme = {
    Main = Color3.fromRGB(18, 17, 28),
    Sidebar = Color3.fromRGB(18, 17, 28),
    Element = Color3.fromRGB(38, 36, 54),
    ElementHover = Color3.fromRGB(50, 46, 70),
    Profile = Color3.fromRGB(52, 52, 68),
    Dropdown = Color3.fromRGB(58, 40, 86),
    DropdownSelected = Color3.fromRGB(82, 56, 118),
    Stroke = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(248, 248, 252),
    SubText = Color3.fromRGB(172, 170, 188),
    Off = Color3.fromRGB(70, 68, 86),
    Accent = Color3.fromRGB(168, 85, 247),
    AccentDark = Color3.fromRGB(124, 58, 237),
    Font = Enum.Font.Gotham,
    FontMedium = Enum.Font.GothamMedium,
    FontBold = Enum.Font.GothamBold,
}

local function clamp(value, minValue, maxValue)
    if value < minValue then return minValue end
    if value > maxValue then return maxValue end
    return value
end

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        if property ~= "Parent" then
            object[property] = value
        end
    end
    object.Parent = parent
    return object
end

local function addCorner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
    }, parent)
end

local function addStroke(parent, transparency, thickness, color)
    return create("UIStroke", {
        Color = color or Theme.Stroke,
        Transparency = transparency or 0.9,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function addPadding(parent, left, right, top, bottom)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

local function tween(object, duration, properties)
    local info = TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local played = TweenService:Create(object, info, properties)
    played:Play()
    return played
end

local function makeDraggable(frame, handle, onClick)
    local dragging = false
    local moved = false
    local dragStart = nil
    local startPosition = nil

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPosition = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if onClick and not moved then
                        onClick()
                    end
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local delta = input.Position - dragStart
        if delta.Magnitude > 6 then
            moved = true
        end

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end)
end

function Library:CreateWindow(config)
    config = config or {}
    local windowName = config.Name or "Yeager Hub [ V2 ]"
    local subtitle = config.Subtitle or "Blox Fruit"

    local oldGui = PlayerGui:FindFirstChild("YeagerHubV2UI")
    if oldGui then
        oldGui:Destroy()
    end

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1000, 520)
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    if viewport.X < 760 then
        isMobile = true
    end

    -- Trong anh hub chiem gan het chieu cao man hinh
    local width = isMobile and clamp(viewport.X * 0.88, 430, 700) or 700
    local height = isMobile and clamp(viewport.Y * 0.94, 300, 475) or 475
    local sidebarWidth = isMobile and 158 or 178
    local topbarHeight = 58

    local gui = create("ScreenGui", {
        Name = "YeagerHubV2UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 20,
    }, PlayerGui)

    local transparentFrames = {}
    local function registerTransparency(frame, offset)
        table.insert(transparentFrames, { Frame = frame, Offset = offset or 0 })
    end

    local main = create("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.54, 0, 0.5, 0),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = Theme.Main,
        BackgroundTransparency = 0.28,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 10,
    }, gui)
    addCorner(main, 10)
    addStroke(main, 0.9, 1)
    registerTransparency(main, 0)

    local mainScale = create("UIScale", { Scale = 0.98 }, main)
    tween(mainScale, 0.2, { Scale = 1 })

    local topbar = create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, topbarHeight),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, main)

    create("TextLabel", {
        Name = "Title",
        Position = UDim2.fromOffset(18, 7),
        Size = UDim2.fromOffset(168, 24),
        BackgroundTransparency = 1,
        Text = windowName,
        TextColor3 = Theme.Accent,
        Font = Theme.FontBold,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 12,
    }, topbar)

    create("TextLabel", {
        Name = "Subtitle",
        Position = UDim2.fromOffset(18, 31),
        Size = UDim2.fromOffset(150, 17),
        BackgroundTransparency = 1,
        Text = subtitle,
        TextColor3 = Theme.SubText,
        Font = Theme.Font,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 12,
    }, topbar)

    local searchButton = create("TextButton", {
        Name = "SearchButton",
        Position = UDim2.fromOffset(190, 12),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Text = "⌕",
        TextColor3 = Theme.Text,
        Font = Theme.FontBold,
        TextSize = 20,
        AutoButtonColor = false,
        ZIndex = 13,
    }, topbar)
    addCorner(searchButton, 17)

    local searchBox = create("TextBox", {
        Name = "Search",
        Position = UDim2.fromOffset(190, 52),
        Size = UDim2.fromOffset(190, 32),
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        PlaceholderText = "Tìm chức năng...",
        PlaceholderColor3 = Theme.SubText,
        Text = "",
        TextColor3 = Theme.Text,
        Font = Theme.Font,
        TextSize = 12,
        ClearTextOnFocus = false,
        Visible = false,
        ZIndex = 60,
    }, main)
    addCorner(searchBox, 8)
    addStroke(searchBox, 0.85, 1)
    addPadding(searchBox, 10, 10, 0, 0)

    local function makeWindowButton(name, text, offsetX, textSize, color)
        return create("TextButton", {
            Name = name,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, offsetX, 0, 10),
            Size = UDim2.fromOffset(30, 30),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = text,
            TextColor3 = color or Theme.Text,
            Font = Theme.Font,
            TextSize = textSize or 15,
            AutoButtonColor = false,
            ZIndex = 13,
        }, topbar)
    end

    makeWindowButton("AccentIcon", "◆", -116, 13, Theme.Accent)
    local minimizeButton = makeWindowButton("Minimize", "—", -84, 15)
    local maximizeButton = makeWindowButton("Maximize", "□", -52, 15)
    local closeButton = makeWindowButton("Close", "×", -18, 19)

    makeDraggable(main, topbar)

    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, topbarHeight),
        Size = UDim2.new(0, sidebarWidth, 1, -topbarHeight),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, main)

    local profileCard = create("Frame", {
        Name = "ProfileCard",
        Position = UDim2.fromOffset(10, 2),
        Size = UDim2.new(1, -20, 0, 58),
        BackgroundColor3 = Theme.Profile,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 12,
    }, sidebar)
    addCorner(profileCard, 9)
    registerTransparency(profileCard, 0.07)

    local avatar = create("ImageLabel", {
        Name = "Avatar",
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.fromOffset(40, 40),
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Image = "",
        ZIndex = 13,
    }, profileCard)
    addCorner(avatar, 20)

    task.spawn(function()
        local ok, content = pcall(function()
            return Players:GetUserThumbnailAsync(
                LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)
        if ok and avatar.Parent then
            avatar.Image = content
        end
    end)

    create("TextLabel", {
        Position = UDim2.fromOffset(58, 9),
        Size = UDim2.new(1, -66, 0, 20),
        BackgroundTransparency = 1,
        Text = LocalPlayer.Name,
        TextColor3 = Theme.Text,
        Font = Theme.FontBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 13,
    }, profileCard)

    create("TextLabel", {
        Position = UDim2.fromOffset(58, 30),
        Size = UDim2.new(1, -66, 0, 17),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        TextColor3 = Theme.SubText,
        Font = Theme.Font,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 13,
    }, profileCard)

    local tabList = create("ScrollingFrame", {
        Name = "TabList",
        Position = UDim2.fromOffset(0, 70),
        Size = UDim2.new(1, 0, 1, -70),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
        ZIndex = 11,
    }, sidebar)
    addPadding(tabList, 10, 10, 4, 10)
    create("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabList)

    local contentHolder = create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(sidebarWidth, topbarHeight),
        Size = UDim2.new(1, -sidebarWidth, 1, -topbarHeight),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, main)

    -- FLOATING BUTTON: vuong den vien trang nhu ben trai anh mau
    local floatingButton = create("TextButton", {
        Name = "FloatingButton",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 42, 0.5, 0),
        Size = UDim2.fromOffset(48, 48),
        BackgroundColor3 = Color3.fromRGB(8, 8, 12),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Text = "Y",
        TextColor3 = Theme.Accent,
        Font = Theme.FontBold,
        TextSize = 20,
        AutoButtonColor = false,
        ZIndex = 50,
    }, gui)
    addCorner(floatingButton, 10)
    addStroke(floatingButton, 0.2, 1.5)

    local notifyHolder = create("Frame", {
        Name = "NotifyHolder",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14),
        Size = UDim2.fromOffset(300, 220),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 100,
    }, gui)
    create("UIListLayout", {
        Padding = UDim.new(0, 6),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, notifyHolder)

    local Window = {
        Gui = gui,
        Main = main,
        FloatingButton = floatingButton,
        Tabs = {},
        CurrentTab = nil,
        _closeDropdown = nil,
    }

    local notifyOrder = 0
    function Window:Notify(options)
        options = options or {}
        notifyOrder = notifyOrder + 1

        local box = create("Frame", {
            LayoutOrder = notifyOrder,
            Size = UDim2.fromOffset(280, 56),
            BackgroundColor3 = Theme.Main,
            BackgroundTransparency = 0.16,
            BorderSizePixel = 0,
            ZIndex = 100,
        }, notifyHolder)
        addCorner(box, 9)
        addStroke(box, 0.45, 1, Theme.Accent)

        local title = create("TextLabel", {
            Position = UDim2.fromOffset(14, 7),
            Size = UDim2.new(1, -24, 0, 20),
            BackgroundTransparency = 1,
            Text = options.Title or "Thông báo",
            TextColor3 = Theme.Text,
            Font = Theme.FontBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 101,
        }, box)

        local body = create("TextLabel", {
            Position = UDim2.fromOffset(14, 29),
            Size = UDim2.new(1, -24, 0, 18),
            BackgroundTransparency = 1,
            Text = options.Text or "",
            TextColor3 = Theme.SubText,
            Font = Theme.Font,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 101,
        }, box)

        task.delay(options.Duration or 3, function()
            if not box.Parent then return end
            tween(box, 0.25, { BackgroundTransparency = 1 })
            tween(title, 0.25, { TextTransparency = 1 })
            tween(body, 0.25, { TextTransparency = 1 })
            task.wait(0.28)
            box:Destroy()
        end)
    end

    function Window:SetTransparency(value)
        value = clamp(value, 0, 0.6)
        for _, item in ipairs(transparentFrames) do
            if item.Frame.Parent then
                item.Frame.BackgroundTransparency = clamp(value + item.Offset, 0, 0.82)
            end
        end
    end

    function Window:ToggleUI(forceState)
        if forceState ~= nil then
            main.Visible = forceState
        else
            main.Visible = not main.Visible
        end
        if main.Visible then
            mainScale.Scale = 0.98
            tween(mainScale, 0.18, { Scale = 1 })
        end
    end

    function Window:Destroy()
        gui:Destroy()
    end

    makeDraggable(floatingButton, floatingButton, function()
        Window:ToggleUI()
    end)

    minimizeButton.MouseButton1Click:Connect(function()
        Window:ToggleUI(false)
    end)

    closeButton.MouseButton1Click:Connect(function()
        Window:Destroy()
    end)

    local maximized = false
    local normalSize = main.Size
    maximizeButton.MouseButton1Click:Connect(function()
        maximized = not maximized
        if maximized then
            normalSize = main.Size
            tween(main, 0.2, {
                Size = UDim2.fromOffset(viewport.X * 0.96, viewport.Y * 0.96),
                Position = UDim2.new(0.5, 0, 0.5, 0),
            })
        else
            tween(main, 0.2, { Size = normalSize })
        end
    end)

    searchButton.MouseButton1Click:Connect(function()
        searchBox.Visible = not searchBox.Visible
        if searchBox.Visible then
            searchBox:CaptureFocus()
        else
            searchBox.Text = ""
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            Window:ToggleUI()
        end
    end)

    local function applySearch()
        local keyword = string.lower(searchBox.Text or "")
        local tab = Window.CurrentTab
        if not tab then return end

        for _, control in ipairs(tab.Controls) do
            if keyword == "" then
                control.Frame.Visible = true
            elseif control.IsSection then
                control.Frame.Visible = false
            else
                control.Frame.Visible = string.find(string.lower(control.Name), keyword, 1, true) ~= nil
            end
        end
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)

    local tabOrder = 0

    function Window:AddTab(tabName, icon)
        tabOrder = tabOrder + 1
        local currentOrder = tabOrder

        local tabButton = create("TextButton", {
            Name = tabName,
            LayoutOrder = currentOrder,
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = Theme.Element,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 12,
        }, tabList)
        addCorner(tabButton, 8)

        local indicator = create("Frame", {
            Name = "Indicator",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, -7, 0.5, 0),
            Size = UDim2.fromOffset(3, 22),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 13,
        }, tabButton)
        addCorner(indicator, 2)

        local iconLabel = create("TextLabel", {
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.fromOffset(26, 38),
            BackgroundTransparency = 1,
            Text = icon or "○",
            TextColor3 = Theme.Text,
            Font = Theme.Font,
            TextSize = 16,
            ZIndex = 13,
        }, tabButton)

        local tabLabel = create("TextLabel", {
            Position = UDim2.fromOffset(40, 0),
            Size = UDim2.new(1, -46, 1, 0),
            BackgroundTransparency = 1,
            Text = tabName,
            TextColor3 = Theme.Text,
            Font = Theme.FontMedium,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
        }, tabButton)

        local page = create("ScrollingFrame", {
            Name = tabName .. "Page",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 0,
            Visible = false,
            ZIndex = 11,
        }, contentHolder)
        addPadding(page, 12, 14, 4, 14)
        create("UIListLayout", {
            Padding = UDim.new(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, page)

        local Tab = {
            Name = tabName,
            Button = tabButton,
            Page = page,
            Controls = {},
            Order = 0,
        }

        local function nextOrder()
            Tab.Order = Tab.Order + 1
            return Tab.Order
        end

        local function registerControl(name, frame, isSection)
            table.insert(Tab.Controls, {
                Name = name,
                Frame = frame,
                IsSection = isSection or false,
            })
        end

        -- Tieu de trang lon nhu chu "Chinh" trong anh
        local pageTitleFrame = create("Frame", {
            LayoutOrder = nextOrder(),
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 12,
        }, page)
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = tabName,
            TextColor3 = Theme.Text,
            Font = Theme.FontBold,
            TextSize = 27,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 13,
        }, pageTitleFrame)
        registerControl(tabName, pageTitleFrame, true)

        local function makeElement(height)
            local frame = create("Frame", {
                LayoutOrder = nextOrder(),
                Size = UDim2.new(1, 0, 0, height or 58),
                BackgroundColor3 = Theme.Element,
                BackgroundTransparency = 0.48,
                BorderSizePixel = 0,
                ZIndex = 12,
            }, page)
            addCorner(frame, 8)
            registerTransparency(frame, 0.2)
            return frame
        end

        local function makeTitleDesc(parent, name, description, widthOffset)
            create("TextLabel", {
                Position = UDim2.fromOffset(14, description and 9 or 0),
                Size = UDim2.new(1, -(widthOffset or 80), 0, description and 21 or 58),
                BackgroundTransparency = 1,
                Text = name,
                TextColor3 = Theme.Text,
                Font = Theme.FontMedium,
                TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = description and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 13,
            }, parent)

            if description then
                create("TextLabel", {
                    Position = UDim2.fromOffset(14, 31),
                    Size = UDim2.new(1, -(widthOffset or 80), 0, 18),
                    BackgroundTransparency = 1,
                    Text = description,
                    TextColor3 = Theme.SubText,
                    Font = Theme.Font,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 13,
                }, parent)
            end
        end

        function Tab:AddSection(text)
            local frame = create("Frame", {
                LayoutOrder = nextOrder(),
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 12,
            }, page)

            create("TextLabel", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 0, 1, -2),
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Theme.Text,
                Font = Theme.FontBold,
                TextSize = 19,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 13,
            }, frame)

            registerControl(text, frame, true)
            return frame
        end

        function Tab:AddLabel(options)
            if type(options) == "string" then
                options = { Name = options }
            end
            options = options or {}
            local frame = makeElement(58)
            makeTitleDesc(frame, options.Name or "Label", options.Description, 28)
            registerControl(options.Name or "Label", frame)
            return frame
        end

        function Tab:AddToggle(options)
            options = options or {}
            local name = options.Name or "Toggle"
            local state = options.Default or false
            local callback = options.Callback or function() end

            local frame = makeElement(58)
            makeTitleDesc(frame, name, options.Description, 78)

            local switch = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset(44, 22),
                BackgroundColor3 = state and Theme.Accent or Theme.Off,
                BackgroundTransparency = 0.08,
                BorderSizePixel = 0,
                ZIndex = 13,
            }, frame)
            addCorner(switch, 11)

            local knob = create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, state and 24 or 2, 0.5, 0),
                Size = UDim2.fromOffset(18, 18),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 14,
            }, switch)
            addCorner(knob, 9)

            local clickArea = create("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 15,
            }, frame)

            local Toggle = {}
            function Toggle:Set(value, fireCallback)
                state = value and true or false
                Library.Flags[name] = state
                tween(switch, 0.15, {
                    BackgroundColor3 = state and Theme.Accent or Theme.Off,
                })
                tween(knob, 0.15, {
                    Position = UDim2.new(0, state and 24 or 2, 0.5, 0),
                })
                if fireCallback ~= false then
                    task.spawn(function()
                        pcall(callback, state)
                    end)
                end
            end

            function Toggle:Get()
                return state
            end

            clickArea.MouseButton1Click:Connect(function()
                Toggle:Set(not state)
            end)

            Library.Flags[name] = state
            registerControl(name, frame)
            return Toggle
        end

        function Tab:AddButton(options)
            options = options or {}
            local name = options.Name or "Button"
            local callback = options.Callback or function() end

            local frame = makeElement(58)
            makeTitleDesc(frame, name, options.Description, 118)

            local pill = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset(88, 34),
                BackgroundColor3 = Theme.Dropdown,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                ZIndex = 13,
            }, frame)
            addCorner(pill, 8)

            create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = options.ButtonText or "Bấm",
                TextColor3 = Theme.Text,
                Font = Theme.FontMedium,
                TextSize = 13,
                ZIndex = 14,
            }, pill)

            local clickArea = create("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 15,
            }, frame)

            clickArea.MouseButton1Click:Connect(function()
                task.spawn(function()
                    pcall(callback)
                end)
            end)

            registerControl(name, frame)
            return frame
        end

        function Tab:AddSlider(options)
            options = options or {}
            local name = options.Name or "Slider"
            local minValue = options.Min or 0
            local maxValue = options.Max or 100
            local value = clamp(options.Default or minValue, minValue, maxValue)
            local callback = options.Callback or function() end

            local frame = makeElement(68)
            makeTitleDesc(frame, name, options.Description, 76)

            local valueLabel = create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -14, 0, 10),
                Size = UDim2.fromOffset(56, 20),
                BackgroundTransparency = 1,
                Text = tostring(math.floor(value)),
                TextColor3 = Theme.Accent,
                Font = Theme.FontBold,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 13,
            }, frame)

            local track = create("Frame", {
                Position = UDim2.new(0, 14, 0, 52),
                Size = UDim2.new(1, -28, 0, 5),
                BackgroundColor3 = Theme.Off,
                BackgroundTransparency = 0.2,
                BorderSizePixel = 0,
                ZIndex = 13,
            }, frame)
            addCorner(track, 3)

            local ratio = (value - minValue) / math.max(maxValue - minValue, 1)
            local fill = create("Frame", {
                Size = UDim2.fromScale(ratio, 1),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                ZIndex = 14,
            }, track)
            addCorner(fill, 3)

            local knob = create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(ratio, 0.5),
                Size = UDim2.fromOffset(15, 15),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 15,
            }, track)
            addCorner(knob, 8)

            local Slider = {}
            function Slider:Set(newValue, fireCallback)
                value = clamp(math.floor(newValue + 0.5), minValue, maxValue)
                local newRatio = (value - minValue) / math.max(maxValue - minValue, 1)
                fill.Size = UDim2.fromScale(newRatio, 1)
                knob.Position = UDim2.fromScale(newRatio, 0.5)
                valueLabel.Text = tostring(value)
                Library.Flags[name] = value
                if fireCallback ~= false then
                    task.spawn(function()
                        pcall(callback, value)
                    end)
                end
            end

            function Slider:Get()
                return value
            end

            local dragging = false
            local function updateFromInput(input)
                local newRatio = clamp(
                    (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1),
                    0,
                    1
                )
                Slider:Set(minValue + ((maxValue - minValue) * newRatio))
            end

            local hitbox = create("TextButton", {
                Position = UDim2.new(0, 0, 0, 40),
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 16,
            }, frame)

            hitbox.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    updateFromInput(input)
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch) then
                    updateFromInput(input)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)

            Library.Flags[name] = value
            registerControl(name, frame)
            return Slider
        end

        function Tab:AddDropdown(options)
            options = options or {}
            local name = options.Name or "Dropdown"
            local values = options.Options or {}
            local selected = options.Default or values[1] or "None"
            local callback = options.Callback or function() end
            local opened = false

            local frame = makeElement(58)
            makeTitleDesc(frame, name, options.Description, 205)

            local field = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset((isMobile and 158 or 190), 38),
                BackgroundColor3 = Theme.Dropdown,
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                ZIndex = 13,
            }, frame)
            addCorner(field, 8)

            local selectedLabel = create("TextLabel", {
                Position = UDim2.fromOffset(14, 0),
                Size = UDim2.new(1, -42, 1, 0),
                BackgroundTransparency = 1,
                Text = tostring(selected),
                TextColor3 = Theme.Text,
                Font = Theme.FontMedium,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 14,
            }, field)

            local arrow = create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -10, 0, 0),
                Size = UDim2.fromOffset(20, 38),
                BackgroundTransparency = 1,
                Text = "⌄",
                TextColor3 = Theme.SubText,
                Font = Theme.FontBold,
                TextSize = 16,
                ZIndex = 14,
            }, field)

            -- Bang dropdown tim phu len tren cac dong duoi, giong anh mau
            local list = create("Frame", {
                Name = name .. "List",
                Size = UDim2.fromOffset(260, #values * 46),
                BackgroundColor3 = Theme.Dropdown,
                BackgroundTransparency = 0.08,
                BorderSizePixel = 0,
                Visible = false,
                ClipsDescendants = true,
                ZIndex = 55,
            }, main)
            addCorner(list, 8)
            addStroke(list, 0.88, 1)
            create("UIListLayout", {
                Padding = UDim.new(0, 0),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, list)

            local optionVisuals = {}
            local Dropdown = {}

            local function refreshOptions()
                for _, item in ipairs(optionVisuals) do
                    local isSelected = item.Value == selected
                    item.Button.BackgroundColor3 = isSelected and Theme.DropdownSelected or Theme.Dropdown
                    item.Button.BackgroundTransparency = isSelected and 0.18 or 0.08
                    item.Bar.Visible = isSelected
                end
            end

            local function closeList()
                opened = false
                arrow.Text = "⌄"
                list.Visible = false
            end

            local function openList()
                if Window._closeDropdown then
                    Window._closeDropdown()
                end
                opened = true
                arrow.Text = "⌃"
                Window._closeDropdown = closeList

                local listWidth = clamp(contentHolder.AbsoluteSize.X * 0.52, 205, 265)
                local listHeight = #values * 46
                list.Size = UDim2.fromOffset(listWidth, listHeight)

                local y = frame.AbsolutePosition.Y - main.AbsolutePosition.Y + 4
                y = clamp(y, topbarHeight + 46, math.max(topbarHeight + 46, main.AbsoluteSize.Y - listHeight - 12))
                list.Position = UDim2.fromOffset(main.AbsoluteSize.X - listWidth - 16, y)
                list.Visible = true
                refreshOptions()
            end

            function Dropdown:Set(value, fireCallback)
                selected = value
                selectedLabel.Text = tostring(value)
                Library.Flags[name] = value
                refreshOptions()
                if fireCallback ~= false then
                    task.spawn(function()
                        pcall(callback, value)
                    end)
                end
            end

            function Dropdown:Get()
                return selected
            end

            function Dropdown:Open()
                openList()
            end

            function Dropdown:Close()
                closeList()
            end

            for index, value in ipairs(values) do
                local optionButton = create("TextButton", {
                    LayoutOrder = index,
                    Size = UDim2.new(1, 0, 0, 46),
                    BackgroundColor3 = Theme.Dropdown,
                    BackgroundTransparency = 0.08,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 56,
                }, list)

                local bar = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(3, 24),
                    BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0,
                    Visible = false,
                    ZIndex = 57,
                }, optionButton)
                addCorner(bar, 2)

                create("TextLabel", {
                    Position = UDim2.fromOffset(16, 0),
                    Size = UDim2.new(1, -28, 1, 0),
                    BackgroundTransparency = 1,
                    Text = tostring(value),
                    TextColor3 = Theme.Text,
                    Font = Theme.FontMedium,
                    TextSize = 15,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 57,
                }, optionButton)

                if index < #values then
                    create("Frame", {
                        AnchorPoint = Vector2.new(0, 1),
                        Position = UDim2.new(0, 12, 1, 0),
                        Size = UDim2.new(1, -24, 0, 1),
                        BackgroundColor3 = Theme.Stroke,
                        BackgroundTransparency = 0.93,
                        BorderSizePixel = 0,
                        ZIndex = 57,
                    }, optionButton)
                end

                table.insert(optionVisuals, {
                    Value = value,
                    Button = optionButton,
                    Bar = bar,
                })

                optionButton.MouseButton1Click:Connect(function()
                    Dropdown:Set(value)
                    closeList()
                end)
            end

            local clickArea = create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset((isMobile and 158 or 190), 58),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 16,
            }, frame)

            clickArea.MouseButton1Click:Connect(function()
                if opened then
                    closeList()
                else
                    openList()
                end
            end)

            page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                if opened then
                    closeList()
                end
            end)

            Library.Flags[name] = selected
            registerControl(name, frame)
            refreshOptions()

            if options.DefaultOpen then
                task.delay(0.18, function()
                    if frame.Parent and Window.CurrentTab == Tab then
                        openList()
                    end
                end)
            end

            return Dropdown
        end

        function Tab:AddInput(options)
            options = options or {}
            local name = options.Name or "Input"
            local callback = options.Callback or function() end

            local frame = makeElement(58)
            makeTitleDesc(frame, name, options.Description, 205)

            local box = create("TextBox", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset((isMobile and 158 or 190), 38),
                BackgroundColor3 = Theme.Dropdown,
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                PlaceholderText = options.Placeholder or "Nhập...",
                PlaceholderColor3 = Theme.SubText,
                Text = options.Default or "",
                TextColor3 = Theme.Text,
                Font = Theme.Font,
                TextSize = 13,
                ClearTextOnFocus = false,
                ZIndex = 13,
            }, frame)
            addCorner(box, 8)
            addPadding(box, 12, 12, 0, 0)

            box.FocusLost:Connect(function()
                Library.Flags[name] = box.Text
                task.spawn(function()
                    pcall(callback, box.Text)
                end)
            end)

            registerControl(name, frame)
            return box
        end

        local function selectTab()
            if Window._closeDropdown then
                Window._closeDropdown()
            end
            searchBox.Visible = false
            searchBox.Text = ""

            for _, otherTab in ipairs(Window.Tabs) do
                local isSelected = otherTab == Tab
                otherTab.Page.Visible = isSelected
                otherTab.Indicator.Visible = isSelected
                tween(otherTab.Button, 0.15, {
                    BackgroundTransparency = isSelected and 0.38 or 1,
                })
            end
            Window.CurrentTab = Tab
            applySearch()
        end

        Tab.Indicator = indicator
        Tab.Icon = iconLabel
        Tab.Label = tabLabel
        Tab.Select = selectTab

        tabButton.MouseButton1Click:Connect(selectTab)
        table.insert(Window.Tabs, Tab)

        return Tab
    end

    return Window
end

--====================================================================--
-- DUNG GIAO DIEN NHU ANH MAU
--====================================================================--

local Window = Library:CreateWindow({
    Name = "Yeager Hub [ V2 ]",
    Subtitle = "Blox Fruit",
})

-- Chuc nang that cho tab Chinh
-- Chi danh M1, khong tu dung chieu Z X C V F
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = nil
pcall(function()
    VirtualUser = game:GetService("VirtualUser")
end)

local FarmState = {
    Mode = "Farm Level",
    Farming = false,
    AutoQuest = false,
    SkipBoss = false,
    AutoFactory = false,
    AutoRaidPirate = false,
    Weapon = "Blox Fruit",
    Distance = 8,
    AttackDelay = 0.12,
    BringMob = false,
    Stack = false,
    StackBring = false,
    AutoRaid = false,
    AwakenFruit = false,
    CollectFruit = false,
    Dungeon = false,
    DungeonBoss = false,
    SeaEvent = false,
    BringRadius = 180,
    MasterRunning = false,
}

local BossNames = {
    ["Cake Prince"] = true,
    ["Cake Queen"] = true,
    ["Dough King"] = true,
    ["Tyrant of the Skies"] = true,
    ["Soul Reaper"] = true,
    ["rip_indra True Form"] = true,
}

local ModeMobs = {
    ["Farm Bone"] = {
        "Reborn Skeleton",
        "Living Zombie",
        "Demonic Soul",
        "Posessed Mummy",
        "Possessed Mummy",
    },
    ["Farm Katakuri"] = {
        "Cookie Crafter",
        "Cake Guard",
        "Baking Staff",
        "Head Baker",
        "Cocoa Warrior",
        "Chocolate Bar Battler",
        "Sweet Thief",
        "Candy Rebel",
        "Candy Pirate",
        "Snow Demon",
        "Peanut Scout",
        "Peanut President",
        "Ice Cream Chef",
        "Ice Cream Commander",
    },
    ["Farm Tyrant"] = {
        "Isle Outlaw",
        "Island Boy",
        "Isle Champion",
        "Sun-kissed Warrior",
        "Serpent Hunter",
        "Skull Slayer",
    },
}

local ModeBoss = {
    ["Farm Bone"] = { "Soul Reaper" },
    ["Farm Katakuri"] = { "Cake Prince", "Dough King" },
    ["Farm Tyrant"] = { "Tyrant of the Skies" },
}

local PirateRaidMobs = {
    "Galley Pirate",
    "Galley Captain",
    "Raider",
    "Mercenary",
    "Snow Trooper",
    "Winter Warrior",
    "Lab Subordinate",
    "Horned Warrior",
    "Magma Ninja",
    "Lava Pirate",
    "Ship Deckhand",
    "Ship Engineer",
    "Ship Steward",
    "Ship Officer",
    "Arctic Warrior",
    "Snow Lurker",
    "Sea Soldier",
}

local SeaPlaceIds = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7449423635] = 3,
}
local function currentSea()
    return SeaPlaceIds[game.PlaceId]
end

local notifyTimes = {}
local function notifyFarm(title, text, throttleKey, throttleSeconds)
    if throttleKey then
        local now = tick()
        if notifyTimes[throttleKey] and now - notifyTimes[throttleKey] < (throttleSeconds or 30) then
            return
        end
        notifyTimes[throttleKey] = now
    end
    Window:Notify({
        Title = title,
        Text = text,
        Duration = 3,
    })
end

local function anyFarmOn()
    return FarmState.Farming or FarmState.AutoFactory or FarmState.AutoRaidPirate
        or FarmState.Stack or FarmState.AutoRaid or FarmState.Dungeon
        or FarmState.SeaEvent or FarmState.CollectFruit
end

local function getCharacter()
    local character = LocalPlayer.Character
    if not character then
        return nil, nil, nil
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not hrp or humanoid.Health <= 0 then
        return nil, nil, nil
    end
    return character, humanoid, hrp
end

local function isAliveEnemy(model)
    if not model or not model:IsA("Model") then
        return false
    end
    if Players:GetPlayerFromCharacter(model) then
        return false
    end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not hrp then
        return false
    end
    return humanoid.Health > 0
end

local function getEnemies()
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        return enemies:GetChildren()
    end
    return {}
end

local function nameInList(name, list)
    if not list then
        return false
    end
    for _, value in ipairs(list) do
        if value == name then
            return true
        end
    end
    return false
end

local function findNearestEnemy(filterFn, maxDistance)
    local character, humanoid, hrp = getCharacter()
    if not hrp then
        return nil
    end
    local nearest = nil
    local nearestDistance = maxDistance or 3000
    for _, enemy in ipairs(getEnemies()) do
        if isAliveEnemy(enemy) and filterFn(enemy) then
            local enemyHrp = enemy:FindFirstChild("HumanoidRootPart")
            local distance = (enemyHrp.Position - hrp.Position).Magnitude
            if distance < nearestDistance then
                nearest = enemy
                nearestDistance = distance
            end
        end
    end
    return nearest
end

local function getQuestTitle()
    local result = nil
    pcall(function()
        local mainGui = PlayerGui:FindFirstChild("Main")
        local questGui = mainGui and mainGui:FindFirstChild("Quest")
        if questGui and questGui.Visible then
            result = questGui.Container.QuestTitle.Title.Text
        end
    end)
    return result
end

local function parseQuestTarget(title)
    if not title then
        return nil
    end
    local text = title
    text = string.gsub(text, "%b()", "")
    text = string.gsub(text, "^%s*Defeat%s+", "")
    text = string.gsub(text, "^%d+%s+", "")
    text = string.gsub(text, "%s+$", "")
    text = string.gsub(text, "^%s+", "")
    if text == "" then
        return nil
    end
    return text
end

local function questNameMatches(enemyName, questTarget)
    if not questTarget then
        return false
    end
    if enemyName == questTarget then
        return true
    end
    if questTarget == enemyName .. "s" then
        return true
    end
    if string.find(questTarget, enemyName, 1, true) then
        return true
    end
    return false
end

local function findToolByType(wantedType)
    local character, humanoid, hrp = getCharacter()
    if not character then
        return nil
    end
    for _, tool in ipairs(character:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == wantedType then
            return tool, true
        end
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == wantedType then
                return tool, false
            end
        end
    end
    return nil, false
end

local function equipWeapon()
    local character, humanoid, hrp = getCharacter()
    if not humanoid then
        return nil
    end
    local tool, equipped = findToolByType(FarmState.Weapon)
    if tool then
        if not equipped then
            pcall(function()
                humanoid:EquipTool(tool)
            end)
            task.wait(0.08)
        end
        return tool
    end
    notifyFarm(
        "Không thấy vũ khí",
        "Không thấy " .. FarmState.Weapon .. " trong balo, tạm đánh bằng Melee",
        "noWeapon",
        60
    )
    if FarmState.Weapon ~= "Melee" then
        local meleeTool, meleeEquipped = findToolByType("Melee")
        if meleeTool then
            if not meleeEquipped then
                pcall(function()
                    humanoid:EquipTool(meleeTool)
                end)
                task.wait(0.08)
            end
            return meleeTool
        end
    end
    return nil
end

local function clickScreenPoint(x, y)
    if VirtualUser then
        local ok = pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(x, y))
            task.wait(0.02)
            VirtualUser:Button1Up(Vector2.new(x, y))
        end)
        if ok then
            return
        end
    end
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.02)
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
end

local function attackOnce(target)
    local tool = equipWeapon()
    if tool then
        pcall(function()
            tool:Activate()
        end)
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local pointX = camera.ViewportSize.X / 2
    local pointY = camera.ViewportSize.Y / 2
    if target then
        local targetHrp = target:FindFirstChild("HumanoidRootPart")
        if targetHrp then
            local vector, onScreen = camera:WorldToViewportPoint(targetHrp.Position)
            if onScreen then
                pointX = vector.X
                pointY = vector.Y
            end
        end
    end
    clickScreenPoint(pointX, pointY)
end

local noclipConnection = nil
local function setNoclip(enabled)
    if enabled and not noclipConnection then
        noclipConnection = RunService.Stepped:Connect(function()
            local character = LocalPlayer.Character
            if character then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    elseif not enabled and noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
end

local moveTween = nil
local function stopMoveTween()
    if moveTween then
        pcall(function()
            moveTween:Cancel()
        end)
        moveTween = nil
    end
end

local function flyToCFrame(targetCFrame, activeFn)
    local character, humanoid, hrp = getCharacter()
    if not hrp then
        return false
    end
    local distance = (hrp.Position - targetCFrame.Position).Magnitude
    if distance < 4 then
        hrp.CFrame = targetCFrame
        return true
    end
    local duration = clamp(distance / 320, 0.15, 14)
    stopMoveTween()
    moveTween = TweenService:Create(
        hrp,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = targetCFrame }
    )
    moveTween:Play()
    local startTime = tick()
    while tick() - startTime < duration do
        if activeFn and not activeFn() then
            stopMoveTween()
            return false
        end
        local currentCharacter, currentHumanoid, currentHrp = getCharacter()
        if not currentHrp then
            stopMoveTween()
            return false
        end
        currentHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        currentHrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        task.wait(0.05)
    end
    moveTween = nil
    return true
end

local function aboveMobCFrame(mob)
    local character, humanoid, hrp = getCharacter()
    local mobHrp = mob:FindFirstChild("HumanoidRootPart")
    if not mobHrp then
        return hrp and hrp.CFrame or CFrame.new(0, 100, 0)
    end
    local position = mobHrp.Position + Vector3.new(0, FarmState.Distance, 0)
    local lookVector = mobHrp.CFrame.LookVector
    lookVector = Vector3.new(lookVector.X, 0, lookVector.Z)
    if lookVector.Magnitude < 0.1 then
        lookVector = Vector3.new(0, 0, -1)
    else
        lookVector = lookVector.Unit
    end
    return CFrame.new(position, position + lookVector)
end

local function lockAboveMob(mob)
    local character, humanoid, hrp = getCharacter()
    if not hrp then
        return
    end
    hrp.CFrame = aboveMobCFrame(mob)
    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
end

local function bringMobs(targetName)
    if not FarmState.BringMob and not FarmState.StackBring then
        return
    end
    local character, humanoid, hrp = getCharacter()
    if not hrp then
        return
    end
    local bringPosition = hrp.Position - Vector3.new(0, FarmState.Distance, 0)
    for _, mob in ipairs(getEnemies()) do
        if isAliveEnemy(mob) and mob.Name == targetName then
            local mobHrp = mob:FindFirstChild("HumanoidRootPart")
            if mobHrp and (mobHrp.Position - hrp.Position).Magnitude <= FarmState.BringRadius then
                pcall(function()
                    mobHrp.CanCollide = false
                    mobHrp.CFrame = CFrame.new(bringPosition)
                    mobHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    mobHrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end)
            end
        end
    end
end

local function findFactoryCore()
    local sea = currentSea()
    if sea and sea ~= 2 then
        return nil
    end
    for _, enemy in ipairs(getEnemies()) do
        if enemy.Name == "Core" and isAliveEnemy(enemy) then
            return enemy
        end
    end
    return nil
end

local function findPirateRaidTarget()
    local sea = currentSea()
    if sea and sea ~= 3 then
        return nil
    end
    return findNearestEnemy(function(enemy)
        return nameInList(enemy.Name, PirateRaidMobs)
    end, 6000)
end

local function chooseFarmTarget()
    local mode = FarmState.Mode
    local sea = currentSea()
    if mode ~= "Farm Level" and sea and sea ~= 3 then
        return nil
    end
    local bosses = ModeBoss[mode]
    if bosses and not FarmState.SkipBoss then
        local boss = findNearestEnemy(function(enemy)
            return nameInList(enemy.Name, bosses)
        end, 6000)
        if boss then
            return boss
        end
    end
    if mode == "Farm Level" then
        if FarmState.AutoQuest then
            local questTarget = parseQuestTarget(getQuestTitle())
            if questTarget then
                local questMob = findNearestEnemy(function(enemy)
                    if FarmState.SkipBoss and BossNames[enemy.Name] then
                        return false
                    end
                    return questNameMatches(enemy.Name, questTarget)
                end, 6000)
                if questMob then
                    return questMob
                end
            end
        end
        return findNearestEnemy(function(enemy)
            return not BossNames[enemy.Name]
        end, 3000)
    end
    local mobList = ModeMobs[mode]
    return findNearestEnemy(function(enemy)
        return nameInList(enemy.Name, mobList)
    end, 6000)
end

local function acceptDialogueIfAny()
    for _, object in ipairs(PlayerGui:GetDescendants()) do
        if object:IsA("TextButton") and object.Visible then
            local text = string.lower(object.Text or "")
            if text == "accept" or text == "yes" or string.find(text, "accept", 1, true) then
                local position = object.AbsolutePosition
                local size = object.AbsoluteSize
                clickScreenPoint(position.X + size.X / 2, position.Y + size.Y / 2)
                return true
            end
        end
    end
    return false
end

local lastQuestAttempt = 0
local function tryTakeQuest()
    if tick() - lastQuestAttempt < 8 then
        return false
    end
    lastQuestAttempt = tick()
    if getQuestTitle() then
        return false
    end
    local character, humanoid, hrp = getCharacter()
    if not hrp then
        return false
    end
    local npcs = workspace:FindFirstChild("NPCs")
    if not npcs then
        return false
    end
    local nearestNpc = nil
    local nearestHrp = nil
    local nearestDistance = 1200
    for _, npc in ipairs(npcs:GetChildren()) do
        if string.find(string.lower(npc.Name), "quest", 1, true) then
            local npcHrp = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
            if npcHrp and npcHrp:IsA("BasePart") then
                local distance = (npcHrp.Position - hrp.Position).Magnitude
                if distance < nearestDistance then
                    nearestNpc = npc
                    nearestHrp = npcHrp
                    nearestDistance = distance
                end
            end
        end
    end
    if not nearestNpc or not nearestHrp then
        notifyFarm(
            "Nhận Nhiệm Vụ",
            "Không thấy NPC nhiệm vụ gần đây, bạn nhận tay 1 lần rồi bật lại",
            "noQuestNpc",
            60
        )
        return false
    end
    local standPosition = (nearestHrp.CFrame * CFrame.new(0, 0, -6)).Position + Vector3.new(0, 2, 0)
    flyToCFrame(CFrame.new(standPosition, nearestHrp.Position), anyFarmOn)
    task.wait(0.3)
    local interacted = false
    for _, descendant in ipairs(nearestNpc:GetDescendants()) do
        if descendant:IsA("ProximityPrompt") and fireproximityprompt then
            pcall(fireproximityprompt, descendant)
            interacted = true
        end
        if descendant:IsA("ClickDetector") and fireclickdetector then
            pcall(fireclickdetector, descendant)
            interacted = true
        end
    end
    if not interacted then
        local camera = workspace.CurrentCamera
        if camera then
            local vector, onScreen = camera:WorldToViewportPoint(nearestHrp.Position)
            if onScreen then
                clickScreenPoint(vector.X, vector.Y)
            end
        end
    end
    task.wait(0.8)
    acceptDialogueIfAny()
    task.wait(0.8)
    if getQuestTitle() then
        notifyFarm("Nhận Nhiệm Vụ", "Đã nhận nhiệm vụ, bắt đầu cày đúng quái", "questTaken", 10)
    else
        notifyFarm(
            "Nhận Nhiệm Vụ",
            "Chưa nhận được tự động, bạn nhận tay 1 lần rồi bật lại",
            "questFailed",
            60
        )
    end
    return true
end

local function higherPriorityTargetExists(priority)
    if priority < 3 and FarmState.AutoFactory and findFactoryCore() then
        return true
    end
    if priority < 2 and FarmState.AutoRaidPirate and findPirateRaidTarget() then
        return true
    end
    return false
end

local function attackTarget(target, priority)
    local targetHumanoid = target:FindFirstChildOfClass("Humanoid")
    if not targetHumanoid then
        return
    end
    local lastHealth = targetHumanoid.Health
    local lastDamageTime = tick()
    local lastBringTime = 0
    local lastPriorityCheck = tick()
    local noDamageLimit = BossNames[target.Name] and 25 or 12
    while anyFarmOn() and isAliveEnemy(target) do
        local character, humanoid, hrp = getCharacter()
        if not hrp then
            return
        end
        if tick() - lastPriorityCheck > 1.5 then
            lastPriorityCheck = tick()
            if higherPriorityTargetExists(priority) then
                return
            end
        end
        if targetHumanoid.Health < lastHealth then
            lastHealth = targetHumanoid.Health
            lastDamageTime = tick()
        elseif tick() - lastDamageTime > noDamageLimit then
            notifyFarm(
                "Không gây sát thương",
                "Đánh " .. target.Name .. " không tụt máu, đổi quái khác",
                "noDamage",
                30
            )
            return
        end
        lockAboveMob(target)
        if tick() - lastBringTime > 0.6 then
            lastBringTime = tick()
            bringMobs(target.Name)
        end
        attackOnce(target)
        task.wait(FarmState.AttackDelay)
    end
end

local function ensureMasterLoop()
    if FarmState.MasterRunning then
        return
    end
    FarmState.MasterRunning = true
    task.spawn(function()
        setNoclip(true)
        while anyFarmOn() do
            local character, humanoid, hrp = getCharacter()
            if not hrp then
                task.wait(1)
            else
                humanoid.AutoRotate = false
                local target = nil
                local priority = 0
                if FarmState.AutoFactory then
                    target = findFactoryCore()
                    if target then
                        priority = 3
                    end
                end
                if not target and FarmState.AutoRaidPirate then
                    target = findPirateRaidTarget()
                    if target then
                        priority = 2
                    end
                end
                if not target and FarmState.CollectFruit then
                    local fruitTool = nil
                    for _, object in ipairs(workspace:GetDescendants()) do
                        if object:IsA("Tool") and string.find(object.Name, "Fruit", 1, true)
                            and object:FindFirstChild("Handle") then
                            fruitTool = object
                            break
                        end
                    end
                    if fruitTool then
                        flyToCFrame(fruitTool.Handle.CFrame + Vector3.new(0, 3, 0), anyFarmOn)
                        task.wait(0.5)
                    end
                end
                if not target and FarmState.SeaEvent then
                    target = findNearestEnemy(function(enemy)
                        return string.find(enemy.Name, "Shark", 1, true) ~= nil
                            or string.find(enemy.Name, "Piranha", 1, true) ~= nil
                    end, 6000)
                    if target then
                        priority = 4
                    end
                end
                if not target and (FarmState.AutoRaid or FarmState.Dungeon) then
                    if FarmState.Dungeon and FarmState.DungeonBoss then
                        target = findNearestEnemy(function(enemy)
                            return BossNames[enemy.Name] == true
                        end, 6000)
                    end
                    if not target then
                        target = findNearestEnemy(function(enemy)
                            return true
                        end, 6000)
                    end
                    if target then
                        priority = 3
                    end
                end
                if not target and FarmState.Stack then
                    target = findNearestEnemy(function(enemy)
                        return not BossNames[enemy.Name]
                    end, 3000)
                    if target then
                        priority = 1
                    end
                end
                if not target and FarmState.Farming then
                    if FarmState.AutoQuest and FarmState.Mode == "Farm Level" and not getQuestTitle() then
                        tryTakeQuest()
                    end
                    if FarmState.Farming then
                        target = chooseFarmTarget()
                        priority = 1
                    end
                end
                if target and isAliveEnemy(target) then
                    local mobHrp = target:FindFirstChild("HumanoidRootPart")
                    local distance = mobHrp and (mobHrp.Position - hrp.Position).Magnitude or 9999
                    if distance > 70 then
                        flyToCFrame(aboveMobCFrame(target), anyFarmOn)
                    else
                        attackTarget(target, priority)
                    end
                    task.wait(0.08)
                else
                    if FarmState.Stack or FarmState.AutoRaid or FarmState.Dungeon or FarmState.SeaEvent then
                        notifyFarm(
                            "Đang chờ quái",
                            "Chưa thấy quái của chế độ đang bật, đứng đúng chỗ rồi chờ",
                            "waitModeMob",
                            45
                        )
                    elseif FarmState.Farming then
                        local sea = currentSea()
                        if FarmState.Mode ~= "Farm Level" and sea and sea ~= 3 then
                            notifyFarm(
                                "Sai Sea",
                                FarmState.Mode .. " chỉ cày được ở Sea 3",
                                "wrongSea",
                                45
                            )
                        else
                            notifyFarm(
                                "Không tìm thấy quái",
                                "Đứng ở đảo của " .. FarmState.Mode .. " rồi bật lại",
                                "noMob",
                                45
                            )
                        end
                    elseif FarmState.AutoFactory then
                        notifyFarm(
                            "Tự Động Factory",
                            "Factory chưa mở, đang chờ Core xuất hiện",
                            "waitFactory",
                            60
                        )
                    elseif FarmState.AutoRaidPirate then
                        notifyFarm(
                            "Tự Động Raid Pirate",
                            "Raid Pirate chưa xuất hiện, đang chờ",
                            "waitRaidPirate",
                            60
                        )
                    end
                    local hoverCFrame = hrp.CFrame
                    local hoverStart = tick()
                    while anyFarmOn() and tick() - hoverStart < 1 do
                        local hoverCharacter, hoverHumanoid, hoverHrp = getCharacter()
                        if not hoverHrp then
                            break
                        end
                        hoverHrp.CFrame = hoverCFrame
                        hoverHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        hoverHrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                        task.wait(0.05)
                    end
                end
            end
        end
        FarmState.MasterRunning = false
        setNoclip(false)
        stopMoveTween()
        local character, humanoid, hrp = getCharacter()
        if humanoid then
            humanoid.AutoRotate = true
        end
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        end
    end)
end


local HomeTab = Window:AddTab("Trang Chủ", "☺")
HomeTab:AddSection("Thông Tin")
HomeTab:AddLabel({
    Name = "Yeager Hub [ V2 ]",
    Description = "Tab Chính đã ghép chức năng thật",
})
HomeTab:AddButton({
    Name = "Discord",
    Description = "Copy link tham gia Discord",
    ButtonText = "Copy",
    Callback = function()
        local link = "https://discord.gg/Qnu2N8kwt"
        if setclipboard then
            setclipboard(link)
        elseif toclipboard then
            toclipboard(link)
        end
        Window:Notify({
            Title = "Discord",
            Text = "Đã copy link Discord",
            Duration = 3,
        })
    end,
})

local MainTab = Window:AddTab("Chính", "⌂")
MainTab:AddSection("Hệ Thống Cày")
MainTab:AddDropdown({
    Name = "Cách Cày",
    Description = "Chọn cách",
    Options = {
        "Farm Level",
        "Farm Bone",
        "Farm Katakuri",
        "Farm Tyrant",
    },
    Default = "Farm Level",
    DefaultOpen = true, -- mo san nhu trong anh, bam vao dropdown de dong
    Callback = function(value)
        FarmState.Mode = value
        print("Cách Cày:", value)
    end,
})
MainTab:AddToggle({
    Name = "Bắt Đầu Cày",
    Description = "Bắt đầu cày",
    Default = false,
    Callback = function(state)
        FarmState.Farming = state
        print("Bắt Đầu Cày:", state)
        if state then
            ensureMasterLoop()
            Window:Notify({
                Title = "Bắt Đầu Cày",
                Text = "Đang cày " .. FarmState.Mode .. ", ẩn hub để đánh không dính giao diện",
                Duration = 3,
            })
        else
            Window:Notify({
                Title = "Bắt Đầu Cày",
                Text = "Đã tắt cày",
                Duration = 3,
            })
        end
    end,
})
MainTab:AddToggle({
    Name = "Nhận Nhiệm Vụ",
    Description = "Nhận nhiệm vụ khi đang cày",
    Default = false,
    Callback = function(state)
        FarmState.AutoQuest = state
        print("Nhận Nhiệm Vụ:", state)
        if state and FarmState.Farming then
            ensureMasterLoop()
        end
    end,
})
MainTab:AddToggle({
    Name = "Bỏ Qua Boss Katakuri/Tyrant",
    Description = "Chỉ cày quái",
    Default = false,
    Callback = function(state)
        FarmState.SkipBoss = state
        print("Bỏ Qua Boss Katakuri/Tyrant:", state)
    end,
})
MainTab:AddSection("Factory & Raid Pirate")
MainTab:AddToggle({
    Name = "Tự Động Factory",
    Description = "Tự động đến Factory khi xuất hiện",
    Callback = function(state)
        FarmState.AutoFactory = state
        print("Tự Động Factory:", state)
        if state then
            ensureMasterLoop()
        end
    end,
})
MainTab:AddToggle({
    Name = "Tự Động Raid Pirate",
    Description = "Tự động đến Raid Pirate khi xuất hiện",
    Callback = function(state)
        FarmState.AutoRaidPirate = state
        print("Tự Động Raid Pirate:", state)
        if state then
            ensureMasterLoop()
        end
    end,
})

MainTab:AddSection("Cài Đặt Cày")
MainTab:AddDropdown({
    Name = "Chọn Vũ Khí",
    Description = "Vũ khí dùng để đánh M1",
    Options = {
        "Melee",
        "Sword",
        "Blox Fruit",
        "Gun",
    },
    Default = "Blox Fruit",
    Callback = function(value)
        FarmState.Weapon = value
        equipWeapon()
        print("Chọn Vũ Khí:", value)
    end,
})
MainTab:AddSlider({
    Name = "Khoảng Cách Cày",
    Description = "Độ cao đứng trên đầu quái",
    Min = 4,
    Max = 20,
    Default = 8,
    Callback = function(value)
        FarmState.Distance = value
    end,
})
MainTab:AddSlider({
    Name = "Tốc Độ Đánh",
    Description = "Số càng nhỏ đánh càng nhanh",
    Min = 5,
    Max = 30,
    Default = 12,
    Callback = function(value)
        FarmState.AttackDelay = value / 100
    end,
})
MainTab:AddToggle({
    Name = "Gom Quái",
    Description = "Gom quái cùng tên lại một chỗ",
    Default = false,
    Callback = function(state)
        FarmState.BringMob = state
        print("Gom Quái:", state)
    end,
})

local function addSimpleTab(name, icon, section, rows)
    local tab = Window:AddTab(name, icon)
    tab:AddSection(section)
    for _, row in ipairs(rows) do
        if row[3] == "button" then
            tab:AddButton({
                Name = row[1],
                Description = row[2],
                ButtonText = "Bấm",
                Callback = function()
                    print(row[1])
                end,
            })
        else
            tab:AddToggle({
                Name = row[1],
                Description = row[2],
                Callback = function(state)
                    print(row[1] .. ":", state)
                end,
            })
        end
    end
    return tab
end


-- Cac tab con lai cua Kasumi, giao dien Yeager
local function commF(...)
    local args = {...}
    local result = nil
    local ok = pcall(function()
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
        local remote = remotes and remotes:WaitForChild("CommF_", 5)
        if remote then
            result = remote:InvokeServer(table.unpack(args))
        end
    end)
    return ok, result
end

local function clickGuiButtonByText(words)
    for _, object in ipairs(PlayerGui:GetDescendants()) do
        if object:IsA("TextButton") and object.Visible then
            local text = string.lower(object.Text or "")
            for _, word in ipairs(words) do
                if string.find(text, word, 1, true) then
                    local position = object.AbsolutePosition
                    local size = object.AbsoluteSize
                    clickScreenPoint(position.X + size.X / 2, position.Y + size.Y / 2)
                    return true
                end
            end
        end
    end
    return false
end

local function findNpcByNamePart(namePart)
    local npcs = workspace:FindFirstChild("NPCs")
    if not npcs then
        return nil, nil
    end
    for _, npc in ipairs(npcs:GetChildren()) do
        if string.find(string.lower(npc.Name), string.lower(namePart), 1, true) then
            local npcHrp = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
            if npcHrp and npcHrp:IsA("BasePart") then
                return npc, npcHrp
            end
        end
    end
    return nil, nil
end

local function flyToNpc(namePart)
    local npc, npcHrp = findNpcByNamePart(namePart)
    if not npc or not npcHrp then
        notifyFarm("Không thấy NPC", "Không thấy " .. namePart .. " ở Sea này", "noNpc" .. namePart, 20)
        return false
    end
    setNoclip(true)
    local standPosition = (npcHrp.CFrame * CFrame.new(0, 0, -6)).Position + Vector3.new(0, 2, 0)
    flyToCFrame(CFrame.new(standPosition, npcHrp.Position), function()
        return true
    end)
    if not anyFarmOn() then
        setNoclip(false)
    end
    return true
end

local StackTab = Window:AddTab("Cày Stack", "⧉")
StackTab:AddSection("Hệ Thống Stack")
StackTab:AddToggle({
    Name = "Bắt Đầu Stack",
    Description = "Cày quái gần nhất để stack",
    Callback = function(state)
        FarmState.Stack = state
        if state then
            ensureMasterLoop()
        end
    end,
})
StackTab:AddToggle({
    Name = "Gom Quái",
    Description = "Gom quái cùng tên lại một chỗ",
    Callback = function(state)
        FarmState.StackBring = state
    end,
})
StackTab:AddSlider({
    Name = "Khoảng Cách Stack",
    Description = "Độ cao đứng trên đầu quái",
    Min = 4,
    Max = 20,
    Default = 8,
    Callback = function(value)
        FarmState.Distance = value
    end,
})

local RaidTab = Window:AddTab("Raid/Trái", "◉")
RaidTab:AddSection("Raid & Trái Ác Quỷ")
RaidTab:AddToggle({
    Name = "Tự Động Raid",
    Description = "Vào raid rồi bật, tự đánh quái raid",
    Callback = function(state)
        FarmState.AutoRaid = state
        if state then
            ensureMasterLoop()
        end
    end,
})
RaidTab:AddToggle({
    Name = "Thức Tỉnh Trái",
    Description = "Hiện nút thức tỉnh là tự bấm",
    Callback = function(state)
        FarmState.AwakenFruit = state
        if state then
            task.spawn(function()
                while FarmState.AwakenFruit do
                    clickGuiButtonByText({ "awaken", "thức tỉnh" })
                    task.wait(3)
                end
            end)
        end
    end,
})
RaidTab:AddToggle({
    Name = "Nhặt Trái",
    Description = "Thấy trái xuất hiện là bay tới nhặt",
    Callback = function(state)
        FarmState.CollectFruit = state
        if state then
            ensureMasterLoop()
        end
    end,
})

local DungeonTab = Window:AddTab("Dungeon", "⚔")
DungeonTab:AddSection("Dungeon")
DungeonTab:AddToggle({
    Name = "Tự Động Dungeon",
    Description = "Vào dungeon rồi bật, tự đánh quái",
    Callback = function(state)
        FarmState.Dungeon = state
        if state then
            ensureMasterLoop()
        end
    end,
})
DungeonTab:AddToggle({
    Name = "Đánh Boss",
    Description = "Ưu tiên đánh boss trước quái thường",
    Callback = function(state)
        FarmState.DungeonBoss = state
    end,
})

local FishState = { Fishing = false }
local FishTab = Window:AddTab("Cá", "◍")
FishTab:AddSection("Hệ Thống Cá")
FishTab:AddToggle({
    Name = "Tự Động Câu Cá",
    Description = "Cầm cần câu, đứng gần nước rồi bật",
    Callback = function(state)
        FishState.Fishing = state
        if state then
            task.spawn(function()
                while FishState.Fishing do
                    local character, humanoid, hrp = getCharacter()
                    if character and humanoid then
                        local rod = nil
                        for _, tool in ipairs(character:GetChildren()) do
                            if tool:IsA("Tool") and string.find(string.lower(tool.Name), "rod", 1, true) then
                                rod = tool
                            end
                        end
                        if not rod then
                            local backpack = LocalPlayer:FindFirstChild("Backpack")
                            if backpack then
                                for _, tool in ipairs(backpack:GetChildren()) do
                                    if tool:IsA("Tool") and string.find(string.lower(tool.Name), "rod", 1, true) then
                                        rod = tool
                                    end
                                end
                            end
                            if rod then
                                pcall(function()
                                    humanoid:EquipTool(rod)
                                end)
                                task.wait(0.3)
                            end
                        end
                        if rod then
                            pcall(function()
                                rod:Activate()
                            end)
                            local camera = workspace.CurrentCamera
                            if camera then
                                clickScreenPoint(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
                            end
                        else
                            notifyFarm("Câu Cá", "Không thấy cần câu trong balo", "noRod", 30)
                        end
                    end
                    task.wait(2.5)
                end
            end)
        end
    end,
})
FishTab:AddButton({
    Name = "Bán Cá",
    Description = "Bay tới Fisherman rồi bấm bán",
    ButtonText = "Bán",
    Callback = function()
        task.spawn(function()
            if flyToNpc("Fisherman") then
                task.wait(0.5)
                clickGuiButtonByText({ "sell", "bán" })
                task.wait(0.8)
                clickGuiButtonByText({ "confirm", "xác nhận", "sell" })
            end
        end)
    end,
})

local SeaTab = Window:AddTab("Sự Kiện Biển", "≈")
SeaTab:AddSection("Sự Kiện Biển")
SeaTab:AddToggle({
    Name = "Tự Động Sự Kiện Biển",
    Description = "Thấy Shark/Piranha là bay tới đánh",
    Callback = function(state)
        FarmState.SeaEvent = state
        if state then
            ensureMasterLoop()
        end
    end,
})
SeaTab:AddLabel({
    Name = "Đánh Quái Biển",
    Description = "Ưu tiên Shark, Piranha, Terrorshark",
})

local IslandState = { Selected = "Castle on the Sea" }
local IslandTab = Window:AddTab("Các Đảo", "△")
IslandTab:AddSection("Dịch Chuyển")
IslandTab:AddDropdown({
    Name = "Chọn Đảo",
    Description = "Chọn đảo ở Sea hiện tại",
    Options = {
        "Castle on the Sea",
        "Port Town",
        "Haunted Castle",
        "Cake Land",
        "Tiki Outpost",
        "Kingdom of Rose",
        "Cafe",
        "Middle Town",
        "Jungle",
        "Frozen Village",
    },
    Default = "Castle on the Sea",
    Callback = function(value)
        IslandState.Selected = value
    end,
})
IslandTab:AddButton({
    Name = "Bay Tới Đảo",
    Description = "Bay tới đảo đã chọn",
    ButtonText = "Bay",
    Callback = function()
        task.spawn(function()
            local targetPart = nil
            local map = workspace:FindFirstChild("Map")
            local searchRoot = map or workspace
            for _, object in ipairs(searchRoot:GetDescendants()) do
                if object.Name == IslandState.Selected then
                    if object:IsA("BasePart") then
                        targetPart = object
                        break
                    elseif object:IsA("Model") then
                        targetPart = object:FindFirstChild("HumanoidRootPart")
                            or object.PrimaryPart
                            or object:FindFirstChildWhichIsA("BasePart", true)
                        if targetPart then
                            break
                        end
                    end
                end
            end
            if targetPart then
                setNoclip(true)
                flyToCFrame(CFrame.new(targetPart.Position + Vector3.new(0, 40, 0)), function()
                    return true
                end)
                if not anyFarmOn() then
                    setNoclip(false)
                end
            else
                notifyFarm(
                    "Các Đảo",
                    "Không tìm thấy " .. IslandState.Selected .. " ở Sea này",
                    "noIsland",
                    10
                )
            end
        end)
    end,
})

local PlayerState = { Speed = 16, Jump = 50, AntiSit = false, Esp = false }
local PlayerTab = Window:AddTab("Người Chơi", "♟")
PlayerTab:AddSection("Người Chơi")
PlayerTab:AddSlider({
    Name = "Tốc Độ Chạy",
    Description = "Chỉnh tốc độ nhân vật",
    Min = 16,
    Max = 120,
    Default = 16,
    Callback = function(value)
        PlayerState.Speed = value
    end,
})
PlayerTab:AddSlider({
    Name = "Nhảy Cao",
    Description = "Chỉnh lực nhảy nhân vật",
    Min = 50,
    Max = 200,
    Default = 50,
    Callback = function(value)
        PlayerState.Jump = value
    end,
})
PlayerTab:AddToggle({
    Name = "Không Ngồi",
    Description = "Không bị ngồi xuống",
    Callback = function(state)
        PlayerState.AntiSit = state
    end,
})
PlayerTab:AddToggle({
    Name = "ESP Người Chơi",
    Description = "Đánh dấu người chơi khác",
    Callback = function(state)
        PlayerState.Esp = state
        if not state then
            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character then
                    local highlight = player.Character:FindFirstChild("YeagerESP")
                    if highlight then
                        highlight:Destroy()
                    end
                end
            end
        end
    end,
})
task.spawn(function()
    while true do
        local character, humanoid, hrp = getCharacter()
        if humanoid then
            if not anyFarmOn() then
                humanoid.WalkSpeed = PlayerState.Speed
                humanoid.JumpPower = PlayerState.Jump
            end
            if PlayerState.AntiSit and humanoid.Sit then
                humanoid.Sit = false
            end
        end
        if PlayerState.Esp then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character
                    and not player.Character:FindFirstChild("YeagerESP") then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "YeagerESP"
                    highlight.FillColor = Color3.fromRGB(168, 85, 247)
                    highlight.FillTransparency = 0.5
                    highlight.OutlineTransparency = 0.2
                    highlight.Parent = player.Character
                end
            end
        end
        task.wait(0.5)
    end
end)

local ShopState = { Style = "Godhuman" }
local ShopTab = Window:AddTab("Cửa Hàng", "▣")
ShopTab:AddSection("Cửa Hàng")
ShopTab:AddButton({
    Name = "Mua Haki",
    Description = "Mua Buso, Geppo, Soru, Observation",
    ButtonText = "Mua",
    Callback = function()
        task.spawn(function()
            for _, ability in ipairs({ "Buso", "Geppo", "Soru", "Ken" }) do
                commF("BuyHaki", ability)
                task.wait(0.3)
            end
            notifyFarm("Cửa Hàng", "Đã gửi lệnh mua Haki", "buyHaki", 5)
        end)
    end,
})
ShopTab:AddDropdown({
    Name = "Chọn Võ",
    Description = "Võ muốn mua",
    Options = {
        "Godhuman",
        "DragonTalon",
        "ElectricClaw",
        "SharkmanKarate",
        "DeathStep",
        "Superhuman",
        "SanguineArt",
    },
    Default = "Godhuman",
    Callback = function(value)
        ShopState.Style = value
    end,
})
ShopTab:AddButton({
    Name = "Mua Võ",
    Description = "Mua võ đã chọn, đủ điều kiện mới mua được",
    ButtonText = "Mua",
    Callback = function()
        task.spawn(function()
            commF("Buy" .. ShopState.Style)
            notifyFarm("Cửa Hàng", "Đã gửi lệnh mua " .. ShopState.Style, "buyStyle", 5)
        end)
    end,
})

local SettingsTab = Window:AddTab("Cài Đặt", "⚙")
SettingsTab:AddSection("Giao Diện")
SettingsTab:AddSlider({
    Name = "Độ Trong Suốt",
    Description = "Chỉnh độ trong suốt của giao diện",
    Min = 10,
    Max = 55,
    Default = 28,
    Callback = function(value)
        Window:SetTransparency(value / 100)
    end,
})
SettingsTab:AddToggle({
    Name = "Nút Vuông Bên Ngoài",
    Description = "Hiện nút ẩn/hiện giao diện",
    Default = true,
    Callback = function(state)
        Window.FloatingButton.Visible = state
    end,
})
SettingsTab:AddButton({
    Name = "Ẩn Giao Diện",
    Description = "Bấm nút vuông để mở lại",
    ButtonText = "Ẩn",
    Callback = function()
        Window:ToggleUI(false)
    end,
})
SettingsTab:AddButton({
    Name = "Xóa Giao Diện",
    Description = "Tắt hoàn toàn giao diện",
    ButtonText = "Xóa",
    Callback = function()
        Window:Destroy()
    end,
})

-- Mo san tab Chinh nhu anh mau
MainTab.Select()

Window:Notify({
    Title = "Yeager Hub [ V2 ]",
    Text = "Giao diện Yeager, chức năng Kasumi đã ghép các tab",
    Duration = 3,
})

return Library
