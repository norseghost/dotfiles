-- Debugging, in short:
--   <leader>db  breakpoint            <leader>dc  start / continue (asks which config)
--   <leader>do  step over  di  into  dO  out       <leader>dt  terminate
-- The UI (scopes, stacks, watches, console) opens/closes with the session;
-- values show inline as virtual text. Adapters and configurations:
--   python  debugpy via nvim-dap-python; plus "attach to container" (:5678)
--   lua     one-small-step-for-vimkind: <leader>dL starts a server in this
--           Neovim, then <leader>dc attaches (or <leader>dd debugs the file)
--   ansible ansibug: <leader>dc in a playbook runs it under the debugger (breakpoints
--           on tasks). `pip install ansibug` into the venv that has ansible-core;
--           point vim.g.ansibug_python at that python if it isn't $VIRTUAL_ENV or pipx.
-- Nothing is set up until the first debug key is pressed.
vim.pack.add({
    "https://github.com/mfussenegger/nvim-dap",
    "https://github.com/nvim-neotest/nvim-nio",
    "https://github.com/rcarriga/nvim-dap-ui",
    "https://github.com/theHamsta/nvim-dap-virtual-text",
    "https://github.com/mfussenegger/nvim-dap-python",
    "https://github.com/jbyuki/one-small-step-for-vimkind",
})

local ready = false
local function dap()
    local d = require("dap")
    if ready then return d end
    ready = true

    vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
    vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
    vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "CursorLine" })

    local ui = require("dapui")
    ui.setup()
    require("nvim-dap-virtual-text").setup()
    d.listeners.after.event_initialized["user"] = function() ui.open() end
    d.listeners.before.event_terminated["user"] = function() ui.close() end
    d.listeners.before.event_exited["user"] = function() ui.close() end

    -- python: a dedicated debugpy venv if you have one, else mason's debugpy
    local venv = vim.fn.expand("~/.local/lib/python/venv/debugpy/bin/python")
    require("dap-python").setup(vim.fn.executable(venv) == 1 and venv or "debugpy-adapter")
    require("dap-python").test_runner = "pytest"
    table.insert(d.configurations.python, {
        type = "python",
        request = "attach",
        name = "Attach to container (debugpy :5678)",
        connect = { host = "127.0.0.1", port = 5678 },
        pathMappings = function()
            return { { localRoot = vim.fn.getcwd(), remoteRoot = vim.fn.input("Path inside container: ", "/app") } }
        end,
    })

    d.adapters.nlua = function(cb, config)
        cb({ type = "server", host = config.host or "127.0.0.1", port = config.port or 8086 })
    end
    d.configurations.lua = { { type = "nlua", request = "attach", name = "Attach to Neovim (osv)" } }

    -- ansibug runs ansible-playbook itself, with the python of the venv it's installed in
    d.adapters.ansible = function(cb)
        local candidates = {
            vim.g.ansibug_python,
            vim.env.VIRTUAL_ENV and (vim.env.VIRTUAL_ENV .. "/bin/python"),
            vim.fn.expand("~/.local/share/pipx/venvs/ansible-core/bin/python"),
            "python3",
        }
        for _, py in ipairs(candidates) do
            if py and vim.fn.executable(py) == 1 and vim.system({ py, "-c", "import ansibug" }):wait().code == 0 then
                return cb({ type = "executable", command = py, args = { "-m", "ansibug", "dap" } })
            end
        end
        vim.notify("ansibug not found: pip install ansibug into the venv with ansible-core", vim.log.levels.ERROR)
    end
    d.configurations["yaml.ansible"] = {
        { type = "ansible", request = "launch", name = "Ansible: this playbook", playbook = "${file}" },
        {
            type = "ansible",
            request = "launch",
            name = "Ansible: this playbook, with arguments",
            playbook = "${file}",
            args = function()
                return vim.split(vim.fn.input("ansible-playbook args: ", "-i inventory --check"), "%s+", { trimempty = true })
            end,
        },
    }
    return d
end

local function map(lhs, rhs, desc, mode, buf)
    vim.keymap.set(mode or "n", "<leader>d" .. lhs, rhs, { desc = desc, buffer = buf })
end
map("b", function() dap().toggle_breakpoint() end, "Breakpoint")
map("B", function() dap().set_breakpoint(vim.fn.input("Condition: ")) end, "Conditional breakpoint")
map("c", function() dap().continue() end, "Start / continue")
map("C", function() dap().run_to_cursor() end, "Run to cursor")
map("o", function() dap().step_over() end, "Step over")
map("i", function() dap().step_into() end, "Step into")
map("O", function() dap().step_out() end, "Step out")
map("l", function() dap().run_last() end, "Run last")
map("t", function() dap().terminate() end, "Terminate")
map("r", function() dap().repl.toggle() end, "REPL")
map("u", function() dap(); require("dapui").toggle() end, "Toggle UI")
map("h", function() dap(); require("dapui").eval() end, "Evaluate", { "n", "x" })

vim.api.nvim_create_autocmd("FileType", {
    pattern = "python",
    callback = function(ev)
        map("m", function() dap(); require("dap-python").test_method() end, "Debug test method", "n", ev.buf)
        map("M", function() dap(); require("dap-python").test_class() end, "Debug test class", "n", ev.buf)
    end,
})
vim.api.nvim_create_autocmd("FileType", {
    pattern = "lua",
    callback = function(ev)
        map("L", function() dap(); require("osv").launch({ port = 8086 }) end, "Lua: start debug server", "n", ev.buf)
        map("d", function() dap(); require("osv").run_this() end, "Lua: debug this file", "n", ev.buf)
    end,
})
>>>>>>> vimpack
