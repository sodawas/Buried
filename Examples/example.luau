local christmas = true;
local repo = "https://raw.githubusercontent.com/sodawas/Buried/refs/heads/main/UI/";
local library = loadstring(game:HttpGet(repo .. "Library"))();
local window = library:CreateWindow({
    Title = "Buried",
    Subtitle = "U I   G A L L E R Y",
    Christmas = christmas,
    Theme = "Default",
    StartupAnimation = true,
    DeferShow = true,
});

local controls = window:CreateTab({ Title = "Controls" });
local appearance = window:CreateTab({ Title = "Appearance" });
local basic = controls:CreateSection({ Title = "Basics", Side = "Left" });
local choices = controls:CreateSection({ Title = "Selection", Side = "Left" });
local preview = controls:CreateSection({ Title = "Live preview", Side = "Right" });
local activity = controls:CreateSection({ Title = "Activity", Side = "Right" });
local palette = appearance:CreateSection({ Title = "Colors", Side = "Left" });
local menu = appearance:CreateSection({ Title = "Window", Side = "Right" });

local log = activity:CreateLog({ Size = 97, Default = { "Gallery ready" } });
local entries = {};
local function report(message)
    if #entries >= 12 then table.remove(entries, 1):Destroy(); end;
    table.insert(entries, log:AddEntry(message));
end;

activity:CreateConfirm({
    Text = "Clear log",
    Message = "Remove all entries from the activity log?",
    ConfirmText = "Clear",
    Callback = function()
        log:Clear();
        table.clear(entries);
    end,
});

local badge = activity:CreateBadge({ Text = "Gallery", Default = "Ready" });
local clicks = 0;
activity:CreateImageButton({
    Text = "Test image button",
    Image = library:Artwork("banner") or "rbxasset://textures/ui/GuiImagePlaceholder.png",
    Height = 90,
    Callback = function()
        clicks += 1;
        badge:SetValue("Clicks " .. clicks, Color3.fromRGB(155, 175, 255));
        report("Image clicked");
    end,
});

local greeting = preview:CreateLabel({ Text = "Hello, Buried!", Alignment = "Center" });
local level = preview:CreateProgress({ Text = "Volume", Default = 50 });
local state = preview:CreateLabel({ Text = "Notifications on" });
local enabled = true;
local function notify()
    report("Button or keybind fired");
    if enabled then library:Notify("Your controls are working.", 3, "Buried"); end;
end;

basic:CreateToggle({
    Text = "Notifications",
    Subtext = "Show a message when testing the button or F6.",
    Default = true,
    Callback = function(value)
        enabled = value;
        state:ChangeText(value and "Notifications on" or "Notifications off");
    end,
});

basic:CreateSlider({
    Text = "Volume",
    Tooltip = "Adjust the volume in the live preview.",
    Limits = { 0, 100 },
    Increment = 1,
    Default = 50,
    Callback = function(value)
        level:SetValue(value);
    end,
});

basic:CreateInput({
    Text = "Display name",
    Placeholder = "Name",
    Default = "Buried",
    Callback = function(value)
        greeting:ChangeText("Hello, " .. (value == "" and "Buried" or value) .. "!");
    end,
});

basic:CreateKeybind({ Text = "Notify", Default = "F6", Callback = notify });
local button = basic:CreateButton({ Text = "Test notification", Callback = notify });
local popup = library:CreateSubWindow({
    Title = "Quick actions",
    Size = UDim2.fromOffset(192, 106),
    Draggable = true,
});
popup:CreateButton({
    Text = "Add log entry",
    Callback = function()
        report("Subwindow clicked");
        popup.Visibility(false);
    end,
});
popup:CreateButton({ Text = "Close", Callback = function() popup.Visibility(false); end });
button:AssignSub(popup);
preview:CreateLabel({ Text = "Right-click Test notification" });

choices:CreateDropdown({
    Text = "Season",
    Choices = { "Spring", "Summer", "Autumn", "Winter" },
    Default = "Winter",
    Callback = function(value)
        report("Season: " .. (value or "None"));
    end,
});

choices:CreateDropdown({
    Text = "Multi-select",
    Subtext = "Select multiple items.",
    Choices = { "Stars", "Moon", "Snow", "Clouds" },
    Multi = true,
    Default = { "Stars", "Moon" },
    Callback = function(values)
        report(#values > 0 and table.concat(values, ", ") or "None selected");
    end,
});

local themes = {};
for name in pairs(library.Themes) do table.insert(themes, name); end;
table.sort(themes);
local theme = palette:CreateDropdown({
    Text = "Theme",
    Choices = themes,
    Default = library.Theme,
    Callback = function(value)
        if value and library.Themes[value] then library.Theme = value; end;
    end,
});

local swatch = palette:CreateLabel({ Text = "Pick a color" });
palette:CreateColorPicker({
    Text = "Color picker",
    Subtext = "Choose a display color.",
    Default = Color3.fromRGB(177, 152, 255),
    Callback = function(color)
        swatch:ChangeText(string.format("RGB  %d / %d / %d", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255)));
    end,
});

palette:CreateSlider({
    Text = "Transparency",
    Subtext = "Adjust the window background.",
    Default = 16,
    Limits = { 0, 75 },
    Increment = 1,
    Callback = function(value) window:SetTransparency(value / 100); end,
});

menu:CreateKeybind({ Text = "Toggle UI", Default = "RightShift", Callback = function() window:Visibility(); end });
menu:CreateButton({ Text = "Minimize", Callback = function() window:Minimize(true); end });
menu:CreateButton({ Text = "Back to controls", Callback = function() controls.Focus(); end });
menu:CreateButton({ Text = "Exit gallery", Callback = function() window:Exit(); end });
local extras = appearance:CreateSection({ Title = "More controls", Side = "Right" });
local meter = extras:CreateProgress({ Text = "Intensity", Default = 50 });
local amount = extras:CreateStepper({
    Text = "Level",
    Limits = { 0, 10 },
    Default = 5,
    Callback = function(value) meter:SetValue(value * 10); end,
});
extras:CreateSegments({
    Text = "Preset",
    Choices = { "Low", "Mid", "High" },
    Default = "Mid",
    Callback = function(value)
        local presets = { Low = 2, Mid = 5, High = 9 };
        amount:SetValue(presets[value]);
    end,
});
window:CreateTools(theme);
window:Show();
