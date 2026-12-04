-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- `:PylspInstall python-lsp-black` for the black plugin
return {
    settings = {
        pylsp = {
            plugins = {
                pydocstyle = { enabled = true, convention = "numpy" },
                black = { enabled = true },
            },
        },
    },
}
