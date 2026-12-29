local awful = require("awful")
local gears = require("gears")
local launches = 0
local spawn = awesome.spawn
awesome.spawn = function(cmd, ...)
    local text = type(cmd) == "table" and table.concat(cmd, " ") or cmd
    if text:find("xsetroot", 1, true) then
        launches = launches + 1
    elseif not text:find("xmessage", 1, true) then
        return
    end
    return spawn(cmd, ...)
end

dofile(os.getenv("HOME") .. "/.config/awesome/rc.lua")
assert(launches == 1, "missing startup cursor")
local windows = {}
client.connect_signal("manage", function(c)
    if c.class ~= "Xmessage" then return end
    table.insert(windows, c)
    if #windows ~= 2 then return end
    gears.timer.delayed_call(function()
        for _, w in ipairs({windows[1], windows[2], windows[1]}) do
            client.focus = w
            assert(client.focus == w)
        end
        awesome.quit()
        assert(launches == 1, "focus spawned xsetroot")
        assert(io.open("/tmp/passed", "w")):close()
    end)
end)
awful.spawn({"xmessage", "first"}, false)
awful.spawn({"xmessage", "second"}, false)
