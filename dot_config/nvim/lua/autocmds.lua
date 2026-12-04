local group = vim.api.nvim_create_augroup("user", { clear = true })
local autocmd = function(event, opts)
    opts.group = group
    vim.api.nvim_create_autocmd(event, opts)
end

autocmd("TextYankPost", { callback = function() vim.hl.on_yank({ timeout = 200 }) end })

-- cursorline only in the active window, and not while inserting
local function cursorline(on)
    return function()
        if vim.bo.buftype == "" then vim.wo.cursorline = on end
    end
end
autocmd({ "WinEnter", "InsertLeave" }, { callback = cursorline(true) })
autocmd({ "WinLeave", "InsertEnter" }, { callback = cursorline(false) })

-- no autocomplete popup in scratch/prompt buffers (pickers, cmdwin, ...)
autocmd("BufEnter", {
    callback = function(ev)
        local bt = vim.bo[ev.buf].buftype
        vim.bo[ev.buf].autocomplete = bt ~= "nofile" and bt ~= "prompt"
    end,
})

-- read-only helper windows: q closes, no colorcolumn
autocmd("FileType", {
    pattern = { "qf", "help", "man", "checkhealth", "nvim-undotree" },
    callback = function(ev)
        vim.bo[ev.buf].buflisted = false
        vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
        vim.wo.colorcolumn = ""
    end,
})
autocmd("FileType", { pattern = "Trouble", callback = function() vim.wo.colorcolumn = "" end })
autocmd("FileType", {
    pattern = { "json", "jsonc" },
    callback = function()
        vim.wo.spell = false
        vim.wo.conceallevel = 0
    end,
})

autocmd("VimResized", { command = "tabdo wincmd =" })

-- jump to the last known cursor position
autocmd("BufReadPost", {
    callback = function(ev)
        if vim.bo[ev.buf].filetype == "gitcommit" then return end
        local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
        if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})
