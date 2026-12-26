if not game:IsLoaded() then
    game.Loaded:Wait();
end;

local version = "Latest";
local repo = "https://raw.githubusercontent.com/sodawas/Buried/main/";
local url = repo .. "loader.luau?launch=" .. os.time();

assert(loadstring(game:HttpGet(url, true)))(version);