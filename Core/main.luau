local christmas = true;
local startup_animation = true;

local http_service = game:GetService("HttpService");
local function get_revision()
    local ok, sha = pcall(function()
        local url = "https://api.github.com/repos/sodawas/Buried/git/ref/heads/main?launch=" .. tostring(os.time()) .. "-" .. tostring(math.floor(os.clock() * 1000));
        return http_service:JSONDecode(game:HttpGet(url, true)).object.sha;
    end);
    if ok and type(sha) == "string" and #sha == 40 and sha:match("^%x+$") then return sha; end;
end;
local revision, fetch, notes, game_module = ...;
if game_module then
    assert(type(game_module) == "table" and game_module.game_id == game.GameId, "Buried: wrong game for this script.");
    local names = { main = true, config = true, account = true };
    local function validate(titles)
        for _, name in ipairs(titles or {}) do
            assert(type(name) == "string" and name:match("%S") and not names[name:lower()], "Buried: invalid or duplicate tab.");
            names[name:lower()] = true;
        end;
    end;
    validate(game_module.tabs);
    validate(game_module.places and game_module.places[game.PlaceId]);
end;
if type(revision) ~= "string" or #revision ~= 40 or not revision:match("^%x+$") then revision = get_revision(); end;
local build_id = revision and revision:sub(1, 8) or "Unavailable";
local repo = "https://raw.githubusercontent.com/sodawas/Buried/" .. (revision or "main") .. "/UI/";
local library = assert(loadstring(fetch and fetch(repo .. "Library", "Library") or game:HttpGet(repo .. "Library")))(revision, fetch);
local setup = library.Setup;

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
    Language = "en",
    AutoGameTitle = true,
    BuildId = build_id,
    Size = Vector2.new(860, 580),
    Transparency = .16,
    Christmas = christmas,
    Snow = true,
    StartupAnimation = startup_animation,
    DeferShow = true,
});

local game_support = {
    [6535529053] = { title = "Meme Defense", tabs = {} },
    [9534705677] = { title = "Sniper Arena", tabs = {} },
};
local game_id = game.GameId or 0;
local place_id = game.PlaceId or 0;
local game_key = game_id > 0 and tostring(game_id) or ("place_" .. tostring(place_id));
local support = game_module or game_support[game_id];
local tab_names = { "Main" };
for _, title in ipairs(support and (support.tabs or {}) or { "Player", "Visuals", "Misc" }) do
    table.insert(tab_names, title);
end;
if support and support.places and support.places[place_id] then
    for _, title in ipairs(support.places[place_id]) do table.insert(tab_names, title); end;
end;
table.insert(tab_names, "Config");
table.insert(tab_names, "Account");
local tabs = {};
for _, title in ipairs(tab_names) do
    tabs[string.lower(title)] = window:CreateTab({ Title = title });
end;

local function create_section(tab, title, side)
    return tab:CreateSection({ Title = title, Side = side });
end;

local saved_section = create_section(tabs.config, "Saved profiles", "Left");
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

local identity = create_section(tabs.account, "Roblox profile", "Left");
local license = create_section(tabs.account, "License preview", "Right");
local client = game:GetService("Players").LocalPlayer;
local username = client.Name and ("@" .. client.Name) or "Unavailable";
local account = {
    status = "Active",
    expiry = "Lifetime",
    activated = "Not linked",
};
local function detail(section, label, value, color)
    local row = pane(section.UI, offset(0, 0), UDim2.new(1, 0, 0, 49), white, 1, 3);
    local key = caption(row, label, offset(5, 1), UDim2.new(1, -10, 0, 17), white, 13, 4);
    local text = caption(row, value, offset(5, 19), UDim2.new(1, -10, 0, 26), color or white, 16, 4);
    key.TextXAlignment = Enum.TextXAlignment.Left;
    text.TextXAlignment = Enum.TextXAlignment.Left;
    text.TextTruncate = Enum.TextTruncate.AtEnd;
    library:Register(key, { TextColor3 = "Subtext" });
    if not color then library:Register(text, { TextColor3 = "Text" }); end;
    section:AddContent(row, label .. " " .. value);
    return text;
end;
detail(identity, "Username", username);
detail(identity, "Display name", client.DisplayName or "Unavailable");
detail(identity, "User ID", tostring(client.UserId or "Unavailable"));
detail(identity, "Account age", client.AccountAge and (tostring(client.AccountAge) .. " days") or "Unavailable");
detail(license, "Key status", account.status, rgb(102, 228, 158));
detail(license, "Key expiry", account.expiry, gold);
detail(license, "Activated date", account.activated);
license:CreateLabel({ Text = "Demo values · No license service" });
local function build_runtime_details()
    local runtime = create_section(tabs.account, "Runtime", "Left");
    local session = create_section(tabs.account, "Session", "Right");
    local name, version = setup:ExecutorInfo();
    detail(runtime, "Executor", name or "Unavailable");
    detail(runtime, "Version", name and version and version ~= "" and version or "Unavailable");
    local cap_label = detail(runtime, "FPS limit", "Unavailable");
    local focus_label = detail(session, "Roblox window", "Unavailable");
    local elapsed_label = detail(session, "Buried uptime", "00:00:00");
    local started = os.clock();
    local next_refresh = 0;
    return function()
        if not tabs.account.Focused or not library.ScreenUI.Enabled or not window.Root.Visible then
            next_refresh = 0;
            return;
        end;
        local now = os.clock();
        if now < next_refresh then return; end;
        next_refresh = now + 1;
        local active = setup:IsActive();
        local cap = setup:GetFPSCap();
        focus_label.Text = if active == nil then "Unavailable" elseif active then "Focused" else "Background";
        cap_label.Text = if cap then tostring(cap) .. " FPS" else "Unavailable";
        elapsed_label.Text = setup:FormatDuration(now - started);
    end;
end;
local update_runtime = build_runtime_details();

local fps_card, summary;
local function update_summary(count, name)
    if not summary then return; end;
    local mode = name and name ~= "" and ("Autoload: " .. name) or "Autoload off";
    summary.Text = tostring(count) .. "  ·  " .. mode;
end;
do
    local general = create_section(tabs.main, "General", "Left");
    local shortcuts = create_section(tabs.main, "Quick access", "Right");
    local banner = pane(general.UI, offset(0, 0), UDim2.new(1, 0, 0, 163), rgb(39, 23, 16), 0, 2, 6);
    banner.ClipsDescendants = true;
    gradient(banner, rgb(255, 197, 138), rgb(82, 64, 82), 55);
    local title = caption(banner, "BURIED", scale(0, .28), scale(1, .44), white, 37, 3);
    local function fit_banner()
        banner.Size = UDim2.new(1, 0, 0, math.clamp(math.round(banner.AbsoluteSize.X * .562), 110, 200));
    end;
    banner:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit_banner);
    fit_banner();
    general:AddContent(banner, "Buried " .. (support and support.title or "Universal"));
    task.spawn(function()
        local asset = library:Artwork("banner");
        if not asset or not banner.Parent then return; end;
        local image = make("ImageLabel", banner, {
            BackgroundTransparency = 1, Image = asset, ScaleType = Enum.ScaleType.Crop,
            Size = scale(1, 1), ZIndex = 4,
        });
        make("UICorner", image, { CornerRadius = UDim.new(0, 6) });
        local function loaded() if image.IsLoaded then title.Visible = false; end; end;
        image:GetPropertyChangedSignal("IsLoaded"):Connect(loaded);
        loaded();
    end);
    detail(general, "Signed in as", username);
    create_button(general, "View account", function() tabs.account.Focus(); end);
    local profiles = create_section(tabs.main, "Profiles", "Left");
    summary = detail(profiles, "Saved profiles", "Checking…");
    create_button(profiles, "Manage profiles", function() tabs.config.Focus(); end);
    for _, title in ipairs(tab_names) do
        if title ~= "Main" and title ~= "Account" then
            local target = tabs[title:lower()];
            create_button(shortcuts, title, function() target.Focus(); end);
        end;
    end;
    local session = create_section(tabs.main, "Session", "Right");
    fps_card = session:CreateStatCard({ Text = "Frame rate", Suffix = " FPS" });
    create_button(session, "Search controls   ·   Ctrl + F", function() window:OpenSearch(); end);
    create_button(session, "Minimize", function() window:Minimize(true); end);
end;

library.Paths.Folder = "Buried";
library.Paths.Secondary = "Games/" .. game_key;

local folder = library.Paths.Folder .. "/" .. library.Paths.Secondary;
local autoload_path = folder .. "/autoload.txt";
local autoload_section = create_section(tabs.config, "Autoload", "Right");
local status = autoload_section:CreateLabel({ Text = "Autoload off" });
local config_name = configs:CreateInput({
    Text = "Name",
    Placeholder = "Name",
    Default = "",
});
configs:CreateLabel({ Text = (support and support.title or "Universal") .. "  ·  " .. game_key });
local profile = configs:CreateDropdown({ Text = "Config", Choices = {} });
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

local function list_configs(directory)
    directory = directory or folder;
    local names = {};
    if isfolder(directory) then
        for _, path in ipairs(listfiles(directory)) do
            local name = path:match("([^/\\]+)%.json$");
            if name and valid_name(name) and isfile(directory .. "/" .. name .. ".json") then
                table.insert(names, name);
            end;
        end;
    end;
    table.sort(names);
    return names;
end;

local active, last_saved, last_ui, flush, load_row;
local ready = false;
local saved_table = saved_section:CreateSavedProfiles({
    Text = "Saved profiles", Callback = function(name) load_row(name); end,
});
local rows = {};
local function rebuild(names)
    table.clear(rows);
    for _, name in ipairs(names) do
        local ok, data = pcall(function() return http_service:JSONDecode(readfile(config_path(name))); end);
        local theme_name = ok and type(data) == "table" and (data.saved_theme or data.menu_theme);
        if theme_name == "Christmas" then theme_name = "Christmas 2026"; end;
        table.insert(rows, { name = name, active = name == active, theme = type(theme_name) == "string" and theme_name or "—" });
    end;
    saved_table:SetRows(rows);
end;
local profile_count = 0;

local function refresh(name)
    local names = list_configs();
    profile_count = #names;
    rebuild(names);
    update_summary(profile_count, isfile(autoload_path) and readfile(autoload_path) or "");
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
    update_summary(profile_count, name);
    status:ChangeText(name and ("Autoload: " .. name) or "Autoload off");
end;

local session_path = folder .. "/session.dat";
local rules = {};
local ui_path = folder .. "/interface.dat";
configs:CreateLabel({ Text = "Auto-save on  ·  1 second" });
local active_label = configs:CreateLabel({ Text = "Active: none" });
local function activate(name, written)
    active = name;
    for _, row in ipairs(rows) do
        row.active = row.name == active;
        if row.active and written then row.theme = library.Theme; end;
    end;
    saved_table:SetRows(rows);
    active_label:ChangeText("Active: " .. (name or "none"));
end;
local function ensure_folder()
    if not isfolder("Buried") then makefolder("Buried"); end;
    if not isfolder("Buried/Games") then makefolder("Buried/Games"); end;
    if not isfolder(folder) then makefolder(folder); end;
end;
local function store(path, raw)
    ensure_folder();
    local previous = isfile(path) and readfile(path);
    if previous == raw then return; end;
    if previous then writefile(path .. ".bak", previous); end;
    writefile(path, raw);
    assert(readfile(path) == raw, "File verification failed");
end;
local function snapshot(interface)
    local data = {};
    for key, widget in pairs(library.Created.Flags) do
        if (rules[key] == nil) == interface then
            local value = widget.Value;
            if typeof(value) == "Color3" then
                value = { R = math.round(value.R * 255), G = math.round(value.G * 255), B = math.round(value.B * 255) };
            end;
            data[key] = value;
        end;
    end;
    if interface then data.menu_key = data.menu_key or "RightShift"; else data.saved_theme = library.Theme; end;
    return http_service:JSONEncode(data);
end;
local function parse_profile(raw)
    if type(raw) ~= "string" or #raw > 65536 then return; end;
    local ok, data = pcall(http_service.JSONDecode, http_service, raw);
    if not ok or type(data) ~= "table" then return; end;
    if data.menu_theme == "Christmas" then data.menu_theme = "Christmas 2026"; end;
    local values, found = {}, false;
    for key, rule in pairs(rules) do
        local value = data[key];
        if value == nil then value = rule.default; else found = true; end;
        if type(value) ~= type(rule.default) then return; end;
        if rule.limits and not (value >= rule.limits[1] and value <= rule.limits[2] and value % 1 == 0) then return; end;
        values[key] = value;
    end;
    if support and not next(rules) and (type(data.saved_theme) == "string" or type(data.menu_theme) == "string") then return values; end;
    if found or (library.Themes[data.menu_theme] and type(data.menu_key) == "string") then return values; end;
end;
local function save_ui()
    local raw = snapshot(true);
    store(ui_path, raw);
    last_ui = raw;
end;
local function load_ui(data)
    if type(data) == "table" and data.menu_theme == "Christmas" then data.menu_theme = "Christmas 2026"; end;
    if type(data) ~= "table" or not library.Themes[data.menu_theme] or type(data.menu_key) ~= "string" then return false; end;
    for key, widget in pairs(library.Created.Flags) do
        local value = data[key];
        if not rules[key] and value ~= nil then
            if key:match("^buried_color_") and type(value) == "table" then
                widget:Load(Color3.fromRGB(value.R, value.G, value.B));
            elseif key == "menu_key" or key == "menu_theme" or type(value) == type(widget.Value) then
                widget:Load(value);
            end;
        end;
    end;
    last_ui = snapshot(true);
    return true;
end;
local function save_profile(name, raw)
    if not raw and active and active ~= name then flush(); end;
    raw = raw or snapshot(false);
    store(config_path(name), raw);
    last_saved = raw;
    activate(name, true);
end;
local function load_config(name)
    if ready and active ~= name then flush(); end;
    local raw = readfile(config_path(name));
    local data = parse_profile(raw);
    if not data then return "Invalid config: " .. name; end;
    if not isfile(ui_path) and load_ui(http_service:JSONDecode(raw)) then save_ui(); end;
    for key, value in pairs(data) do library.Created.Flags[key]:Load(value); end;
    last_saved = snapshot(false);
    activate(name);
    return "Loaded " .. name .. ".";
end;



local next_warning = 0;
local function run_action(action)
    if busy then return; end;
    busy = true;
    local ok, message = pcall(action);
    busy = false;
    if not ok then
        if action == flush and os.clock() < next_warning then return; end;
        next_warning = os.clock() + 30;
        warn(message);
        message = "Config operation failed. Check file access.";
    end;
    if message then
        library:Notify(message, 3, "Configs");
    end;
end;

load_row = function(name)
    run_action(function()
        if not valid_name(name) or not isfile(config_path(name)) then refresh(active); return "Profile unavailable."; end;
        local message = load_config(name);
        if active == name then profile:SetValue(name); end;
        return message;
    end);
end;

local function config_button(section, text, action, needs_selection, needs_name)
    create_button(section, text, function()
        run_action(function()
            local name = profile.Value;
            local target = config_name.Value:match("^%s*(.-)%s*$");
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
            return action(name, target);
        end);
    end);
end;

config_button(configs, "Create Config", function(_, target)
    save_profile(target);
    refresh(target);
    config_name:SetValue("");
    return "Created " .. target .. ".";
end, false, true);

config_button(configs, "Save Config", function(name)
    save_profile(name);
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
    if active == name then activate(target); end;
    refresh(target);
    config_name:SetValue("");
    return "Renamed to " .. target .. ".";
end, true, true);

local function confirm_delete(name)
    local shade = make("TextButton", library.ScreenUI, {
        Name = "ConfirmDelete", Size = scale(1, 1), Text = "", BackgroundColor3 = rgb(0, 0, 0),
        BackgroundTransparency = .4, AutoButtonColor = false, ZIndex = 5000,
    });
    local panel = pane(shade, scale(.5, .5), offset(364, 158), rgb(26, 24, 36), 0, 5001, 8);
    panel.AnchorPoint = center;
    caption(panel, "Delete profile?", offset(12, 12), offset(340, 26), white, 18, 5002);
    local title = caption(panel, name, offset(12, 39), offset(340, 60), gold, 14, 5002);
    title.TextWrapped = true;
    local function choice(text, x, color, callback)
        local button = make("TextButton", panel, {
            Position = offset(x, 106), Size = offset(160, 36), Text = text, Font = bold,
            TextSize = 14, TextColor3 = white, BackgroundColor3 = color, ZIndex = 5003,
        });
        make("UICorner", button, { CornerRadius = UDim.new(0, 5) });
        button.Activated:Connect(function()
            shade:Destroy();
            if callback then run_action(callback); end;
        end);
    end;
    choice("Cancel", 16, rgb(55, 51, 72));
    choice("Delete", 188, rgb(163, 46, 67), function()
        if not isfile(config_path(name)) then return "Profile no longer exists."; end;
        if get_autoload() == name then set_autoload(nil); end;
        delfile(config_path(name));
        if active == name then activate(nil); last_saved = nil; end;
        refresh(active);
        return "Deleted " .. name .. ".";
    end);
end;
config_button(configs, "Delete Config", confirm_delete, true);
config_button(configs, "Duplicate Config", function(name, target)
    local raw = readfile(config_path(name));
    if not parse_profile(raw) then return "Invalid profile."; end;
    store(config_path(target), raw);
    refresh(target);
    config_name:SetValue("");
    return "Duplicated as " .. target .. ".";
end, true, true);
local transfer = create_section(tabs.config, "Transfer", "Left");
local legacy_folder = "Buried/TestBase";
local legacy_names = list_configs(legacy_folder);
if #legacy_names > 0 then
    local old = transfer:CreateDropdown({ Text = "Legacy profile", Choices = legacy_names });
    config_button(transfer, "Copy to this game", function(_, target)
        local name = old.Value;
        if not name or not valid_name(name) then return "Select a legacy profile first."; end;
        local raw = readfile(legacy_folder .. "/" .. name .. ".json");
        if not parse_profile(raw) then return "Invalid legacy profile."; end;
        store(config_path(target), raw);
        refresh(target);
        config_name:SetValue("");
        return "Copied " .. target .. ". Load it to activate.";
    end, false, true);
end;
local json_input = transfer:CreateInput({ Text = "Profile JSON", Placeholder = "Paste JSON here", Default = "" });
config_button(transfer, "Export JSON", function(name)
    local values = parse_profile(readfile(config_path(name)));
    if not values then return "Invalid profile."; end;
    if support then values.saved_theme = library.Theme; end;
    local raw = http_service:JSONEncode(values);
    json_input:SetValue(raw);
    if setup:CopyText(raw) then return "Copied saved profile to clipboard."; end;
    return "Select and copy the JSON field.";
end, true);
config_button(transfer, "Import JSON", function(_, target)
    local values = parse_profile(json_input.Value);
    if not values then return "Invalid profile JSON."; end;
    if support then values.saved_theme = library.Theme; end;
    store(config_path(target), http_service:JSONEncode(values));
    refresh(target);
    config_name:SetValue("");
    return "Imported " .. target .. ". Load it to activate.";
end, false, true);
config_button(appearance, "Save UI settings", function()
    save_ui();
    return "Interface saved separately.";
end);
config_button(appearance, "Load UI settings", function()
    if not isfile(ui_path) then return "No interface saved."; end;
    if not load_ui(http_service:JSONDecode(readfile(ui_path))) then return "Invalid interface."; end;
    return "Interface loaded.";
end);
flush = function()
    local raw = snapshot(false);
    if raw ~= last_saved then
        if active and isfile(config_path(active)) then
            save_profile(active, raw);
        else
            if active then activate(nil); end;
            store(session_path, raw);
            last_saved = raw;
        end;
    end;
    local ui = snapshot(true);
    if ui ~= last_ui then store(ui_path, ui); last_ui = ui; end;
end;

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

local run_service = game:GetService("RunService");
local options = {};
local function control(section, key, title, default, limits, hint)
    rules[key] = { default = default, limits = limits };
    options[key] = default;
    local info = {
        Text = title, Default = default, Flag = key, Subtext = hint,
        Callback = function(value) options[key] = value; end,
    };
    if limits then
        info.Limits = limits;
        info.Increment = 1;
        return section:CreateSlider(info);
    end;
    return section:CreateToggle(info);
end;
local cleanup_game;
if support and support.mount then
    cleanup_game = support.mount({
        window = window, library = library, tabs = tabs, options = options,
        section = create_section, button = create_button, control = control,
        folder = folder, valid_name = valid_name, ensure_folder = ensure_folder, store = store,
    });
end;
local step, cleanup_universal;
if not support then
    local players = game:GetService("Players");
    local input = game:GetService("UserInputService");
    local player = create_section(tabs.player, "Character", "Left");
    local visuals = create_section(tabs.visuals, "Display", "Left");
    local misc = create_section(tabs.misc, "General", "Left");
    local movement = create_section(tabs.player, "Flight", "Right");
    local speed = control(player, "custom_speed", "WalkSpeed", false);
    control(player, "walk_speed", "Walking speed", 24, { 1, 100 });
    local flight = control(movement, "flight", "Fly", false, nil, "WASD to move, Space to rise, Left Ctrl to descend.");
    control(movement, "flight_speed", "Flight speed", 40, { 5, 150 });
    local esp = control(visuals, "player_esp", "Player ESP", false);
    control(visuals, "team_filter", "Hide teammates", false);
    control(visuals, "esp_range", "Range (studs)", 500, { 50, 3000 });
    local zoom = control(misc, "custom_fov", "Custom field of view", false);
    control(misc, "field_of_view", "Field of view", 80, { 40, 110 });
    local shadows = control(misc, "disable_shadows", "Disable shadows", false);
    create_button(misc, "Disable all features", function()
        for _, item in ipairs({ speed, flight, esp, zoom, shadows }) do item:SetValue(false); end;
    end);

    local saved, highlights = {}, {};
    local function override(key, object, property, value)
        local old = saved[key];
        if old and (old.object ~= object or value == nil) then
            if old.object[property] == old.last then old.object[property] = old.value; end;
            saved[key] = nil;
            old = nil;
        end;
        if object and value ~= nil then
            if not old then
                saved[key] = { object = object, property = property, value = object[property], last = value };
            else
                old.last = value;
            end;
            if object[property] ~= value then object[property] = value; end;
        end;
    end;
    local function update_highlights(origin)
        local visible = {};
        if origin and options.player_esp then
            for _, other in ipairs(players:GetPlayers()) do
                local model = other.Character;
                local target = model and model:FindFirstChild("HumanoidRootPart");
                local teammate = client.Team and not client.Neutral and not other.Neutral and other.Team == client.Team;
                if other ~= client and target and not (options.team_filter and teammate)
                    and (target.Position - origin.Position).Magnitude <= options.esp_range then
                    visible[model] = true;
                    if not highlights[model] then
                        highlights[model] = make("Highlight", model, {
                            Adornee = model, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                            FillColor = rgb(147, 112, 255), FillTransparency = .78, OutlineColor = white,
                        });
                    end;
                end;
            end;
        end;
        for model, mark in pairs(highlights) do
            if not visible[model] then mark:Destroy(); highlights[model] = nil; end;
        end;
    end;
    local function axis(a, b)
        return (input:IsKeyDown(Enum.KeyCode[a]) and 1 or 0) - (input:IsKeyDown(Enum.KeyCode[b]) and 1 or 0);
    end;
    local lighting = game:GetService("Lighting");
    local flying_root, velocity, attachment;
    local function land()
        if velocity then velocity:Destroy(); attachment:Destroy(); end;
        velocity, attachment, flying_root = nil, nil, nil;
    end;
    local elapsed = 0;
    step = function(dt)
        local character = client.Character;
        local humanoid = character and character:FindFirstChildOfClass("Humanoid");
        local root = humanoid and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart") or nil;
        local camera = workspace.CurrentCamera;
        override("speed", humanoid, "WalkSpeed", options.custom_speed and options.walk_speed or nil);
        override("camera", camera, "FieldOfView", options.custom_fov and options.field_of_view or nil);
        local shadow_value;
        if options.disable_shadows then shadow_value = false; end;
        override("lighting", lighting, "GlobalShadows", shadow_value);
        local active = root and camera and options.flight and not humanoid.Sit;
        if flying_root and (not active or flying_root ~= root) then land(); end;
        if active then
            if not velocity then
                flying_root = root;
                attachment = make("Attachment", root, {});
                velocity = make("LinearVelocity", root, {
                    Attachment0 = attachment, RelativeTo = Enum.ActuatorRelativeTo.World,
                    ForceLimitsEnabled = false, VectorVelocity = Vector3.zero,
                });
            end;
            local direction = Vector3.zero;
            if not input:GetFocusedTextBox() then
                direction = camera.CFrame.LookVector * axis("W", "S") + camera.CFrame.RightVector * axis("D", "A")
                    + Vector3.yAxis * axis("Space", "LeftControl");
            end;
            velocity.VectorVelocity = direction * (options.flight_speed / math.max(1, direction.Magnitude));
        end;
        elapsed += dt;
        if elapsed >= .2 then elapsed = 0; update_highlights(root); end;
    end;
    cleanup_universal = function()
        land();
        update_highlights(nil);
        for key, old in pairs(saved) do override(key, nil, old.property, nil); end;
    end;
end;
local timer, frames, frame_time = 0, 0, 0;
local function autosave_tick(dt)
    timer += dt;
    if ready and timer >= 1 and not busy then
        timer %= 1;
        run_action(flush);
    end;
end;
local connection = run_service.Heartbeat:Connect(function(dt)
    autosave_tick(dt);
    update_runtime();
    if step then step(dt); end;
end);
local fps_connection = fps_card and run_service.RenderStepped:Connect(function(dt)
    frames += 1;
    frame_time += dt;
    if frame_time >= 1 then
        if library.ScreenUI.Enabled and tabs.main.Focused and window.Root.Visible then
            fps_card:SetValue(math.round(frames/frame_time));
        end;
        frames, frame_time = 0, 0;
    end;
end);
local original_exit = window.Exit;
function window:Exit()
    connection:Disconnect();
    if fps_connection then fps_connection:Disconnect(); end;
    run_action(flush);
    if type(cleanup_game) == "function" then pcall(cleanup_game); cleanup_game = nil; end;
    if cleanup_universal then cleanup_universal(); end;
    original_exit(self);
end;

window:CreateTools(theme, tabs.config);
run_action(function()
    if isfile(ui_path) then load_ui(http_service:JSONDecode(readfile(ui_path))); end;
end);
run_action(function()
    local name = get_autoload();
    refresh(name);
    if name == "" then
        if isfile(session_path) then
            local data = parse_profile(readfile(session_path));
            if data then
                for key, value in pairs(data) do library.Created.Flags[key]:Load(value); end;
                last_saved = snapshot(false);
            end;
        end;
        return;
    end;
    if not profile.Value then
        set_autoload(nil);
        return "Autoload config missing. Autoload disabled.";
    end;
    status:ChangeText("Autoload: " .. name);
    return load_config(name);
end);
ready = true;
window:Show();
if revision then
    pcall(function()
        local marker = folder .. "/last_build.txt";
        if isfile(marker) and readfile(marker) == revision then return; end;
        local message = notes;
        if not message then
            local url = "https://api.github.com/repos/sodawas/Buried/commits/" .. revision;
            local ok, info = pcall(function() return http_service:JSONDecode(game:HttpGet(url)); end);
            if ok and info.commit then message = info.commit.message; end;
        end;
        if type(message) == "string" then
            library:Notify(message:sub(1, 200), 8, "What's new · " .. build_id);
            ensure_folder();
            writefile(marker, revision);
        end;
    end);
end;
