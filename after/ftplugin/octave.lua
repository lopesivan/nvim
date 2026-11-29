-- ~/.config/nvim/after/ftplugin/octave.lua

local buf = vim.api.nvim_get_current_buf()
vim.schedule(function()
  if vim.api.nvim_buf_is_valid(buf) then
    vim.bo[buf].syntax = "matlab"
  end
end)

vim.cmd.runtime("after/ftplugin/matlab.lua") -- linter
