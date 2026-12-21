--[[
    Obsidian x Linoria Mobile UI Library
    Optimized for Mobile Executors (Size: 350x250)
    Supports: Double Borders, Top Tabs with Emoji, Zigzag Groupboxes, ColorPicker, Background Image
]]

local InputService = game:GetService('UserInputService')
local TextService = game:GetService('TextService')
local CoreGui = game:GetService('CoreGui')
local Teams = game:GetService('Teams')
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService')
local HttpService = game:GetService('HttpService')

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end

local ScreenGui = Instance.new('ScreenGui')
ScreenGui.Name = 'ObsidianLinoria_Mobile'
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

pcall(function()
    ProtectGui(ScreenGui)
    ScreenGui.Parent = (gethui and gethui()) or CoreGui
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild('PlayerGui')
end

local Toggles = {}
local Options = {}

getgenv().Toggles = Toggles
getgenv().Options = Options

local Library = {
    Registry = {},
    RegistryMap = {},
    HudRegistry = {},

    -- Obsidian & Linoria Color Scheme
    FontColor = Color3.fromRGB(240, 240, 240),
    MainColor = Color3.fromRGB(22, 22, 26),
    BackgroundColor = Color3.fromRGB(15, 15, 18),
    AccentColor = Color3.fromRGB(130, 87, 229), -- Obsidian Purple Accent
    OutlineColor = Color3.fromRGB(52, 52, 60),  -- Linoria Grey Line
    Black = Color3.fromRGB(0, 0, 0),            -- Linoria Black Line
    EmojiColor = Color3.fromRGB(170, 130, 255),
    ToggleBtnColor = Color3.fromRGB(130, 87, 229),

    -- Background Image (Anime character support e.g., Marin Kitagawa rbxassetid)
    BackgroundImage = "",
    BackgroundImageTransparency = 0.85,

    Font = Enum.Font.Code,
    OpenedFrames = {},
    DependencyBoxes = {},

    Signals = {},
    ScreenGui = ScreenGui,
    ToggleKeybind = Enum.KeyCode.RightControl,
    WindowVisible = true,
}

-- Utility Functions
function Library:SafeCallback(f, ...)
    if (not f) then return end
    local success, err = pcall(f, ...)
    if not success then
        warn('[ObsidianLinoria Error]:', err)
    end
end

function Library:AttemptSave()
    if Library.SaveManager then
        Library.SaveManager:Save()
    end
end

function Library:Create(Class, Properties)
    local _Instance = (typeof(Class) == 'string') and Instance.new(Class) or Class
    for Property, Value in next, Properties do
        _Instance[Property] = Value
    end
    return _Instance
end

function Library:AddToRegistry(Instance, Properties, IsHud)
    local Idx = #Library.Registry + 1
    local Data = {
        Instance = Instance,
        Properties = Properties,
        Idx = Idx,
    }
    table.insert(Library.Registry, Data)
    Library.RegistryMap[Instance] = Data
    if IsHud then
        table.insert(Library.HudRegistry, Data)
    end
end

function Library:RemoveFromRegistry(Instance)
    local Data = Library.RegistryMap[Instance]
    if Data then
        for Idx = #Library.Registry, 1, -1 do
            if Library.Registry[Idx] == Data then
                table.remove(Library.Registry, Idx)
            end
        end
        for Idx = #Library.HudRegistry, 1, -1 do
            if Library.HudRegistry[Idx] == Data then
                table.remove(Library.HudRegistry, Idx)
            end
        end
        Library.RegistryMap[Instance] = nil
    end
end

function Library:UpdateColorsUsingRegistry()
    for Idx, Object in next, Library.Registry do
        for Property, ColorIdx in next, Object.Properties do
            if type(ColorIdx) == 'string' then
                Object.Instance[Property] = Library[ColorIdx]
            elseif type(ColorIdx) == 'function' then
                Object.Instance[Property] = ColorIdx()
            end
        end
    end
end

function Library:GiveSignal(Signal)
    table.insert(Library.Signals, Signal)
end

function Library:Unload()
    for Idx = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Idx)
        if Connection and Connection.Disconnect then
            Connection:Disconnect()
        end
    end
    if Library.OnUnload then
        Library.OnUnload()
    end
    ScreenGui:Destroy()
end

function Library:OnUnload(Callback)
    Library.OnUnload = Callback
end

-- Mobile & PC Friendly Draggable Function
function Library:MakeDraggable(Instance, Cutoff)
    Instance.Active = true
    local Dragging, DragInput, DragStart, StartPos

    Instance.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            if Cutoff then
                local LocalY = Input.Position.Y - Instance.AbsolutePosition.Y
                if LocalY > Cutoff then return end
            end
            Dragging = true
            DragStart = Input.Position
            StartPos = Instance.Position

            Input.Changed:Connect(function()
                if Input.UserInputState == Enum.UserInputState.End then
                    Dragging = false
                end
            end)
        end
    end)

    Instance.InputChanged:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
            DragInput = Input
        end
    end)

    Library:GiveSignal(InputService.InputChanged:Connect(function(Input)
        if Input == DragInput and Dragging then
            local Delta = Input.Position - DragStart
            Instance.Position = UDim2.new(
                StartPos.X.Scale,
                StartPos.X.Offset + Delta.X,
                StartPos.Y.Scale,
                StartPos.Y.Offset + Delta.Y
            )
        end
    end))
end

-- Linoria Double Border Helper (Outer Black Line + Inner Grey Line)
function Library:ApplyDoubleBorder(ParentFrame, MainColorKey)
    MainColorKey = MainColorKey or 'MainColor'
    ParentFrame.BackgroundColor3 = Library.Black
    ParentFrame.BorderSizePixel = 0

    local Inner = Library:Create('Frame', {
        Name = 'InnerBorder',
        BackgroundColor3 = Library[MainColorKey],
        BorderColor3 = Library.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        BorderSizePixel = 1,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        Parent = ParentFrame
    })

    Library:AddToRegistry(ParentFrame, { BackgroundColor3 = 'Black' })
    Library:AddToRegistry(Inner, { BackgroundColor3 = MainColorKey, BorderColor3 = 'OutlineColor' })
    return Inner
end

function Library:GetTextBounds(Text, Font, Size, Resolution)
    local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080))
    return Bounds.X, Bounds.Y
end

function Library:CreateLabel(Properties, IsHud)
    local _Instance = Library:Create('TextLabel', {
        BackgroundTransparency = 1,
        Font = Library.Font,
        TextColor3 = Library.FontColor,
        TextSize = 12,
        TextStrokeTransparency = 0.5,
        TextStrokeColor3 = Color3.new(0, 0, 0),
    })
    Library:AddToRegistry(_Instance, { TextColor3 = 'FontColor' }, IsHud)
    for k, v in next, Properties do
        _Instance[k] = v
    end
    return _Instance
end

function Library:CreatePopupFrame(AnchorElement, Size)
    local Outer = Library:Create('Frame', {
        BackgroundColor3 = Library.Black,
        BorderSizePixel = 0,
        Size = Size,
        Visible = false,
        ZIndex = 100,
        Parent = ScreenGui
    })
    local Inner = Library:ApplyDoubleBorder(Outer, 'MainColor')
    Inner.ZIndex = 101
    return Outer, Inner
end

-- Base Addons (ColorPicker & KeyPicker)
local BaseAddons = {}
do
    local Funcs = {}

    function Funcs:AddColorPicker(Idx, Info)
        local ParentObj = self
        local ToggleLabel = self.TextLabel

        local ColorPicker = {
            Value = Info.Default or Color3.new(1, 1, 1),
            Transparency = Info.Transparency or 0,
            Type = 'ColorPicker',
            Title = Info.Title or 'Color Picker',
            Callback = Info.Callback or function() end,
        }

        local function SetHSVFromRGB(Color)
            local H, S, V = Color3.toHSV(Color)
            ColorPicker.Hue = H
            ColorPicker.Sat = S
            ColorPicker.Vib = V
        end
        SetHSVFromRGB(ColorPicker.Value)

        local DisplayFrame = Library:Create('TextButton', {
            BackgroundColor3 = ColorPicker.Value,
            BorderColor3 = Library.Black,
            BorderSizePixel = 1,
            Size = UDim2.new(0, 22, 0, 12),
            Position = UDim2.new(1, -24, 0.5, -6),
            Text = '',
            AutoButtonColor = false,
            ZIndex = 6,
            Parent = ToggleLabel
        })

        local DisplayOutline = Library:Create('UIStroke', {
            Color = Library.OutlineColor,
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = DisplayFrame
        })
        Library:AddToRegistry(DisplayOutline, { Color = 'OutlineColor' })

        -- Picker Popup Window (Mobile Friendly Size)
        local PickerOuter, PickerInner = Library:CreatePopupFrame(DisplayFrame, UDim2.new(0, 175, 0, 165))
        Library:MakeDraggable(PickerOuter, 20)

        local TitleLabel = Library:CreateLabel({
            Size = UDim2.new(1, -8, 0, 16),
            Position = UDim2.new(0, 4, 0, 2),
            Text = ColorPicker.Title,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 102,
            Parent = PickerInner
        })

        local CloseBtn = Library:Create('TextButton', {
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(1, -18, 0, 2),
            BackgroundTransparency = 1,
            Text = 'X',
            TextColor3 = Library.FontColor,
            Font = Library.Font,
            TextSize = 11,
            ZIndex = 103,
            Parent = PickerInner
        })

        -- Sat/Vib Map
        local SatVibMap = Library:Create('ImageButton', {
            BorderColor3 = Library.OutlineColor,
            BorderSizePixel = 1,
            Position = UDim2.new(0, 6, 0, 22),
            Size = UDim2.new(0, 130, 0, 115),
            AutoButtonColor = false,
            Image = 'rbxassetid://4155801252',
            BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1),
            ZIndex = 102,
            Parent = PickerInner
        })

        local SatVibCursor = Library:Create('Frame', {
            Size = UDim2.new(0, 6, 0, 6),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 1,
            ZIndex = 104,
            Parent = SatVibMap
        })

        -- Hue Slider
        local HueSelector = Library:Create('ImageButton', {
            BorderColor3 = Library.OutlineColor,
            BorderSizePixel = 1,
            Position = UDim2.new(0, 144, 0, 22),
            Size = UDim2.new(0, 20, 0, 115),
            AutoButtonColor = false,
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 102,
            Parent = PickerInner
        })

        local HueGrad = Library:Create('UIGradient', {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
            }),
            Parent = HueSelector
        })

        local HueCursor = Library:Create('Frame', {
            Size = UDim2.new(1, 2, 0, 3),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, ColorPicker.Hue, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 1,
            ZIndex = 104,
            Parent = HueSelector
        })

        local HexBox = Library:Create('TextBox', {
            Position = UDim2.new(0, 6, 0, 141),
            Size = UDim2.new(1, -12, 0, 16),
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderSizePixel = 1,
            Font = Library.Font,
            TextSize = 11,
            TextColor3 = Library.FontColor,
            Text = '#' .. ColorPicker.Value:ToHex(),
            ZIndex = 102,
            Parent = PickerInner
        })
        Library:AddToRegistry(HexBox, { BackgroundColor3 = 'BackgroundColor', BorderColor3 = 'OutlineColor', TextColor3 = 'FontColor' })

        function ColorPicker:Display()
            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)
            SatVibMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            DisplayFrame.BackgroundColor3 = ColorPicker.Value
            SatVibCursor.Position = UDim2.new(ColorPicker.Sat, 0, 1 - ColorPicker.Vib, 0)
            HueCursor.Position = UDim2.new(0.5, 0, ColorPicker.Hue, 0)
            HexBox.Text = '#' .. ColorPicker.Value:ToHex()
            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
        end

        function ColorPicker:SetValueRGB(Color)
            SetHSVFromRGB(Color)
            ColorPicker:Display()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
            local oldCb = ColorPicker.Callback
            ColorPicker.Callback = function(v)
                oldCb(v)
                Func(v)
            end
        end

        -- Touch/Mouse Handling for SatVibMap
        local PickingSat = false
        local function UpdateSat(InputPos)
            local RelX = math.clamp((InputPos.X - SatVibMap.AbsolutePosition.X) / SatVibMap.AbsoluteSize.X, 0, 1)
            local RelY = math.clamp((InputPos.Y - SatVibMap.AbsolutePosition.Y) / SatVibMap.AbsoluteSize.Y, 0, 1)
            ColorPicker.Sat = RelX
            ColorPicker.Vib = 1 - RelY
            ColorPicker:Display()
        end

        SatVibMap.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                PickingSat = true
                UpdateSat(Input.Position)
            end
        end)

        -- Touch/Mouse Handling for HueSelector
        local PickingHue = false
        local function UpdateHue(InputPos)
            local RelY = math.clamp((InputPos.Y - HueSelector.AbsolutePosition.Y) / HueSelector.AbsoluteSize.Y, 0, 1)
            ColorPicker.Hue = RelY
            ColorPicker:Display()
        end

        HueSelector.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                PickingHue = true
                UpdateHue(Input.Position)
            end
        end)

        Library:GiveSignal(InputService.InputChanged:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                if PickingSat then UpdateSat(Input.Position) end
                if PickingHue then UpdateHue(Input.Position) end
            end
        end))

        Library:GiveSignal(InputService.InputEnded:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                PickingSat = false
                PickingHue = false
            end
        end))

        HexBox.FocusLost:Connect(function()
            local ok, col = pcall(function() return Color3.fromHex(HexBox.Text) end)
            if ok and col then
                ColorPicker:SetValueRGB(col)
            else
                HexBox.Text = '#' .. ColorPicker.Value:ToHex()
            end
        end)

        DisplayFrame.MouseButton1Click:Connect(function()
            PickerOuter.Visible = not PickerOuter.Visible
            if PickerOuter.Visible then
                PickerOuter.Position = UDim2.new(0.5, -87, 0.5, -82)
            end
        end)

        CloseBtn.MouseButton1Click:Connect(function()
            PickerOuter.Visible = false
        end)

        Options[Idx] = ColorPicker
        return self
    end

    function Funcs:AddKeyPicker(Idx, Info)
        local ToggleLabel = self.TextLabel
        local KeyPicker = {
            Value = Info.Default or 'RightControl',
            Type = 'KeyPicker',
            Mode = Info.Mode or 'Toggle',
            Callback = Info.Callback or function() end,
        }

        local KeyBtn = Library:Create('TextButton', {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderSizePixel = 1,
            Size = UDim2.new(0, 46, 0, 14),
            Position = UDim2.new(1, -48, 0.5, -7),
            Text = '[' .. tostring(KeyPicker.Value) .. ']',
            TextColor3 = Library.FontColor,
            Font = Library.Font,
            TextSize = 10,
            ZIndex = 6,
            Parent = ToggleLabel
        })
        Library:AddToRegistry(KeyBtn, { BackgroundColor3 = 'BackgroundColor', BorderColor3 = 'OutlineColor', TextColor3 = 'FontColor' })

        local Picking = false
        KeyBtn.MouseButton1Click:Connect(function()
            Picking = true
            KeyBtn.Text = '[...]'
        end)

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input, GameProcessed)
            if Picking and Input.UserInputType == Enum.UserInputType.Keyboard then
                Picking = false
                KeyPicker.Value = Input.KeyCode.Name
                KeyBtn.Text = '[' .. KeyPicker.Value .. ']'
                if Info.MenuKeybind then
                    Library.ToggleKeybind = Input.KeyCode
                end
                Library:SafeCallback(KeyPicker.Callback, Input.KeyCode)
            end
        end))

        function KeyPicker:SetValue(Val)
            local KeyName = typeof(Val) == 'EnumItem' and Val.Name or tostring(Val)
            KeyPicker.Value = KeyName
            KeyBtn.Text = '[' .. KeyName .. ']'
            if Info.MenuKeybind and Enum.KeyCode[KeyName] then
                Library.ToggleKeybind = Enum.KeyCode[KeyName]
            end
        end

        Options[Idx] = KeyPicker
        return self
    end

    BaseAddons.__index = Funcs
end

-- Base Groupbox Elements
local BaseGroupbox = {}
do
    local Funcs = {}

    function Funcs:AddLabel(Text, DoesWrap)
        local Label = {}
        local TextLabel = Library:CreateLabel({
            Size = UDim2.new(1, -6, 0, DoesWrap and 24 or 14),
            Text = Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = DoesWrap or false,
            ZIndex = 5,
            Parent = self.Container
        })
        Label.TextLabel = TextLabel

        function Label:SetText(NewText)
            TextLabel.Text = NewText
        end

        setmetatable(Label, BaseAddons)
        self:Resize()
        return Label
    end

    function Funcs:AddDivider()
        local DividerOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 3),
            ZIndex = 5,
            Parent = self.Container
        })
        local DividerInner = Library:Create('Frame', {
            BackgroundColor3 = Library.OutlineColor,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, 1),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 6,
            Parent = DividerOuter
        })
        Library:AddToRegistry(DividerOuter, { BackgroundColor3 = 'Black' })
        Library:AddToRegistry(DividerInner, { BackgroundColor3 = 'OutlineColor' })
        self:Resize()
    end

    function Funcs:AddToggle(Idx, Info)
        local Toggle = {
            Value = Info.Default or false,
            Type = 'Toggle',
            Callback = Info.Callback or function() end,
        }

        local Holder = Library:Create('TextButton', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 16),
            Text = '',
            ZIndex = 5,
            Parent = self.Container
        })

        local BoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0.5, -6),
            Size = UDim2.new(0, 12, 0, 12),
            ZIndex = 6,
            Parent = Holder
        })
        local BoxInner = Library:Create('Frame', {
            BackgroundColor3 = Toggle.Value and Library.AccentColor or Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderSizePixel = 1,
            Position = UDim2.new(0, 1, 0, 1),
            Size = UDim2.new(1, -2, 1, -2),
            ZIndex = 7,
            Parent = BoxOuter
        })
        Library:AddToRegistry(BoxOuter, { BackgroundColor3 = 'Black' })
        Library:AddToRegistry(BoxInner, { BorderColor3 = 'OutlineColor' })

        local Label = Library:CreateLabel({
            Position = UDim2.new(0, 18, 0, 0),
            Size = UDim2.new(1, -18, 1, 0),
            Text = Info.Text or Idx,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = Holder
        })
        Toggle.TextLabel = Label

        function Toggle:Display()
            BoxInner.BackgroundColor3 = Toggle.Value and Library.AccentColor or Library.MainColor
        end

        function Toggle:SetValue(Bool)
            Toggle.Value = Bool
            Toggle:Display()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
        end

        function Toggle:OnChanged(Func)
            local old = Toggle.Callback
            Toggle.Callback = function(v)
                old(v)
                Func(v)
            end
        end

        Holder.MouseButton1Click:Connect(function()
            Toggle:SetValue(not Toggle.Value)
        end)

        setmetatable(Toggle, BaseAddons)
        Toggles[Idx] = Toggle
        self:Resize()
        return Toggle
    end

    function Funcs:AddButton(Text, Func)
        local Button = {}
        local Outer = Library:Create('TextButton', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 20),
            Text = '',
            AutoButtonColor = false,
            ZIndex = 5,
            Parent = self.Container
        })
        local Inner = Library:ApplyDoubleBorder(Outer, 'MainColor')
        Inner.ZIndex = 6

        local Label = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            Text = Text,
            ZIndex = 7,
            Parent = Inner
        })

        Outer.MouseButton1Click:Connect(function()
            Inner.BackgroundColor3 = Library.AccentColor
            task.delay(0.12, function()
                Inner.BackgroundColor3 = Library.MainColor
            end)
            Library:SafeCallback(Func)
        end)

        self:Resize()
        return Button
    end

    function Funcs:AddSlider(Idx, Info)
        local Slider = {
            Value = Info.Default or Info.Min or 0,
            Min = Info.Min or 0,
            Max = Info.Max or 100,
            Rounding = Info.Rounding or 0,
            Type = 'Slider',
            Callback = Info.Callback or function() end,
        }

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 26),
            ZIndex = 5,
            Parent = self.Container
        })

        local Title = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 12),
            Text = Info.Text or Idx,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = Holder
        })

        local BarOuter = Library:Create('TextButton', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, 14),
            Size = UDim2.new(1, 0, 0, 11),
            Text = '',
            AutoButtonColor = false,
            ZIndex = 6,
            Parent = Holder
        })

        local BarInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderSizePixel = 1,
            Position = UDim2.new(0, 1, 0, 1),
            Size = UDim2.new(1, -2, 1, -2),
            ZIndex = 7,
            Parent = BarOuter
        })
        Library:AddToRegistry(BarOuter, { BackgroundColor3 = 'Black' })
        Library:AddToRegistry(BarInner, { BackgroundColor3 = 'MainColor', BorderColor3 = 'OutlineColor' })

        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 0, 1, 0),
            ZIndex = 8,
            Parent = BarInner
        })
        Library:AddToRegistry(Fill, { BackgroundColor3 = 'AccentColor' })

        local ValueText = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            Text = tostring(Slider.Value) .. (Info.Suffix or ''),
            TextSize = 10,
            ZIndex = 9,
            Parent = BarInner
        })

        local function Round(val)
            if Slider.Rounding == 0 then
                return math.floor(val + 0.5)
            end
            local mult = 10 ^ Slider.Rounding
            return math.floor(val * mult + 0.5) / mult
        end

        function Slider:SetValue(Val)
            Val = math.clamp(Round(tonumber(Val) or Slider.Min), Slider.Min, Slider.Max)
            Slider.Value = Val
            local Pct = (Val - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.new(Pct, 0, 1, 0)
            ValueText.Text = tostring(Val) .. (Info.Suffix or '')
            Library:SafeCallback(Slider.Callback, Val)
        end
        Slider:SetValue(Slider.Value)

        local Dragging = false
        local function Update(InputPos)
            local Pct = math.clamp((InputPos.X - BarInner.AbsolutePosition.X) / BarInner.AbsoluteSize.X, 0, 1)
            local Val = Slider.Min + (Slider.Max - Slider.Min) * Pct
            Slider:SetValue(Val)
        end

        BarOuter.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                Update(Input.Position)
            end
        end)

        Library:GiveSignal(InputService.InputChanged:Connect(function(Input)
            if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
                Update(Input.Position)
            end
        end))

        Library:GiveSignal(InputService.InputEnded:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        Options[Idx] = Slider
        self:Resize()
        return Slider
    end

    function Funcs:AddInput(Idx, Info)
        local InputObj = {
            Value = Info.Default or '',
            Type = 'Input',
            Callback = Info.Callback or function() end,
        }

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 32),
            ZIndex = 5,
            Parent = self.Container
        })

        local Title = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 12),
            Text = Info.Text or Idx,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = Holder
        })

        local BoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, 14),
            Size = UDim2.new(1, 0, 0, 18),
            ZIndex = 6,
            Parent = Holder
        })
        local BoxInner = Library:ApplyDoubleBorder(BoxOuter, 'BackgroundColor')
        BoxInner.ZIndex = 7

        local TextBox = Library:Create('TextBox', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -6, 1, 0),
            Position = UDim2.new(0, 3, 0, 0),
            Font = Library.Font,
            TextSize = 11,
            TextColor3 = Library.FontColor,
            PlaceholderText = Info.Placeholder or '',
            PlaceholderColor3 = Color3.fromRGB(120, 120, 130),
            Text = InputObj.Value,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 8,
            Parent = BoxInner
        })
        Library:AddToRegistry(TextBox, { TextColor3 = 'FontColor' })

        function InputObj:SetValue(Text)
            InputObj.Value = tostring(Text)
            TextBox.Text = InputObj.Value
            Library:SafeCallback(InputObj.Callback, InputObj.Value)
        end

        TextBox.FocusLost:Connect(function()
            InputObj:SetValue(TextBox.Text)
        end)

        Options[Idx] = InputObj
        self:Resize()
        return InputObj
    end

    function Funcs:AddDropdown(Idx, Info)
        local Dropdown = {
            Values = Info.Values or {},
            Value = Info.Default or (Info.Values and Info.Values[1]) or '',
            Type = 'Dropdown',
            Callback = Info.Callback or function() end,
        }

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 32),
            ZIndex = 5,
            Parent = self.Container
        })

        local Title = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 12),
            Text = Info.Text or Idx,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = Holder
        })

        local BtnOuter = Library:Create('TextButton', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, 14),
            Size = UDim2.new(1, 0, 0, 18),
            Text = '',
            AutoButtonColor = false,
            ZIndex = 6,
            Parent = Holder
        })
        local BtnInner = Library:ApplyDoubleBorder(BtnOuter, 'BackgroundColor')
        BtnInner.ZIndex = 7

        local DisplayText = Library:CreateLabel({
            Size = UDim2.new(1, -18, 1, 0),
            Position = UDim2.new(0, 4, 0, 0),
            Text = tostring(Dropdown.Value),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 8,
            Parent = BtnInner
        })

        local Arrow = Library:CreateLabel({
            Size = UDim2.new(0, 14, 1, 0),
            Position = UDim2.new(1, -15, 0, 0),
            Text = '▼',
            TextSize = 9,
            ZIndex = 8,
            Parent = BtnInner
        })

        local ListOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 145, 0, 90),
            Visible = false,
            ZIndex = 90,
            Parent = ScreenGui
        })
        local ListInner = Library:ApplyDoubleBorder(ListOuter, 'MainColor')
        ListInner.ZIndex = 91

        local Scroll = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, -4, 1, -4),
            Position = UDim2.new(0, 2, 0, 2),
            ScrollBarThickness = 2,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ZIndex = 92,
            Parent = ListInner
        })

        local ListLayout = Library:Create('UIListLayout', {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 1),
            Parent = Scroll
        })

        function Dropdown:BuildList()
            for _, child in ipairs(Scroll:GetChildren()) do
                if child:IsA('TextButton') then child:Destroy() end
            end
            for _, val in ipairs(Dropdown.Values) do
                local OptBtn = Library:Create('TextButton', {
                    Size = UDim2.new(1, 0, 0, 18),
                    BackgroundColor3 = (val == Dropdown.Value) and Library.AccentColor or Library.BackgroundColor,
                    BorderSizePixel = 0,
                    Font = Library.Font,
                    TextSize = 11,
                    TextColor3 = Library.FontColor,
                    Text = tostring(val),
                    ZIndex = 93,
                    Parent = Scroll
                })
                OptBtn.MouseButton1Click:Connect(function()
                    Dropdown:SetValue(val)
                    ListOuter.Visible = false
                    Arrow.Text = '▼'
                end)
            end
            Scroll.CanvasSize = UDim2.new(0, 0, 0, #Dropdown.Values * 19)
        end

        function Dropdown:SetValue(Val)
            Dropdown.Value = Val
            DisplayText.Text = tostring(Val)
            Dropdown:BuildList()
            Library:SafeCallback(Dropdown.Callback, Val)
        end

        function Dropdown:SetValues(NewValues)
            Dropdown.Values = NewValues or {}
            Dropdown:BuildList()
        end

        BtnOuter.MouseButton1Click:Connect(function()
            ListOuter.Visible = not ListOuter.Visible
            Arrow.Text = ListOuter.Visible and '▲' or '▼'
            if ListOuter.Visible then
                local AbsPos = BtnOuter.AbsolutePosition
                ListOuter.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + 20)
                ListOuter.Size = UDim2.new(0, BtnOuter.AbsoluteSize.X, 0, math.min(90, math.max(24, #Dropdown.Values * 19 + 4)))
                Dropdown:BuildList()
            end
        end)

        Dropdown:BuildList()
        Options[Idx] = Dropdown
        self:Resize()
        return Dropdown
    end

    BaseGroupbox.__index = Funcs
end

-- Create Mobile Floating Toggle Button (Linoria Border Style)
function Library:CreateMobileToggleButton(ToggleText)
    local BtnOuter = Library:Create('TextButton', {
        Name = 'MobileToggleBtn',
        BackgroundColor3 = Library.Black,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 18, 0.5, -22),
        Size = UDim2.new(0, 46, 0, 46),
        Text = '',
        AutoButtonColor = false,
        ZIndex = 200,
        Parent = ScreenGui
    })

    local BtnInner = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.ToggleBtnColor,
        BorderMode = Enum.BorderMode.Inset,
        BorderSizePixel = 2,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 201,
        Parent = BtnOuter
    })

    local Corner = Library:Create('UICorner', {
        CornerRadius = UDim.new(0, 8),
        Parent = BtnOuter
    })
    local InnerCorner = Library:Create('UICorner', {
        CornerRadius = UDim.new(0, 7),
        Parent = BtnInner
    })

    local IconLabel = Library:CreateLabel({
        Size = UDim2.new(1, 0, 1, 0),
        Text = ToggleText or '💎',
        TextSize = 18,
        TextColor3 = Library.ToggleBtnColor,
        ZIndex = 202,
        Parent = BtnInner
    })

    Library:AddToRegistry(BtnOuter, { BackgroundColor3 = 'Black' })
    Library:AddToRegistry(BtnInner, { BackgroundColor3 = 'MainColor', BorderColor3 = 'ToggleBtnColor' })
    Library:AddToRegistry(IconLabel, { TextColor3 = 'ToggleBtnColor' })

    Library:MakeDraggable(BtnOuter)

    BtnOuter.MouseButton1Click:Connect(function()
        Library:Toggle()
    end)

    Library.MobileToggleButton = BtnOuter
    return BtnOuter
end

-- Create Main Window (Default 350x250 for Mobile)
function Library:CreateWindow(Config)
    Config = Config or {}
    local Title = Config.Title or 'Obsidian x Linoria'
    local Size = Config.Size or UDim2.fromOffset(350, 250)
    local Position = Config.Position or UDim2.new(0.5, -Size.X.Offset / 2, 0.5, -Size.Y.Offset / 2)

    local Window = {
        Tabs = {},
    }

    -- Outer Black Border
    local Outer = Library:Create('Frame', {
        Name = 'MainWindow',
        BackgroundColor3 = Library.Black,
        BorderSizePixel = 0,
        Position = Position,
        Size = Size,
        Visible = true,
        ZIndex = 1,
        Parent = ScreenGui
    })
    Library:MakeDraggable(Outer, 22)

    -- Inner Grey Border (Linoria Signature)
    local Inner = Library:ApplyDoubleBorder(Outer, 'BackgroundColor')
    Inner.ZIndex = 2

    -- Background Anime Image Holder
    local BgImage = Library:Create('ImageLabel', {
        Name = 'BackgroundImage',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Image = Library.BackgroundImage,
        ImageTransparency = Library.BackgroundImageTransparency,
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 2,
        Parent = Inner
    })
    Library.BgImageLabel = BgImage

    -- Top Accent Line (Obsidian Purple Bar)
    local AccentBar = Library:Create('Frame', {
        BackgroundColor3 = Library.AccentColor,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2),
        ZIndex = 4,
        Parent = Inner
    })
    Library:AddToRegistry(AccentBar, { BackgroundColor3 = 'AccentColor' })

    -- Header Title
    local TitleLabel = Library:CreateLabel({
        Position = UDim2.new(0, 6, 0, 3),
        Size = UDim2.new(1, -12, 0, 16),
        Text = Title,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 12,
        ZIndex = 4,
        Parent = Inner
    })

    -- Main Section Container (Linoria Double Box inside Window)
    local MainSectionOuter = Library:Create('Frame', {
        BackgroundColor3 = Library.Black,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 5, 0, 21),
        Size = UDim2.new(1, -10, 1, -26),
        ZIndex = 3,
        Parent = Inner
    })
    local MainSectionInner = Library:ApplyDoubleBorder(MainSectionOuter, 'MainColor')
    MainSectionInner.BackgroundTransparency = 0.25
    MainSectionInner.ZIndex = 3

    -- Top Tab Bar (Horizontal Scrollable for Mobile)
    local TabArea = Library:Create('ScrollingFrame', {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 4, 0, 4),
        Size = UDim2.new(1, -8, 0, 22),
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 4,
        Parent = MainSectionInner
    })

    local TabLayout = Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
        Parent = TabArea
    })

    local TabContainer = Library:Create('Frame', {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 4, 0, 28),
        Size = UDim2.new(1, -8, 1, -32),
        ZIndex = 4,
        Parent = MainSectionInner
    })

    -- Update CanvasSize automatically for tabs
    TabLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        TabArea.CanvasSize = UDim2.new(0, TabLayout.AbsoluteContentSize.X + 4, 0, 0)
    end)

    function Library:Toggle()
        Library.WindowVisible = not Library.WindowVisible
        Outer.Visible = Library.WindowVisible
    end

    -- Menu Keybind Listener
    Library:GiveSignal(InputService.InputBegan:Connect(function(Input, GameProcessed)
        if not GameProcessed and Input.UserInputType == Enum.UserInputType.Keyboard then
            if Input.KeyCode == Library.ToggleKeybind then
                Library:Toggle()
            end
        end
    end))

    -- Create Mobile Toggle Button automatically
    if Config.MobileToggle ~= false then
        Library:CreateMobileToggleButton(Config.ToggleEmoji or '💎')
    end

    function Window:AddTab(Name, Emoji)
        local Tab = {
            Groupboxes = {},
            LeftHeight = 0,
            RightHeight = 0,
            BoxCount = 0,
        }

        local TabText = (Emoji and (Emoji .. ' ') or '') .. Name
        local TextWidth = Library:GetTextBounds(TabText, Library.Font, 11)

        local TabBtnOuter = Library:Create('TextButton', {
            BackgroundColor3 = Library.Black,
            BorderSizePixel = 0,
            Size = UDim2.new(0, TextWidth + 14, 1, 0),
            Text = '',
            AutoButtonColor = false,
            ZIndex = 5,
            Parent = TabArea
        })
        local TabBtnInner = Library:ApplyDoubleBorder(TabBtnOuter, 'BackgroundColor')
        TabBtnInner.ZIndex = 6

        local EmojiLabel
        local NameLabel
        if Emoji then
            EmojiLabel = Library:CreateLabel({
                Position = UDim2.new(0, 4, 0, 0),
                Size = UDim2.new(0, 14, 1, 0),
                Text = Emoji,
                TextColor3 = Library.EmojiColor,
                TextSize = 11,
                ZIndex = 7,
                Parent = TabBtnInner
            })
            Library:AddToRegistry(EmojiLabel, { TextColor3 = 'EmojiColor' })

            NameLabel = Library:CreateLabel({
                Position = UDim2.new(0, 19, 0, 0),
                Size = UDim2.new(1, -21, 1, 0),
                Text = Name,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 11,
                ZIndex = 7,
                Parent = TabBtnInner
            })
        else
            NameLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0),
                Text = Name,
                TextSize = 11,
                ZIndex = 7,
                Parent = TabBtnInner
            })
        end

        -- Scrollable Tab Frame
        local TabFrame = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Library.AccentColor,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Visible = false,
            ZIndex = 4,
            Parent = TabContainer
        })
        Library:AddToRegistry(TabFrame, { ScrollBarImageColor3 = 'AccentColor' })

        -- 2 Columns for Zigzag Automatic Layout
        local LeftSide = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(0.5, -3, 1, 0),
            ZIndex = 4,
            Parent = TabFrame
        })
        local LeftLayout = Library:Create('UIListLayout', {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 5),
            Parent = LeftSide
        })

        local RightSide = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 3, 0, 0),
            Size = UDim2.new(0.5, -3, 1, 0),
            ZIndex = 4,
            Parent = TabFrame
        })
        local RightLayout = Library:Create('UIListLayout', {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 5),
            Parent = RightSide
        })

        local function UpdateCanvas()
            local MaxH = math.max(LeftLayout.AbsoluteContentSize.Y, RightLayout.AbsoluteContentSize.Y)
            TabFrame.CanvasSize = UDim2.new(0, 0, 0, MaxH + 8)
        end
        LeftLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(UpdateCanvas)
        RightLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(UpdateCanvas)

        function Tab:ShowTab()
            for _, t in pairs(Window.Tabs) do
                t.Frame.Visible = false
                t.Inner.BackgroundColor3 = Library.BackgroundColor
            end
            TabFrame.Visible = true
            TabBtnInner.BackgroundColor3 = Library.MainColor
        end

        TabBtnOuter.MouseButton1Click:Connect(function()
            Tab:ShowTab()
        end)

        -- Automatic Zigzag Groupbox Placement
        function Tab:AddGroupbox(BoxName)
            Tab.BoxCount = Tab.BoxCount + 1
            local TargetSide = (Tab.BoxCount % 2 == 1) and LeftSide or RightSide
            return Tab:_CreateGroupbox(BoxName, TargetSide)
        end

        function Tab:AddLeftGroupbox(BoxName)
            return Tab:_CreateGroupbox(BoxName, LeftSide)
        end

        function Tab:AddRightGroupbox(BoxName)
            return Tab:_CreateGroupbox(BoxName, RightSide)
        end

        function Tab:_CreateGroupbox(BoxName, ParentSide)
            local Groupbox = {}

            -- Linoria Double Border Groupbox
            local BoxOuter = Library:Create('Frame', {
                BackgroundColor3 = Library.Black,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 40),
                ZIndex = 4,
                Parent = ParentSide
            })
            local BoxInner = Library:ApplyDoubleBorder(BoxOuter, 'BackgroundColor')
            BoxInner.BackgroundTransparency = 0.2
            BoxInner.ZIndex = 4

            -- Groupbox Top Accent Highlight
            local Highlight = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 1),
                ZIndex = 5,
                Parent = BoxInner
            })
            Library:AddToRegistry(Highlight, { BackgroundColor3 = 'AccentColor' })

            local BoxTitle = Library:CreateLabel({
                Position = UDim2.new(0, 5, 0, 2),
                Size = UDim2.new(1, -10, 0, 14),
                Text = BoxName,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 11,
                ZIndex = 5,
                Parent = BoxInner
            })

            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 5, 0, 18),
                Size = UDim2.new(1, -10, 1, -22),
                ZIndex = 5,
                Parent = BoxInner
            })

            local UIList = Library:Create('UIListLayout', {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
                Parent = Container
            })

            Groupbox.Container = Container
            Groupbox.BoxOuter = BoxOuter

            function Groupbox:Resize()
                task.defer(function()
                    local H = UIList.AbsoluteContentSize.Y + 24
                    BoxOuter.Size = UDim2.new(1, 0, 0, math.max(32, H))
                end)
            end

            setmetatable(Groupbox, BaseGroupbox)
            return Groupbox
        end

        Tab.Frame = TabFrame
        Tab.Inner = TabBtnInner
        Window.Tabs[Name] = Tab

        if #Window.Tabs == 0 then
            Tab:ShowTab()
        end

        return Tab
    end

    return Window
end

-- Helper to update anime/custom background image dynamically
function Library:SetBackgroundImage(AssetId, Transparency)
    Library.BackgroundImage = AssetId or ""
    if Transparency then
        Library.BackgroundImageTransparency = Transparency
    end
    if Library.BgImageLabel then
        Library.BgImageLabel.Image = Library.BackgroundImage
        Library.BgImageLabel.ImageTransparency = Library.BackgroundImageTransparency
    end
end

return Library
