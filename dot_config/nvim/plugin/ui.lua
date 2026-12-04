-- Look and feel: colorscheme, icons, statusline, key hints, indent guide, zoom/zen.
-- (mini.nvim where there's no native equivalent; zoom and zen are plain Neovim)
local termux = vim.g.is_termux
vim.pack.add({
    "https://github.com/nvim-mini/mini.nvim",
    termux and "https://github.com/miikanissi/modus-themes.nvim" or "https://github.com/gbprod/nord.nvim",
})
vim.cmd.colorscheme(termux and "modus_operandi" or "nord")

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons() -- neogit asks for the devicons API

-- statusline ----------------------------------------------------------------
local sl = require("mini.statusline")
local bars = { "__", "▁▁", "▂▂", "▃▃", "▄▄", "▅▅", "▆▆", "▇▇", "██" }

local function diagnostics() -- workspace-wide, not just this buffer
    local count, out = vim.diagnostic.count(), {}
    local levels = { { "ERROR", "\u{f057} " }, { "WARN", "\u{f071} " }, { "INFO", "\u{f05a}" } }
    for _, l in ipairs(levels) do
        local n = count[vim.diagnostic.severity[l[1]]]
        if n and n > 0 then out[#out + 1] = l[2] .. n end
    end
    return table.concat(out, " ")
end

local function debugging()
    if package.loaded.dap and require("dap").session() then return "\u{f188} " .. require("dap").status() end
    return ""
end

local function filetype()
    local ft = vim.bo.filetype
    if ft == "" then return "" end
    return MiniIcons.get("filetype", ft) .. " " .. ft
end

local function progress()
    return bars[math.ceil(vim.fn.line(".") / vim.fn.line("$") * #bars)]
end

sl.setup({
    content = {
        active = function()
            local mode, mode_hl = sl.section_mode({ trunc_width = 9999 }) -- one letter
            return sl.combine_groups({
                { hl = mode_hl, strings = { mode } },
                { hl = "MiniStatuslineDevinfo", strings = { sl.section_git({ trunc_width = 40 }), diagnostics() } },
                "%<",
                { hl = "MiniStatuslineFilename", strings = { sl.section_filename({ trunc_width = 140 }) } },
                "%=",
                {
                    hl = "MiniStatuslineFileinfo",
                    strings = {
                        debugging(),
                        sl.section_diff({ trunc_width = 75 }),
                        filetype(),
                        tostring(vim.bo.shiftwidth),
                        vim.wo.wrap and "\u{f810}" or "\u{fbd6}",
                    },
                },
                { hl = mode_hl, strings = { sl.section_searchcount({ trunc_width = 75 }), sl.section_location({ trunc_width = 75 }), progress() } },
            })
        end,
    },
})

-- key hints ----------------------------------------------------------------------
-- Leaf labels come from each mapping's `desc`; these are the group names.
local clue = require("mini.clue")
local groups = {
    B = "Blog", T = "Test", d = "Debug", g = "Git", m = "Markdown", p = "Plugins", s = "Search",
    t = "Toggle / tabs", x = "Diagnostics / lists", z = "Zen / notes", a = "Table align", i = "Table insert",
    K = "Keyboard (QMK)",
}
local clues = { clue.gen_clues.builtin_completion(), clue.gen_clues.g(), clue.gen_clues.marks(),
    clue.gen_clues.registers(), clue.gen_clues.windows(), clue.gen_clues.z() }
for key, desc in pairs(groups) do
    clues[#clues + 1] = { mode = "n", keys = "<Leader>" .. key, desc = "+" .. desc }
    clues[#clues + 1] = { mode = "x", keys = "<Leader>" .. key, desc = "+" .. desc }
end
clue.setup({
    triggers = {
        { mode = "n", keys = "<Leader>" }, { mode = "x", keys = "<Leader>" },
        { mode = "n", keys = "<LocalLeader>" },
        { mode = "n", keys = "g" }, { mode = "x", keys = "g" },
        { mode = "n", keys = "s" }, { mode = "x", keys = "s" }, -- mini.surround: sa sd sr sf sF sh sn
        { mode = "n", keys = "z" }, { mode = "x", keys = "z" },
        { mode = "n", keys = "[" }, { mode = "n", keys = "]" },
        { mode = "n", keys = "'" }, { mode = "n", keys = "`" }, { mode = "x", keys = "'" }, { mode = "x", keys = "`" },
        { mode = "n", keys = '"' }, { mode = "x", keys = '"' },
        { mode = "i", keys = "<C-r>" }, { mode = "c", keys = "<C-r>" },
        { mode = "n", keys = "<C-w>" },
    },
    clues = clues,
    window = { delay = 300, config = { width = "auto" } },
})

-- indent guide ---------------------------------------------------------------------
require("mini.indentscope").setup({ symbol = "│" })
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "help", "man", "qf", "minipick", "nvim-undotree", "checkhealth" },
    callback = function(ev) vim.b[ev.buf].miniindentscope_disable = true end,
})

-- zoom: the current window in its own tab (toggle) ------------------------------------
local function zoom()
    if vim.t.zoomed then
        vim.t.zoomed = nil
        vim.cmd.tabclose()
    elseif #vim.api.nvim_tabpage_list_wins(0) > 1 then
        vim.cmd("tab split")
        vim.t.zoomed = true
    end
end

-- zen: the buffer in a centred 100-column window over a blank backdrop ----------------
-- Windows Terminal: also bumps the font size while it's on.
local script = [[C:\Users\marti\WinDocs\Scripts\setwtfontsize.ps1]]
local old_size
local function set_font(size)
    return vim.fn.system({ "pwsh", "-NoProfile", "-NoLogo", "-File", script, tostring(size) })
end

local zen
local function toggle_zen()
    if zen then
        pcall(vim.api.nvim_win_close, zen.win, true)
        pcall(vim.api.nvim_win_close, zen.backdrop, true)
        vim.o.laststatus = zen.laststatus
        zen = nil
        if vim.fn.has("win32") == 1 and old_size then set_font(old_size) end
        return
    end
    local buf = vim.api.nvim_get_current_buf()
    zen = { laststatus = vim.o.laststatus }
    vim.o.laststatus = 0
    local backdrop = vim.api.nvim_create_buf(false, true)
    zen.backdrop = vim.api.nvim_open_win(backdrop, false, {
        relative = "editor", row = 0, col = 0, width = vim.o.columns, height = vim.o.lines,
        style = "minimal", focusable = false, zindex = 40,
    })
    local width = math.min(100, vim.o.columns)
    zen.win = vim.api.nvim_open_win(buf, true, {
        relative = "editor", row = 0, col = math.floor((vim.o.columns - width) / 2),
        width = width, height = vim.o.lines - 1, style = "minimal", zindex = 50,
    })
    vim.wo[zen.win].wrap = true
    vim.wo[zen.win].linebreak = true
    vim.wo[zen.win].statuscolumn = ""
    if vim.fn.has("win32") == 1 then
        local ok, parsed = pcall(vim.json.decode, set_font(18))
        if ok and parsed and parsed.Old then old_size = parsed.Old end
    end
end

vim.keymap.set("n", "<leader>zm", toggle_zen, { desc = "Zen mode" })
vim.keymap.set("n", "<leader>zz", zoom, { desc = "Zoom window (tab)" })
>>>>>>> vimpack
