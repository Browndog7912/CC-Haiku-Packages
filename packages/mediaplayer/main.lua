local wm = require("/system/apis/wm")

local basalt = _G.desktopUIBasalt
local frame = basalt.getMainFrame()
local termwid, termhigh = term.getSize()
speaker = peripheral.find("speaker")
if speaker == nil then return end
local windowId, mediaFrame = wm.addDrgWindowFrame(32, 5, 4, termhigh - 5, "Media Player", true, false, false)


ipodconfig = { "mtr:tactile_map_music", "music.game", "music.end", "music.menu", "coconut_mall", "music.credits", "music.under_water" }

local config = require("/system/apis/config")

function theme(key, fallback)
    local theme = config.getCurrentTheme()
    if theme[key] == nil then return fallback else return theme[key] end
    return fallback
end

dialogTheme = {
    windowTitleBar=theme("windowTitleBar", colors.blue),
    windowTitleBarText=theme("windowTitleBarText", colors.white),
    windowCloseButton=theme("windowCloseButton", colors.red),
    windowMinimiseButton=theme("windowMinimiseButton", colors.yellow),
    windowMaximizeButton=theme("windowMaximizeButton", colors.green),
    windowMinimiseForground=theme("windowMinimiseForground", colors.black),
    windowMaximizeForground=theme("windowMaximizeForground", colors.white),
    windowMaximizeForground=theme("windowCloseForground", colors.white),
    windowBackground=theme("windowBackground", colors.white),
    windowTextColor=theme("windowTextColor", colors.black),
    userInputBackground=theme("userInputBackground", colors.gray),
    userInputTextColor=theme("userInputTextColor", colors.white),
    userInputPlaceholder=theme("userInputPlaceholder", colors.white),
    windowButtonBackground=theme("windowButtonBackground", colors.gray),
    windowButtonForground=theme("windowButtonForground", colors.white),

    welcomeBackground=theme("welcomeBackground", colors.cyan),
    welcomeTopBar=theme("welcomeTopBar", colors.blue),
    welcomeText=theme("welcomeText", colors.white),
    welcomeForground=theme("welcomeForground", colors.white),
}



local sound = mediaFrame:addComboBox({
    x = 2,
    y = 2,
    width = 20,
    placeholder = "Your song id",
    dropHeight = 2,
    autoComplete = true,
    items = ipodconfig,
})
    
local submitButton = mediaFrame:addButton({
    x = 23,
    y = 2,
    width = 4,
    height = 1,
    text = "Play",
    foreground = colors.white,
    background = colors.green,
}):onClick(function()
    if string.find(sound.text, ".dfpwm") then
        dfpwmMessage()
        basalt.schedule(function()
            shell.run("speaker play "..sound.text)
            os.reboot()
        end)
    else
        speaker.playSound(sound.text)
    end
end)

local stopBTN = mediaFrame:addButton({
    x = 28,
    y = 2,
    width = 4,
    height = 1,
    text = "Stop",
    foreground = colors.white,
    background = colors.red,
}):onClick(function()
    speaker.stop()
end)
