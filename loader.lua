-- loader.lua
local Branch = ... or "v4beta"
local FloodGUIRepo = "https://raw.githubusercontent.com/tomatotxt/Flood-GUI/refs/heads/" .. Branch

local hasFS = type(isfolder) == "function"
    and type(makefolder) == "function"
    and type(writefile) == "function"

if hasFS then
    for _, dir in ipairs({ "Flood-GUI", "Flood-GUI/TAS", "Flood-GUI/TAS FILES" }) do
        if not isfolder(dir) then
            pcall(makefolder, dir)
        end
    end
end

local function fetch(webpath)
    local fullurl = (FloodGUIRepo .. webpath):gsub(" ", "%%20")
    local ok, res = pcall(game.HttpGet, game, fullurl)
    if not ok or type(res) ~= "string" or #res == 0 or res:match("^404: Not Found") then
        warn("[Flood GUI Loader] HTTP fetch failed for " .. fullurl .. ": " .. tostring(res))
        return nil
    end
    if hasFS then
        pcall(writefile, "Flood-GUI" .. webpath, res)
    end
    return res
end

local startimport = tick()
local targetPath = "/Flood GUI v4"
local source = fetch(targetPath)

if source then
    print("Imported Flood GUI in " .. tostring(tick() - startimport))
    local chunk
    if hasFS and type(loadfile) == "function" then
        local ok, fn = pcall(loadfile, "Flood-GUI" .. targetPath)
        if ok and type(fn) == "function" then
            chunk = fn
        end
    end
    if not chunk then
        chunk = loadstring(source)
    end
    if chunk then
        chunk(Branch)
    end
elseif hasFS and type(isfile) == "function" and type(loadfile) == "function" and isfile("Flood-GUI" .. targetPath) then
    warn("[Flood GUI Loader] Using cached local copy of Flood GUI v4.")
    local ok, chunk = pcall(loadfile, "Flood-GUI" .. targetPath)
    if ok and type(chunk) == "function" then
        chunk(Branch)
    end
end
