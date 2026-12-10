-- ~/.config/nvim/lua/my/example_plugin.lua
-- Wrapper: cria comando/keymap e delega pro módulo real em example_plugin.

local M = {}

function M.setup(opts)
    require("example_plugin").setup(opts)

    vim.api.nvim_create_user_command("Example", function(cmd_opts)
        require("example_plugin").run(cmd_opts.fargs)
    end, {
        nargs = "*",
        complete = function()
            return { "-help", "-name:", "-verbose" }
        end,
    })
end

return M
