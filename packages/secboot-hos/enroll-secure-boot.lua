local libcert = require "cert"
libcert.util = require "cert.util"
local random = require "ccryptolib.random"
local secureboot = require "secureboot"
local sha2 = require "sha2"

if fs.exists("/rom/pxboot/certs/enrolled/" .. os.computerID()) then
    printError("This computer is already enrolled in secure boot. Use unenroll-secure-boot to unenroll first.")
    return
end

if not fs.isDir("/disk") then
    print("Please insert a floppy disk into an attached disk drive. This disk will become the key for the computer.")
    while not fs.isDir("/disk") do os.pullEvent("disk") end
end

print("HaikuOS Secure Boot")
print("Read the guid by running help enroll-secure-boot")
write("Do you wish to continue? (y/N) ")
local response = read()
if response:lower() ~= "y" then return end

write("Createing Name: ".._G.os_session_username)
local name = _G.os_session_username
while name == "" do
    write("Name must not be empty.\nEnter your name: ")
    name = read()
end
write("Enter a password for the key (leave blank for no password): ")
local password = read("\7")
if password == "" then password = nil end

local iter
if password then
    print("Tuning password hash speed, please wait...")
    iter = 128
    local sha2_hmac, sha2_sha256, string_char, string_byte, table_unpack = sha2.hmac, sha2.sha256, string.char, string.byte, table.unpack
    repeat
    	iter = iter * 2
    	sleep(0)
    	local start = os.epoch "utc"
    	if not pcall(libcert.util.pbkdf2, function(d, k) return {string_byte(sha2_hmac(sha2_sha256, k, string_char(table_unpack(d))), 1, -1)} end, 32, password, "saltdoesntmatter", iter, 32) then
            iter = iter / 2
    	    break
    	end
        print(iter, os.epoch "utc" - start)
    until os.epoch "utc" - start > 2000
    sleep(0)
end

print("Generating key...")
random.initWithTiming()
local key, pk8 = libcert.generatePrivateKeyForSigning(password, iter)
sleep(0)
print("Saving key...")
local file, err = fs.open("/disk/secure-boot-" .. os.computerID() .. ".key", "wb")
if not file then
    printError("An error occurred while saving the key to disk (" .. err .. "). The computer has not been enrolled in secure boot. Make sure the disk is writable and has enough free space.")
    return
end
file.write(pk8)
file.close()
sleep(0)
print("Generating certificate request...")
local pk10 = libcert.generateCSR(pk8, {
    [libcert.container.nameOIDs.commonName] = name,
    [libcert.container.nameOIDs.uniqueIdentifier] = tostring(os.computerID())
}, password)
sleep(0)
print("Requesting certificate from server...")
local cert = secureboot.enroll(pk10)
print("Saving certificate...")
file, err = fs.open("/disk/secure-boot-" .. os.computerID() .. ".pem", "wb")
if not file then
    pcall(fs.delete, "/disk/secure-boot-" .. os.computerID() .. ".key")
    secureboot.unenroll(cert, libcert.sign(cert, pk8, tostring(os.computerID()), nil, password))
    printError("An error occurred while saving the key to disk (" .. err .. "). The computer has been unenrolled in secure boot. Make sure the disk is writable and has enough free space.")
    return
end
file.write(cert)
file.close()
sleep(0)

local pxboot_config = [[
defaultentry = nil
timeout = 15

menuentry "Rescue shell" {
    description "Boot the CraftOS shell. (insecure)";
    chainloader "/disk/startup.lua";
}
]]
print("Creating rescue files...")
file, err = fs.open("/disk/pxboot_config.lua", "wb")
if file then
    file.write(pxboot_config)
    file.close()
    file, err = fs.open("/disk/pxboot_config.lua.sig", "wb")
    if file then
        file.write(libcert.sign(cert, pk8, pxboot_config, nil, password))
        file.close()
    else
        printError("Could not write pxboot_config.lua.sig (" ..
        err .. "). The computer was enrolled successfully, but the key disk cannot be used to rescue the computer.")
    end
else
    printError("Could not write pxboot_config.lua (" ..
    err .. "). The computer was enrolled successfully, but the key disk cannot be used to rescue the computer.")
end
sleep(0)
file, err = fs.open("/disk/startup.lua", "wb")
if file then
    file.write('shell.run("shell")')
    file.close()
    file, err = fs.open("/disk/startup.lua.sig", "wb")
    if file then
        file.write(libcert.sign(cert, pk8, 'shell.run("shell")', nil, password))
        file.close()
    else
        printError("Could not write startup.lua.sig (" .. err .. "). The computer was enrolled successfully, but the key disk cannot be used to rescue the computer.")
    end
else
    printError("Could not write startup.lua (" .. err .. "). The computer was enrolled successfully, but the key disk cannot be used to rescue the computer.")
end

term.setTextColor(colors.lime)
print("Secure boot has successfully been enrolled for this computer. All boot files must now be signed with your key.")



local boot_config = [[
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
]]

file, err = fs.open("/pxboot_config.lua", "wb")
file.write(boot_config)
file.close()

file, err = fs.open("/pxboot_config.lua.sig", "wb")
if file then
    file.write(libcert.sign(cert, pk8, boot_config, nil, password))
    file.close()
else
    printError("Could not write pxboot_config.lua.sig (" ..
    err .. "). The computer was enrolled successfully, but the hdd cannot be used to boot the computer.")
end

file = assert(fs.open("/boot/init.lua", "rb"))
local data = file.readAll()
file.close()
file, err = fs.open("/boot/init.lua.sig", "wb")
if file then
    file.write(libcert.sign(cert, pk8, data, nil, password))
    file.close()
else
    printError("Could not write init.lua.sig (" ..
    err .. "). The computer was enrolled successfully, but the hdd cannot be used to boot the computer.")
end

if fs.exists("/startup.lua") then
    fs.delete("/startup.lua")
end

term.setTextColor(colors.lightBlue)
print("Haiku OS is now signed")