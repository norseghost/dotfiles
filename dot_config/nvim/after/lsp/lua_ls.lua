-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- outside a project with its own .luarc, treat the workspace as Neovim Lua
---@type vim.lsp.Config
return {
    on_init = function(client)
        if not vim.tbl_get(client, "workspace_folders", 1, "name") then return end
        client.settings = vim.tbl_deep_extend("force", client.settings, {
            Lua = {
                runtime = { version = "LuaJIT" },
                workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
            },
        })
    end,
    settings = {
        Lua = {
            format = {
                enable = true,
                defaultConfig = { indent_style = "space", indent_size = "4", quote_style = "double" },
            },
            diagnostics = { neededFileStatus = { ["codestyle-check"] = "Any" } },
        },
    },
}
