-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- overrides for nvim-lspconfig's ansiblels (filetype yaml.ansible: see ftdetect/)
return {
    -- also fall back to the git root when there's no ansible.cfg / .ansible-lint
    root_markers = { { "ansible.cfg", ".ansible-lint" }, ".git" },
    settings = {
        ansible = {
            ansible = { path = "ansible" },
            executionEnvironment = { enabled = false },
            validation = { enabled = true, lint = { enabled = true, path = "ansible-lint" } },
        },
    },
}
