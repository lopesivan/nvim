-- ultsnipets.lua
return {
  {
    "SirVer/ultisnips",
    lazy = false,
    config = function()
      vim.g.UltiSnipsRemoveSelectModeMappings = 0
      vim.g.UltiSnipsEditSplit = "vertical"
      vim.g.UltiSnipsExpandTrigger = "<c-a>"
      vim.g.UltiSnipsJumpForwardTrigger = "<nop>"
      vim.g.UltiSnipsJumpBackwardTrigger = "<nop>"
      vim.g.UltiSnipsSnippetDirectories = {
        string.format("%s/%s", vim.fn.stdpath("config"), "UltiSnips"),
      }

      -- 🔑 Recarrega snippets ao salvar em qualquer arquivo
      vim.api.nvim_create_autocmd("BufWritePost", {
        callback = function()
          require("config.luasnip").setup()
          -- vim.notify("LuaSnip recarregado", vim.log.levels.INFO)
        end,
      })

      vim.api.nvim_create_autocmd("BufWritePost", {
        callback = function()
          vim.fn["UltiSnips#RefreshSnippets"]()
          -- vim.notify("UltiSnips recarregados!", vim.log.levels.INFO)
        end,
      })

      -- vim.api.nvim_create_autocmd("BufWritePost", {
      --     callback = function(args)
      --         local file = vim.api.nvim_buf_get_name(args.buf)
      --         local snippets_dir = vim.fs.normalize(
      --             vim.fn.stdpath("config") .. "/UltiSnips/"
      --         )
      --
      --         if
      --             vim.startswith(vim.fs.normalize(file), snippets_dir)
      --         then
      --             vim.fn["UltiSnips#RefreshSnippets"]()
      --         end
      --     end,
      --
      --     desc = "Recarrega UltiSnips após salvar seus snippets",
      -- })

      -- -- 🔑 Recarrega snippets ao ENTRAR em qualquer arquivo
      -- vim.api.nvim_create_autocmd("BufEnter", {
      --     callback = function()
      --         vim.cmd("call UltiSnips#RefreshSnippets()")
      --     end,
      -- })
      --
      -- -- 🔑 Recarrega snippets ao ENTRAR em modo insert
      -- vim.api.nvim_create_autocmd("InsertEnter", {
      --     callback = function()
      --         vim.cmd("call UltiSnips#RefreshSnippets()")
      --     end,
      -- })

      -- 🔑 Recarrega snippets periodicamente (a cada 2 segundos)
      -- Útil se você está editando snippets em outro terminal
      -- vim.api.nvim_create_autocmd("CursorHoldI", {
      --     callback = function()
      --         vim.cmd("call UltiSnips#RefreshSnippets()")
      --     end,
      -- })
    end,
    dependencies = {
      {
        "lopesivan/vim-pythonx",
        "lopesivan/vim-snippets",
        build = function()
          vim.cmd([[UpdateRemotePlugins]])
        end,
      },
    },
  },
}
