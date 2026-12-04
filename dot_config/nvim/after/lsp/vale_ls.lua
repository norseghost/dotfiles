-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- Style linting for prose. The rules live outside Neovim, in ~/.config/vale (this repo's
-- vale/ directory): vale-ls finds a project .vale.ini first, else that global one.
return {
    filetypes = { "markdown", "text" }, -- lspconfig's default also covers html/xml/tex/rst/asciidoc
    init_options = {
        syncOnStartup = false, -- `vale sync` is a deliberate step (it downloads the Harper rules)
        lintOnChange = true,   -- lint as you type, debounced
    },
}
