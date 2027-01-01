-- processAPI API
processAPI = {}
local wm = require("/system/apis/wm")
local config = require("/system/apis/config")
local event = require("/system/apis/event")
local termx, termy = _G.termsizex, _G.termsizey
function processAPI.init()
    _G.procesesList = {}
    event.on("os.logout", function()
        _G.procesesList = {}
    end)
    
    -- How the values are layed out 
    --[[
    {
        [1] = { -- ID is 1
            id=1, -- The processes ID
            mainwindowid = 1, -- the main procesesList main window
        }
    }
    ]]
end

function processAPI.startWindowProcess(programid, args)

    local processID = #_G.procesesList + 1
    local installedApps = config.getInstalledApps()
    local programPath = installedApps[programid]
    if programPath == nil then return "Invalid Path" end
    if not fs.exists(programPath) then return "Path not found!" end
    local file = fs.open(programPath, "r")
    local text = file.readAll()
    local progdata = textutils.unserialise(tostring(text))
    if progdata["exe"] == nil then return "Invalid Program Data" end
    local title = progdata["title"] 
    if progdata["background"] == true then pcall(function() shell.run(progdata["exe"]); end) return end
    --if progdata["title"] == nil then local title = "Application" end 
    local windowid = wm.drawWindowApplication(progdata["exe"], title, termx, termy - 1, 1, 1, processID, args)
    _G.procesesList[processID] = { id = processID, wmId = windowid, ["programid"] =  programid, ["programPath"] = programPath}
    event.dispatch("taskar.refreshTasks")
end

function processAPI.showProcess(processID)
    if _G.procesesList[processID] == nil then return end
    --if _G.procesesList[processID][id] == nil then return end
    --if _G.procesesList[processID][wmId] == nil then return end
    --if not _G.procesesList[processID][id] == processID then return end
    local ok, result = pcall(function()
        wm.show(_G.procesesList[processID]["wmId"])
    end)
    return ok, result
end

function processAPI.startWindowProcessNoID(programid)
    --print(#_G.procesesList)
    --table.insert(_G.procesesList, { id = #_G.procesesList + 1 })
    local termx, termy = term.getSize()

    wm.drawWindowApplication(programid, "Test Application", termx, termy - 1, 1, 1)
end

return processAPI