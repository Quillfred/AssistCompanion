-- luacheck config: lint + retail API check (tests/lint/README.md). Run from the repo root:
--   luacheck .
std = "lua51"
max_line_length = false
codes = true
exclude_files = { ".git/", "graphify-out/", "tools/" }
ignore = {
    "212",        -- unused argument: handlers keep the game's full signature
    "213",        -- unused loop variable
    "42.", "43.", -- shadowing: style only
    "542",        -- empty if branch
    "581",        -- 'not (a > b)': style only
}

local wowapi = assert(loadfile("tests/lint/wowapi.lua"))()
read_globals = wowapi.read_globals("tests/lint/retail", {
    -- Retail globals the annotations don't define
    "RAID_CLASS_COLORS", "Settings",
    -- Read only with a fallback when missing (`X or default`, `if X then`)
    "RANGE_INDICATOR",
    -- Another addon's function (minimap shape addons), used only when it exists
    "GetMinimapShape",
    -- NOT on retail (absent from the annotations): old names read behind a nil check,
    -- for older clients. Don't add to this list without checking the retail client.
    "GetAddOnMetadata", "InterfaceOptions_AddCategory", "InterfaceOptionsFrame_OpenToCategory",
})

-- Globals the addon writes
globals = {
    "AssistCompanionDB", "AssistCompanion_OnAddonCompartmentClick",
    "SLASH_ASSISTCOMPANION1", "SLASH_ASSISTCOMPANION2", "SlashCmdList",
}

-- Tests stand in for the game: they define its globals as stubs.
files["tests/"] = { ignore = { "1..", "411" } }
