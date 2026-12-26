local version, game_module = ...;
local http = game:GetService("HttpService");
local stable = "0a44096d559f8326b37873847a255fdaa7455d55";
local function fetch(url, label, decode)
    for attempt = 1, 3 do
        local ok, value = pcall(function()
            local body = game:HttpGet(url, true);
            assert(type(body) == "string" and #body > 0);
            if decode then return http:JSONDecode(body); end;
            return body;
        end);
        if ok and value then return value; end;
        if attempt < 3 then task.wait(attempt); end;
    end;
    error("Buried: Could not fetch " .. label .. " after 3 attempts. Check connection, GitHub limits and version.", 0);
end;
local function start()
    local revision = version or "Latest";
    local notes;
    if revision == "Latest" then
        local info = fetch("https://api.github.com/repos/sodawas/Buried/commits/main?launch=" .. http:GenerateGUID(false), "latest build", true);
        revision = info.sha;
        notes = info.commit and info.commit.message;
    elseif revision == "Stable" then
        revision = stable;
    end;
    assert(type(revision) == "string" and #revision == 40 and revision:match("^%x+$"), "Buried: Use Latest, Stable or a full 40-character commit ID.");
    local root = "https://raw.githubusercontent.com/sodawas/Buried/" .. revision .. "/";
    local path = if revision == stable then "test_base.luau" else "Core/main.luau";
    local source;
    if version and version ~= "Latest" and revision ~= stable then
        -- Older pinned revisions kept the entry point at the repository root.
        local ok, body = pcall(fetch, root .. path, path);
        if ok then
            source = body;
        else
            path = "test_base.luau";
        end;
    end;
    local run, reason = loadstring(source or fetch(root .. path, path));
    assert(run, "Buried: Invalid " .. path .. ". " .. tostring(reason));
    return run(revision, fetch, notes, game_module);
end;
local ok, result = pcall(start);
if not ok then
    warn(result);
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Buried · Startup failed", Text = tostring(result):sub(1, 170), Duration = 9 });
    end);
    error(result, 0);
end;
return result;
