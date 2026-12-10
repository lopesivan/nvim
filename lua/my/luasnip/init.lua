local M = {}

function M.setup()
  local ok, ls = pcall(require, "luasnip")
  if not ok then
    return
  end

  local types = require("luasnip.util.types")

  ls.config.set_config({
    history = false,
    updateevents = "TextChanged,TextChangedI",
    region_check_events = "CursorMoved,CursorHold,InsertEnter",
    delete_check_events = "TextChanged,TextChangedI",
    enable_autosnippets = true,
    ext_opts = {
      [types.choiceNode] = {
        active = {
          virt_text = { { " « ", "NonTest" } },
        },
      },
    },
  })

  require("my.luasnip.globals").setup()
  -- require("my.luasnip.rst").setup()
  require("my.luasnip.loader").load_ft_snippets()
  require("my.luasnip.keymaps").setup()
end

return M
