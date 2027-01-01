-- AuroraOS Window Manager
local termwid, termhigh = term.getSize()
local config = require("/system/apis/config")
local event = require("/system/apis/event")
local progenv = require("/system/apis/progenv")
local theme = require("/system/apis/theme")

windoman = {}

wmTheme = {
    windowTitleBar=theme.getColor("windowTitleBar", colors.brown),
    windowTitleBarText=theme.getColor("windowTitleBarText", colors.white),
    windowCloseButton=theme.getColor("windowCloseButton", colors.red),
    windowMinimiseButton=theme.getColor("windowMinimiseButton", colors.yellow),
    windowMaximizeButton=theme.getColor("windowMaximizeButton", colors.green),
    windowMinimiseForground=theme.getColor("windowMinimiseForground", colors.black),
    windowMaximizeForground=theme.getColor("windowMaximizeForground", colors.white),
    windowMaximizeForground=theme.getColor("windowCloseForground", colors.white),
    windowBackground=theme.getColor("windowBackground", colors.white)
}


function windoman.init()
    _G.windowFrames = {}

end

function windoman.drawWindowApplication(program, title, windowwidth, windowhight, windowx, windowy, processID, args)
    if program == nil then return false end 
    if not fs.exists(program) then return false end
    if windowwidth == nil then return false end 
    if windowhight == nil then return false end 
    if windowx == nil then return false end 
    if windowy == nil then return false end 
    if title == nil then local title = "Application" end 
    if processID == nil then local processID = 0 end
    local basalt = _G.desktopUIBasalt
    local frame = basalt.getMainFrame()
    local windowFrame = windoman.drawFrameWindow(windowwidth, windowhight, windowx, windowy)
    --debugger.stop()
    local windowID = #_G.windowFrames + 1
    local WindowCloseButton = windowFrame:addButton({
        width = 1,
        height = 1,
        y = 1,
        x = windowwidth,
        text = "X",
        background = wmTheme.windowCloseButton,
        foreground = wmTheme.windowCloseForground,
    })

    WindowCloseButton:onClick(function(self, mouseButton, x, y)
        if not(processID == 0) or not(processID == nil) then
            _G.procesesList[processID] = nil
        end
        table.remove(_G.windowFrames, windowID)
        windowFrame:destroy()
        event.dispatch("taskar.refreshTasks")
    end)
    
    local WindowMinimiseButton = windowFrame:addButton({
        width = 1,
        height = 1,
        y = 1,
        x = windowwidth - 1,
        text = string.char(22),
        background = wmTheme.windowMinimiseButton,
        foreground = wmTheme.windowMinimiseForground,
    })
    WindowMinimiseButton:onClick(function(self, mouseButton, x, y)
        windowFrame.visible = false
        _G.windowFrames[windowID]["showing"] = false
        _G.windowFrames[windowID]["focus"] = false
        event.dispatch("taskar.refreshTasks")
    end)
    local WindowTitle = windowFrame:addLabel({
        width = windowwidth - 2,
        height = 1,
        y = 1,
        x = 1,
        text = title,
        foreground =  wmTheme.windowTitleBarText,
    })
    local WindowProgram = windowFrame:addProgram({
        x = 1,
        y = 2,
        width = windowwidth,
        height = windowhight - 1,
    })
    
    WindowProgram.env = progenv.build({
        processid = 0,
        ["windowid"] = windowID,
    })
    if args == nil then
        WindowProgram:execute(program)
    else
        WindowProgram:execute(program, args)
    end
    WindowProgram:onDone(function(self, ok, result)
        table.remove(_G.windowFrames, windowID)
        windowFrame:destroy()
    end)

    WindowProgram:onError(function(self, err, trace)
        local dialog = require("/system/apis/dialog")
        if dialog then
            dialog.showError(basalt, "App Crashed", tostrin(err))
        end
    end)
    WindowProgram:focus()
    windowFrame:toFront()
    pcall(function()if _G.wm_lastFocus then _G.windowFrames[_G.wm_lastFocus]["focus"] = false end end)
    table.insert(_G.windowFrames, { id = windowID, ["program"] = program, ["Title"] = title, ["windowframe"] = windowFrame, showing = true, elements = { WindowCloseButton, WindowMinimiseButton, WindowTitle, program }, ["processId"] = processID })
    _G.windowFrames[windowID]["focus"] = true
    _G.wm_lastFocus = windowID

    return windowID
end

function windoman.show(id)
    local windowFrame = _G.windowFrames[id]["windowframe"]
    windowFrame.visible = true
    windowFrame:toFront()
    pcall(function()if _G.wm_lastFocus then _G.windowFrames[_G.wm_lastFocus]["focus"] = false end end)
    _G.windowFrames[id]["showing"] = true
    _G.windowFrames[id]["focus"] = true
    windowFrame:focus()
    _G.wm_lastFocus = id
    event.dispatch("taskar.refreshTasks")
end

function windoman.close(id)
    if _G.wm_lastFocus == id then _G.wm_lastFocus = nil end
    local windowFrame = _G.windowFrames[id]["windowframe"]
    table.remove(_G.windowFrames, windowID)
    windowFrame:destroy()
    event.dispatch("taskar.refreshTasks")
end

function windoman.forceClose(id)
    local windowFrame = _G.windowFrames[id]["windowframe"]
    table.remove(_G.windowFrames, windowID)
    windowFrame:destroy()
end

function windoman.hideWindow(id)
    _G.windowFrames[id]["showing"] = false
    _G.windowFrames[id]["focus"] = false
    local windowFrame = _G.windowFrames[id]["windowframe"]
    windowFrame.visible = false
    event.dispatch("taskar.refreshTasks")
end

function windoman.setWindowTitle(id, title)
    local windowFrame = _G.windowFrames[id]
    windowFrame.title = title
    local windowTitleElement = _G.windowFrames[id]["elements"][3]
    if windowTitleElement == nil then return nil end
    windowTitleElement.text = title
    event.dispatch("taskar.refreshTasks")
end


function windoman.getTitle(id)
    local windowTitleElement = _G.windowFrames[id]["elements"][3]
    if windowTitleElement == nil then return nil end
    return windowTitleElement.text
end

function windoman.getFocus(id)
    return _G.windowFrames[id]["focus"]
end

function windoman.closeAllWindows() 
    for key, value in pairs(_G.windowFrames) do
        windoman.forceClose(key)
        sleep(1)
    end
end

function windoman.drawFrameWindow(fwidth, fheight, fx, fy)
    local basalt = _G.desktopUIBasalt
    local frame = basalt.getMainFrame()
    local windowFrame = frame:addFrame({
        width = fwidth,
        height = fheight,
        x = fx,
        y = fy,
        background = wmTheme.windowBackground,
    })

    local titleBar = windowFrame:addFrame({
        width = fwidth,
        height = 1,
        y = 1,
        background = wmTheme.windowTitleBar,
    })
    return windowFrame
end

function windoman.drawWindow(fwidth, fheight, fx, fy, title, close, minimise, noclosework)
    local basalt = _G.desktopUIBasalt
    local frame = basalt.getMainFrame()
    local windowFrame = windoman.drawFrameWindow(fwidth, fheight, fx, fy)
    local windowID = #_G.windowFrames + 1

    local WindowTitle = windowFrame:addLabel({
        width = fwidth - 2,
        height = 1,
        y = 1,
        x = 1,
        text = title,
        foreground = wmTheme.windowTitleBarText
    })

    if close then
        local WindowCloseButton = windowFrame:addButton({
            width = 1,
            height = 1,
            y = 1,
            x = fwidth,
            text = "X",
            foreground = wmTheme.windowCloseForground,
            background = wmTheme.windowCloseButton,
        })
        if not noclosework == true then
            WindowCloseButton:onClick(function(self, mouseButton, x, y)
                table.remove(_G.windowFrames, windowID)
                windowFrame:destroy()
            end)
        end
    end
    if minimise then
        local WindowMinimiseButton = windowFrame:addButton({
            width = 1,
            height = 1,
            y = 1,
            x = fwidth - 1,
            text = string.char(22),
            background = wmTheme.windowMinimiseButton,
            foreground = wmTheme.windowMinimiseForground,
        })

        WindowMinimiseButton:onClick(function(self, mouseButton, x, y)
            windowFrame.visible = false
            _G.windowFrames[windowID]["showing"] = false
        end)
    end

    
    windowFrame:focus()
    table.insert(_G.windowFrames, { id = windowID, ["Title"] = title, ["windowframe"] = windowFrame, showing = true, elements = { nil, nil, WindowTitle, nil } })

    return windowID, windowFrame
end 

local function absoluteEventPosition(source, x, y)
    local source_x, source_y = source:getAbsolutePosition()
    return source_x + (tonumber(x) or 1) - 1,
        source_y + (tonumber(y) or 1) - 1
end

function windoman.addDrgWindowFrame(fwidth, fheight, fx, fy, title, close, minimise, noclosework)
    local basalt = _G.desktopUIBasalt
    local frame = basalt.getMainFrame()
    local dragWindow = frame:addFrame({
        width = fwidth,
        height = fheight,
        x = fx,
        y = fy,
        background = wmTheme.windowTitleBar,
        draggable = true,
    })

    local windowFrame = dragWindow:addFrame({
        width = "{parent.width}",
        height = "{parent.height - 1}",
        x = 1,
        y = 2,
        background = wmTheme.windowBackground,
    })

    dragWindow:setDraggingMap({{x=1, y=1, width="full", height=1}})

    local titleBar = dragWindow:addLabel({
        width = fwidth,
        height = 1,
        y = 1,
        text = title,
    })
    
    if close then
        local WindowCloseButton = dragWindow:addButton({
            width = 1,
            height = 1,
            y = 1,
            x = fwidth,
            text = "X",
            foreground = wmTheme.windowCloseForground,
            background = wmTheme.windowCloseButton,
        })
        if not noclosework == true then
            WindowCloseButton:onClick(function(self, mouseButton, x, y)
                table.remove(_G.windowFrames, windowID)
                dragWindow:destroy()
            end)
        end
    end
    if minimise then
        local WindowMinimiseButton = dragWindow:addButton({
            width = 1,
            height = 1,
            y = 1,
            x = fwidth - 1,
            text = string.char(22),
            background = wmTheme.windowMinimiseButton,
            foreground = wmTheme.windowMinimiseForground,
        })

        WindowMinimiseButton:onClick(function(self, mouseButton, x, y)
            dragWindow.visible = false
            _G.windowFrames[windowID]["showing"] = false
        end)
    end

    
    dragWindow:focus()
    dragWindow:toFront()
    table.insert(_G.windowFrames, { id = windowID, ["Title"] = title, ["windowframe"] = windowFrame, showing = true, elements = { nil, nil, WindowTitle, nil } })

    return windowID, windowFrame
end

--[[function drawWindow(notbasalt, fwidth, fheight, fx, fy, fclosebutton)
    local basalt = _G.desktopUIBasalt
    local frame = basalt.getMainFrame()
    local windowFrame = frame:addFrame({
        width = fwidth,
        height = fheight,
        x = fx,
        y = fy,
    })

    local titleBar = windowFrame:addFrame({
        width = termwid,
        height = 1,
        y = 1,
        background = colors.blue
    })

    if fclosebutton == true then
        local WindowCloseButton = titleBar:addButton({
            width = 1,
            height = 1,
            y = 1,
            x = fwidth,
            text = "X",
            background = colors.red
        })

        WindowCloseButton:onClick(function(self, mouseButton, x, y)
            windowFrame.visible = false
            windowFrame = null
        end)
    end

    return windowFrame
end]]

return windoman