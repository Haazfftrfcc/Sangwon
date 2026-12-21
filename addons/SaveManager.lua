--[[
    SaveManager for Obsidian x Linoria Mobile UI
    Supports: Save Config, Load Config, Delete Config, Config List, Refresh
]]

local HttpService = game:GetService('HttpService')

local SaveManager = {
    Folder = 'ObsidianLinoria_Configs',
    Library = nil,
}

function SaveManager:SetLibrary(Lib)
    self.Library = Lib
end

function SaveManager:SetFolder(FolderName)
    self.Folder = FolderName
    self:BuildFolderTree()
end

function SaveManager:BuildFolderTree()
    if isfolder and makefolder then
        if not isfolder(self.Folder) then
            pcall(function() makefolder(self.Folder) end)
        end
    end
end

function SaveManager:GetConfigList()
    self:BuildFolderTree()
    local List = {}
    if listfiles then
        local ok, files = pcall(listfiles, self.Folder)
        if ok and files then
            for _, file in ipairs(files) do
                local name = file:match('([^/\\]+)%.json$')
                if name then
                    table.insert(List, name)
                end
            end
        end
    end
    return List
end

function SaveManager:Save(Name)
    if not Name or Name == '' then return false end
    self:BuildFolderTree()

    local Data = {
        Toggles = {},
        Options = {},
    }

    for Idx, Toggle in pairs(Toggles) do
        Data.Toggles[Idx] = Toggle.Value
    end

    for Idx, Option in pairs(Options) do
        if Option.Type == 'ColorPicker' then
            Data.Options[Idx] = { Type = 'ColorPicker', Hex = Option.Value:ToHex() }
        elseif Option.Type == 'KeyPicker' then
            Data.Options[Idx] = { Type = 'KeyPicker', Value = Option.Value }
        elseif Option.Type == 'Slider' or Option.Type == 'Input' or Option.Type == 'Dropdown' then
            Data.Options[Idx] = { Type = Option.Type, Value = Option.Value }
        end
    end

    local ok, encoded = pcall(function() return HttpService:JSONEncode(Data) end)
    if ok and writefile then
        pcall(writefile, self.Folder .. '/' .. Name .. '.json', encoded)
        return true
    end
    return false
end

function SaveManager:Load(Name)
    if not Name or Name == '' then return false end
    local Path = self.Folder .. '/' .. Name .. '.json'
    if isfile and readfile and isfile(Path) then
        local ok, raw = pcall(readfile, Path)
        if ok and raw then
            local ok2, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok2 and decoded then
                if decoded.Toggles then
                    for Idx, Val in pairs(decoded.Toggles) do
                        if Toggles[Idx] then
                            Toggles[Idx]:SetValue(Val)
                        end
                    end
                end
                if decoded.Options then
                    for Idx, Obj in pairs(decoded.Options) do
                        if Options[Idx] then
                            if Obj.Type == 'ColorPicker' and Obj.Hex then
                                Options[Idx]:SetValueRGB(Color3.fromHex(Obj.Hex))
                            elseif Obj.Value ~= nil then
                                Options[Idx]:SetValue(Obj.Value)
                            end
                        end
                    end
                end
                return true
            end
        end
    end
    return false
end

function SaveManager:Delete(Name)
    if not Name or Name == '' then return false end
    local Path = self.Folder .. '/' .. Name .. '.json'
    if isfile and delfile and isfile(Path) then
        pcall(delfile, Path)
        return true
    end
    return false
end

function SaveManager:BuildConfigSection(Tab)
    local Group = Tab:AddGroupbox('Config')

    Group:AddInput('ConfigName', {
        Text = 'Config Name',
        Placeholder = 'default',
        Default = 'default',
    })

    Group:AddDropdown('ConfigList', {
        Text = 'Config List',
        Values = self:GetConfigList(),
        Default = '',
    })

    Group:AddButton('Save Config', function()
        local name = Options.ConfigName.Value
        if name ~= '' then
            self:Save(name)
            Options.ConfigList:SetValues(self:GetConfigList())
        end
    end)

    Group:AddButton('Load Config', function()
        local name = Options.ConfigList.Value
        if name ~= '' then
            self:Load(name)
        end
    end)

    Group:AddButton('Delete Config', function()
        local name = Options.ConfigList.Value
        if name ~= '' then
            self:Delete(name)
            Options.ConfigList:SetValues(self:GetConfigList())
        end
    end)

    Group:AddButton('Refresh List', function()
        Options.ConfigList:SetValues(self:GetConfigList())
    end)
end

return SaveManager
