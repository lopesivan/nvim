-- which-key.lua
return {
  {
    "folke/which-key.nvim",
    dependencies = {
      "echasnovski/mini.icons",
      "nvim-tree/nvim-web-devicons",
    },
    event = "VeryLazy",
    opts = {
      show_help = true,
      show_keys = true,
      notify = false,
      triggers = {
        { "<leader>", mode = { "n", "v" } },
        { "g", mode = { "n", "v" } },
        { "z", mode = { "n", "v" } },
        { "]", mode = { "n", "v" } },
        { "[", mode = { "n", "v" } },
        { "<c-w>", mode = "n" },
        { '"', mode = { "n", "v" } },
        { "'", mode = { "n", "v" } },
        { "`", mode = { "n", "v" } },
        { "d", mode = { "n", "v" } },
        { "y", mode = { "n", "v" } },
        { "c", mode = { "n", "v" } },
        { "<", mode = { "n", "v" } },
        { ">", mode = { "n", "v" } },
        -- sem "=" aqui
      },
      icons = {
        mappings = false,
        rules = false,
        breadcrumb = "►",
        separator = "►",
        ellipsis = ".",
        keys = {
          Up = "↑ ",
          Down = "↓ ",
          Left = "← ",
          Right = "→ ",
          C = "^-",
          M = "m-",
          D = "dd",
          S = "s-",
          CR = "cr",
          Esc = "esc ",
          ScrollWheelDown = "v",
          ScrollWheelUp = "^ ",
          NL = "nl",
          BS = "bs",
          Space = "_",
          Tab = ">>",
          F1 = "f1",
          F2 = "f2",
          F3 = "f3",
          F4 = "f4",
          F5 = "f5",
          F6 = "f6",
          F7 = "f7",
          F8 = "f8",
          F9 = "f9",
          F10 = "f10",
          F11 = "f11",
          F12 = "f12",
        },
      },
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },

      -- Quickfix / Location
      { "<leader>Q", "<cmd>lclose<cr>", desc = "L Close" },
      { "<leader>q", "<cmd>cclose<cr>", desc = "C Close" },
      -- New File helpers
      {
        "<leader>N",
        string.format(
          "<cmd>luafile %s/%s<cr>",
          vim.fn.stdpath("config"),
          "lua/my/new_file_plenary_async.lua"
        ),
        desc = "🆕 New File",
        noremap = false,
        nowait = true,
      },

      {
        "<leader>y",
        "<cmd>Telescope yabs tasks<cr>",
        desc = "🦂 Open yabs",
        noremap = false,
        nowait = true,
      },
      -- Terminal / Open
      { "<c-b>", "<cmd>Spawn<cr>", desc = "🐚 Open terminal" },
      { "<leader>ot", "<cmd>Spawn<cr>", desc = "🐚 Open terminal" },
      {
        "<leader>cn",
        ":botright terminal<cr>",
        desc = "💻 new terminal",
      },
      {
        "<leader>cR",
        ":split term://R<cr>",
        desc = "💻 new R terminal",
      },
      {
        "<leader>cJ",
        ":split term://julia<cr>",
        desc = "💻 new Julia terminal",
      },

      {
        "<leader>cs",
        function()
          require("my.repl").set_job_id()
        end,
        desc = "⚓ set terminal",
      },
      -- REPL / Code
      {
        "<leader>e",
        "<cmd>lua require('my.repl').set_command()<cr>",
        desc = "⚙️ Set current cell to send",
      },
      {
        "<leader>j",
        "<cmd>lua require('my.repl').set_job_command()<cr>",
        desc = "🐚 Define command in input",
      },
      {
        "<leader>X",
        "<cmd>lua require('my.repl').send_to_term()<cr>",
        desc = "🔥 Send selected command to terminal",
      },
      {
        "<leader>e",
        ":lua require('my.repl').set_vcommand()<CR>",
        mode = "v",
        desc = "📥Set current cell's to send",
      },
    },
  },
}
