-- Tests with neotest (python/pytest). Debug a test with <leader>Td (uses nvim-dap).
-- Set up on first use.
vim.pack.add({
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/nvim-neotest/nvim-nio",
    "https://github.com/nvim-neotest/neotest",
    "https://github.com/nvim-neotest/neotest-python",
})

local ready = false
local function nt()
    if not ready then
        ready = true
        require("neotest").setup({
            adapters = { require("neotest-python")({ dap = { justMyCode = false } }) },
        })
    end
    return require("neotest")
end

local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { desc = desc })
end
map("<leader>Tt", function() nt().run.run() end, "Run nearest test")
map("<leader>Tf", function() nt().run.run(vim.fn.expand("%")) end, "Run file")
map("<leader>Td", function() nt().run.run({ strategy = "dap" }) end, "Debug nearest test")
map("<leader>TD", function() nt().run.run({ vim.fn.expand("%"), strategy = "dap" }) end, "Debug file")
map("<leader>Tl", function() nt().run.run_last() end, "Run last")
map("<leader>Ts", function() nt().summary.toggle() end, "Summary")
map("<leader>To", function() nt().output.open({ enter = true }) end, "Output")
map("<leader>Tx", function() nt().run.stop() end, "Stop")
map("]n", function() nt().jump.next({ status = "failed" }) end, "Next failed test")
map("[n", function() nt().jump.prev({ status = "failed" }) end, "Previous failed test")
