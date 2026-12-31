defaultentry = "HaikuOS"
title = "Haiku pxboot"
timeout = 5
backgroundcolor = colors.black
selectcolor = colors.white
titlecolor = colors.lightGray

menuentry "HaikuOS" {
    description "Boot HaikuOS normally.";
    chainloader "/boot/init.lua";
    args "--splash";
}

menuentry "HaikuOS (NO GUI)" {
    description "Boot HaikuOS with no desktop,";
    chainloader "/boot/init.lua";
    args "--shell";
}

menuentry "CraftOS" {
    description "Boot into CraftOS.";
    craftos;
}

