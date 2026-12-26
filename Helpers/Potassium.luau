-- Optional Potassium integrations. No calls are made until a helper is used.
return function(setup, revision)
    local limit = 2 * 1024 * 1024;
    local function call(fn, ...)
        if type(fn) ~= "function" then return nil, "API unavailable"; end;
        local ok, value = pcall(fn, ...);
        if not ok then return nil, tostring(value); end;
        return value;
    end;
    local function action(fn, ...)
        if type(fn) ~= "function" then return false, "API unavailable"; end;
        local ok, result = pcall(fn, ...);
        if not ok then return false, tostring(result); end;
        if result == false then return false, "Operation rejected"; end;
        return true;
    end;
    local function codec(name, fallback, data, ...)
        if type(data) ~= "string" or #data > limit then return nil, "Invalid or oversized input"; end;
        local fn = type(crypt) == "table" and crypt[name] or fallback;
        local value, err = call(fn, data, ...);
        if type(value) ~= "string" then return nil, err or "Invalid codec result"; end;
        return value;
    end;
    function setup:Compress(data)
        local packed, err = codec("lz4compress", lz4compress, data);
        if not packed then return nil, err; end;
        if #packed > limit then return nil, "Compressed data exceeds limit"; end;
        return packed, #data;
    end;
    function setup:Decompress(data, size)
        if type(size) ~= "number" or size % 1 ~= 0 or size < 0 or size > limit then
            return nil, "Invalid original length";
        end;
        local raw, err = codec("lz4decompress", lz4decompress, data, size);
        if not raw or #raw ~= size then return nil, err or "Length mismatch"; end;
        return raw;
    end;
    function setup:EncodeBase64(data)
        if type(data) == "string" and #data > limit * .75 then return nil, "Encoded data exceeds limit"; end;
        return codec("base64encode", base64encode, data);
    end;
    function setup:DecodeBase64(data)
        return codec("base64decode", base64decode, data);
    end;
    function setup:Console() return action(rconsolecreate); end;
    function setup:ConsoleTitle(title) return action(rconsolesettitle or rconsolename, title); end;
    function setup:ConsoleClear() return action(rconsoleclear); end;
    function setup:ConsoleInput() return call(rconsoleinput); end;
    function setup:ConsoleDestroy() return action(rconsoledestroy); end;
    function setup:MessageBox(text, title, flags)
        return call(messagebox, text, title or "Buried", flags or 0);
    end;
    function setup:CopyModel(data)
        if type(data) ~= "string" or data == "" then return false, "Expected model data"; end;
        return action(setrbxclipboard, data);
    end;
    function setup:Regex(pattern) return call(Regex and Regex.new, pattern); end;
    function setup:RegexEscape(text) return call(Regex and Regex.Escape, text); end;

    function setup:SetFPSCap(cap)
        if type(cap) ~= "number" or cap % 1 ~= 0 or cap < 1 or cap > 2000 then
            return false, "Expected an integer from 1 to 2000";
        end;
        return action(setfpscap, cap);
    end;
    function setup:OnFocusChanged(callback)
        if type(callback) ~= "function" then return nil, "Expected callback"; end;
        local last, err = self:IsActive();
        if last == nil then return nil, err; end;
        local elapsed = 0;
        return game:GetService("RunService").Heartbeat:Connect(function(dt)
            elapsed += dt;
            if elapsed < .25 then return; end;
            elapsed = 0;
            local active = self:IsActive();
            if active ~= nil and active ~= last then
                last = active;
                callback(active);
            end;
        end);
    end;

    function setup:HttpRequest(options)
        if type(options) ~= "table" or type(options.Url) ~= "string" or not options.Url:match("^https://") then
            return nil, "Expected HTTPS request options";
        end;
        local response, err = call(request, options);
        if type(response) ~= "table" then return nil, err or "Invalid HTTP response"; end;
        return response;
    end;
    function setup:SafeRequest(url, hosts)
        if type(url) ~= "string" or url:find("[%s%c\\]") then return nil, "Invalid URL"; end;
        local host = url:match("^https://([%w%.%-]+)/");
        if not host or type(hosts) ~= "table" or hosts[host:lower()] ~= true then
            return nil, "Host not allowed";
        end;
        local response, err = self:HttpRequest({ Url = url, Method = "GET" });
        if not response then return nil, err; end;
        local status = tonumber(response.StatusCode);
        if not status or status < 200 or status >= 300 then return nil, "HTTP " .. tostring(status); end;
        if type(response.Body) ~= "string" or #response.Body > limit then return nil, "Invalid or oversized response"; end;
        return response.Body;
    end;
    function setup:GetJSON(url, hosts)
        local body, err = self:SafeRequest(url, hosts);
        if not body then return nil, err; end;
        return self:SafeJSON(body, limit);
    end;
    function setup:CheckUpdates()
        local data, err = self:GetJSON("https://api.github.com/repos/sodawas/Buried/commits/main", { ["api.github.com"] = true });
        if type(data) ~= "table" or type(data.sha) ~= "string" or #data.sha ~= 40 or not data.sha:match("^%x+$") then
            return nil, err or "Missing commit ID";
        end;
        local result = { latest = data.sha, current = revision };
        if revision and #revision == 40 then result.changed = revision ~= data.sha; end;
        return result;
    end;
end;
