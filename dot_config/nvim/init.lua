-- Neovim 0.12+.
--
vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.is_termux = (vim.uv.os_homedir() or ""):find("termux", 1, true) ~= nil

require("options")
require("keymaps")
require("autocmds")
