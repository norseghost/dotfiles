-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- Spellcheck for code (identifiers, comments, strings). Prose is spellwand + native
-- spell + Vale, so markdown/text/gitcommit are left out of lspconfig's default list.
return {
    filetypes = { "c", "lua", "python", "ruby", "toml" },
}
