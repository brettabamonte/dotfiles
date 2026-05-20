return {
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            "rcarriga/nvim-dap-ui",
            "nvim-neotest/nvim-nio",
        },
        config = function()
            local dap = require("dap")
            local dapui = require("dapui")

            dapui.setup()

            -- Highlight the current stopped line in red
            vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#5c1f1f" })
            vim.fn.sign_define("DapStopped", {
                text = "→",
                texthl = "DiagnosticError",
                linehl = "DapStoppedLine",
                numhl = "DiagnosticError",
            })
            vim.fn.sign_define("DapBreakpoint", {
                text = "●",
                texthl = "DiagnosticError",
            })

            -- Python adapter configuration using debugpy.
            dap.adapters.python = function(cb, config)
                if config.request == "attach" then
                    local port = (config.connect or config).port
                    local host = (config.connect or config).host or "127.0.0.1"
                    cb({
                        type = "server",
                        port = assert(port, "`connect.port` is required for a python `attach` configuration"),
                        host = host,
                        options = {
                            source_filetype = "python",
                        },
                    })
                else
                    cb({
                        type = "executable",
                        command = vim.fn.exepath("python3"),
                        args = { "-m", "debugpy.adapter" },
                        options = {
                            source_filetype = "python",
                        },
                    })
                end
            end

            dap.configurations.python = {
                {
                    type = "python",
                    request = "launch",
                    name = "Launch file",
                    program = "${file}",
                    pythonPath = function()
                        local cwd = vim.fn.getcwd()
                        if vim.fn.executable(cwd .. "/venv/bin/python") == 1 then
                            return cwd .. "/venv/bin/python"
                        elseif vim.fn.executable(cwd .. "/.venv/bin/python") == 1 then
                            return cwd .. "/.venv/bin/python"
                        else
                            return vim.fn.exepath("python3") or "python"
                        end
                    end,
                },
                {
                    type = "python",
                    request = "launch",
                    name = "Launch file with arguments",
                    program = "${file}",
                    args = function()
                        local args_string = vim.fn.input("Arguments: ")
                        return vim.split(args_string, " +")
                    end,
                    pythonPath = function()
                        local cwd = vim.fn.getcwd()
                        if vim.fn.executable(cwd .. "/venv/bin/python") == 1 then
                            return cwd .. "/venv/bin/python"
                        elseif vim.fn.executable(cwd .. "/.venv/bin/python") == 1 then
                            return cwd .. "/.venv/bin/python"
                        else
                            return vim.fn.exepath("python3") or "python"
                        end
                    end,
                },
                {
                    type = "python",
                    request = "attach",
                    name = "Attach remote",
                    justMyCode = false,
                    connect = function()
                        local host = vim.fn.input("Host [127.0.0.1]: ")
                        host = host ~= "" and host or "127.0.0.1"
                        local port = tonumber(vim.fn.input("Port [5678]: ")) or 5678
                        return { host = host, port = port }
                    end,
                },
                {
                    type = "python",
                    request = "attach",
                    name = "Attach remote (Docker)",
                    justMyCode = false,
                    connect = function()
                        local host = vim.fn.input("Host [127.0.0.1]: ")
                        host = host ~= "" and host or "127.0.0.1"
                        local port = tonumber(vim.fn.input("Port [5678]: ")) or 5678
                        return { host = host, port = port }
                    end,
                    pathMappings = function()
                        local remote = vim.fn.input("Remote root [/code]: ")
                        remote = remote ~= "" and remote or "/code"
                        return {
                            {
                                localRoot = vim.fn.getcwd(),
                                remoteRoot = remote,
                            },
                        }
                    end,
                },
                {
                    type = "python",
                    request = "launch",
                    name = "FastAPI",
                    module = "uvicorn",
                    args = function()
                        local app = vim.fn.input("App module [main:app]: ")
                        app = app ~= "" and app or "main:app"
                        local port = vim.fn.input("Port [8000]: ")
                        port = port ~= "" and port or "8000"
                        return { app, "--port", port, "--reload" }
                    end,
                    pythonPath = function()
                        local cwd = vim.fn.getcwd()
                        if vim.fn.executable(cwd .. "/venv/bin/python") == 1 then
                            return cwd .. "/venv/bin/python"
                        elseif vim.fn.executable(cwd .. "/.venv/bin/python") == 1 then
                            return cwd .. "/.venv/bin/python"
                        else
                            return vim.fn.exepath("python3") or "python"
                        end
                    end,
                },
            }

            -- Open/close dapui automatically when debugging starts/ends.
            dap.listeners.after.event_initialized["dapui_config"] = function()
                dapui.open()
            end
            dap.listeners.before.event_terminated["dapui_config"] = function()
                dapui.close()
            end
            dap.listeners.before.event_exited["dapui_config"] = function()
                dapui.close()
            end

            -- Keymaps for debugging.
            vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Start/Continue" })
            vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
            vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
            vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Debug: Step Out" })
            vim.keymap.set("n", "<Leader>b", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
            vim.keymap.set("n", "<Leader>B", function()
                dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
            end, { desc = "Debug: Set Conditional Breakpoint" })
            vim.keymap.set("n", "<Leader>du", dapui.toggle, { desc = "Debug: Toggle UI" })
        end,
    },
}
