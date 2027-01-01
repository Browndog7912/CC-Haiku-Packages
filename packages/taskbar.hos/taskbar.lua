local termwid, termhigh = term.getSize()
local startmenu = require("/system/apis/startmenu")
local config = require("/system/apis/config")
local theme = require("/system/apis/theme")
local process = require("/system/apis/process")
local wm = require("/system/apis/wm")
local event = require("/system/apis/event")
local taskbar = {}

function taskbar.init() end

local colors = {
    taskbarColor = colors.blue,
    startButtonColor = colors.green,
    clockButtonColor = colors.cyan
}

local function getTaskbarPosition()
    local config = config.getSystemConfig(false)
    --if config == nil then return end
    --if config["taskbar"] == nil then return end
    --if config["taskbar"]["position"] == nil then return end
    return config["taskbar"]["position"]
end

tbcolors = {
    taskbarColor=theme.getColor("taskbarBackground", colors.blue),
    startButtonColor=theme.getColor("startButtonBackground", colors.green),
    clockButtonColor=theme.getColor("taskbarClockBackground", colors.cyan),
    -- Forground
    startButtonForground=theme.getColor("startButtonForground", colors.white),
    taskbarClockForground=theme.getColor("taskbarClockForground", colors.white),
}

function taskbar.displayTaskbar(basalt)
    _G.taskbar_api_no_taskbar = false
    local taskbarYPos = termhigh

    local frame = basalt.getMainFrame()
    _G.taskbarapi_taskbar = frame:addFrame({
        width = termwid,
        height = 1,
        y = taskbarYPos,
        text = "",
        background = tbcolors.taskbarColor
    })

    local taskbarPos = getTaskbarPosition()

    if taskbarPos == "top" then
        _G.taskbarapi_taskbar.y = 1
    else
        _G.taskbarapi_taskbar.y = taskbarYPos
    end

    local startButton = _G.taskbarapi_taskbar:addButton({
        width = 5,
        height = 1,
        y = 1,
        text = "Start",
        background = tbcolors.startButtonColor,
        forground = tbcolors.startButtonForground,
    })

    local clockButton = _G.taskbarapi_taskbar:addButton({
        width = string.len(textutils.formatTime(os.time())),
        height = 1,
        x = termwid - string.len(textutils.formatTime(os.time())) + 1,
        y = 1,
        text = textutils.formatTime(os.time()),
        background = tbcolors.clockButtonColor,
    })

    basalt.schedule(function()
        while true do
            sleep(0.01)
            clockButton.text = textutils.formatTime(os.time())
            clockButton.width = string.len(textutils.formatTime(os.time()))
            clockButton.x = termwid - string.len(textutils.formatTime(os.time())) + 1
        end
    end)

    if topbar == true then
        clockButton.x = math.floor(termwid / 2 - string.len(textutils.formatTime(os.time())) + 4)
    end

    startButton:onClick(function(self, mouseButton, x, y)
        startmenu.pressStartButton(basalt)
    end)

    _G.taskbar_tasklist = _G.taskbarapi_taskbar:addRow({
        width = "{parent.width - 12}",
        height = 1,
        y = 1,
        x = 6,
        gap = 1,
        background = tbcolors.taskbarColor,
        scrollable = true,
        scrollXEnabled = true,
        scrollYEnabled = false,
        scrollbar = "hidden",
    })

    taskbar.refreshTasks()

    event.on("taskar.refreshTasks", function()
        if _G.taskbar_api_no_taskbar == true then return else
            taskbar.refreshTasks()
        end
    end)

    event.on("startmenu.open", function()
        if _G.taskbar_api_no_taskbar == true then return else
            _G.taskbarapi_taskbar:toFront()
        end
    end)

    clockButton:onClick(function(self, mouseButton, x, y)
    local toast = frame:addToast()
    toast:show("The time is "..textutils.formatTime(os.time()))
end)

end

function taskbar.refreshTasks()
    if _G.taskbar_api_no_taskbar == true then return end
    _G.taskbar_tasklist = _G.taskbarapi_taskbar:addRow({
        width = "{parent.width - 12}",
        height = 1,
        y = 1,
        x = 6,
        gap = 1,
        background = tbcolors.taskbarColor,
        scrollable = true,
        scrollXEnabled = true,
        scrollYEnabled = false,
        scrollbar = "hidden",
    })

    local tbprocs = _G.procesesList
    --TASKBARTASKSLIST = {}
    for index, item in ipairs(tbprocs) do
        local windowtitle = wm.getTitle(tonumber(item["wmId"]))
        if wm.getFocus(tonumber(item["wmId"])) then
            txtcolor = colours.yellow
        else
            txtcolor = colours.white
        end
        _G.taskbar_tasklist:addButton({
            width = #tostring(windowtitle),
            height = 1,
            text = tostring(windowtitle),
            background = colours.cyan,
            foreground = txtcolor,
        }):onClick(function()
            process.showProcess(tonumber(item["id"]))
        end)
        --[[
        local windowtitle = wm.getTitle(item["wmId"])
        local processid = item["id"]
        --table.insert(TASKBARTASKSLIST, {item, windowtitle, processid})
        _G.taskbar_tasklist:addButton({
            width = 5,
            height = 2,
            text = windowtitle,
        }):onClick(function()
            process.showProcess(processid)
        end)]]
    end


end

function taskbar.closeTaskbar() 
    event.clear("taskar.refreshTasks")
    event.clear("startmenu.open")
    _G.taskbar_api_no_taskbar = true
    _G.taskbarapi_taskbar:destroy()
end

return taskbar