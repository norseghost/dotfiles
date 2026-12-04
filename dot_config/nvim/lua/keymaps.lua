local map = vim.keymap.set

-- windows -----------------------------------------------------------------
for _, k in ipairs({ "h", "j", "k", "l" }) do
    map("n", "<C-" .. k .. ">", "<C-w>" .. k, { desc = "Go to window " .. k })
    map("t", "<C-" .. k .. ">", "<C-\\><C-n><C-w>" .. k, { desc = "Go to window " .. k })
end
map("n", "<C-Up>", "<cmd>resize -2<cr>", { desc = "Shorter" })
map("n", "<C-Down>", "<cmd>resize +2<cr>", { desc = "Taller" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Narrower" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Wider" })
map("n", "<A-l>", "<cmd>bnext<cr>", { desc = "Next buffer" }) -- also ]b / [b
map("n", "<A-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })

-- movement / editing ----------------------------------------------------------
-- move by display line unless a count is given
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })
map("n", "^", "g^")
map("n", "$", "g$")
map("n", "Q", "<nop>") -- no Ex mode
map("n", "!", ":!")
map("n", "<C-c>", "ciw", { desc = "Change word" })
map("x", "<", "<gv")
map("x", ">", ">gv")
-- n always searches forward, N backward, regardless of / or ?
for _, m in ipairs({ "n", "x", "o" }) do
    map(m, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
    map(m, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })
end
-- finer-grained undo while typing prose
for _, k in ipairs({ ",", ".", ";" }) do map("i", k, k .. "<c-g>u") end
-- fix the previous misspelling with the first suggestion
map("i", "<c-s>", "<c-g>u<Esc>[s1z=`]a<c-g>u", { desc = "Fix last misspelling" })
map("n", "<c-s>", "[s1z=<c-o>", { desc = "Fix last misspelling" })
map("n", "<esc>", "<cmd>nohlsearch<cr><esc>", { desc = "Clear search highlight" })
-- command-line popup menu navigation
map("c", "<C-j>", 'pumvisible() ? "\\<C-n>" : "\\<C-j>"', { expr = true })
map("c", "<C-k>", 'pumvisible() ? "\\<C-p>" : "\\<C-k>"', { expr = true })

-- files / windows ------------------------------------------------------------
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Close window" }) -- 'confirm' asks about unsaved changes
map("n", "<leader>Q", "<cmd>wqa<cr>", { desc = "Save all and quit" })
map("n", "<leader>u", function()
    vim.cmd.packadd("nvim.undotree")
    require("undotree").open({
        command = "30vnew",
        title = function(buf)
            local name = vim.fn.fnamemodify(vim.fn.bufname(buf), ":t")
            return " UndoTree: " .. (name ~= "" and name or "[No Name]") .. " "
        end,
    })
end, { desc = "Undo tree" })

-- lists / diagnostics (pickers for diagnostics and TODOs are in plugin/coding.lua) ---
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location list" })
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix list" })

-- toggles --------------------------------------------------------------------
map("n", "<leader>ts", "<cmd>setlocal spell! spell?<cr>", { desc = "Spelling" })
map("n", "<leader>tw", "<cmd>setlocal wrap! wrap?<cr>", { desc = "Word wrap" })
map("n", "<leader>tv", "<cmd>let &l:conceallevel = &l:conceallevel ? 0 : 3 | setlocal conceallevel?<cr>", { desc = "Conceal" })
map("n", "<leader>td", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Diagnostics" })
map("n", "<leader>tl", function()
    local langs = { "en", "da", "en,da" }
    local current = vim.bo.spelllang
    local idx = 0
    for i, l in ipairs(langs) do
        if l == current then idx = i end
    end
    vim.bo.spelllang = langs[idx % #langs + 1]
    vim.wo.spell = true
    vim.cmd("setlocal spelllang?")
end, { desc = "Cycle spell language" })
map("n", "grc", function()
    vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
end, { desc = "Toggle codelens" })

-- tabs -----------------------------------------------------------------------
map("n", "<leader>tn", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<leader>tN", "<cmd>tabnew %<cr>", { desc = "Buffer in new tab" })
map("n", "<leader>tc", "<cmd>tabclose<cr>", { desc = "Close tab" })
map("n", "<leader>tC", "<cmd>tabonly<cr>", { desc = "Close other tabs" })

-- plugins (vim.pack) -----------------------------------------------------------
map("n", "<leader>pp", function() vim.pack.update(nil, { offline = true }) end, { desc = "List plugins" })
map("n", "<leader>pu", function() vim.pack.update() end, { desc = "Update plugins (:write applies)" })
map("n", "<leader>ph", "<cmd>checkhealth vim.pack<cr>", { desc = "Plugin health" })
map("n", "<leader>pc", function()
    local unused = vim.iter(vim.pack.get())
        :filter(function(p) return not p.active end)
        :map(function(p) return p.spec.name end)
        :totable()
    if #unused == 0 then return vim.notify("No unused plugins") end
    if vim.fn.confirm("Delete: " .. table.concat(unused, ", "), "&Yes\n&No", 2) == 1 then
        vim.pack.del(unused)
    end
end, { desc = "Delete unused plugins" })
