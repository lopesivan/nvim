-- hello.lua
return {
  {
    name = "local-hello",
    dir = vim.fn.stdpath("config"),
    keys = {
      {
        "<leader>hw",
        function()
          R("my.template").load()
        end,
        desc = "Hello World",
      },
      {
        "<leader>1",
        function()
          R("my.template").yaml()
        end,
        desc = "Python Cheetah Yaml template",
      },
      {
        "<leader>2",
        "<cmd>Cheetah<cr>",
        desc = "Load Cheetah template",
      },
    },
  },
}
