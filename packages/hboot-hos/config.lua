{
    title = "HaikuOS Boot",
    craftOS = true,
    boot = {
        {
            ["name"] = "Hakiu OS",
            ["boot"] = "/boot/init.lua",
        },
        {
            ["name"] = "Hakiu OS (Recovery) [WIP]",
            ["boot"] = "/boot/init.lua --recovery",
        },
        {
            ["name"] = "Haiku Shell",
            ["boot"] = "/boot/init.lua --shell",
        }
    }
}