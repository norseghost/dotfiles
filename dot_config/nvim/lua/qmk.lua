-- QMK: compile, flash, and the compile database clangd needs for QMK's headers.
--   :Qmk compile | flash | compiledb
-- Acts on the keymap you're editing: .../keyboards/<keyboard>/keymaps/<keymap>/…
-- Elsewhere in a QMK tree (the keyboard's config.h, say) it asks, and remembers.
local M = {}

local function target()
    local path = vim.api.nvim_buf_get_name(0)
    local root, kb, km = path:match("^(.*)/keyboards/(.-)/keymaps/([^/]+)/")
    if root then
        vim.g.qmk_last = { kb = kb, km = km }
        return { root = root, kb = kb, km = km }
    end
    root = path:match("^(.*)/keyboards/") or vim.fs.root(path, "qmk.json")
    if not root then
        return vim.notify("Not inside a QMK tree (keyboards/<kb>/keymaps/<km>/)", vim.log.levels.WARN)
    end
    local last = vim.g.qmk_last or {}
    local kb = vim.fn.input("Keyboard: ", last.kb or "")
    local km = kb ~= "" and vim.fn.input("Keymap: ", last.km or "default") or ""
    if kb == "" or km == "" then return end
    vim.g.qmk_last = { kb = kb, km = km }
    return { root = root, kb = kb, km = km }
end

local function qmk(args, t)
    return vim.list_extend({ "qmk" }, vim.list_extend(vim.deepcopy(args), { "-kb", t.kb, "-km", t.km }))
end

--- gcc-style diagnostics from qmk's output -> quickfix items (paths relative to the QMK root)
local function parse(root, text)
    local items = {}
    for line in text:gmatch("[^\r\n]+") do
        line = line:gsub("\27%[[%d;]*m", "")
        local file, lnum, col, kind, msg = line:match("^(.-):(%d+):(%d+): (%a[%a ]-): (.*)$")
        if file then
            items[#items + 1] = {
                filename = vim.fs.normalize(file:sub(1, 1) == "/" and file or (root .. "/" .. file)),
                lnum = tonumber(lnum),
                col = tonumber(col),
                type = kind:find("warning") and "W" or kind:find("note") and "I" or "E",
                text = msg,
            }
        end
    end
    return items
end

local function async(cmd, t, done)
    if vim.fn.executable(cmd[1]) == 0 then
        return vim.notify("qmk not found on PATH (python -m pip install qmk)", vim.log.levels.ERROR)
    end
    vim.system(cmd, { cwd = t.root, text = true }, vim.schedule_wrap(function(res)
        done(res, (res.stdout or "") .. (res.stderr or ""))
    end))
end

function M.compile()
    local t = target()
    if not t then return end
    local what = ("%s:%s"):format(t.kb, t.km)
    vim.notify("QMK: compiling " .. what .. "…")
    async(qmk({ "compile" }, t), t, function(res, out)
        local items = parse(t.root, out)
        vim.fn.setqflist({}, " ", { title = "qmk compile " .. what, items = items })
        if res.code == 0 then
            vim.notify(("QMK: compiled %s (%d warning%s)"):format(what, #items, #items == 1 and "" or "s"))
        elseif #items > 0 then
            vim.notify(("QMK: %s failed, %d problem%s"):format(what, #items, #items == 1 and "" or "s"), vim.log.levels.ERROR)
            vim.cmd("copen")
        else
            local tail = vim.list_slice(vim.split(vim.trim(out), "\n"), -6)
            vim.notify(("QMK: %s failed\n%s"):format(what, table.concat(tail, "\n")), vim.log.levels.ERROR)
        end
    end)
end

--- interactive (waits for the bootloader), so it gets a terminal
function M.flash()
    local t = target()
    if t then require("term").run(qmk({ "flash" }, t), { cwd = t.root, key = "qmk-flash" }) end
end

--- writes compile_commands.json in the QMK root, then restarts clangd on it
function M.compiledb()
    local t = target()
    if not t then return end
    vim.notify("QMK: generating compile_commands.json…")
    async(qmk({ "generate-compilation-database" }, t), t, function(res, out)
        if res.code ~= 0 then
            return vim.notify("QMK: compile database failed\n" .. out:sub(-300), vim.log.levels.ERROR)
        end
        vim.notify("QMK: wrote " .. t.root .. "/compile_commands.json")
        if #vim.lsp.get_clients({ name = "clangd" }) > 0 then vim.cmd("lsp restart clangd") end
    end)
end

function M.setup()
    local actions = { compile = M.compile, flash = M.flash, compiledb = M.compiledb }
    vim.api.nvim_create_user_command("Qmk", function(o)
        local fn = actions[o.fargs[1]]
        if not fn then return vim.notify("Qmk: compile, flash or compiledb", vim.log.levels.ERROR) end
        fn()
    end, {
        nargs = 1,
        complete = function() return vim.tbl_keys(actions) end,
        desc = "QMK: compile | flash | compiledb",
    })
end

return M
