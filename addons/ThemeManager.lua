--[[
    ThemeManager for Obsidian x Linoria Mobile UI
    Supports: Accent, Main, Background, Outline, Emoji, Toggle Button Colors + Anime Background Image
]]

local ThemeManager = {}

ThemeManager.Folder = 'ObsidianLinoria_Themes'
ThemeManager.Library = nil

ThemeManager.BuiltInThemes = {
    ['Obsidian'] = {
        FontColor = Color3.fromRGB(240, 240, 240),
        MainColor = Color3.fromRGB(22, 22, 26),
        BackgroundColor = Color3.fromRGB(15, 15, 18),
        AccentColor = Color3.fromRGB(130, 87, 229),
        OutlineColor = Color3.fromRGB(52, 52, 60),
        EmojiColor = Color3.fromRGB(170, 130, 255),
        ToggleBtnColor = Color3.fromRGB(130, 87, 229),
    },
    ['Marin Kitagawa'] = {
        FontColor = Color3.fromRGB(255, 245, 248),
        MainColor = Color3.fromRGB(28, 20, 26),
        BackgroundColor = Color3.fromRGB(18, 12, 16),
        AccentColor = Color3.fromRGB(255, 105, 180), -- Hot Pink
        OutlineColor = Color3.fromRGB(85, 50, 70),
        EmojiColor = Color3.fromRGB(255, 182, 193),
        ToggleBtnColor = Color3.fromRGB(255, 105, 180),
        -- 예시 배경 이미지 ID (원하시는 rbxassetid로 교체하세요)
        BackgroundImage = 'rbxassetid://13584781234',
        BackgroundImageTransparency = 0.82
    },
    ['Linoria Dark'] = {
        FontColor = Color3.fromRGB(255, 255, 255),
        MainColor = Color3.fromRGB(28, 28, 28),
        BackgroundColor = Color3.fromRGB(20, 20, 20),
        AccentColor = Color3.fromRGB(0, 85, 255),
        OutlineColor = Color3.fromRGB(50, 50, 50),
        EmojiColor = Color3.fromRGB(0, 140, 255),
        ToggleBtnColor = Color3.fromRGB(0, 85, 255),
    },
    ['Midnight Red'] = {
        FontColor = Color3.fromRGB(245, 245, 245),
        MainColor = Color3.fromRGB(20, 16, 16),
        BackgroundColor = Color3.fromRGB(12, 10, 10),
        AccentColor = Color3.fromRGB(220, 50, 65),
        OutlineColor = Color3.fromRGB(60, 40, 40),
        EmojiColor = Color3.fromRGB(255, 80, 95),
        ToggleBtnColor = Color3.fromRGB(220, 50, 65),
    }
}

function ThemeManager:SetLibrary(Lib)
    self.Library = Lib
end

function ThemeManager:ApplyTheme(ThemeName)
    local Theme = self.BuiltInThemes[ThemeName]
    if not Theme or not self.Library then return end

    for Key, Val in pairs(Theme) do
        if Key == 'BackgroundImage' or Key == 'BackgroundImageTransparency' then
            self.Library[Key] = Val
        else
            self.Library[Key] = Val
        end
    end

    if Theme.BackgroundImage then
        self.Library:SetBackgroundImage(Theme.BackgroundImage, Theme.BackgroundImageTransparency or 0.85)
    end

    -- Sync ColorPickers if present
    if Options.AccentColor then Options.AccentColor:SetValueRGB(Theme.AccentColor) end
    if Options.MainColor then Options.MainColor:SetValueRGB(Theme.MainColor) end
    if Options.BackgroundColor then Options.BackgroundColor:SetValueRGB(Theme.BackgroundColor) end
    if Options.OutlineColor then Options.OutlineColor:SetValueRGB(Theme.OutlineColor) end
    if Options.EmojiColor then Options.EmojiColor:SetValueRGB(Theme.EmojiColor) end
    if Options.ToggleBtnColor then Options.ToggleBtnColor:SetValueRGB(Theme.ToggleBtnColor) end

    self.Library:UpdateColorsUsingRegistry()
end

function ThemeManager:ApplyToTab(Tab)
    local Group = Tab:AddGroupbox('Theme & Colors')

    Group:AddLabel('Accent Color'):AddColorPicker('AccentColor', {
        Default = self.Library.AccentColor,
        Title = 'UI Accent',
        Callback = function(v)
            self.Library.AccentColor = v
            self.Library:UpdateColorsUsingRegistry()
        end
    })

    Group:AddLabel('Main Color'):AddColorPicker('MainColor', {
        Default = self.Library.MainColor,
        Title = 'Main Surface',
        Callback = function(v)
            self.Library.MainColor = v
            self.Library:UpdateColorsUsingRegistry()
        end
    })

    Group:AddLabel('Background'):AddColorPicker('BackgroundColor', {
        Default = self.Library.BackgroundColor,
        Title = 'Background',
        Callback = function(v)
            self.Library.BackgroundColor = v
            self.Library:UpdateColorsUsingRegistry()
        end
    })

    Group:AddLabel('Grey Line'):AddColorPicker('OutlineColor', {
        Default = self.Library.OutlineColor,
        Title = 'Linoria Outline',
        Callback = function(v)
            self.Library.OutlineColor = v
            self.Library:UpdateColorsUsingRegistry()
        end
    })

    Group:AddLabel('Emoji Color'):AddColorPicker('EmojiColor', {
        Default = self.Library.EmojiColor,
        Title = 'Tab Emoji Color',
        Callback = function(v)
            self.Library.EmojiColor = v
            self.Library:UpdateColorsUsingRegistry()
        end
    })

    Group:AddLabel('Toggle Btn'):AddColorPicker('ToggleBtnColor', {
        Default = self.Library.ToggleBtnColor,
        Title = 'Mobile Toggle Btn',
        Callback = function(v)
            self.Library.ToggleBtnColor = v
            self.Library:UpdateColorsUsingRegistry()
        end
    })

    Group:AddDivider()

    local ThemeNames = {}
    for Name in pairs(self.BuiltInThemes) do
        table.insert(ThemeNames, Name)
    end

    Group:AddDropdown('ThemePreset', {
        Text = 'Preset Theme',
        Values = ThemeNames,
        Default = 'Obsidian',
        Callback = function(val)
            self:ApplyTheme(val)
        end
    })

    Group:AddInput('BgImageId', {
        Text = 'Bg Image (rbxassetid)',
        Placeholder = 'rbxassetid://...',
        Default = self.Library.BackgroundImage,
        Callback = function(val)
            self.Library:SetBackgroundImage(val)
        end
    })

    Group:AddSlider('BgImageAlpha', {
        Text = 'Image Transparency',
        Min = 0,
        Max = 1,
        Default = self.Library.BackgroundImageTransparency,
        Rounding = 2,
        Callback = function(val)
            self.Library:SetBackgroundImage(self.Library.BackgroundImage, val)
        end
    })
end

return ThemeManager
