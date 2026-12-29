local lgi = require("lgi")
local resources = assert(lgi.Gio.Resource.load("/usr/share/vice/common/vice.gresource"))
lgi.Gio.resources_register(resources)
local prefix = "/org/pokefinder/vice/"
for _, name in ipairs({"C64", "C64SC", "C64DTV", "SCPU64", "C128", "PLUS4", "CBM-II", "VIC20", "PET", "SID"}) do
    local path = prefix .. name .. ".svg"
    assert(resources:lookup_data(path, 0))
    local icon = assert(lgi.GdkPixbuf.Pixbuf.new_from_resource(path))
    assert(icon.width == 48 and icon.height == 48, name)
end
assert(lgi.Gio.resources_lookup_data(prefix .. "CBM_Logo.svg", 0))
