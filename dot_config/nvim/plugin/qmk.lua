-- QMK keymaps (C): compile, flash, compile database. clangd and format-on-save
-- handling are in coding.lua / after/lsp/clangd.lua; the logic is lua/qmk.lua.
require("qmk").setup()
vim.keymap.set("n", "<leader>Kc", "<cmd>Qmk compile<cr>", { desc = "Compile keymap" })
vim.keymap.set("n", "<leader>Kf", "<cmd>Qmk flash<cr>", { desc = "Flash keymap" })
vim.keymap.set("n", "<leader>Kd", "<cmd>Qmk compiledb<cr>", { desc = "Compile database (for clangd)" })
