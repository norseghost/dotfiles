-- Git: hunks in the buffer (mini.diff), repo commands (mini.git), full UI (neogit).
vim.pack.add({
    "https://github.com/nvim-mini/mini.nvim",
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/NeogitOrg/neogit",
})

-- gh{motion} stages a hunk, gH{motion} resets it (ghgh / gHgH: the hunk under the cursor);
-- ]h [h ]H [H jump between hunks
require("mini.diff").setup({
    view = { style = "sign", signs = { add = "│", change = "├", delete = "▸" } },
})
require("mini.git").setup()

require("neogit").setup({
    graph_style = "unicode",
    kind = "floating",
    integrations = { mini_pick = true },
    commit_editor = { kind = "floating", show_staged_diff = true, staged_diff_split_kind = "split", spell_check = true },
})

local map = vim.keymap.set
map("n", "<leader>go", function() MiniDiff.toggle_overlay() end, { desc = "Diff overlay" })
map("n", "<leader>gS", function() MiniDiff.do_hunks(0, "apply") end, { desc = "Stage all hunks in buffer" })
map("n", "<leader>gR", function() MiniDiff.do_hunks(0, "reset") end, { desc = "Reset all hunks in buffer" })
map({ "n", "x" }, "<leader>gB", function() MiniGit.show_at_cursor() end, { desc = "Blame: commit at cursor" })
map("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Neogit status" })
map("n", "<leader>gc", "<cmd>Neogit commit<cr>", { desc = "Commit" })
map("n", "<leader>gp", "<cmd>Neogit pull<cr>", { desc = "Pull" })
map("n", "<leader>gP", "<cmd>Neogit push<cr>", { desc = "Push" })
map("n", "<leader>gb", function() MiniExtra.pickers.git_branches() end, { desc = "Branches" })
map("n", "<leader>gC", function() MiniExtra.pickers.git_commits() end, { desc = "Commits" })
>>>>>>> vimpack
