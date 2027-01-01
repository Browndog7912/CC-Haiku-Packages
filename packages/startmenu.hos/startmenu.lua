-- Add StartMenu
local wm = require("/system/apis/wm")
local process = require("/system/apis/process")
local event = require("/system/apis/event")
local dialog = require("/system/apis/dialog")
local theme = require("/system/apis/theme")
local auth = require("/system/apis/auth")

local myTheme = {
    primary=theme.getColor("primary", colors.blue),
    primaryForg=theme.getColor("primaryForg", colors.white),
    text=theme.getColor("windowTextColor", colors.white),
    success=theme.getColor("success", colors.green), --theme("success", colors.green), -- success
    danger=theme.getColor("danger", colors.red), --theme("danger", colors.red), -- danger
    startMenuBackg=theme.getColor("startMenuBackg", colors.blue),
    startMenuForg=theme.getColor("startMenuForg", colors.white),
    startMenuListBackg=theme.getColor("startMenuListBackg", colors.white),
    startMenuListForg=theme.getColor("startMenuListForg", colors.black),
}

local termwid, termhigh = term.getSize()
local startMenu = nil
startmenu = {}
_G.desktopStartMenuIsOpen = false

function startmenu.init()
    
end

function startmenu.getTableKeys(tab)
    local keyset = {}
    for k, v in pairs(tab) do
        keyset[#keyset + 1] = k
    end
    return keyset
end
function startmenu.getStartMenuProg()
    local config = require("/system/apis/config")
    local ok, result = pcall(function() 
        return config.getSystemConfig(false)["startmenu"]["pinned"]
    end)
    if not ok then return {} end
    if result == nil then return {} end
    return result
end


function startmenu.pressStartButton(basalt)
    local frame = basalt.getMainFrame()

    local animation = basalt.use("animation")
    if _G.desktopStartMenuIsOpen == true then
        local startFrame = startMenu
        _G.desktopStartMenuIsOpen = false
        isOpen = false
        startFrame:animate({x=1, y=termhigh + 1}, 0.15, "easeIn", function()
            startFrame:destroy()
        end)
        return
    end


    startmenu.openStartMenu(basalt)
end

function startmenu.closeStartMenu(basalt)
    if _G.desktopStartMenuIsOpen == true then
        local startFrame = startMenu
        _G.desktopStartMenuIsOpen = false
        isOpen = false
        event.dispatch("startmenu.close")
        startFrame:animate({x=1, y=termhigh + 1}, 0.15, "easeIn", function()
            startFrame:destroy()
        end)
        return
    end
end

function startmenu.openStartMenu(basalt) 
    
    local frame = basalt.getMainFrame()
    local startFrame = startMenu
    startMenu = frame:addFrame({
        x = 1,
        y = termhigh + 1,
        width = 29,
        height = 15,
        background = myTheme.startMenuBackg
    })  
    startMenu:toFront()
    event.dispatch("startmenu.open")
    startMenu:animate({x=1, y=termhigh - 15}, 0.15, "easeIn", function()
    end)
    _G.desktopStartMenuIsOpen = true


    local startMenuPrograms = startMenu:addList({
        height = 9,
        y = 3,
        items = startmenu.getStartMenuProg(),
        selectionBackground = myTheme.primary,
        selectionForeground = myTheme.primaryForg,
        foreground = myTheme.startMenuListForg,
        background = myTheme.startMenuListBackg,
    })

    local startMenuSidebar = startMenu:addList({
        height = 10,
        x = 17,
        y = 3,
        items = { "Files", "Documents", "Pictures", "Music", "Computer", "Control Panel", "Run" },
        selectionBackground = myTheme.primary,
        selectionForeground = myTheme.primaryForg,
        foreground = myTheme.startMenuListForg,
        background = myTheme.startMenuListBackg,
    })

    local powerButton = startMenu:addButton({
        text = "Power",
        height = 1,
        width = 5,
        background = colors.red,
        foreground = colors.white,
        x = 23,
        y = 14,
    })

    local allApplicationsBTN = startMenu:addButton({
        text = "All Programs >",
        background = myTheme.startMenuListBackg,
        foreground = myTheme.startMenuListForg,
        height = 1,
        width = 16,
        x = 1,
        y = 12,
    })

    local logoutButton = startMenu:addButton({
        text = "Logout",
        background = colors.yellow,
        foreground = colors.black,
        height = 1,
        width = 6,
        x = 16,
        y = 14,
    })

    local accountLogo = startMenu:addLabel({
        text = tostring(_G.os_session_username),
        height = 1,
        width = 6,
        x = 2,
        y = 1,
    })

    startMenuPrograms:onSelect(function(_, _, item)
        startmenu.closeStartMenu(basalt)
        process.startWindowProcess(item.value)
    end)

    allApplicationsBTN:onClick(function()
        if allApplicationsBTN.text == "< Pinned Program" then
            allApplicationsBTN.text = "All Programs >"
            startMenuPrograms.items = startmenu.getStartMenuProg()
            return
        end

        if allApplicationsBTN.text == "All Programs >" then
            allApplicationsBTN.text = "< Pinned Program"
            startMenuPrograms.items = startmenu.getTableKeys(config.getInstalledApps())
        end

    end)

    startMenuSidebar:onSelect(function(_, _, item)
        startmenu.closeStartMenu(basalt)
        if item.value == "Run" then
            dialog.showRunBox(basalt)
        end
        if item.value == "Files" then
            process.startWindowProcessNoID("/system/systemapps/files/main.lua", basalt)
            --wm.runApp("/system/shell.lua", basalt)
        end
        if item.value == "Control Panel" then
            process.startWindowProcess("control panel")
            --wm.runApp("/system/systemprograms/cpl/main.lua", basalt)
        end
    end)

    logoutButton:onClick(function(_, _, item)
        event.dispatch("os.logout")
        _G.logingOut = true
        _G.desktopUIBasalt.stop()
    end)

    powerButton:onClick(function(_, _, item)
        startmenu.closeStartMenu(basalt)
        dialog.showPowerBox(basalt)
    end)
end

return startmenu