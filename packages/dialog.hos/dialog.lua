-- Dialog Service
local termwid, termhigh = term.getSize()
local wm = require("/system/apis/wm")
local config = require("/system/apis/config")
local theme = require("/system/apis/theme")
dialog = {}

dialogTheme = {
    windowTitleBar=theme.getColor("windowTitleBar", colors.blue),
    windowTitleBarText=theme.getColor("windowTitleBarText", colors.white),
    windowCloseButton=theme.getColor("windowCloseButton", colors.red),
    windowMinimiseButton=theme.getColor("windowMinimiseButton", colors.yellow),
    windowMaximizeButton=theme.getColor("windowMaximizeButton", colors.green),
    windowMinimiseForground=theme.getColor("windowMinimiseForground", colors.black),
    windowMaximizeForground=theme.getColor("windowMaximizeForground", colors.white),
    windowMaximizeForground=theme.getColor("windowCloseForground", colors.white),
    windowBackground=theme.getColor("windowBackground", colors.white),
    windowTextColor=theme.getColor("windowTextColor", colors.black),
    userInputBackground=theme.getColor("userInputBackground", colors.gray),
    userInputTextColor=theme.getColor("userInputTextColor", colors.white),
    userInputPlaceholder=theme.getColor("userInputPlaceholder", colors.white),
    windowButtonBackground=theme.getColor("windowButtonBackground", colors.gray),
    windowButtonForground=theme.getColor("windowButtonForground", colors.white),

    welcomeBackground=theme.getColor("welcomeBackground", colors.cyan),
    welcomeTopBar=theme.getColor("welcomeTopBar", colors.blue),
    welcomeText=theme.getColor("welcomeText", colors.white),
    welcomeForground=theme.getColor("welcomeForground", colors.white),
}

function dialog.showRunBox(basalt)
    local frame = basalt.getMainFrame()
    local windowId, runFrame = wm.addDrgWindowFrame(32, 4, 2, termhigh - 5, "Run", true, false, false)
    runFrame.backgroud = colors.white

    runFrame:addLabel({
        text = "Open: ",
        x = 2,
        y = 2,
        foreground = dialogTheme.windowTextColor,
    })

    local input = runFrame:addInput({
        x = 8,
        y = 2,
        width = 20,
        placeholder = "Run Program Here",
        foreground = dialogTheme.userInputTextColor,
        background = dialogTheme.userInputBackground,
    })
    
    local submitButton = runFrame:addButton({
        x = 29,
        y = 2,
        width = 3,
        height = 1,
        text = "Run",
        foreground = dialogTheme.windowButtonForground,
        background = dialogTheme.windowButtonBackground,
    })

    submitButton:onClick(function(self, mouseButton, x, y)
        dialog.showError(_G.desktopUIBasalt, "Unsupported", "This feature is not working yet!")
    end)
end

function dialog.showPowerBox(basalt)
    local termwid, termhigh = term.getSize()
    local frame = basalt.getMainFrame()
    local id, powerFrame = wm.addDrgWindowFrame(20, 5, 5, termhigh - 17, "Turn of computer", true)
    powerFrame.background = dialogTheme.welcomeBackground
    local bottomBar = powerFrame:addFrame({
        width = 20,
        height = 1,
        y = 4,
        background = dialogTheme.welcomeTopBar
    })
    
    local cancelButton = bottomBar:addButton({
        x = 14,
        y = 1,
        width = 6,
        height = 1,
        text = "Cancel",
    })

    local shutdownButton = powerFrame:addButton({
        x = 3,
        y = 2,
        width = 8,
        height = 1,
        background = colors.red,
        text = "Shutdown",
    }):onClick(function()
        os.shutdown()
    end)

    local restartButton = powerFrame:addButton({
        x = 12,
        y = 2,
        width = 7,
        background = colors.green,
        height = 1,
        text = "Restart",
    }):onClick(function()
        os.reboot()
    end)
    cancelButton:onClick(function(self, mouseButton, x, y)
        powerFrame:destroy()
    end)
end


function dialog.showError(basalt, title, message) 
    local frame = basalt.getMainFrame()
    local dialog = frame:addDialog({
        boxWidth = 32,
        titleBackground = dialogTheme.windowTitleBar,
        titleForeground = dialogTheme.windowTitleBarText,
        boxBackground = dialogTheme.windowBackground,
        boxForeground = dialogTheme.windowTextColor,
    })
    dialog:alert(title, message)
end

function dialog.showErrorM(title, message, basalt) 
    --local basalt = _G.desktopUIBasalt 
    local frame = basalt.getMainFrame()
    local dialog = frame:addDialog({
        boxWidth = 32,
        titleBackground = dialogTheme.windowTitleBar,
        titleForeground = dialogTheme.windowTitleBarText,
        boxBackground = dialogTheme.windowBackground,
        boxForeground = dialogTheme.windowTextColor,
    })
    dialog:alert(title, message)
end

function dialog.showInfo(title, message, basalt)
    --local basalt = _G.desktopUIBasalt 
    local frame = basalt.getMainFrame()
    local dialogS = frame:addDialog({
        boxWidth = 32,
        titleBackground = dialogTheme.windowTitleBar,
        titleForeground = dialogTheme.windowTitleBarText,
        boxBackground = dialogTheme.windowBackground,
        boxForeground = dialogTheme.windowTextColor,
    })
    dialogS:alert(title, message)
end

function dialog.showPrompt(title, message, defInput, callback, basalt) 
    --local basalt = _G.desktopUIBasalt 
    local frame = basalt.getMainFrame()
    local dialog = frame:addDialog({
        boxWidth = 32,
        titleBackground = dialogTheme.windowTitleBar,
        titleForeground = dialogTheme.windowTitleBarText,
        boxBackground = dialogTheme.windowBackground,
        boxForeground = dialogTheme.windowTextColor,
    })
    dialog:prompt(title, message, defInput, function(text) 
        pcall(callback, text)
    end)
end


function dialog.showFilePicker(title, message) 
    local basalt = _G.desktopUIBasalt
    local frame = basalt.getMainFrame()
    local desktopwidth, desktopheight = frame:getSize()
    wm.drawWindow(32, 20, 5, 5, 5, "Dialog", true, false, false)
end

function dialog.confirm(title, message, yescallback, nocallback, basalt)
    --local basalt = _G.desktopUIBasalt 
    local frame = basalt.getMainFrame()
    local askPromptDialog = frame:addDialog({
            boxWidth = 32,
            titleBackground = colors.blue,
            boxBackground = colors.white,
            boxForeground = colors.black,
        })
        askPromptDialog:confirm(title, message, function(yes)
            if yes == true then
                pcall(yescallback)
                return
            end
            pcall(nocallback)
            return
        end)
        askPromptDialog:focus()
end

function logoutofuser()
    local basalt = _G.desktopUIBasalt
    local frame = basalt.getMainFrame()
    local askPromptDialog = frame:addDialog({
        boxWidth = 32,
        titleBackground = colors.blue,
        boxBackground = colors.white,
        boxForeground = colors.black,
    })
    askPromptDialog:confirm("Log out ".._G.osProductName, "Logout of the user?", function(yes)
        if yes == true then
            _G.desktopUIBasalt.stop()
            os.shutdown()
        end
    end)
    askPromptDialog:focus()
end

function dialog.init()
    -- Placeholder for things to come!
end

return dialog