-- Run a command in a bottom terminal split. With opts.key, a still-running
-- instance is shown again instead of starting a second one (dev servers).
local M = {}
local running = {}

---@param cmd string[]
---@param opts? { cwd?: string, env?: table, key?: string, height?: integer }
function M.run(cmd, opts)
    opts = opts or {}
    if vim.fn.executable(cmd[1]) == 0 then
        return vim.notify(cmd[1] .. " not found on PATH", vim.log.levels.ERROR)
    end
    local buf = opts.key and running[opts.key]
    if buf and vim.api.nvim_buf_is_valid(buf) then
        local win = vim.fn.bufwinid(buf)
        if win ~= -1 then return vim.api.nvim_set_current_win(win) end
        return vim.cmd(("botright %dsplit | buffer %d"):format(opts.height or 12, buf))
    end
    vim.cmd(("botright %dnew"):format(opts.height or 12))
    vim.fn.jobstart(cmd, { term = true, cwd = opts.cwd, env = opts.env })
    if opts.key then
        buf = vim.api.nvim_get_current_buf()
        running[opts.key] = buf
        vim.api.nvim_create_autocmd("TermClose", {
            buffer = buf,
            once = true,
            callback = function() running[opts.key] = nil end,
        })
    end
end

return M
