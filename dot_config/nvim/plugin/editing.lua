-- Editing helpers: pairs, surround, move, align, trailing whitespace, increment, sudo write.
vim.g.suda_smart_edit = 1 -- must be set before suda loads
vim.pack.add({
    "https://github.com/nvim-mini/mini.nvim",
    "https://github.com/monaqa/dial.nvim",
    "https://github.com/lambdalisue/suda.vim",
})

local map = vim.keymap.set

-- pairs: only when it won't land in front of a word you already typed. To wrap
-- existing text use surround instead: saiw" wraps the word, sa" on a selection.
--   ( [ {  pair when the next char is whitespace, a closer, or punctuation
--   " ' `  also need a non-word char before (so don't, 5", e.g. stay single)
local open_ok = "[^\\][%s%)%]},;.]"
local quote_ok = "[^%w\\][%s%)%]},;.:]"
require("mini.pairs").setup({
    mappings = {
        ["("] = { neigh_pattern = open_ok },
        ["["] = { neigh_pattern = open_ok },
        ["{"] = { neigh_pattern = open_ok },
        ['"'] = { neigh_pattern = quote_ok },
        ["'"] = { neigh_pattern = quote_ok },
        ["`"] = { neigh_pattern = quote_ok },
    },
})

-- surround: sa / sd / sr / sf / sh
require("mini.surround").setup()

-- move lines/selections with <M-hjkl>; <M-h>/<M-l> stay free in normal mode for buffers
require("mini.move").setup({ mappings = { line_left = "", line_right = "" } })
map("x", "J", function() MiniMove.move_selection("down") end, { desc = "Move selection down" })
map("x", "K", function() MiniMove.move_selection("up") end, { desc = "Move selection up" })

require("mini.align").setup() -- ga / gA

-- trailing whitespace + blank lines at the end, on save (not where they mean something)
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("user.trim", { clear = true }),
    callback = function(ev)
        if vim.tbl_contains({ "markdown", "diff", "gitcommit" }, vim.bo[ev.buf].filetype) then return end
        local view = vim.fn.winsaveview()
        vim.cmd([[silent keeppatterns %s/\s\+$//e]])
        vim.cmd([[silent keeppatterns %s/\n\+\%$//e]])
        vim.fn.winrestview(view)
    end,
})

-- <C-a>/<C-x> that also handle dates, bools and semver
local augend = require("dial.augend")
require("dial.config").augends:register_group({
    default = {
        augend.integer.alias.decimal,
        augend.integer.alias.hex,
        augend.date.alias["%Y-%m-%d"], -- front matter
        augend.date.alias["%Y/%m/%d"],
        augend.constant.alias.bool,
        augend.semver.alias.semver,
    },
})
for key, dir in pairs({ ["<C-a>"] = "increment", ["<C-x>"] = "decrement" }) do
    map("n", key, function() require("dial.map").manipulate(dir, "normal") end, { desc = dir })
    map("n", "g" .. key, function() require("dial.map").manipulate(dir, "gnormal") end, { desc = dir .. " (sequence)" })
    map("x", key, function() require("dial.map").manipulate(dir, "visual") end, { desc = dir })
    map("x", "g" .. key, function() require("dial.map").manipulate(dir, "gvisual") end, { desc = dir .. " (sequence)" })
end

map("n", "<leader>W", "<cmd>SudaWrite<cr>", { desc = "Save as root" })
