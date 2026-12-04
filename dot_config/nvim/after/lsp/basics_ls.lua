-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- path + snippet completion everywhere; snippets come from snippets/package.json
return {
    settings = {
        buffer = { enable = false },
        path = { enable = true },
        snippet = {
            enable = true,
            sources = { vim.fn.stdpath("config") .. "/snippets" }, -- must be absolute
        },
    },
}
