<<<<<<< HEAD
local writing = {
    {
        "jaytyrrell13/static.nvim",
        opts = {
            strategy = "neovim"
        },
        ft = { "markdown" },

        keys = {
            { "<leader>Sb", ":Static build<cr>" },
            { "<leader>Ss", ":Static serve<cr>" },
            { "<leader>Sp", ":Static prod<cr>" },
        },
    }
}

return writing
=======
-- Writing: blog (Hugo/Jekyll), citations, spelling, notes. Markdown editing itself is in
-- markdown.lua; prose style is Vale (vale_ls in coding.lua's server list, rules in
-- ~/.config/vale).
vim.pack.add({
    "https://github.com/benzhou1/spellwand.nvim", -- fork with the multi-line @spell fix
    "https://github.com/zk-org/zk-nvim",
})

local map = vim.keymap.set

-- blog ----------------------------------------------------------------------------
require("blog").setup()
map("n", "<leader>Bs", "<cmd>Blog serve<cr>", { desc = "Serve site" })
map("n", "<leader>Bb", "<cmd>Blog build<cr>", { desc = "Build site" })
map("n", "<leader>Bp", "<cmd>Blog prod<cr>", { desc = "Build for production" })
map("n", "<leader>Bn", "<cmd>Blog new<cr>", { desc = "New post" })
map("n", "<leader>mc", function() require("bib").pick() end, { desc = "Insert citation" })

-- spelling ---------------------------------------------------------------------------
-- Neovim's own spell does the checking (spelllang/spellfile in options.lua). spellwand
-- shows the same results as LSP diagnostics + code actions (gra), with suggestions in
-- the message. In insert mode it deliberately waits (upstream: never block typing), so
-- suggestions appear when you leave insert mode; the live underline is native, and
-- <c-s> / <C-x>s fix or suggest while typing.
vim.lsp.config("spellwand", {
    settings = { spellwand = { num_suggestions_in_diagnostics = 3 } },
})
vim.lsp.enable("spellwand")
map("n", "zg", "zg<cmd>SpellwandRefresh!<cr>", { remap = false, desc = "Add to spellfile" })
map("n", "zw", "zw<cmd>SpellwandRefresh!<cr>", { remap = false, desc = "Mark as wrong" })

-- notes: zettelkasten (needs the `zk` CLI) --------------------------------------------
require("zk").setup({ picker = "minipick" })
map("n", "<leader>zc", "<cmd>ZkNew<cr>", { desc = "New note" })
map("x", "<leader>zc", ":'<,'>ZkNewFromTitleSelection<cr>", { desc = "New note from selection" })
map("n", "<leader>zn", "<cmd>ZkNotes<cr>", { desc = "Notes" })
map("n", "<leader>zb", "<cmd>ZkBacklinks<cr>", { desc = "Backlinks" })
map("n", "<leader>zl", "<cmd>ZkLinks<cr>", { desc = "Links" })
map("n", "<leader>zt", "<cmd>ZkTags<cr>", { desc = "Tags" })
>>>>>>> vimpack
