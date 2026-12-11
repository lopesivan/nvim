-- winbar.lua
-- /home/ivan/.config/nvim/lua/my/winbar.lua

if vim.o.compatible or vim.g.loaded_my_winbar then
  return
end
vim.g.loaded_my_winbar = "v01"

local M = {}

-- Buffers/janelas auxiliares onde não faz sentido mostrar barra superior
local ignored_filetypes = {
  help = true,
  qf = true,
  netrw = true,
  ["neo-tree"] = true,
  NvimTree = true,
  TelescopePrompt = true,
}

function M.render_winbar()
  local ft = vim.bo.filetype
  if ignored_filetypes[ft] or vim.bo.buftype == "prompt" then
    return ""
  end

  local buf = vim.api.nvim_get_current_buf()
  local name = vim.api.nvim_buf_get_name(buf)
  local filename = name ~= "" and vim.fn.fnamemodify(name, ":~:.")
    or "[Sem Nome]"
  local modified = vim.bo.modified and " [+]" or ""
  local readonly = vim.bo.readonly and " [RO]" or ""
  local diff_tag = vim.wo.diff and " [DIFF]" or ""

  -- Alinha à direita (%=) com destaque sutil e mostra o número do buffer
  return string.format(
    "%%=%%#WinBar# %s%s%s %%#Comment#[Buf:%d]%s ",
    filename,
    modified,
    readonly,
    buf,
    diff_tag
  )
end

-- Barra superior global (tabline) listando todos os buffers abertos com número
function M.render_tabline()
  local parts = {}
  local current = vim.api.nvim_get_current_buf()

  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted then
      local name = vim.api.nvim_buf_get_name(buf)
      local short = name ~= "" and vim.fn.fnamemodify(name, ":t")
        or "[Sem Nome]"
      local mod = vim.bo[buf].modified and "+" or ""
      local hl = (buf == current) and "%#TabLineSel#" or "%#TabLine#"

      table.insert(parts, string.format("%s %d:%s%s ", hl, buf, short, mod))
    end
  end

  table.insert(parts, "%#TabLineFill#")
  return table.concat(parts)
end

function M.setup()
  -- Mostra o nome do arquivo + [Buf:N] no topo de CADA janela/split
  vim.o.winbar = "%!v:lua.require('my.winbar').render_winbar()"

  -- Mostra a lista de buffers numerados no topo da tela (tabline)
  vim.o.showtabline = 2
  vim.o.tabline = "%!v:lua.require('my.winbar').render_tabline()"
end

M.setup()

return M
