local christmas = true;
local startup_animation = true;

local repo = "https://raw.githubusercontent.com/sodawas/Buried/refs/heads/main/UI/";
local library = loadstring(game:HttpGet(repo .. "Library"))();
local setup = library.Setup;

local http_service = game:GetService("HttpService");
local maid = setup:Maid().new();
local rgb = Color3.fromRGB;
local scale = UDim2.fromScale;
local offset = UDim2.fromOffset;
local center = Vector2.new(.5, .5);
local white = rgb(255, 250, 246);
local gold = rgb(255, 207, 123);

local bold = Enum.Font.GothamBold;

local function make(class, parent, props)
    local obj = Instance.new(class);
    for key, value in pairs(props) do
        obj[key] = value;
    end;
    obj.Parent = parent;
    return obj;
end;

local function pane(parent, pos, size, color, alpha, z, radius)
    local frame = make("Frame", parent, {
        Position = pos, Size = size, BackgroundColor3 = color,
        BackgroundTransparency = alpha, ZIndex = z, BorderSizePixel = 0,
    });
    if radius then
        make("UICorner", frame, { CornerRadius = UDim.new(0, radius) });
    end;
    return frame;
end;

local function caption(parent, text, pos, size, color, pixels, z)
    return make("TextLabel", parent, {
        Text = text, Font = bold, TextSize = pixels, TextColor3 = color,
        Position = pos, Size = size, ZIndex = z, BackgroundTransparency = 1,
    });
end;

local function gradient(parent, a, b, angle)
    return make("UIGradient", parent, { Color = ColorSequence.new(a, b), Rotation = angle });
end;

local window = library:CreateWindow({
    Title = "Buried",
    Subtitle = christmas and "W I N T E R" or "R E L L   S E A S",
    Size = Vector2.new(750, 500),
    Transparency = .16,
    Christmas = christmas,
    Snow = true,
    StartupAnimation = startup_animation,
    DeferShow = true,
});

local tabs = {};
for index, title in ipairs({ "Main", "Player", "Visuals", "Misc", "Config" }) do
    tabs[string.lower(title)] = window:CreateTab({ Title = title });
end;

local function create_section(tab, title, side)
    return tab:CreateSection({ Title = title, Side = side });
end;

local general = create_section(tabs.main, "General", "Left");
local player = create_section(tabs.player, "Character", "Left");
local visuals = create_section(tabs.visuals, "Display", "Left");
local misc = create_section(tabs.misc, "General", "Left");
local configs = create_section(tabs.config, "Configs", "Left");
local appearance = create_section(tabs.config, "Appearance", "Right");
local menu = create_section(tabs.config, "Menu", "Right");

local function create_button(section, text, callback)
    return section:CreateButton({
        Text = text,
        Alignment = "Center",
        Callback = callback,
    });
end;

local shortcuts = create_section(tabs.main, "Quick access", "Right");
local banner = pane(general.UI, offset(0, 0), UDim2.new(1, 0, 0, 140), white, 0, 2, 10);
banner.ClipsDescendants = true;
gradient(banner, christmas and rgb(126, 28, 54) or rgb(66, 50, 133), rgb(19, 20, 47), 57);
local stars = Random.new(47);
for i = 1, 35 do
    pane(banner, offset(stars:NextInteger(4, 220), stars:NextInteger(4, 110)), offset(2, 2), white, stars:NextNumber(.3, .82), 3, 2);
end;
for i = 1, 4 do
    local diameter = 96 - 13 * i;
    local moon = pane(banner, offset(178, 51), offset(diameter, diameter), christmas and gold or white, i == 4 and 0 or .91, 4, 60);
    moon.AnchorPoint = center;
end;
for i, peak in ipairs({ 8, 63, 136, 203, 250 }) do
    local mountain = pane(banner, offset(peak, 160 - (i % 3) * 13), offset(104, 104), white, 0, 5, 6);
    mountain.AnchorPoint = center;
    mountain.Rotation = 45;
    gradient(mountain, christmas and rgb(128, 52, 74) or rgb(89, 84, 153), rgb(15, 15, 36), 45);
    pane(mountain, offset(0, 0), offset(14, 14), white, .26, 6, 3);
end;
local function banner_line(text, y, pixels, color)
    local line = caption(banner, text, offset(15, y), offset(143, 28), color, pixels, 7);
    line.TextXAlignment = Enum.TextXAlignment.Left;
end;
banner_line(christmas and "WINTER EDITION" or "CRYSTAL EDITION", 12, 10, christmas and gold or white);
banner_line("Buried", 39, 28, white);
banner_line("R E L L   S E A S", 65, 10, white);
for _, title in ipairs({ "Player", "Visuals", "Misc" }) do
    create_button(shortcuts, title, function()
        tabs[string.lower(title)].Focus();
    end);
end;

create_button(general, "Open Config", function()
    tabs.config.Focus();
end);

library.Paths.Folder = "Lunal";
library.Paths.Secondary = "RellSeas";

local folder = library.Paths.Folder .. "/" .. library.Paths.Secondary;
local autoload_path = folder .. "/autoload.txt";
local autoload_section = create_section(tabs.config, "Autoload", "Right");
local status = autoload_section:CreateLabel({ Text = "Autoload off" });
local config_name = configs:CreateInput({
    Text = "Name",
    Placeholder = "Name",
    Default = "",
});
local profile = configs:CreateDropdown({ Text = "Config", Choices = {} });
local pending_delete;
local delete_until = 0;
local busy = false;

local function config_path(name)
    return folder .. "/" .. name .. ".json";
end;

local function valid_name(name)
    local base = name:lower():match("^[^.]*");
    return #name > 0 and #name <= 64 and not name:find('[%c<>:"/\\|?*]')
        and not name:find("[. ]$") and not name:find("^%s")
        and base ~= "con" and base ~= "prn" and base ~= "aux" and base ~= "nul"
        and not base:match("^com%d$") and not base:match("^lpt%d$");
end;

local function list_configs()
    local names = {};
    if isfolder(folder) then
        for _, path in ipairs(listfiles(folder)) do
            local name = path:match("([^/\\]+)%.json$");
            if name and valid_name(name) and isfile(config_path(name)) then
                table.insert(names, name);
            end;
        end;
    end;
    table.sort(names);
    return names;
end;

local function refresh(name)
    local names = list_configs();
    profile:SetOptions(names);
    if name and table.find(names, name) then
        profile:SetValue(name);
    end;
end;

local function get_autoload()
    return isfile(autoload_path) and readfile(autoload_path) or "";
end;

local function set_autoload(name)
    if name then
        writefile(autoload_path, name);
    elseif isfile(autoload_path) then
        delfile(autoload_path);
    end;
    status:ChangeText(name and ("Autoload: " .. name) or "Autoload off");
end;

local function load_config(name)
    local ok, data = pcall(function()
        return http_service:JSONDecode(readfile(config_path(name)));
    end);
    if not ok or type(data) ~= "table" or not library.Themes[data.menu_theme]
        or type(data.menu_key) ~= "string" or data.menu_key == "" then
        return "Invalid config: " .. name;
    end;
    library.Paths.Data = name;
    library:Load();
    return "Loaded " .. name .. ".";
end;

local function run_action(action)
    if busy then return; end;
    busy = true;
    local ok, message = pcall(action);
    busy = false;
    if not ok then
        warn(message);
        message = "Config operation failed. Check file access.";
    end;
    if message then
        library:Notify(message, 3, "Configs");
    end;
end;

local function config_button(section, text, action, needs_selection, needs_name)
    create_button(section, text, function()
        run_action(function()
            local name = profile.Value;
            local target = config_name.Value:match("^%s*(.-)%s*$");
            local confirmed = name and pending_delete == name and os.clock() <= delete_until;
            pending_delete = nil;
            if needs_selection and (not name or not valid_name(name) or not isfile(config_path(name))) then
                return "Select an existing config first.";
            end;
            if needs_name then
                if not valid_name(target) then
                    return "Enter a valid file name (1-64 bytes).";
                end;
                for _, existing in ipairs(list_configs()) do
                    if existing:lower() == target:lower() then
                        return "That name is already in use.";
                    end;
                end;
                if isfile(config_path(target)) then
                    return "That file already exists.";
                end;
            end;
            return action(name, target, confirmed);
        end);
    end);
end;

config_button(configs, "Create Config", function(_, target)
    library.Paths.Data = target;
    library:Save();
    refresh(target);
    config_name:SetValue("");
    return "Created " .. target .. ".";
end, false, true);

config_button(configs, "Save Config", function(name)
    library.Paths.Data = name;
    library:Save();
    return "Saved " .. name .. ".";
end, true);

config_button(configs, "Load Config", load_config, true);

config_button(configs, "Rename Config", function(name, target)
    local raw = readfile(config_path(name));
    writefile(config_path(target), raw);
    if readfile(config_path(target)) ~= raw then
        return "Copy failed. Original kept.";
    end;
    if get_autoload() == name then
        set_autoload(target);
    end;
    delfile(config_path(name));
    refresh(target);
    config_name:SetValue("");
    return "Renamed to " .. target .. ".";
end, true, true);

config_button(configs, "Delete Config", function(name, _, confirmed)
    if not confirmed then
        pending_delete = name;
        delete_until = os.clock() + 5;
        return "Click Delete again within 5s to delete " .. name .. ".";
    end;
    if get_autoload() == name then
        set_autoload(nil);
    end;
    delfile(config_path(name));
    refresh();
    return "Deleted " .. name .. ".";
end, true);

config_button(configs, "Refresh List", function(name)
    refresh(name);
end);

config_button(autoload_section, "Set Autoload", function(name)
    set_autoload(name);
    return "Will load " .. name .. " on startup.";
end, true);

config_button(autoload_section, "Disable Autoload", function()
    set_autoload(nil);
    return "Autoload disabled.";
end);

local themes = {};
for name in pairs(library.Themes) do
    table.insert(themes, name);
end;
table.sort(themes);

local theme;
theme = appearance:CreateDropdown({
    Text = "Theme",
    Choices = themes,
    Default = library.Theme,
    Flag = "menu_theme",
    Callback = function(value)
        if library.Themes[value] then
            library.Theme = value;
        else
            theme:SetValue(library.Theme);
        end;
    end,
});

local menu_key = menu:CreateKeybind({
    Text = "Toggle Menu",
    Default = "RightShift",
    Flag = "menu_key",
    Callback = function()
        window:Visibility();
    end,
});

create_button(menu, "Minimize", function()
    if not menu_key.Value then
        menu_key:SetKey("RightShift");
    end;
    window:Minimize(true);
end);

create_button(menu, "Reset Menu", function()
    theme:SetValue("Default");
    menu_key:SetKey("RightShift");
end);

create_button(menu, "Exit Menu", function()
    maid:DoCleaning();
    window:Exit();
end);

window:CreateTools(theme);
run_action(function()
    local name = get_autoload();
    refresh(name);
    if name == "" then return; end;
    if not profile.Value then
        set_autoload(nil);
        return "Autoload config missing. Autoload disabled.";
    end;
    status:ChangeText("Autoload: " .. name);
    return load_config(name);
end);
window:Show();
