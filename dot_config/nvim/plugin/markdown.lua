-- Markdown editing: rendering, links, lists/tasks.
-- (blog, citations, spelling and notes are in writing.lua)
vim.pack.add({
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",
    "https://github.com/tadmccorkle/markdown.nvim",
})

require("render-markdown").setup({
    code = { width = "block", right_pad = 1 },
    completions = { lsp = { enabled = true } }, -- callouts, checkboxes via the LSP omnifunc
})

require("markdown").setup({
    on_attach = function(buf)
        local map = function(mode, lhs, rhs) vim.keymap.set(mode, lhs, rhs, { buffer = buf }) end
        map({ "n", "i" }, "<C-CR>", "<Cmd>MDListItemBelow<CR>")
        map({ "n", "i" }, "<M-C-CR>", "<Cmd>MDListItemAbove<CR>")
        map("n", "<M-c>", "<Cmd>MDTaskToggle<CR>")
        map("x", "<M-c>", ":MDTaskToggle<CR>")
    end,
})
>>>>>>> vimpack
