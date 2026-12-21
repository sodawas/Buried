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
local revision = ...;
if type(revision) ~= "string" or #revision ~= 40 or not revision:match("^%x+$") then revision = get_revision(); end;
local build_id = revision and revision:sub(1, 8) or "Unavailable";
local repo = "https://raw.githubusercontent.com/sodawas/Buried/" .. (revision or "main") .. "/UI/";
local library = loadstring(game:HttpGet(repo .. "Library"))(revision);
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
    Subtitle = "T E S T   B A S E",
    BuildId = build_id,
    Size = Vector2.new(860, 580),
    Transparency = .16,
    Christmas = christmas,
    Snow = true,
    StartupAnimation = startup_animation,
    DeferShow = true,
});

local tabs = {};
for index, title in ipairs({ "Main", "Player", "Visuals", "Misc", "Config", "Account" }) do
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
local banner = pane(general.UI, offset(0, 0), UDim2.new(1, 0, 0, 163), rgb(39, 23, 16), 0, 2, 6);
banner.ClipsDescendants = true;
gradient(banner, rgb(255, 197, 138), rgb(82, 64, 82), 55);
local title = caption(banner, "BURIED", scale(0, .28), scale(1, .44), white, 37, 3);
local function fit_banner()
    banner.Size = UDim2.new(1, 0, 0, math.clamp(math.round(banner.AbsoluteSize.X * .562), 110, 200));
end;
banner:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit_banner);
fit_banner();
general:AddContent(banner, "Buried Test Base");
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
local summary = detail(profiles, "Saved profiles", "Checking…");
local function update_summary(count, name)
    local mode = name and name ~= "" and ("Autoload: " .. name) or "Autoload off";
    summary.Text = tostring(count) .. "  ·  " .. mode;
end;
create_button(profiles, "Manage profiles", function() tabs.config.Focus(); end);
for _, title in ipairs({ "Player", "Visuals", "Misc", "Config" }) do
    create_button(shortcuts, title, function() tabs[string.lower(title)].Focus(); end);
end;
local session = create_section(tabs.main, "Session", "Right");
detail(session, "Edition", christmas and "Test Base  ·  Winter" or "Test Base");
create_button(session, "Search controls   ·   Ctrl + F", function() window:OpenSearch(); end);
create_button(session, "Minimize", function() window:Minimize(true); end);

library.Paths.Folder = "Buried";
library.Paths.Secondary = "TestBase";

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

local profile_count = 0;

local function refresh(name)
    local names = list_configs();
    profile_count = #names;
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

local players = game:GetService("Players");
local input = game:GetService("UserInputService");
local run_service = game:GetService("RunService");
local movement = create_section(tabs.player, "Flight", "Right");
local options = {};
local function control(section, key, title, default, limits, hint)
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
local function step(dt)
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
local connection = run_service.Heartbeat:Connect(step);
local original_exit = window.Exit;
function window:Exit()
    connection:Disconnect();
    land();
    update_highlights(nil);
    for key, old in pairs(saved) do override(key, nil, old.property, nil); end;
    original_exit(self);
end;

window:CreateTools(theme, tabs.config);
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
