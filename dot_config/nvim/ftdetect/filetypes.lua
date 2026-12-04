-- Neovim detects neither Ansible nor Compose files out of the box, and the
-- language servers key on the compound filetypes.
local ansible = {
    ".*/playbooks/.*%.ya?ml",
    ".*/roles/.*/tasks/.*%.ya?ml",
    ".*/roles/.*/handlers/.*%.ya?ml",
    ".*/group_vars/.*%.ya?ml",
    ".*/host_vars/.*%.ya?ml",
    ".*/site%.ya?ml",
    ".*/main%.ya?ml",
    ".*/playbook%.ya?ml",
    ".*/nfr%.ya?ml",
    ".*/deploy%.ya?ml",
}
local pattern = {
    -- compose.yaml, docker-compose.yml, docker-compose.override.yml, compose.prod.yaml, ...
    [".*/docker%-compose[%w_.%-]*%.ya?ml"] = "yaml.docker-compose",
    [".*/compose[%w_.%-]*%.ya?ml"] = "yaml.docker-compose",
}
for _, p in ipairs(ansible) do pattern[p] = "yaml.ansible" end

vim.filetype.add({
    pattern = pattern,
    filename = {
        ["docker-compose.yml"] = "yaml.docker-compose",
        ["docker-compose.yaml"] = "yaml.docker-compose",
        ["compose.yml"] = "yaml.docker-compose",
        ["compose.yaml"] = "yaml.docker-compose",
        ["docker-bake.hcl"] = "hcl.docker-bake",
    },
})
