local o = vim.opt
local cfg = vim.fn.stdpath("config")

-- experimental message/cmdline UI (defaults are fine)
require("vim._core.ui2").enable({})

-- general ---------------------------------------------------------------
o.updatetime = 100
o.timeoutlen = 400
o.clipboard = { "unnamed", "unnamedplus" }
o.backup = true
o.backupdir = vim.fn.stdpath("state") .. "/backup//" -- trailing // keeps full path in names
o.undofile = true
o.undolevels = 250
o.undoreload = 500
o.autowrite = true
o.confirm = true
o.virtualedit = "block"
o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal"

-- ui --------------------------------------------------------------------
o.termguicolors = true
o.laststatus = 3
o.mouse = "a"
o.cursorline = true
o.colorcolumn = "+5" -- textwidth + 5
o.scrolloff = 0
o.title = true
o.showmode = false
o.showcmd = false
o.equalalways = false
o.splitright = true
o.splitkeep = "screen"
o.wildignorecase = true
o.number = true
o.signcolumn = "auto:5"
o.list = true
o.listchars = { nbsp = "⦸", tab = "▷┅", extends = "»", precedes = "«", trail = "•" }
o.fillchars = { diff = "∙", fold = "·", vert = "┃", eob = " " }

-- spelling (English + Danish; zg writes to the per-language .add files) ---
o.spell = true
o.spelllang = { "en", "da" }
o.spellcapcheck = "" -- don't flag an uncapitalised first word
o.spellfile = { cfg .. "/spell/en.utf-8.add", cfg .. "/spell/da.utf-8.add" } -- same order as spelllang
o.thesaurus = vim.fn.stdpath("data") .. "/spell/mthesaur.txt"

-- folds: treesitter ------------------------------------------------------
o.foldlevelstart = 99
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- indent / formatting ----------------------------------------------------
o.tabstop = 4
o.shiftwidth = 4
o.expandtab = true
o.breakindent = true
o.linebreak = true
o.wrap = false
o.textwidth = 75
o.formatoptions = { c = true, r = true, o = true, q = true, j = true }
o.whichwrap = "b,s,h,l,<,>,[,],~"

-- search -----------------------------------------------------------------
o.ignorecase = true
o.smartcase = true
if vim.fn.executable("rg") == 1 then
    o.grepprg = "rg --vimgrep -H --no-heading --column --smart-case -P"
    o.grepformat = "%f:%l:%c:%m,%f:%l:%m"
end

-- completion: Neovim's own (autocomplete + LSP omnifunc), no plugin --------
o.autocomplete = true
o.complete = { "o^9", ".^3", "w^3", "b^3", "kspell^5" }
o.completeopt = { "menu", "menuone", "fuzzy", "noselect", "noinsert", "popup" }

-- diagnostics ------------------------------------------------------------
vim.diagnostic.config({
    virtual_text = { spacing = 4, prefix = "●", current_line = false }, -- current line gets virtual_lines instead
    virtual_lines = { current_line = true },
    severity_sort = true,
    update_in_insert = false,
})
