-- Desktop Session (for loging out and in)
local taskbar = require("/system/apis/taskbar")
local startmenu = require("/system/apis/startmenu")
local wm = require("/system/apis/wm")
local event = require("/system/apis/event")


desktop_session = {}

function desktop_session.logout() 
    event.dispatch("os.logout")
    _G.logingOut = true
    _G.desktopUIBasalt.stop()
    shell.run("/system/desktop/desktop.lua /system/desktop/newauth.lua")
    event.clear("taskar.refreshTasks")
    event.clear("startmenu.open")
    shell.run("/system/desktop/desktop.lua /system/desktop/newauth.lua")
end

return desktop_session