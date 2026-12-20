-- gen_retail_api.lua: writes tests/lint/retail/{globals,functions}.txt (the format
-- tests/lint/wowapi.lua reads) from Ketho's vscode-wow-api annotations (MIT).
--
--   git clone https://github.com/Ketho/vscode-wow-api.git /tmp/ketho
--   git -C /tmp/ketho checkout <commit>
--   lua5.1 tools/gen_retail_api.lua /tmp/ketho <commit> [outdir]
--
-- globals.txt: every top-level name the annotations define (functions, frames, tables,
-- constants). functions.txt: every "Root.member" they define, plus the plain functions.
-- Never edit the outputs by hand: regenerate from a newer commit instead.

local root, commit, out = arg[1], arg[2], arg[3] or "tests/lint/retail"
assert(root and commit, "usage: lua5.1 tools/gen_retail_api.lua <vscode-wow-api checkout> <commit> [outdir]")

local p = io.popen('find "' .. root .. '/Annotations" -name "*.lua" | LC_ALL=C sort')
local files = {}
for f in p:lines() do files[#files + 1] = f end
p:close()
assert(#files > 0, "no annotation files under " .. root .. "/Annotations")

local globals, functions = {}, {}
for _, path in ipairs(files) do
    for l in io.lines(path) do
        local name = l:match("^function ([%a_][%w_]*)%s*%(") or l:match("^([%a_][%w_]*)%s*=[^=]")
        if name and name ~= "local" then
            globals[name] = true
            if l:match("^function") then functions[name] = true end
        end
        local ns, member = l:match("^function ([%a_][%w_]*)%.([%a_][%w_]*)%s*%(")
        if not ns then ns, member = l:match("^([%a_][%w_]*)%.([%a_][%w_]*)%s*=[^=]") end
        if ns then
            globals[ns] = true
            functions[ns .. "." .. member] = true
        end
    end
end

local function write(name, set, what)
    local list = {}
    for k in pairs(set) do list[#list + 1] = k end
    table.sort(list)
    local f = assert(io.open(out .. "/" .. name, "w"))
    f:write("# ", what, "\n# retail, from Ketho/vscode-wow-api ", commit,
        " Annotations by tools/gen_retail_api.lua (never edit by hand)\n")
    f:write(table.concat(list, "\n"), "\n")
    f:close()
    print(name .. ": " .. #list)
end
os.execute('mkdir -p "' .. out .. '"')
write("globals.txt", globals, "top-level names the annotations define")
write("functions.txt", functions, "functions and Root.member names the annotations define")
