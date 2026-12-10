-- ~/.config/nvim/my/example_plugin.lua
return {
  {
    name = "local-example-plugin",
    dir = string.format("%s/my/example_plugin", vim.fn.stdpath("config")),
    cmd = {
      "Example",
    },
    keys = {
      {
        "<leader>me",
        function()
          require("example_plugin").run({ "-verbose" })
        end,
        desc = "Executa example plugin (verbose)",
      },
    },
    config = function()
      require("my.example_plugin").setup({
        notify = true,
      })
    end,
  },
}
