# Buried user guide

[Start](#quick-start) · [Window](#window) · [Controls](#controls) · [Tools](#tools) · [Profiles](#profiles) · [Troubleshooting](#troubleshooting)

## Quick start

Open [example.luau](../Examples/example.luau) for an interactive gallery. Use [Core/main.luau](../Core/main.luau) for a project with named profiles. Both files load [UI/Library](../UI/Library), which loads [UI/Manager](../UI/Manager). For a single commented file in VS Code, open [Buried-Docs.luau](Buried-Docs.luau).

The demos require a Luau environment with Roblox UI services, CoreGui access, game:HttpGet and loadstring. Profiles also require local file operations. A standard Studio LocalScript does not provide all these capabilities. Review remote code before running it. Files on main can change.

This starter connects a slider to a progress bar. Press Right Shift to show or hide the window.

~~~lua
local repo = "https://raw.githubusercontent.com/sodawas/Buried/refs/heads/main/UI/";
local library = loadstring(game:HttpGet(repo .. "Library"))();
local window = library:CreateWindow({
    Title = "Buried",
    AutoGameTitle = true,
    Christmas = true,
    Theme = "Default",
    StartupAnimation = true,
    Language = "en",
    Size = Vector2.new(860, 580),
    Transparency = .16,
    DeferShow = true,
});
local main = window:CreateTab({ Title = "Main" });
local left = main:CreateSection({ Title = "Audio", Side = "Left" });
local right = main:CreateSection({ Title = "Preview", Side = "Right" });
local meter = right:CreateProgress({ Text = "Volume", Default = 50 });
local volume = left:CreateSlider({
    Text = "Volume",
    Limits = { 0, 100 },
    Increment = 1,
    Default = 50,
    Flag = "audio_volume",
    Callback = function(value)
        meter:SetValue(value);
    end,
});
left:CreateKeybind({
    Text = "Toggle UI",
    Default = "RightShift",
    Callback = function() window:Visibility(); end,
});
window:Show();
~~~

## Window

| Option | Behavior |
| --- | --- |
| Title, Subtitle | AutoGameTitle = true shows the experience name without emoji or square-bracket tags. It falls back to the place name, then ROBLOX. Omit it for a fixed Subtitle. Call `window:SetSubtitle("Winter")` to update the subtitle. |
| Language | English is the default. Use `Language = "en"` at startup or `window:SetLanguage("en")` while running. The language icon switches between English and German. |
| Translations | Optional table mapping English source strings to their German equivalents. Unrecognized text stays unchanged. |
| Christmas | Enabled by default. Set it to false when creating the window to remove winter decorations. Use Snow = false to keep the trim without falling snow. |
| Theme | Default is the starting palette. Crystal and Christmas 2026 are independent color choices. |
| StartupAnimation | Set to true to play the intro before the window appears. |
| Size | Vector2 in pixels. The library defaults to 860 × 580. The test base requests 860 × 580. The layout fits smaller screens automatically. |
| Transparency | 0 is opaque and 1 is transparent. Try `window:SetTransparency(.25)`. |
| DeferShow | Set to true to build controls and load a profile before calling `window:Show()`. |

### Navigation

- Press **Ctrl + F** or click the magnifier to search. Clear the query with the small × or close search with Esc. Use `window:CloseSearch()` in code.
- **−** minimizes the window and **+** restores it. Call `window:Minimize(true)` or `window:Minimize(false)`.
- The top-right **×** hides the window. Call `window:Visibility(true)` to restore it or omit the argument to toggle visibility. Use `window:Exit()` for final cleanup.
- Scroll each column with the mouse wheel or touch. Scrollbars are hidden.
- Call `main.Focus()` to select the tab. Use `left:Search("volume")` to filter a section and `left:Search("")` to clear the filter.

## Controls

These examples share the starter's variables. In the Markdown examples, insert additional code before the final Show call. Text sets a label, Default initializes a value and Callback responds to a change. Give every saved control a unique Flag. Initialize dependent state explicitly because some controls skip their callback during construction.

| Method | Configuration | Common operation |
| --- | --- | --- |
| CreateConfirm | Text, Message, ConfirmText, CancelText, Callback, OnCancel | Open or close a confirmation dialog. |
| CreateBadge | Text, Default, Color | Update a short status and its dot. |
| CreateImageButton | Text, Image, Height, Callback | Replace the image or caption. |
| CreateLabel | Text and optional Alignment | `status:ChangeText("Ready")` |
| CreateButton | Text and Callback | Run an action on click. |
| CreateToggle | Boolean Default and optional Subtext | `toggle:SetValue(true)` |
| CreateSlider | Limits and Increment | `volume:SetValue(75)` |
| CreateInput | Placeholder and Default string | `input:SetValue("Samir")` |
| CreateKeybind | Key name such as RightShift | `key:SetKey("F6")` |
| CreateDropdown | Choices and optional Multi | Select a string or a list of strings. |
| CreateSegments | Short list of visible choices | `preset:SetValue("High")` |
| CreateStepper | Limits and Increment | `amount:SetValue(7)` |
| CreateProgress | Percentage from 0 to 100 | `meter:SetValue(80)` |
| CreateColorPicker | Color3 default | `picker:SetValue(Color3.fromRGB(90, 160, 255))` |
| CreateLog | Height in Size and initial entries in Default | AddEntry, RemoveEntry and Clear |

### Confirmation, status and images

~~~lua
local badge = right:CreateBadge({ Text = "Changes", Default = "Saved" });
local reset = right:CreateConfirm({
    Text = "Reset preview",
    Message = "Discard the preview changes?",
    ConfirmText = "Reset",
    CancelText = "Keep",
    Callback = function() badge:SetValue("Reset", Color3.fromRGB(99, 215, 160)); end,
});
local image = right:CreateImageButton({
    Text = "Edit preview",
    Height = 84,
    Image = library:Artwork("banner") or "",
    Callback = function() badge:SetValue("Edited", Color3.fromRGB(255, 195, 86)); end,
});
~~~

- `reset:Open()` opens the same dialog as the row. Only confirmation runs `Callback`. Cancel and a backdrop click call the optional `OnCancel`. Escape and `reset:Close()` dismiss silently.
- `badge:ChangeText(text)` updates the left title. Use `badge:SetColor(color)` for the dot and `badge:SetValue(value, color)` for the status. Keep values short.
- `image:SetImage(id)` accepts numeric asset IDs and Roblox image URIs. Use `image:ChangeText(text)` for the caption or `image:Fire()` to run the callback.

### Optional runtime helpers

Use `library.Setup:Capabilities()` to check which functions are present. The boolean fields are `hui`, `clipboard`, `read`, `write`, `image`, `executor`, `focus` and `fps_cap`. Presence does not guarantee a successful call.

| Helper | Result | Potassium API |
| --- | --- | --- |
| `setup:ExecutorInfo()` | Name and optional version | [identifyexecutor](https://docs.potassium.pro/api-reference/Miscellaneous%20Library/identifyexecutor) or `getexecutorname` |
| `setup:IsActive()` | True when Roblox has focus, false when in the background | [isrbxactive](https://docs.potassium.pro/api-reference/Input%20Library/isrbxactive), `isgameactive` or `iswindowactive` |
| `setup:GetFPSCap()` | Configured limit, independent of the current frame rate | [getfpscap](https://docs.potassium.pro/api-reference/Miscellaneous%20Library/getfpscap) |
| `setup:CopyText(text)` | True on success, false and an error on failure | [setclipboard](https://docs.potassium.pro/api-reference/Miscellaneous%20Library/setclipboard) or `toclipboard` |
| `setup:LocalImage(path)` | Asset URI for a workspace-relative image | [getcustomasset](https://docs.potassium.pro/api-reference/Instance%20Library/getcustomasset) |
| `setup:MountGui(screen_ui)` | Mounts the main window with CoreGui as fallback | [gethui](https://docs.potassium.pro/api-reference/Instance%20Library/gethui) or `get_hidden_gui` |

The lookup helpers return `nil` and an error if unavailable. Check `setup:IsActive() == false` to distinguish an unfocused window from an unavailable API.

~~~lua
local setup = library.Setup;
local asset, reason = setup:LocalImage("Buried/Images/banner.png");
if asset then image:SetImage(asset); else warn(reason); end;
right:CreateButton({
    Text = "Copy status",
    Callback = function()
        local ok, err = setup:CopyText(badge.Value);
        if not ok then warn(err); end;
    end,
});
~~~

Local images must be existing PNG or JPEG files under `Buried/`. The helper checks the relative path and extension. It does not inspect the file contents. Clipboard access only writes the supplied string.

### Input and notifications

~~~lua
local status = right:CreateLabel({ Text = "Ready" });
local log = right:CreateLog({ Size = 100, Default = { "Start" } });
local toggle = left:CreateToggle({
    Text = "Notifications",
    Subtext = "Show a message when testing.",
    Default = true,
    Flag = "show_notices",
});
local input = left:CreateInput({
    Text = "Name",
    Placeholder = "Your name",
    Default = "Buried",
    Callback = function(value) status:ChangeText(value); end,
});
local test = left:CreateButton({
    Text = "Test",
    Callback = function()
        log:AddEntry("Test");
        if toggle.Value then library:Notify("Ready", 3, "Buried"); end;
    end,
});
~~~

The arguments to `library:Notify(message, duration, title)` are the body, duration in seconds and heading. Save the returned object and call `notice:Dismiss()` to close it early. Use `log:RemoveEntry(1)` to remove an entry by index and `log:Clear()` to clear the log.

### Dropdowns

~~~lua
local season = left:CreateDropdown({
    Text = "Season",
    Choices = { "Summer", "Winter" },
    Default = "Winter",
    Callback = function(value) status:ChangeText(value or "None selected"); end,
});
season:AddOption("Spring");
season:RemoveOption("Summer");
season:SetOptions({ "Spring", "Winter" }, true);
season:SetValue("Winter");
local effects = left:CreateDropdown({
    Text = "Effects",
    Multi = true,
    Choices = { "Snow", "Stars", "Glow" },
    Default = { "Snow" },
    Callback = function(values) status:ChangeText(table.concat(values, ", ")); end,
});
~~~

Multi-select controls use lists for both Default and Value. Here the selection updates the status text. Connect your own effects in the callback. Dropdowns, steppers, segments and progress bars accept a second argument of true in SetValue to suppress the callback.

### Presets and colors

~~~lua
local amount = right:CreateStepper({
    Text = "Level",
    Limits = { 0, 10 },
    Increment = 1,
    Default = 5,
    Callback = function(value) meter:SetValue(value * 10); end,
});
local preset = right:CreateSegments({
    Text = "Preset",
    Choices = { "Low", "Mid", "High" },
    Default = "Mid",
    Callback = function(value)
        local levels = { Low = 2, Mid = 5, High = 9 };
        amount:SetValue(levels[value]);
    end,
});
local picker = right:CreateColorPicker({
    Text = "Color",
    Default = Color3.fromRGB(90, 160, 255),
    Callback = function(color) status:ChangeText(color:ToHex()); end,
});
~~~

### Context menus

Right-click the Test button to open its attached menu. Call the submenu's Visibility function with a dot.

~~~lua
local popup = library:CreateSubWindow({
    Title = "Actions",
    Size = UDim2.fromOffset(192, 106),
    Draggable = true,
});
popup:CreateButton({
    Text = "Clear log",
    Callback = function()
        log:Clear();
        popup.Visibility(false);
    end,
});
test:AssignSub(popup);
~~~

## Tools

Both demos include Tools. For your own window, create the tab after your other controls and before loading a profile or showing the window.

~~~lua
window:CreateTools();
~~~

If you already have a theme dropdown populated from library.Themes, pass it to `window:CreateTools(theme)` to keep its selection in sync with the editor. Repeated calls return the existing tab.

### Favorites

Right-click a control to pin or unpin it. Select a favorite in Quick access to open its tab and briefly mark the row. Edit favorites offers a searchable selection list for touch devices and controls with their own context menus. Tools excludes its own controls. Favorites use the original tab and control names, so renamed entries may need to be pinned again.

### Keybinds

Click a shortcut and press a new key. Escape or Backspace keeps the previous binding. An exclamation mark indicates that multiple actions share a key. Give each saved keybind its own Flag.

### Theme editor

Change the accent, background, panels, text or icons to activate Custom and preview the result. The remaining colors come from Default. Switching palettes keeps your edits available. Reset colors restores the five editable colors. Winter decorations are independent of the palette.

### Tooltips and performance

Hover for about half a second to see a tooltip. The fallback is the subtitle or label. Supply custom help through Tooltip.

~~~lua
left:CreateButton({
    Text = "Test notification",
    Tooltip = "Show a notification for three seconds.",
    Callback = function() library:Notify("Ready", 3, "Buried"); end,
});
~~~

Performance mode disconnects snow updates and skips decorative layers and most tweens. With getfpscap and setfpscap it raises a lower positive client cap to 2000. Disable the mode or exit the menu to restore the previous limit. Hiding the window keeps the setting active. Set PerformanceMode = true in CreateWindow to skip the intro too. Autoload runs after window creation. Set Tooltips = false to disable hints at startup.

Save the selected profile in the test base after making changes. The gallery has no profile manager. Reserve buried_favorites, buried_tips, buried_performance and flags beginning with buried_color_ for Tools.

## Profiles

Open the Config tab in the test base.

1. Enter a name and click **Create Config**. Names must be 1–64 bytes long. Avoid reserved names, path separators and trailing dots.
2. Select a profile. **Save Config** updates the file. **Load Config** restores saved values.
3. Enter a new name and click **Rename Config**. Use **Refresh List** to rescan the folder.
4. Set Autoload restores the selected profile on startup. Disable Autoload clears it.
5. Delete Config opens a confirmation dialog. Deleting the autoload profile clears autoload.
6. Select a saved profile, enter a new name and choose Duplicate Config to copy its saved values.
7. Export JSON copies saved features. Paste JSON under Transfer, enter a new name and press Import JSON. Load the imported profile to activate it.
8. Save UI settings stores the theme, custom colors, menu key, favorites and preferences in Buried/Games/<GameId>/interface.dat. It loads on startup independently of profiles. Reset Menu restores Default and RightShift.
9. Auto-save is always enabled. Every second and on exit, changed UI settings and feature values are saved separately. Without an active profile, session.dat stores the unnamed session and restores it when Autoload is off. Create, Save and Load set the active profile. Selecting a name alone does not switch profiles. Saved profiles sorts by name and displays three entries per page. Theme is the palette at the last save. Loading features leaves the shared UI theme unchanged. Main shows up to 24 one-second FPS samples while visible.

### Loader

Use the following code with Latest, Stable or a full commit ID. Latest resolves main. Stable uses a fixed revision. Network requests retry up to three times. The first launch after a build change shows the commit message if available. The initial loader download requires GitHub access.

~~~lua
local url = "https://raw.githubusercontent.com/sodawas/Buried/main/loader.luau?launch=" .. os.time();
assert(loadstring(game:HttpGet(url, true)))("Latest");
~~~

### Custom profiles

~~~lua
library.Paths.Folder = "Buried";
library.Paths.Secondary = "Gallery";
library.Paths.Data = "Winter";
left:CreateButton({ Text = "Save", Callback = function() library:Save(); end });
left:CreateButton({ Text = "Load", Callback = function() library:Load(); end });
~~~

This example writes Buried/Gallery/Winter.json. Create all controls before calling Load. Only registered flags are restored. Loading can run callbacks. For separate JSON data, use `library:SaveExternal("notes", data)` and `library:LoadExternal("notes")` in the External subfolder.

## Themes and manager

Use `library.Theme = "Crystal";` to change the palette. Iterate over `pairs(library.Themes)` to list names. Register your own objects with `library:Register(frame, { BackgroundColor3 = "Background" })`. Remove the binding with `library:Unregister(frame)`. Call `library:RefreshTheme(true)` after editing palette values directly.

Basics exposes player, players, mouse, input, tween, run, gui and http. Call Basics again to refresh the player and mouse if LocalPlayer was unavailable.

InputRecorder accepts a string, EnumItem or array of keys. Record honors cancel keys even for processed input. Bind skips processed input unless its fourth argument is true. Keep the returned connection for cleanup.

File paths are relative. Write creates missing folders. Parent traversal, drive prefixes and trailing dots or spaces are rejected. Read returns file contents or a folder listing.

ReadJSON and LoadExternal return a decoded value. WriteJSON and SaveExternal return true. On failure these four methods return nil and an error string. Check the error because false is valid JSON.

Maid runs tasks in reverse order. A task may also be another Maid or a table with DoCleaning, Disconnect or Destroy. Tasks added during cleanup wait for the next pass.

~~~lua
local files = library.Setup:File();
local ok, save_error = files:WriteJSON("Buried/Example/preferences.json", { scale = 1 });
if not ok then warn(save_error); end;
local settings, read_error = files:ReadJSON("Buried/Example/preferences.json");
if read_error then warn(read_error); end;
local maid = library.Setup:Maid().new();
maid:GiveTask(library.Setup:InputRecorder():Bind(Enum.KeyCode.F6, function()
    print("F6 pressed");
end));
maid:GiveTask(function() print("UI closed"); end);
left:CreateButton({
    Text = "Exit",
    Callback = function()
        maid:DoCleaning();
        window:Exit();
    end,
});
~~~

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Old design | Close the old instance and reopen the latest example. Standalone copies embed their own library. |
| Missing snow | Check Christmas, Snow and PerformanceMode. Changing themes only changes colors. |
| Unexpected palette | Choose Default and save UI settings. |
| Hidden window | Check DeferShow and the final Show call. Press the assigned menu key after hiding the window. |
| Missing value | Verify the flag, profile name, folder and local file access. |
| Wrong language | Select EN in the header or set Language to en when creating the window. |

## Test Base

Test Base opens at 860 × 580. The sidebar shows the first eight characters of the GitHub main commit resolved at launch. Restart to pick up a new build. If the GitHub API is unavailable, the UI loads from main and displays Unavailable. The Account tab reads Roblox profile data. License values are demo data until a license service is connected. In Config > Transfer, select a legacy profile, enter a new name and choose Copy to this game. Load the copy and set Autoload separately. Artwork needs local PNG file access and a custom asset loader. A text title is used when images cannot load.

## Manager helpers

The Account tab shows the executor name and version under Runtime. The FPS limit, Roblox window focus and Buried uptime refresh once per second while the tab is visible. Missing runtime APIs show "Unavailable". Uptime starts when Buried builds the account panel.

### Files, validation and reporting

Use `local setup = library.Setup;`. The following helpers also work on the standalone manager.

| Method | Behavior |
| --- | --- |
| `ValidatePath(path)` | Normalizes a relative path under `Buried/` and rejects traversal and reserved device names. This is a string check, not filesystem isolation. |
| `AppendFile(path, text)` | Creates or appends to a file. Returns a success flag. |
| `BackupConfig(path)` | Copies the file to `.bak`, reads it back and returns the backup path. The profile writer stops if verification fails. |
| `SafeJSON(raw, limit)` | Decodes JSON with a default 64 KiB limit and 2 MiB maximum. Returns nil and an error for invalid input or JSON null. |
| `ValidateConfig(data, rules)` | Returns known fields and whether any matched. Each rule has a default and optional integer limits. Invalid values return nil and an error. |
| `LoadAsset(path)` | Resolves a workspace PNG, JPEG, MP3, OGG or WAV under `Buried/`. Only the path and extension are checked. |
| `ErrorReport(component, reason)` | Appends UTC time and two category codes to `Buried/Logs/errors.log`. Supply fixed codes such as `profile` and `invalid_json`. Never pass secrets or user data. |

### Optional Potassium module

The library loads [Potassium.luau](../Helpers/Potassium.luau) at the same revision. If the download fails, the core UI remains available. When using the manager alone, call the module's returned installer with the manager and revision. Functions below are opt-in. The module does not automatically send reports or change client settings.

| Methods | Behavior |
| --- | --- |
| `Compress(data)`, `Decompress(packed, original_length)` | LZ4 compression returns bytes and the original length. Keep both. Maximum output size is 2 MiB. |
| `EncodeBase64(data)`, `DecodeBase64(text)` | Convert between binary data and text. Neither operation provides confidentiality. |
| `Console()`, `ConsoleTitle(title)`, `ConsoleClear()`, `ConsoleInput()`, `ConsoleDestroy()` | Manage the console. Input waits for a response. |
| `MessageBox(text, title, flags)`, `CopyModel(data)` | Open a native prompt or copy valid Studio model data. Use CopyText for plain text. |
| `Regex(pattern)`, `RegexEscape(text)` | Compile a pattern or escape a literal string. |
| `SetFPSCap(cap)`, `OnFocusChanged(callback)` | Set an integer limit from 1 to 2000 or subscribe to focus changes. Disconnect the returned connection when done. |
| `HttpRequest(options)` | Sends caller-provided HTTPS request options. Use trusted URLs only. |
| `SafeRequest(url, hosts)`, `GetJSON(url, hosts)` | GET with an exact initial hostname allowlist, 2xx check and a 2 MiB body check after download. The underlying client controls redirects. Use trusted endpoints only. |
| `CheckUpdates()` | Queries GitHub for the main commit. Returns latest, current and, when pinned, changed. Does not install code. |

~~~lua
local setup = library.Setup;
local hosts = { ["api.github.com"] = true };
if setup.GetJSON and setup:Capabilities().http then
    local repo, err = setup:GetJSON("https://api.github.com/repos/sodawas/Buried", hosts);
    if repo then print(repo.full_name); else warn(err); end;
end;
~~~

### Standalone utilities

These methods work through `library.Setup` or the table returned by [UI/Manager](../UI/Manager) without creating a window.

| Method | Behavior |
| --- | --- |
| `setup:FormatDuration(seconds)` | Formats nonnegative seconds as HH:MM:SS. Hours continue past 24. |
| `setup:GetPath(root, ...)` | Looks up nested table keys and numeric indices. Missing paths return nil. A stored false is preserved. |
| `setup:DeepCopy(value)` | Copies plain tables, including cycles, shared references and table keys. Metatables are omitted. Instances remain references. |
| `setup:WaitUntil(predicate, timeout, interval)` | Checks immediately, then every 0.1 seconds by default. Returns the first truthy value or nil and "Timeout" after 10 seconds by default. Predicate errors propagate. |
| `setup:Retry(callback, attempts, interval)` | Calls the callback with a 1-based attempt number. Retries thrown errors only, with 3 attempts and 0.5 seconds between attempts by default. Returns true and all results, or false and the last error. |

~~~lua
local setup = library.Setup;
local defaults = { audio = { enabled = false } };
local profile = setup:DeepCopy(defaults);
print(setup:GetPath(profile, "audio", "enabled")); -- false
print(setup:FormatDuration(3661)); -- 01:01:01

local player = setup:WaitUntil(function()
    return game:GetService("Players").LocalPlayer;
end, 5);

local ok, result = setup:Retry(function()
    return assert(setup:File():ReadJSON("Buried/settings.json"));
end, 2, 1);
~~~

### Events and timing

Signal creates a local event. Connect returns a connection. Once runs only on the next fire. Give the signal to a Maid to release all listeners.

Tween starts immediately and returns a Roblox Tween. Duration is in seconds. The optional fourth and fifth arguments are easing style and direction. Defaults are Quad and Out.

Cache accepts an optional lifetime in seconds. Set can override it per entry. Get returns nil for missing or expired data and preserves false. Remove deletes one key. Prune removes expired entries. Clear removes all entries.

Logger supports Debug, Info, Warn and Error. Debug and Console default to false. Console enables Potassium rconsole output and may open its console. Missing or failing console functions fall back to print or warn. Error only logs.

Debounce accepts the first call immediately. During the cooldown it returns false without queuing calls. An accepted call returns true followed by the callback results.

Timer creates a stopped one-shot timer. Start restarts the full duration. Pause preserves the remaining seconds. Resume continues a paused timer. Stop cancels it. Destroy prevents reuse. Give timers to a Maid for automatic cleanup.

~~~lua
local manager = library.Setup;
local helpers = manager:Maid().new();
local log = manager:Logger("Buried", { Debug = true, Console = false });
local cache = helpers:GiveTask(manager:Cache(60));
local changed = helpers:GiveTask(manager:Signal());
changed:Once(function(value)
    log:Info("First update", value);
end);
local update = manager:Debounce(0.3, function(value)
    cache:Set("status", value);
    changed:Fire(value);
end);
local timer = helpers:GiveTask(manager:Timer(2, function()
    log:Debug("Current status", cache:Get("status"));
end));
update("Ready");
timer:Start();
timer:Pause();
log:Debug("Seconds left", timer:Remaining());
timer:Resume();
local function fade(frame)
    return helpers:GiveTask(manager:Tween(frame, 0.2, { BackgroundTransparency = 0.25 }));
end;
local function close_helpers()
    helpers:DoCleaning();
end;
~~~

Call fade with a Frame and close_helpers when closing the UI.

Game support uses game.GameId for profiles, UI settings, session and autoload. Places in one experience share these files. Unknown games use the universal tabs with their own folder. Main always opens first. Registered games add their own tabs before Config and Account. Player, Visuals and Misc only run in universal mode. Pass a table as the second argument to launch("Latest", game_module). Set game_id, title, tabs and optional places keyed by place ID. The mount(ui) function receives tabs, section, button, control, options, window and library. Return a cleanup function if needed.
