--[[
    Realkid : Blox Fruit
    Redz Style UI - Transparent / Mobile / Simple

    - Giao dien trong suot, gon tren mobile
    - Sidebar tab cuon duoc
    - Toggle xanh khi bat, khong co mau vang
    - Nut tron nho, vien trang, keo duoc, bam de an/hien
    - Ten hub nam tren thanh tren cung
    - Search chi tim chuc nang, khong de ten hub o do
    - Thong bao o tren, tu tat sau vai giay

    Day la ban UI mau de test giao dien.
    Cac toggle o duoi moi print trang thai, chua gan code farm that.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Library = {}
Library.Flags = {}

local Theme = {
    Main = Color3.fromRGB(16, 17, 22),
    Sidebar = Color3.fromRGB(20, 21, 28),
    Element = Color3.fromRGB(30, 32, 42),
    ElementHover = Color3.fromRGB(38, 41, 54),
    Stroke = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(245, 247, 250),
    SubText = Color3.fromRGB(165, 172, 188),
    Off = Color3.fromRGB(58, 62, 74),
    Accent = Color3.fromRGB(0, 205, 120), -- xanh la
    Danger = Color3.fromRGB(235, 87, 87),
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
    local windowName = config.Name or "Realkid : Blox Fruit"
    local subtitle = config.Subtitle or "Blox Fruit"

    local oldGui = PlayerGui:FindFirstChild("RealkidRedzUI")
    if oldGui then
        oldGui:Destroy()
    end

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(900, 500)
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    if viewport.X < 720 then
        isMobile = true
    end

    local width = isMobile and clamp(viewport.X * 0.86, 390, 560) or 590
    local height = isMobile and clamp(viewport.Y * 0.82, 270, 365) or 385
    local sidebarWidth = isMobile and 122 or 140
    local topbarHeight = 44

    local gui = create("ScreenGui", {
        Name = "RealkidRedzUI",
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
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = Theme.Main,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 10,
    }, gui)
    addCorner(main, 12)
    addStroke(main, 0.86, 1)
    registerTransparency(main, 0)

    local mainScale = create("UIScale", { Scale = 0.97 }, main)
    tween(mainScale, 0.22, { Scale = 1 })

    -- TOP BAR -------------------------------------------------------------
    local topbar = create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, topbarHeight),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, main)

    create("Frame", {
        Name = "TopbarLine",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Stroke,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, topbar)

    local logo = create("Frame", {
        Name = "Logo",
        Position = UDim2.fromOffset(10, 9),
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = 12,
    }, topbar)
    addCorner(logo, 8)

    create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "R",
        TextColor3 = Color3.fromRGB(8, 24, 16),
        Font = Theme.FontBold,
        TextSize = 15,
        ZIndex = 13,
    }, logo)

    -- Ten hub nam tren thanh giao dien, khong nam o search / tab Discord
    create("TextLabel", {
        Name = "Title",
        Position = UDim2.fromOffset(44, 5),
        Size = UDim2.fromOffset(isMobile and 165 or 220, 20),
        BackgroundTransparency = 1,
        Text = windowName,
        TextColor3 = Theme.Text,
        Font = Theme.FontBold,
        TextSize = isMobile and 13 or 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 12,
    }, topbar)

    create("TextLabel", {
        Name = "Subtitle",
        Position = UDim2.fromOffset(44, 24),
        Size = UDim2.fromOffset(isMobile and 165 or 220, 14),
        BackgroundTransparency = 1,
        Text = subtitle,
        TextColor3 = Theme.SubText,
        Font = Theme.Font,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 12,
    }, topbar)

    local searchBox = create("TextBox", {
        Name = "Search",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -76, 0.5, 0),
        Size = UDim2.fromOffset(isMobile and 104 or 150, 28),
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        PlaceholderText = "Tim chuc nang...",
        PlaceholderColor3 = Theme.SubText,
        Text = "",
        TextColor3 = Theme.Text,
        Font = Theme.Font,
        TextSize = 11,
        ClearTextOnFocus = false,
        ZIndex = 12,
    }, topbar)
    addCorner(searchBox, 8)
    addStroke(searchBox, 0.92, 1)
    addPadding(searchBox, 9, 9, 0, 0)
    registerTransparency(searchBox, 0.17)

    local minimizeButton = create("TextButton", {
        Name = "Minimize",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -38, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        Text = "-",
        TextColor3 = Theme.Text,
        Font = Theme.FontBold,
        TextSize = 16,
        AutoButtonColor = false,
        ZIndex = 12,
    }, topbar)
    addCorner(minimizeButton, 8)

    local closeButton = create("TextButton", {
        Name = "Close",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        Text = "x",
        TextColor3 = Theme.Text,
        Font = Theme.FontBold,
        TextSize = 14,
        AutoButtonColor = false,
        ZIndex = 12,
    }, topbar)
    addCorner(closeButton, 8)

    makeDraggable(main, topbar)

    -- SIDEBAR -------------------------------------------------------------
    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, topbarHeight),
        Size = UDim2.new(0, sidebarWidth, 1, -topbarHeight),
        BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = 0.24,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, main)
    registerTransparency(sidebar, 0.06)

    create("Frame", {
        Name = "SidebarLine",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Stroke,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, sidebar)

    local tabList = create("ScrollingFrame", {
        Name = "TabList",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Accent,
        ScrollBarImageTransparency = 0.35,
        ZIndex = 11,
    }, sidebar)
    addPadding(tabList, 8, 8, 8, 8)
    create("UIListLayout", {
        Padding = UDim.new(0, 4),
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

    -- FLOATING BUTTON -----------------------------------------------------
    local floatingButton = create("TextButton", {
        Name = "FloatingButton",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 38, 0.5, 0),
        Size = UDim2.fromOffset(46, 46),
        BackgroundColor3 = Theme.Main,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Text = "R",
        TextColor3 = Theme.Accent,
        Font = Theme.FontBold,
        TextSize = 19,
        AutoButtonColor = false,
        ZIndex = 50,
    }, gui)
    addCorner(floatingButton, 23) -- hinh tron
    addStroke(floatingButton, 0.12, 1.5) -- vien trang o ngoai logo

    -- NOTIFY --------------------------------------------------------------
    local notifyHolder = create("Frame", {
        Name = "NotifyHolder",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14),
        Size = UDim2.fromOffset(290, 220),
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
    }

    local notifyOrder = 0
    function Window:Notify(options)
        options = options or {}
        notifyOrder = notifyOrder + 1

        local box = create("Frame", {
            Name = "Notify",
            LayoutOrder = notifyOrder,
            Size = UDim2.fromOffset(272, 54),
            BackgroundColor3 = Theme.Main,
            BackgroundTransparency = 0.14,
            BorderSizePixel = 0,
            ZIndex = 100,
        }, notifyHolder)
        addCorner(box, 10)
        addStroke(box, 0.55, 1, Theme.Accent)

        create("Frame", {
            Position = UDim2.fromOffset(0, 10),
            Size = UDim2.fromOffset(3, 34),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 101,
        }, box)

        local title = create("TextLabel", {
            Position = UDim2.fromOffset(14, 7),
            Size = UDim2.new(1, -24, 0, 19),
            BackgroundTransparency = 1,
            Text = options.Title or "Thong bao",
            TextColor3 = Theme.Text,
            Font = Theme.FontBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 101,
        }, box)

        local body = create("TextLabel", {
            Position = UDim2.fromOffset(14, 27),
            Size = UDim2.new(1, -24, 0, 19),
            BackgroundTransparency = 1,
            Text = options.Text or "",
            TextColor3 = Theme.SubText,
            Font = Theme.Font,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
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
        value = clamp(value, 0, 0.55)
        for _, item in ipairs(transparentFrames) do
            if item.Frame.Parent then
                item.Frame.BackgroundTransparency = clamp(value + item.Offset, 0, 0.75)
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
            mainScale.Scale = 0.97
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

    function Window:AddTab(tabName)
        tabOrder = tabOrder + 1
        local currentOrder = tabOrder

        local tabButton = create("TextButton", {
            Name = tabName,
            LayoutOrder = currentOrder,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Theme.ElementHover,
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
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(3, 18),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 13,
        }, tabButton)
        addCorner(indicator, 2)

        local tabLabel = create("TextLabel", {
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -16, 1, 0),
            BackgroundTransparency = 1,
            Text = tabName,
            TextColor3 = Theme.SubText,
            Font = Theme.FontMedium,
            TextSize = 12,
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
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.35,
            Visible = false,
            ZIndex = 11,
        }, contentHolder)
        addPadding(page, 10, 10, 10, 10)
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

        local function makeElement(height)
            local frame = create("Frame", {
                LayoutOrder = nextOrder(),
                Size = UDim2.new(1, 0, 0, height),
                BackgroundColor3 = Theme.Element,
                BackgroundTransparency = 0.32,
                BorderSizePixel = 0,
                ZIndex = 12,
            }, page)
            addCorner(frame, 8)
            addStroke(frame, 0.93, 1)
            registerTransparency(frame, 0.14)
            return frame
        end

        local function makeLabel(parent, text, widthOffset)
            return create("TextLabel", {
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -(widthOffset or 70), 1, 0),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Theme.Text,
                Font = Theme.FontMedium,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 13,
            }, parent)
        end

        function Tab:AddSection(text)
            local frame = create("Frame", {
                LayoutOrder = nextOrder(),
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 12,
            }, page)

            create("TextLabel", {
                Size = UDim2.new(0, 170, 1, 0),
                BackgroundTransparency = 1,
                Text = string.upper(text),
                TextColor3 = Theme.Accent,
                Font = Theme.FontBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 13,
            }, frame)

            create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.new(1, -178, 0, 1),
                BackgroundColor3 = Theme.Stroke,
                BackgroundTransparency = 0.92,
                BorderSizePixel = 0,
                ZIndex = 12,
            }, frame)

            registerControl(text, frame, true)
            return frame
        end

        function Tab:AddLabel(text)
            local frame = makeElement(38)
            local label = makeLabel(frame, text, 24)
            label.TextColor3 = Theme.SubText
            label.Font = Theme.Font
            label.TextWrapped = true
            label.TextTruncate = Enum.TextTruncate.None
            registerControl(text, frame)
            return frame
        end

        function Tab:AddToggle(options)
            options = options or {}
            local name = options.Name or "Toggle"
            local state = options.Default or false
            local callback = options.Callback or function() end

            local frame = makeElement(38)
            makeLabel(frame, name, 66)

            local switch = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(40, 20),
                BackgroundColor3 = state and Theme.Accent or Theme.Off,
                BackgroundTransparency = 0.05,
                BorderSizePixel = 0,
                ZIndex = 13,
            }, frame)
            addCorner(switch, 10)

            local knob = create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, state and 22 or 2, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 14,
            }, switch)
            addCorner(knob, 8)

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
                -- Doi thang sang xanh khi bat, khong qua mau vang
                tween(switch, 0.15, {
                    BackgroundColor3 = state and Theme.Accent or Theme.Off,
                })
                tween(knob, 0.15, {
                    Position = UDim2.new(0, state and 22 or 2, 0.5, 0),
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

            local frame = makeElement(38)
            makeLabel(frame, name, 44)

            create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                BackgroundTransparency = 1,
                Text = ">",
                TextColor3 = Theme.Accent,
                Font = Theme.FontBold,
                TextSize = 15,
                ZIndex = 13,
            }, frame)

            local clickArea = create("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 15,
            }, frame)

            clickArea.MouseButton1Down:Connect(function()
                tween(frame, 0.1, { BackgroundColor3 = Theme.ElementHover })
            end)
            clickArea.MouseButton1Up:Connect(function()
                tween(frame, 0.12, { BackgroundColor3 = Theme.Element })
            end)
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

            local frame = makeElement(50)

            create("TextLabel", {
                Position = UDim2.fromOffset(12, 5),
                Size = UDim2.new(1, -82, 0, 18),
                BackgroundTransparency = 1,
                Text = name,
                TextColor3 = Theme.Text,
                Font = Theme.FontMedium,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 13,
            }, frame)

            local valueLabel = create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 5),
                Size = UDim2.fromOffset(58, 18),
                BackgroundTransparency = 1,
                Text = tostring(math.floor(value)),
                TextColor3 = Theme.Accent,
                Font = Theme.FontBold,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 13,
            }, frame)

            local track = create("Frame", {
                Position = UDim2.new(0, 12, 0, 34),
                Size = UDim2.new(1, -24, 0, 5),
                BackgroundColor3 = Theme.Off,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                ZIndex = 13,
            }, frame)
            addCorner(track, 3)

            local fill = create("Frame", {
                Size = UDim2.fromScale((value - minValue) / math.max(maxValue - minValue, 1), 1),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                ZIndex = 14,
            }, track)
            addCorner(fill, 3)

            local knob = create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale((value - minValue) / math.max(maxValue - minValue, 1), 0.5),
                Size = UDim2.fromOffset(14, 14),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 15,
            }, track)
            addCorner(knob, 7)

            local Slider = {}
            function Slider:Set(newValue, fireCallback)
                value = clamp(math.floor(newValue + 0.5), minValue, maxValue)
                local ratio = (value - minValue) / math.max(maxValue - minValue, 1)
                fill.Size = UDim2.fromScale(ratio, 1)
                knob.Position = UDim2.fromScale(ratio, 0.5)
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
                local ratio = clamp(
                    (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1),
                    0,
                    1
                )
                Slider:Set(minValue + ((maxValue - minValue) * ratio))
            end

            local hitbox = create("TextButton", {
                Position = UDim2.new(0, 0, 0, 24),
                Size = UDim2.new(1, 0, 0, 26),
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

            local frame = makeElement(38)
            frame.ClipsDescendants = true
            makeLabel(frame, name, 150)

            local selectedLabel = create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -34, 0, 0),
                Size = UDim2.fromOffset(112, 38),
                BackgroundTransparency = 1,
                Text = tostring(selected),
                TextColor3 = Theme.Accent,
                Font = Theme.FontMedium,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 13,
            }, frame)

            local arrow = create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -10, 0, 0),
                Size = UDim2.fromOffset(18, 38),
                BackgroundTransparency = 1,
                Text = "v",
                TextColor3 = Theme.SubText,
                Font = Theme.FontBold,
                TextSize = 12,
                ZIndex = 13,
            }, frame)

            local list = create("Frame", {
                Position = UDim2.fromOffset(8, 42),
                Size = UDim2.new(1, -16, 0, #values * 32),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 13,
            }, frame)
            create("UIListLayout", {
                Padding = UDim.new(0, 4),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, list)

            local Dropdown = {}
            local function closeList()
                opened = false
                arrow.Text = "v"
                tween(frame, 0.16, { Size = UDim2.new(1, 0, 0, 38) })
                task.delay(0.16, function()
                    if not opened then
                        list.Visible = false
                    end
                end)
            end

            function Dropdown:Set(value, fireCallback)
                selected = value
                selectedLabel.Text = tostring(value)
                Library.Flags[name] = value
                if fireCallback ~= false then
                    task.spawn(function()
                        pcall(callback, value)
                    end)
                end
            end

            function Dropdown:Get()
                return selected
            end

            for index, value in ipairs(values) do
                local optionButton = create("TextButton", {
                    LayoutOrder = index,
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundColor3 = Theme.Sidebar,
                    BackgroundTransparency = 0.22,
                    BorderSizePixel = 0,
                    Text = tostring(value),
                    TextColor3 = Theme.Text,
                    Font = Theme.Font,
                    TextSize = 12,
                    AutoButtonColor = false,
                    ZIndex = 14,
                }, list)
                addCorner(optionButton, 7)

                optionButton.MouseButton1Click:Connect(function()
                    Dropdown:Set(value)
                    closeList()
                end)
            end

            local clickArea = create("TextButton", {
                Size = UDim2.new(1, 0, 0, 38),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 15,
            }, frame)

            clickArea.MouseButton1Click:Connect(function()
                opened = not opened
                if opened then
                    list.Visible = true
                    arrow.Text = "^"
                    tween(frame, 0.16, {
                        Size = UDim2.new(1, 0, 0, 46 + (#values * 36)),
                    })
                else
                    closeList()
                end
            end)

            Library.Flags[name] = selected
            registerControl(name, frame)
            return Dropdown
        end

        function Tab:AddInput(options)
            options = options or {}
            local name = options.Name or "Input"
            local callback = options.Callback or function() end

            local frame = makeElement(38)
            makeLabel(frame, name, 150)

            local box = create("TextBox", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(128, 28),
                BackgroundColor3 = Theme.Sidebar,
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                PlaceholderText = options.Placeholder or "Nhap...",
                PlaceholderColor3 = Theme.SubText,
                Text = options.Default or "",
                TextColor3 = Theme.Text,
                Font = Theme.Font,
                TextSize = 12,
                ClearTextOnFocus = false,
                ZIndex = 13,
            }, frame)
            addCorner(box, 7)
            addPadding(box, 8, 8, 0, 0)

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
            for _, otherTab in ipairs(Window.Tabs) do
                local isSelected = otherTab == Tab
                otherTab.Page.Visible = isSelected
                otherTab.Indicator.Visible = isSelected
                otherTab.Label.TextColor3 = isSelected and Theme.Text or Theme.SubText
                otherTab.Label.Font = isSelected and Theme.FontBold or Theme.FontMedium
                tween(otherTab.Button, 0.15, {
                    BackgroundTransparency = isSelected and 0.28 or 1,
                })
            end
            Window.CurrentTab = Tab
            searchBox.Text = ""
            applySearch()
        end

        Tab.Indicator = indicator
        Tab.Label = tabLabel
        Tab.Select = selectTab

        tabButton.MouseButton1Click:Connect(selectTab)
        table.insert(Window.Tabs, Tab)

        if #Window.Tabs == 1 then
            selectTab()
        end

        return Tab
    end

    return Window
end

--====================================================================--
-- VI DU SU DUNG / DEMO
--====================================================================--

local Window = Library:CreateWindow({
    Name = "Realkid : Blox Fruit",
    Subtitle = "Redz Style - Mobile",
})

local FarmTab = Window:AddTab("Farm")
FarmTab:AddSection("Auto Farm")
FarmTab:AddToggle({
    Name = "Auto Farm Level",
    Default = false,
    Callback = function(state)
        print("Auto Farm Level:", state)
    end,
})
FarmTab:AddToggle({
    Name = "Auto Quest",
    Default = false,
    Callback = function(state)
        print("Auto Quest:", state)
    end,
})
FarmTab:AddDropdown({
    Name = "Select Weapon",
    Options = { "Melee", "Sword", "Blox Fruit", "Gun" },
    Default = "Blox Fruit",
    Callback = function(value)
        print("Weapon:", value)
    end,
})
FarmTab:AddSlider({
    Name = "Farm Distance",
    Min = 5,
    Max = 30,
    Default = 12,
    Callback = function(value)
        print("Farm Distance:", value)
    end,
})
FarmTab:AddSection("Bring Mob")
FarmTab:AddToggle({
    Name = "Bring Mob",
    Default = false,
    Callback = function(state)
        print("Bring Mob:", state)
    end,
})
FarmTab:AddSlider({
    Name = "Bring Radius",
    Min = 50,
    Max = 350,
    Default = 200,
    Callback = function(value)
        print("Bring Radius:", value)
    end,
})

local CombatTab = Window:AddTab("Combat Settings")
CombatTab:AddSection("Combat")
CombatTab:AddToggle({
    Name = "Fast Attack",
    Callback = function(state) print("Fast Attack:", state) end,
})
CombatTab:AddToggle({
    Name = "Auto Haki",
    Callback = function(state) print("Auto Haki:", state) end,
})
CombatTab:AddSlider({
    Name = "Attack Distance",
    Min = 10,
    Max = 100,
    Default = 60,
    Callback = function(value) print("Attack Distance:", value) end,
})

-- Giu du tab theo file Kasumi ban gui, sidebar cuon duoc nen khong bi mat tab
local otherTabs = {
    "Hop Farm",
    "Priority",
    "Auto Level 3000",
    "Christmas Event",
    "Quest And Item",
    "Stack Farming",
    "PVP",
    "Fishing/Slap Fish",
    "Esp",
    "Fruits / Raid",
    "Teleport Island",
    "Stats",
    "Upgrade Race",
    "Sea Event",
    "Draco/Prehistoric",
    "Shop",
    "Server",
}

for _, tabName in ipairs(otherTabs) do
    local tab = Window:AddTab(tabName)
    tab:AddSection(tabName)
    tab:AddToggle({
        Name = "Enable " .. tabName,
        Callback = function(state)
            print(tabName .. ":", state)
        end,
    })
    tab:AddLabel("Cho nay de gan chuc nang that vao sau.")
end

local DiscordTab = Window:AddTab("Discord")
DiscordTab:AddSection("Community")
DiscordTab:AddLabel("Bam nut duoi de copy link Discord.")
DiscordTab:AddButton({
    Name = "Copy Discord Link",
    Callback = function()
        local link = "https://discord.gg/Qnu2N8kwt"
        if setclipboard then
            setclipboard(link)
        elseif toclipboard then
            toclipboard(link)
        end
        Window:Notify({
            Title = "Discord",
            Text = "Da copy link Discord",
            Duration = 3,
        })
    end,
})

local SettingsTab = Window:AddTab("Settings")
SettingsTab:AddSection("Interface")
SettingsTab:AddSlider({
    Name = "UI Transparency",
    Min = 5,
    Max = 45,
    Default = 18,
    Callback = function(value)
        Window:SetTransparency(value / 100)
    end,
})
SettingsTab:AddToggle({
    Name = "Floating Button",
    Default = true,
    Callback = function(state)
        Window.FloatingButton.Visible = state
    end,
})
SettingsTab:AddButton({
    Name = "Hide UI",
    Callback = function()
        Window:ToggleUI(false)
    end,
})
SettingsTab:AddButton({
    Name = "Destroy UI",
    Callback = function()
        Window:Destroy()
    end,
})

local WebhookTab = Window:AddTab("Discord Webhook")
WebhookTab:AddSection("Webhook")
WebhookTab:AddInput({
    Name = "Webhook URL",
    Placeholder = "Paste URL...",
    Callback = function(text)
        print("Webhook:", text)
    end,
})
WebhookTab:AddToggle({
    Name = "Send Webhook",
    Callback = function(state)
        print("Send Webhook:", state)
    end,
})

Window:Notify({
    Title = "Realkid Hub",
    Text = "Giao dien da tai xong",
    Duration = 3,
})

return Library
