-- Working across files: picker, buffers, sessions, scratch buffers.  (mini.nvim)
vim.pack.add({
    "https://github.com/nvim-mini/mini.nvim",
    "https://github.com/sh1Nome/mini-pick-preview.nvim"
})

local map = vim.keymap.set

local pick = require("mini.pick")
pick.setup({
    window = {
        config = function()
            return {
                width = math.floor((vim.o.columns - 8) / 2),
            }
        end,
    },
})
require("mini-pick-preview").setup()
vim.ui.select = pick.ui_select
require("mini.extra").setup()
local extra = MiniExtra.pickers

-- open buffers, most recently used first, without the current one
local function buffers()
    local current = vim.api.nvim_get_current_buf()
    local infos = vim.tbl_filter(function(b) return b.bufnr ~= current end, vim.fn.getbufinfo({ buflisted = 1 }))
    table.sort(infos, function(a, b) -- lastused has 1s resolution; newer buffer wins ties
        if a.lastused ~= b.lastused then return a.lastused > b.lastused end
        return a.bufnr > b.bufnr
    end)
    local items = vim.tbl_map(function(b)
        local name = b.name ~= "" and vim.fn.fnamemodify(b.name, ":~:.") or "[No Name]"
        return { text = name .. (b.changed == 1 and " [+]" or ""), bufnr = b.bufnr }
    end, infos)
    pick.start({ source = { name = "Buffers", items = items } })
end

map("n", "<leader>f", pick.builtin.files, { desc = "Find files" })
map("n", "<leader>F", pick.builtin.grep_live, { desc = "Find text" })
map("n", "<leader>b", buffers, { desc = "Buffers" })
map("n", "<leader>/", function() extra.buf_lines({ scope = "current" }) end, { desc = "Find in buffer" })
map("n", "<leader>sh", pick.builtin.help, { desc = "Help" })
map("n", "<leader>sM", extra.manpages, { desc = "Man pages" })
map("n", "<leader>sr", extra.oldfiles, { desc = "Recent files" })
map("n", "<leader>sR", extra.registers, { desc = "Registers" })
map("n", "<leader>sk", extra.keymaps, { desc = "Keymaps" })
map("n", "<leader>sC", extra.commands, { desc = "Commands" })
map("n", "<leader>sd", extra.diagnostic, { desc = "Diagnostics" })

-- delete a buffer without closing its window ---------------------------------------
require("mini.bufremove").setup()
map("n", "<leader>c", function() MiniBufremove.delete() end, { desc = "Delete buffer" })
map("n", "<leader>C", function() MiniBufremove.wipeout() end, { desc = "Wipe buffer" })

-- sessions: one per directory (+ git branch), saved on quit, restored on a bare `nvim`
local sessions = require("mini.sessions")
sessions.setup({
    autoread = false,
    autowrite = false,
    file = "", -- no Session.vim files in projects
    directory = vim.fn.stdpath("state") .. "/sessions",
    verbose = { read = false, write = false, delete = true },
})

local function session_name()
    local cwd = vim.fn.getcwd()
    local out = vim.system({ "git", "branch", "--show-current" }, { text = true, cwd = cwd }):wait()
    local branch = out.code == 0 and vim.trim(out.stdout) or ""
    local name = cwd .. (branch ~= "" and ("@" .. branch) or "")
    return (name:gsub("[/\\:]", "%%"))
end

vim.g.session_autosave = true
local group = vim.api.nvim_create_augroup("user.sessions", { clear = true })
vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    nested = true,
    callback = function()
        if vim.fn.argc() ~= 0 then return end
        local name = session_name()
        if sessions.detected[name] then sessions.read(name, { verbose = false }) end
    end,
})
vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
        if not vim.g.session_autosave then return end
        local named = vim.tbl_filter(function(b) return b.name ~= "" end, vim.fn.getbufinfo({ buflisted = 1 }))
        if #named > 0 then sessions.write(session_name(), { force = true, verbose = false }) end
    end,
})
map("n", "<leader>ss", function() sessions.select() end, { desc = "Sessions" })
map("n", "<leader>tS", function()
    vim.g.session_autosave = not vim.g.session_autosave
    vim.notify("Session saving: " .. (vim.g.session_autosave and "on" or "off"))
end, { desc = "Session saving" })

-- scratch files: one per directory, kept across restarts -----------------------------
local scratch_dir = vim.fn.stdpath("state") .. "/scratch"
map("n", "<leader>.", function()
    vim.fn.mkdir(scratch_dir, "p")
    local ext = vim.fn.expand("%:e")
    vim.cmd.edit(("%s/%s.%s"):format(scratch_dir, (vim.fn.getcwd():gsub("[/\\:]", "%%")), ext ~= "" and ext or "md"))
end, { desc = "Scratch file" })
map("n", "<leader>S", function()
    vim.fn.mkdir(scratch_dir, "p")
    pick.builtin.files(nil, { source = { cwd = scratch_dir, name = "Scratch files" } })
end, { desc = "Pick scratch file" })
