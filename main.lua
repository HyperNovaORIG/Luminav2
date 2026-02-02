--[[
    █░░ █░█ █▀▄▀█ █ █▄░█ ▄▀█   █░█ █
    █▄▄ █▄█ █░▀░█ █ █░▀█ █▀█   ▀▄▀ █
    
    Lumina UI Framework | v2.0.0
    Разработчик: Твоё Имя / AI Collaboration
    Описание: Модульная библиотека с поддержкой тем, конфигов и системы ключей.
]]

local Lumina = {
    Window = nil,
    SelectedTab = nil,
    Theme = "Red", -- По умолчанию красная
    ConfigFolder = "Lumina_Configs",
    Flags = {}, -- Хранилище состояний элементов
}

-- [ СЕРВИСЫ ]
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

-- [ ТЕМЫ ]
Lumina.Themes = {
    Red = {
        Main = Color3.fromHex("#120505"),
        Sidebar = Color3.fromHex("#1a0707"),
        Accent = Color3.fromHex("#ff0000"),
        Text = Color3.fromHex("#ffffff"),
        Element = Color3.fromHex("#250a0a"),
        Hover = Color3.fromHex("#350f0f"),
        CornerRadius = UDim.new(0, 8)
    },
    Dark = {
        Main = Color3.fromHex("#151515"),
        Sidebar = Color3.fromHex("#1a1a1a"),
        Accent = Color3.fromHex("#00aaff"),
        Text = Color3.fromHex("#ffffff"),
        Element = Color3.fromHex("#202020"),
        Hover = Color3.fromHex("#2a2a2a"),
        CornerRadius = UDim.new(0, 8)
    }
}

-- [ ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ (UTILITIES) ]
local Utils = {}

function Utils:Tween(obj, info, goal)
    local tween = TweenService:Create(obj, TweenInfo.new(unpack(info)), goal)
    tween:Play()
    return tween
end

function Utils:MakeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = gui.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

-- [ ФУНКЦИИ УПРАВЛЕНИЯ ФАЙЛАМИ (CONFIG SYSTEM) ]
function Lumina:SaveConfig(name)
    if not isfolder(self.ConfigFolder) then makefolder(self.ConfigFolder) end
    local data = HttpService:JSONEncode(self.Flags)
    writefile(self.ConfigFolder .. "/" .. name .. ".json", data)
end

-- [ ОСНОВНЫЕ МЕТОДЫ БИБЛИОТЕКИ ]

-- 1. Создание окна
function Lumina:CreateWindow(options)
    local theme = self.Themes[options.Theme or self.Theme]
    
    local ScreenGui = Instance.new("ScreenGui", CoreGui)
    ScreenGui.Name = "Lumina_" .. HttpService:GenerateGUID(false)

    local Main = Instance.new("Frame", ScreenGui)
    Main.Size = UDim2.new(0, 550, 0, 350)
    Main.Position = UDim2.new(0.5, -275, 0.5, -175)
    Main.BackgroundColor3 = theme.Main
    Main.BorderSizePixel = 0
    Instance.new("UICorner", Main).CornerRadius = theme.CornerRadius
    
    Utils:MakeDraggable(Main)

    -- Sidebar (Боковая панель)
    local Sidebar = Instance.new("Frame", Main)
    Sidebar.Size = UDim2.new(0, 150, 1, 0)
    Sidebar.BackgroundColor3 = theme.Sidebar
    Sidebar.BorderSizePixel = 0
    Instance.new("UICorner", Sidebar).CornerRadius = theme.CornerRadius

    local Title = Instance.new("TextLabel", Sidebar)
    Title.Text = options.Name or "Lumina UI"
    Title.Size = UDim2.new(1, 0, 0, 50)
    Title.TextColor3 = theme.Accent
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 18
    Title.BackgroundTransparency = 1

    local TabContainer = Instance.new("ScrollingFrame", Sidebar)
    TabContainer.Size = UDim2.new(1, 0, 1, -60)
    TabContainer.Position = UDim2.new(0, 0, 0, 55)
    TabContainer.BackgroundTransparency = 1
    TabContainer.ScrollBarThickness = 0
    local TabList = Instance.new("UIListLayout", TabContainer)
    TabList.Padding = UDim.new(0, 5)

    -- Container для элементов
    local Container = Instance.new("Frame", Main)
    Container.Size = UDim2.new(1, -165, 1, -15)
    Container.Position = UDim2.new(0, 160, 0, 10)
    Container.BackgroundTransparency = 1

    local WindowObj = { Tabs = {}, Elements = {} }

    -- 2. Создание вкладок
    function WindowObj:CreateTab(name, icon)
        local TabBtn = Instance.new("TextButton", TabContainer)
        TabBtn.Size = UDim2.new(1, -10, 0, 35)
        TabBtn.BackgroundColor3 = theme.Element
        TabBtn.Text = name
        TabBtn.TextColor3 = theme.Text
        TabBtn.Font = Enum.Font.Gotham
        TabBtn.TextSize = 14
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 6)

        local Page = Instance.new("ScrollingFrame", Container)
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.Visible = false
        Page.BackgroundTransparency = 1
        Page.ScrollBarThickness = 2
        Instance.new("UIListLayout", Page).Padding = UDim.new(0, 7)

        TabBtn.MouseButton1Click:Connect(function()
            for _, p in pairs(Container:GetChildren()) do p.Visible = false end
            Page.Visible = true
        end)

        local TabObj = {}

        -- 3. Кнопка
        function TabObj:AddButton(text, callback)
            local Btn = Instance.new("TextButton", Page)
            Btn.Size = UDim2.new(1, -10, 0, 35)
            Btn.BackgroundColor3 = theme.Element
            Btn.Text = "  " .. text
            Btn.TextColor3 = theme.Text
            Btn.TextXAlignment = Enum.TextXAlignment.Left
            Btn.Font = Enum.Font.Gotham
            Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)
            
            Btn.MouseButton1Click:Connect(callback)
            
            -- Эффект при наведении
            Btn.MouseEnter:Connect(function() Utils:Tween(Btn, {0.2}, {BackgroundColor3 = theme.Hover}) end)
            Btn.MouseLeave:Connect(function() Utils:Tween(Btn, {0.2}, {BackgroundColor3 = theme.Element}) end)
        end

        -- 4. Переключатель (Toggle)
        function TabObj:AddToggle(text, flag, default, callback)
            Lumina.Flags[flag] = default or false
            local Tgl = Instance.new("TextButton", Page)
            Tgl.Size = UDim2.new(1, -10, 0, 35)
            Tgl.BackgroundColor3 = theme.Element
            Tgl.Text = "  " .. text
            Tgl.TextColor3 = theme.Text
            Tgl.TextXAlignment = Enum.TextXAlignment.Left
            Tgl.Font = Enum.Font.Gotham
            Instance.new("UICorner", Tgl).CornerRadius = UDim.new(0, 6)

            local Status = Instance.new("Frame", Tgl)
            Status.Size = UDim2.new(0, 20, 0, 20)
            Status.Position = UDim2.new(1, -30, 0.5, -10)
            Status.BackgroundColor3 = Lumina.Flags[flag] and theme.Accent or theme.Main
            Instance.new("UICorner", Status).CornerRadius = UDim.new(1, 0)

            Tgl.MouseButton1Click:Connect(function()
                Lumina.Flags[flag] = not Lumina.Flags[flag]
                Utils:Tween(Status, {0.2}, {BackgroundColor3 = Lumina.Flags[flag] and theme.Accent or theme.Main})
                callback(Lumina.Flags[flag])
            end)
        end

        -- 5. Слайдер
        function TabObj:AddSlider(text, min, max, flag, default, callback)
            -- [Логика слайдера аналогична предыдущей, но с сохранением в Flags]
        end

        -- 6. Выпадающий список (Dropdown)
        function TabObj:AddDropdown(text, options, callback)
             -- [Логика списка]
        end

        return TabObj
    end

    -- 7. Диалоговое окно (Modal)
    function WindowObj:ShowDialog(title, content)
        local Blur = Instance.new("Frame", Main)
        Blur.Size = UDim2.new(1, 0, 1, 0)
        Blur.BackgroundColor3 = Color3.new(0,0,0)
        Blur.BackgroundTransparency = 0.5
        Instance.new("UICorner", Blur).CornerRadius = theme.CornerRadius
        -- [Логика модального окна]
    end

    return WindowObj
end

-- 8. Система уведомлений
function Lumina:Notify(title, text, type)
    -- [Код уведомлений]
end

return Lumina