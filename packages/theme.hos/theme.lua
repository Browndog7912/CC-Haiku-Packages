-- Config API
local config = require("/system/apis/config")
local themeAPI = {}

-- Runs a check to see if themes are missing
function themeAPI.themeCheck()
    -- Creates themes folder if missing
    if fs.exists("/system/config/themes/") == false then
        fs.makeDir("/system/config/themes/")
    end
end

function themeAPI.init()
    -- Checks if the Themes folder exists
    themeAPI.themeCheck()
end

fallbackTheme = {
    ["name"] = "Classic",
    ["primary"] = colors.blue,
    ["success"] = colors.green,
    ["danger"] = colors.red,
    ["border"] = colors.gray,
    ["windowTitleBar"] = colors.blue,
    ["windowTitleBarText"] = colors.white,
    ["windowCloseButton"] = colors.red,
    ["windowMinimiseButton"] = colors.yellow,
    ["windowMaximizeButton"] = colors.green,
    ["windowMinimiseForground"] = colors.black,
    ["windowMaximizeForground"] = colors.white,
    ["windowCloseForground"] = colors.white,

    -- Taskbar
    ["taskbarBackground"] = colors.blue,
    ["taskbarClockBackground"] = colors.cyan,
    ["taskbarClockForground"] = colors.white,
    ["taskbarProcessBackground"] = colors.cyan,
    ["taskbarProcessForground"] = colors.white,
    ["startButtonBackground"] = colors.green,
    ["startButtonForground"] = colors.white,

    -- Applications
    --["darktheme"] = false,
    ["windowBackground"] = colors.white,
    ["windowSurfaceColor"] = colors.lightGray,
    ["windowSurfaceTextColor"] = colors.black,
    ["windowTextColor"] = colors.black,
    ["windowSecondaryText"] = colors.gray,

    ["windowButtonBackground"] = colors.lightGray,
    ["windowButtonForground"] = colors.black,
    ["windowButtonForeground"] = colors.black,

    ["surfaceButtonBackground"] = colors.gray,
    ["surfaceButtonForground"] = colors.white,

    ["surfaceLightText"] = colors.gray,

    ["desktopBackground"] = colors.cyan,

    -- Contex Menu
    ["menuBackground"] = colors.gray,
    ["menuText"] = colors.white,
    ["menuTextSecondary"] = colors.lightGray,

    -- User Input Field
    ["userInputBackground"] = colors.gray,
    ["userInputTextColor"] = colors.white,
    ["userInputPlaceholder"] = colors.lightGray,

    -- "Welcome" screen
    ["welcomeBackground"] = colors.cyan,
    ["welcomeTopBar"] = colors.blue,
    ["welcomeText"] = colors.white,
    ["welcomeTopBarText"] = colors.white,

    -- Start Menu
    ["startMenuBackg"] = colors.blue,
    ["startMenuForg"] = colors.white,
    ["startMenuListBackg"] = colors.white,
    ["startMenuListForg"] = colors.black,
}

-- Generates a list of all installed themes
function themeAPI.getAllThemes()
    themesList = {}

    themesList[1] = fallbackTheme
    -- Add fallback theme (Classic theme)
    -- If there are no themes installed
    -- and to prevent the themes being broken
    -- because of missing file

    -- Creates themes folder if missing
    themeAPI.themeCheck()

    local systemConfigPath = fs.list("/system/config/themes/")
    for i = 1, #systemConfigPath do
        if not fs.exists(fs.combine("/system/config/themes/", systemConfigPath[i])) then break end
        local file = fs.open(fs.combine("/system/config/themes/", systemConfigPath[i]), "r")
        local text = file.readAll()
        local data = textutils.unserialise(tostring(text))
        file.close()
        table.insert(themesList, data)
    end
    
    return themesList
end

-- Gets the a theme with a name
function themeAPI.getTheme(configItem)
    local allThemes = themeAPI.getAllThemes()
    for i = 1, #allThemes do
        if allThemes[i].name == configItem then
            return allThemes[i]
        end
    end
    return nil
end

-- Gets the current theme
function themeAPI.getCurrentTheme()
    configS = config.getSystemConfig()
    if configS["apperance"].theme == nil then return nil end
    local theme = themeAPI.getTheme(configS["apperance"].theme)
    return theme
end

function themeAPI.setCurrentTheme(applytheme)
    if themeAPI.getTheme(applytheme) == nil then return false end
    configS = config.getSystemConfig()
    configS["apperance"].theme = applytheme
    config.setSystemConfig(configS, false)
    return true
end

function themeAPI.getColor(key, fallback)
    local currentTheme = themeAPI.getCurrentTheme()
    if currentTheme[key] == nil then return fallback else return currentTheme[key] end
    return fallback
end

-- Custom theme modification

-- When a theme's color has been modifyed the 
-- system will have to create a custom theme
-- This sets up the theme
function themeAPI.createCustomTheme()
    myTheme = themeAPI.getCurrentTheme()
    if myTheme == nil then myTheme = fallbackTheme end
    currentThemeOf = mythemeAPI.name
    mythemeAPI.name = "My Current Theme"
    mythemeAPI.custom = true
    mythemeAPI.themeOf = currentThemeOf
    local file = fs.open("/system/config/themes/custom.theme", "w")
    file.write(textutils.serialise(myTheme))
    file.close()
    return true, "/system/config/themes/custom.theme"
end

-- Get custom theme
function themeAPI.getCustomTheme()
    --Checks if the theme is the same colors as the applyed one
    -- and checks if the custom theme exsits
    if not fs.exists("/system/config/themes/custom.theme") then
        themeAPI.createCustomTheme()
    end
    if not themeAPI.customThemeCheckCl() then
        themeAPI.createCustomTheme()
    end

    local file = fs.open("/system/config/themes/custom.theme", "r")
    local text = file.readAll()
    local data = textutils.unserialise(tostring(text))
    if not data[custom] == true then 
        themeAPI.createCustomTheme() 
        local file = fs.open("/system/config/themes/custom.theme", "r")
        local text = file.readAll()
        local data = textutils.unserialise(tostring(text))
        return data
    end
    return data
end

-- Checks if the current theme has the same colors as the current theme applyed
function themeAPI.customThemeCheckCl()
    if not fs.exists("/system/config/themes/custom.theme") then
        themeAPI.createCustomTheme()
    end

    local file = fs.open("/system/config/themes/custom.theme", "r")
    local text = file.readAll()
    local data = textutils.unserialise(tostring(text))
    customTheme = data
    currentTheme = themeAPI.getCurrentTheme()
    if currentthemeAPI.name == customthemeAPI.name then 
        return true, 1
    elseif customthemeAPI.themeOf == currentthemeAPI.name then
        return true
    else
        return false
    end
    return false
end


-- When a theme's color has been modifyed the 
-- system will have to create a custom theme
-- This sets up the theme
function themeAPI.modifyTheme(thkey, thvalue)
    local customTheme = themeAPI.getCustomTheme()
    customTheme[thkey] = thvalue
    
    local file = fs.open("/system/config/themes/custom.theme", "w")
    file.write(textutils.serialise(customTheme))
    file.close()

    themeAPI.setCurrentTheme("My Current Theme")

    return customTheme
end

return themeAPI