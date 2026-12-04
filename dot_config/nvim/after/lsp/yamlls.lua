-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- yaml.docker-compose is handled by docker_language_server, yaml.ansible by ansiblels
return {
    filetypes = { "yaml", "yaml.gitlab", "yaml.helm-values" },
    settings = { redhat = { telemetry = { enabled = false } } },
}
