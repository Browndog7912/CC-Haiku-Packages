local basalt = require("/apis/basalt")
local driver = require("/system/apis/driver")
local config = require("/system/apis/config")
local theme = require("/system/apis/theme")

local appTheme = {
    background=theme.getColor("windowBackground", colors.white),
    foreground=theme.getColor("windowTextColor", colors.black),
    muted=theme.getColor("windowsSecondaryText", colors.gray),
    surface=theme.getColor("windowSurfaceColor", colors.lightGray),
    surfaceForg=theme.getColor("windowSurfaceTextColor",colors.black),
    primary=theme.getColor("primary", colors.blue),
    primaryForg=theme.getColor("primaryForg", colors.white),
    text=theme.getColor("windowTextColor", colors.white),
    success=theme.getColor("success", colors.green), --theme("success", colors.green), -- success
    danger=theme.getColor("danger", colors.red), --theme("danger", colors.red), -- danger
    border=theme.getColor("border", colors.gray), --theme("border", colors.gray), --border
    windowButtonBackground=theme.getColor("windowButtonBackground", colors.lightGray),
    windowButtonForground=theme.getColor("windowButtonForground", colors.black),
    surfaceButtonBackground=theme.getColor("surfaceButtonBackground", colors.lightGray),
    surfaceButtonForground=theme.getColor("surfaceButtonForground", colors.black),
    pressed=colors.cyan, --theme("btn_clicked", colors.cyan), -- btn_clicked
}


local frame = basalt.getMainFrame()
frame.background = colors.white
driverapi.refreshDevices()


-- Create the toolbar
local toolbar = frame:addFrame({
    x=1, 
    y=1, 
    width="{parent.width}", height=2,
    background=appTheme.background,
})

local function toolbarButton(x, width, text, callback)
    local button = toolbar:addButton({
        x=x,
        y=1, 
        width=width, 
        height=1, 
        text=text,
        foreground=colors.white, --appTheme.toolbarforground, 
        background=appTheme.border,
    })
    button:setStateStyle("hover", {background=appTheme.primary, foreground=appTheme.primaryForg})
    button:setStateStyle("pressed", {background=appTheme.pressed, foreground=colors.black})
    button:onClickUp(function(_, mouse_button)
        callback()
    end)
    return button
end

toolbar:addFrame({
    x=1, y=1, width="{parent.width}", height=1,
    background=appTheme.border, 
    disabled=true,
})

-- ##################
-- #GET DEVICES LIST#
-- ##################


function makeList(device)
    devices = driver.getDevices()
    drivdevis = devices[device]
    perfs = {}
    if drivdevis == nil then return {} end
    for index, item in pairs(drivdevis) do
        table.insert(perfs, { text = item["name"] } )
    end
    return perfs
end

function createDevicesList()
    driverapi.refreshDevices()
    label = "Unknown PC"
    if os.getComputerLabel() == nil then
        label = os.getComputerID()
    else
        label = os.getComputerLabel()
    end

local devices = {
    {
        text = label,
        expanded = true,
        children = {
            {
                text = "Speakers",
                areas = { },
                children = makeList("speaker"),
            },
            {
                text = "Modems",
                areas = {  },
                children = makeList("modem"),
            },
            {
                text = "Printers",
                areas = {},
                children = makeList("printer"),
            },
            {
                text = "Drives",
                areas = {},
                children = makeList("drive"),
            },
            {
                text = "Monitors",
                areas = { },
                children = makeList("monitor"),
            },
            {
                text = "Computer",
                areas = {},
                children = makeList("computer"),
            },
        },
    },
}
return devices
end

-- "Infobar"
function drawInfoBar()

    local infobar = frame:addFrame({
        x = 18,
        y = 2,
        width = basalt.fill(),
        height = basalt.fill(),
        background = colors.white
    })

    deviceTitle = infobar:addLabel({
        x = 2,
        y = 2,
        text = "Select an Device",
        foreground = colors.black,
    })

    deviceType = infobar:addLabel({
        x = 2,
        y = 3,
        text = "Type: deviceType",
        foreground = colors.black,
    })

    infoFrame = infobar:addFrame({
        background = appTheme.surface,
        x = 2,
        y = 5,
        width = "{parent.width - 2}",
        height = 4,
    })

    infoFrame:addLabel({
        x = 1,
        y = 1,
        text = "Info",
        foreground = appTheme.surfaceForg
    })

    actionFrame = infobar:addFrame({
        background = appTheme.surface,
        x = 2,
        y = 10,
        width = "{parent.width - 2}",
        height = 4,
    })

    actionFrame:addLabel({
        x = 1,
        y = 1,
        text = "Actions",
        foreground = appTheme.surfaceForg
    })
end

-- Creating the tree

function createTree()
    local devicelist = createDevicesList()
    devicesTree = frame:addTree({
        x = 1,
        y = 2,
        width = 17,
        height = basalt.fill(),
        nodes = devicelist,
        selectionBackground = appTheme.primary,
        selectionForeground = appTheme.primaryForg,
        foreground = appTheme.surfaceForg,
        background = appTheme.surface,
    })

    devicesTree:onSelect(function(self, node)
        drawInfoBar()
        deviceTitle.text = node.text
        if node.text == label then
            deviceType.text = "This PC"
            infoFrame:addLabel({
                x = 1,
                y = 2,
                text = "Computer Id: "..os.getComputerID(),
                foreground = appTheme.surfaceForg
            })
            actionFrame:addButton({
                background = appTheme.surfaceButtonBackground,
                foreground = appTheme.surfaceButtonForground,
                text = "Shutdown",
                x = 1,
                y = 2,
                width = 10,
                height = 1,
            }):onClick(function()
                os.shutdown()
            end)
            actionFrame:addButton({
                background = appTheme.surfaceButtonBackground,
                foreground = appTheme.surfaceButtonForground,
                text = "Restart",
                x = 12,
                y = 2,
                width = 9,
                height = 1,
            }):onClick(function()
                os.reboot()
            end)
        elseif peripheral.getType(node.text) == nil then
            deviceType.text = "Catagory"
            actionFrame:destroy()
            infoFrame:destroy()
        else
            deviceType.text = "Type: "..tostring(peripheral.getType(node.text))
            if peripheral.getType(node.text) == "modem" then
                drawModemInfomation(node.text)
            elseif peripheral.getType(node.text) == "speaker" then
                drawSpeaker(node.text)
            elseif peripheral.getType(node.text) == "drive" then
                drawDrive(node.text)
            elseif peripheral.getType(node.text) == "printer" then
                drawPrinter(node.text)
            elseif peripheral.getType(node.text) == "computer" then
                drawComputerDevice(node.text)
            end
        end
    end)

    devicesTree:setSelectedNode(devicelist[1])
    devicesTree:focus()
end

function drawModemInfomation(modem)
    local attModem = peripheral.wrap(modem)
    local wired = infoFrame:addLabel({
        x = 1,
        y = 2,
        text = "unknown",
        foreground = appTheme.surfaceForg
    })

    local isOn = infoFrame:addLabel({
        x = 16,
        y = 2,
        text = "unknown",
        foreground = appTheme.surfaceForg
    })
    if attModem.isWireless() == true then wired.text = "Wireless Modem" else wired.text = "Wired Modem" end
    if rednet.isOpen(modem) == true then isOn.text = "Modem is On"; isOn.foreground = colors.black; isOn.background = colors.lime else isOn.text = "Modem is Off"; isOn.foreground = colors.white; isOn.background = colors.red end
    
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Turn on",
        x = 1,
        y = 2,
        width = 9,
        height = 1,
    }):onClick(function()
        rednet.open(modem)
        if rednet.isOpen(modem) == true then isOn.text = "Modem is On"; isOn.foreground = colors.black; isOn.background = colors.lime else isOn.text = "Modem is Off"; isOn.foreground = colors.white; isOn.background = colors.red end
    end)
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Turn off",
        x = 11,
        y = 2,
        width = 10,
        height = 1,
    }):onClick(function()
        rednet.close(modem)
        if rednet.isOpen(modem) == true then isOn.text = "Modem is On"; isOn.foreground = colors.black; isOn.background = colors.lime else isOn.text = "Modem is Off"; isOn.foreground = colors.white; isOn.background = colors.red end
    end)
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Make Default",
        x = 1,
        y = 4,
        width = 14,
        height = 1,
    })
end

function drawSpeaker(speaker)
    local attSpeaker = peripheral.wrap(speaker)
    local defaultSpeaker = infoFrame:addLabel({
        x = 1,
        y = 2,
        text = "unknown",
        foreground = appTheme.surfaceForg
    })

    if false == true then defaultSpeaker.text = "Default Speaker" else defaultSpeaker.text = "Not the Default Speaker" end
    
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Test",
        x = 1,
        y = 2,
        width = 9,
        height = 1,
    }):onClick(function()
        attSpeaker.playNote("harp")
    end)
    
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Make Default",
        x = 1,
        y = 4,
        width = 14,
        height = 1,
    })
end

function drawDrive(diskInsert)
    local attDisk = peripheral.wrap(diskInsert)
    newDiskIns = diskInsert
    
    if disk.isPresent(diskInsert) then
    if disk.hasAudio(diskInsert) then
        local label = infoFrame:addLabel({
            x = 1,
            y = 2,
            text = "Disc Title: " .. tostring(disk.getAudioTitle(diskInsert)),
            foreground = appTheme.surfaceForg,
        })
        actionFrame:addButton({
            background = appTheme.surfaceButtonBackground,
            foreground = appTheme.surfaceButtonForground,
            text = "Eject",
            x = 1,
            y = 2,
            width = 9,
            height = 1,
        }):onClick(function()
            disk.eject(diskInsert)
        end)
        actionFrame:addButton({
            background = appTheme.success,
            foreground = appTheme.surfaceButtonForground,
            text = "Play",
            x = 1,
            y = 3,
            width = 6,
            height = 1,
        }):onClick(function()
            disk.playAudio(diskInsert)
        end)
        
        actionFrame:addButton({
            background = appTheme.danger,
            foreground = appTheme.surfaceButtonForground,
            text = "Stop",
            x = 7,
            y = 3,
            width = 6,
            height = 1,
        }):onClick(function()
            disk.stopAudio(diskInsert)
        end)
        return
    end
    
    if disk.getLabel(diskInsert) == nil then 
        diskLabel = "Floppy Disk"
    else
        diskLabel = tostring(disk.getLabel(diskInsert))
    end


    local ok, value = pcall(tostring(disk.getID(diskInsert)))
    if not ok then
        diskid = "?"
    end
    if value == nil then 
        diskid = "thinks its nil"
    else
        diskid = tostring(disk.getID(diskInsert))
    end

    local label = infoFrame:addLabel({
        x = 1,
        y = 2,
        text = "Label: " .. diskLabel,
        foreground = appTheme.surfaceForg,
    })
    local id = infoFrame:addLabel({
        x = 1,
        y = 3,
        text = "Disk ID: " .. diskid,
        foreground = appTheme.surfaceForg,
    })
    local mountPath = infoFrame:addLabel({
        x = 1,
        y = 3,
        text = "Mount Path: " .. disk.getMountPath(diskInsert),
        foreground = appTheme.surfaceForg,
    })


    
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Eject",
        x = 1,
        y = 2,
        width = 9,
        height = 1,
    }):onClick(function()
        disk.eject(diskInsert)
        sleep(0.1)
        drawDrive(diskInsert)
    end)

    end
end

function drawPrinter(printer)
    local attPrinter = peripheral.wrap(printer)
    local defaultPrinter = infoFrame:addLabel({
        x = 1,
        y = 2,
        text = "unknown",
        foreground = appTheme.surfaceForg
    })

    local inkLevel = infoFrame:addLabel({
        x = 1,
        y = 3,
        text = "Ink Level: " .. tostring(attPrinter.getInkLevel()),
        foreground = appTheme.surfaceForg
    })

    local paperLevel = infoFrame:addLabel({
        x = 1,
        y = 4,
        text = "Paper Level: " .. tostring(attPrinter.getPaperLevel()),
        foreground = appTheme.surfaceForg
    })

    if false == true then defaultPrinter.text = "Default Printer" else defaultPrinter.text = "Not the Default Printer" end
    
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Print Test Papaer",
        x = 1,
        y = 2,
        width = 20,
        height = 1,
    }):onClick(function()
        -- Start a new page, or print an error.
        if not attPrinter.newPage() then
            local dialog = frame:addDialog({
                boxWidth = 32,
                titleBackground = appTheme.primary,
                boxBackground = appTheme.background,
                boxForeground = appTheme.foreground,
            })
            dialog:alert("Error Printing Paper", "Printer: Do you have any paper or ink in your printer?")
            return
        end

        -- Write to the page
        attPrinter.setPageTitle("Test Paper")
        attPrinter.write("Your test paper has printed")
        attPrinter.setCursorPos(1, 3)
        attPrinter.write("Here it is!")

        -- And finally print the page!
        if not attPrinter.endPage() then
            local dialog = frame:addDialog({
                boxWidth = 32,
                titleBackground = appTheme.primary,
                boxBackground = appTheme.background,
                boxForeground = appTheme.foreground,
            })
            dialog:alert("Error Printing Paper", "Printer: Cannot end the page. Is there enough space?")
            return
        end
    end)
    
    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Make Default",
        x = 1,
        y = 4,
        width = 14,
        height = 1,
    })
end

function drawComputerDevice(computer)
    local attComputer = peripheral.wrap(computer)
    local pcslot1 = infoFrame:addLabel({
        x = 1,
        y = 2,
        text = "unknown",
        foreground = appTheme.surfaceForg
    })
    local pcslot2 = infoFrame:addLabel({
        x = 1,
        y = 3,
        text = "unknown",
        foreground = appTheme.surfaceForg
    })
    local pcslot3 = infoFrame:addLabel({
        x = 1,
        y = 4,
        text = "unknown",
        foreground = appTheme.surfaceForg
    })
    if attComputer.getLabel() == nil then pcslot1.text = "Id: " .. tostring(attComputer.getID()) else pcslot1.text = "Label: " .. tostring(attComputer.getLabel()) end
    if attComputer.getLabel() == nil then pcslot2.text = "On: " .. tostring(attComputer.isOn()) else pcslot2.text = "Id: " .. tostring(attComputer.getID()) end
    if attComputer.getLabel() == nil then pcslot3.text = "" else pcslot3.text = "On: " .. tostring(attComputer.isOn()) end

    local shutodwnbtn = actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Shutdown",
        x = 1,
        y = 2,
        width = 10,
        height = 1,
    }):onClick(function()
        attComputer.shutdown()
        sleep(0.01)
        if attComputer.getLabel() == nil then pcslot1.text = "Id: " .. tostring(attComputer.getID()) else pcslot1.text = "Label: " .. tostring(attComputer.getLabel()) end
        if attComputer.getLabel() == nil then pcslot2.text = "On: " .. tostring(attComputer.isOn()) else pcslot2.text = "Id: " .. tostring(attComputer.getID()) end
        if attComputer.getLabel() == nil then pcslot3.text = "" else pcslot3.text = "On: " .. tostring(attComputer.isOn()) end
        --if attComputer.isOn() == true then onbutton.disabled = true else onbutton.disabled = false end
        --if attComputer.isOn() == true then shutodwnbtn.disabled = false else shutodwnbtn.disabled = true end
    end)

    actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Restart",
        x = 12,
        y = 2,
        width = 9,
        height = 1,
    }):onClick(function()
        attComputer.reboot()
        sleep(0.01)
        if attComputer.getLabel() == nil then pcslot1.text = "Id: " .. tostring(attComputer.getID()) else pcslot1.text = "Label: " .. tostring(attComputer.getLabel()) end
        if attComputer.getLabel() == nil then pcslot2.text = "On: " .. tostring(attComputer.isOn()) else pcslot2.text = "Id: " .. tostring(attComputer.getID()) end
        if attComputer.getLabel() == nil then pcslot3.text = "" else pcslot3.text = "On: " .. tostring(attComputer.isOn()) end
        --if attComputer.isOn() == true then onbutton.disabled = true else onbutton.disabled = false end
        --if attComputer.isOn() == true then shutodwnbtn.disabled = false else shutodwnbtn.disabled = true end
    end)

    local onbutton = actionFrame:addButton({
        background = appTheme.surfaceButtonBackground,
        foreground = appTheme.surfaceButtonForground,
        text = "Turn on",
        x = 1,
        y = 4,
        width = 9,
        height = 1,
    }):onClick(function()
        attComputer.turnOn()
        sleep(0.01)
        if attComputer.getLabel() == nil then pcslot1.text = "Id: " .. tostring(attComputer.getID()) else pcslot1.text = "Label: " .. tostring(attComputer.getLabel()) end
        if attComputer.getLabel() == nil then pcslot2.text = "On: " .. tostring(attComputer.isOn()) else pcslot2.text = "Id: " .. tostring(attComputer.getID()) end
        if attComputer.getLabel() == nil then pcslot3.text = "" else pcslot3.text = "On: " .. tostring(attComputer.isOn()) end
        --if attComputer.isOn() == true then onbutton.disabled = true else onbutton.disabled = false end
        --if attComputer.isOn() == true then shutodwnbtn.disabled = false else shutodwnbtn.disabled = true end
    end)
end

createTree()

-- Toolbar Menus
-- Contexmenu add

function refreshBtn()
    devicesTree:destroy()
    createTree()
end

function fileMenu()
    local contextMenu = frame:addContextMenu()
    contextMenu:setItems({
        { text = "Options", callback = openSelected },
        { separator = true },
        { text = "Exit", callback = exitApp },
    })
    contextMenu:openAt(2,2)
end

function viewMenu()
    local contextMenu = frame:addContextMenu()
    contextMenu:setItems({
        { text = "- Devices by type", callback = openSelected },
    })
    contextMenu:openAt(15,2)
end

function helpMenu()
    local contextMenu = frame:addContextMenu()
    contextMenu:setItems({
        { text = "Help Topics", callback = openSelected },
        { separator = true },
        { text = "About", callback = about },
    })
    contextMenu:openAt(20,2)
end

function about()
    local dialog = frame:addDialog({
        boxWidth = 32,
        titleBackground = appTheme.primary,
        boxBackground = appTheme.background,
        boxForeground = appTheme.foreground,
    })
    dialog:alert("About", "Device Manager v1.0: View and manage device hardware settings and driver software installed on your computer.")
end

function exitApp()
    basalt.stop()
end

toolbarButton(2, 4, "File", fileMenu)
toolbarButton(7, 7, "Refresh", refreshBtn)
toolbarButton(15, 4, "View", viewMenu)
toolbarButton(20, 4, "Help", helpMenu)
basalt.run()
