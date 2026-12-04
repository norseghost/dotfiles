-- Coding: syntax (treesitter), language servers, docstrings, TODOs, Lua scratchpad.
-- (debugging is in dap.lua, tests in test.lua)
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        local d = ev.data
        if d.spec.name == "nvim-treesitter" and d.kind == "update" then
            if not d.active then vim.cmd.packadd("nvim-treesitter") end
            vim.cmd("TSUpdate")
        end
    end,
})
vim.pack.add({
    "https://github.com/nvim-mini/mini.nvim",
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    "https://github.com/neovim/nvim-lspconfig", -- default server configs; lsp/*.lua are overrides
    "https://github.com/danymat/neogen",
    "https://github.com/rafcamlet/nvim-luapad",
})

local map = vim.keymap.set

-- treesitter ----------------------------------------------------------------------
-- Highlighting/folds are Neovim's own; nvim-treesitter (main branch) supplies the
-- parsers and queries. Needs the `tree-sitter` CLI + a C compiler to build them.
local parsers = {
    -- ansible / docker / shell
    "yaml", "jinja", "jinja_inline", "dockerfile", "bash", "ini", "hcl", "gitignore",
    -- writing: markdown, front matter, Hugo (go templates), Jekyll (liquid), bibtex
    "markdown", "markdown_inline", "toml", "html", "gotmpl", "liquid", "bibtex", "latex",
    -- python / lua / c / ruby
    "python", "regex", "lua", "luadoc", "c", "cpp", "ruby",
    -- neovim, git, misc
    "vim", "vimdoc", "query", "diff", "git_config", "gitcommit", "json",
}
if vim.fn.executable("tree-sitter") == 1 then
    require("nvim-treesitter").install(parsers) -- async; skips what's installed
end

-- Treesitter indent is experimental: lua/python/bash only. C keeps cindent (it
-- copes with big initializer lists like keymap matrices); yaml, markdown etc.
-- keep Neovim's own indent scripts.
local ts_indent = { lua = true, python = true, bash = true, sh = true }
vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        if not pcall(vim.treesitter.start, ev.buf) then return end
        if ts_indent[ev.match] then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

-- language servers ----------------------------------------------------------------
-- nvim-lspconfig provides each server's defaults (cmd, filetypes, root markers);
-- after/lsp/<name>.lua in this config contains overrides

vim.pack.add({ "https://github.com/mason-org/mason.nvim" })
require("mason").setup()

-- :MasonEnsure installs whatever's missing from this list (run once per machine)
local packages = {
    "ansible-language-server",
    "ansible-lint",
    "bash-language-server",
    "basics-language-server",
    "clangd",
    "codebook",
    "debugpy",
    "docker-language-server",
    "lua-language-server",
    "marksman",
    "python-lsp-server",
    "vale",
    "vale-ls",
    "yaml-language-server",
}

vim.api.nvim_create_user_command("MasonEnsure", function()
    local registry = require("mason-registry")
    registry.refresh(function()
        for _, name in ipairs(packages) do
            local ok, pkg = pcall(registry.get_package, name)
            if ok and not pkg:is_installed() then
                vim.notify("mason: installing " .. name)
                pkg:install()
                -- manually install bibli-ls
                vim.notify("external: installing bibli-ls")
                vim.fn.system("pipx install bibli-ls")
            end
        end
    end)
end, { desc = "Install the LSP servers/tools listed in plugin/coding.lua" })


local servers = {
    "ansiblels",
    "bashls",
    "basics_ls",
    "docker_language_server",
    "marksman",
    "pylsp",
    "yamlls",
    "vale_ls",
    "clangd",
    "codebook",
    "lua_ls",
    "bibli-ls"
}
-- only enable servers that are actually installed: no spawn errors. A few lspconfig
-- configs build `cmd` with a function (looking for a project-local binary first), so
-- their binary is listed here.
local function installed(name)
    local cmd = vim.lsp.config[name].cmd
    if type(cmd) == "table" then return vim.fn.executable(cmd[1]) == 1 end
    local bin = ({ yamlls = "yaml-language-server" })[name]
    return bin == nil or vim.fn.executable(bin) == 1
end
for _, name in ipairs(servers) do
    if installed(name) then vim.lsp.enable(name) end
end

-- global LSP features (once, not per attach)
vim.lsp.inlay_hint.enable()
vim.lsp.on_type_formatting.enable()
vim.lsp.linked_editing_range.enable()

local group = vim.api.nvim_create_augroup("user.lsp", { clear = true })

-- LSP omnifunc feeds Neovim's built-in autocomplete (see 'complete' / 'autocomplete')
vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
        end
    end,
})

-- format on save with whatever LSP can format (toggle: <leader>tf) -----------------
vim.g.autoformat = true
vim.api.nvim_create_autocmd("BufWritePre", {
    group = group,
    callback = function(ev)
        if not vim.g.autoformat or vim.b[ev.buf].autoformat == false then return end
        if #vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/formatting" }) > 0 then
            vim.lsp.buf.format({ bufnr = ev.buf, timeout_ms = 2000 })
        end
    end,
})
map("n", "<leader>tf", function()
    vim.g.autoformat = not vim.g.autoformat
    vim.notify("Format on save: " .. (vim.g.autoformat and "on" or "off"))
end, { desc = "Format on save" })

-- QMK keymaps are hand-aligned matrices: never reformat them on save
-- (gq / vim.lsp.buf.format() still work on demand)
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "c", "cpp" },
    callback = function(ev)
        local path = vim.api.nvim_buf_get_name(ev.buf)
        if path:find("/keyboards/", 1, true) or path:find("/qmk_", 1, true)
            or vim.fs.basename(path) == "keymap.c" or vim.fs.root(path, "qmk.json") then
            vim.b[ev.buf].autoformat = false
        end
    end,
})

-- docstrings (neogen, Neovim's native snippets) ----------------------------------------
require("neogen").setup({
    snippet_engine = "nvim",
    languages = {
        python = { template = { annotation_convention = "numpydoc" } },
        lua = { template = { annotation_convention = "emmylua" } },
        sh = { template = { annotation_convention = "google_bash" } },
        ruby = { template = { annotation_convention = "yard" } },
        c = { template = { annotation_convention = "doxygen" } },
        cpp = { template = { annotation_convention = "doxygen" } },
    },
})
map("n", "<leader>nn", function() require("neogen").generate() end, { desc = "Generate docstring" })

-- TODO/FIXME/HACK/NOTE: highlight (mini.hipatterns) + find (picker) ---------------------
local hipatterns = require("mini.hipatterns")
hipatterns.setup({
    highlighters = {
        fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
        hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
        todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
        note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
    },
})
map("n", "<leader>xt", function()
    MiniPick.builtin.grep({ pattern = [[\b(TODO|FIXME|HACK|NOTE)\b]] })
end, { desc = "TODOs" })
map("n", "<leader>xx", function() MiniExtra.pickers.diagnostic({ scope = "current" }) end,
    { desc = "Buffer diagnostics" })
map("n", "<leader>xX", function() MiniExtra.pickers.diagnostic({ scope = "all" }) end, { desc = "Workspace diagnostics" })

map("n", "<leader>tL", "<cmd>Luapad<cr>", { desc = "Luapad (Lua scratch REPL)" })
>>>>>>> vimpack
