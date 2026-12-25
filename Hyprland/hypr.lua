-- This is the Hyprland config used by MerryDesktop. It is based off the official template.
-- Refer to the wiki for more information on customizing this config.
-- https://wiki.hypr.land/configuring/

-- Links to other files
require("hyprani") -- animations
require("hyprbind") -- keybinds
require("hyprenv") -- enviroment variables
require("hyprhardware") -- hardware config
require("hyprlook") -- look and feel
require("hyprperm") -- permission system
require("hyprwin") -- window rules

---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal = "kitty"
local shell = "qs -p \"/opt/merrydesktop/shell/shell.qml\""
local osdDock = "qs -p \"/opt/merrydesktop/shell/dock.osd.qml\""
local lockscreen = "qs -p \"/opt/merrydesktop/shell/lockscreen/shell.qml\""


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function ()
    hl.dsp.exec_cmd(shell)
    hl.dsp.exec_cmd(osdDock)
    hl.dsp.workspace.toggle_special("magic")
end)



