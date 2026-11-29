-- ~/.config/nvim/after/ftplugin/matlab.lua
local ok, lint = pcall(require, "lint")
if not ok then
  return
end

lint.linters.mh_lint = {
  cmd = vim.fn.stdpath("data") .. "/mason/bin/mh_lint",
  stdin = false,
  args = { "--brief" },
  stream = "stdout",
  ignore_exitcode = true,
  parser = require("lint.parser").from_errorformat("%f:%l:%c: %m", {
    source = "miss_hit",
    severity = vim.diagnostic.severity.WARN,
  }),
}

lint.linters_by_ft.matlab = { "mh_lint" }
lint.linters_by_ft.octave = { "mh_lint" }

local buf = vim.api.nvim_get_current_buf()
vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
  group = vim.api.nvim_create_augroup("LintMatlab" .. buf, { clear = true }),
  buffer = buf,
  callback = function()
    lint.try_lint()
  end,
})

lint.try_lint()

-- ---------------------------------------------------------------------------

local function octave_help()
  local word = vim.fn.expand("<cword>"):gsub("[^%w_]", "")
  if word == "" then
    return
  end

  vim.system(
    { "octave-cli", "-q", "--no-gui", "--eval", ("help('%s')"):format(word) },
    { text = true },
    vim.schedule_wrap(function(res)
      local out = vim.trim((res.stdout or "") .. (res.stderr or ""))
      if out == "" then
        out = "Sem ajuda para: " .. word
      end
      local lines = vim.split(out, "\n", { plain = true })

      local width = 0
      for _, l in ipairs(lines) do
        width = math.max(width, vim.fn.strdisplaywidth(l))
      end
      width = math.min(width + 2, math.floor(vim.o.columns * 0.8))
      local height = math.min(#lines, math.floor(vim.o.lines * 0.7))

      local b = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_buf_set_lines(b, 0, -1, false, lines)
      vim.bo[b].bufhidden = "wipe"
      vim.bo[b].modifiable = false

      vim.api.nvim_open_win(b, true, {
        relative = "cursor",
        row = 1,
        col = 0,
        width = width,
        height = height,
        style = "minimal",
        border = "rounded",
        title = " octave: " .. word .. " ",
      })
      vim.keymap.set(
        "n",
        "q",
        "<Cmd>close<CR>",
        { buffer = b, nowait = true }
      )
      vim.keymap.set(
        "n",
        "<Esc>",
        "<Cmd>close<CR>",
        { buffer = b, nowait = true }
      )
    end)
  )
end

vim.keymap.set("n", "K", octave_help, {
  buffer = true,
  desc = "Octave help",
})

-- ---------------------------------------------------------------------------

local function goto_definition()
  local word = vim.fn.expand("<cword>")
  if word == "" then
    return
  end

  local esc = vim.pesc(word)
  local pats = {
    "^%s*function%s+%[[^%]]*%]%s*=%s*()" .. esc .. "[%s%(]",
    "^%s*function%s+[%w_]+%s*=%s*()" .. esc .. "[%s%(]",
    "^%s*function%s+()" .. esc .. "[%s%(]",
    "^%s*function%s+()" .. esc .. "$",
  }

  -- 1. function no próprio buffer
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  for i, line in ipairs(lines) do
    for _, p in ipairs(pats) do
      local col = line:match(p)
      if col then
        vim.cmd("normal! m'") -- registra no jumplist (Ctrl-o volta)
        vim.api.nvim_win_set_cursor(0, { i, col - 1 })
        return
      end
    end
  end

  -- 2. arquivo nome.m / nome.oc na pasta do buffer ou no cwd
  local dirs = { vim.fn.expand("%:p:h"), vim.fn.getcwd() }
  for _, dir in ipairs(dirs) do
    for _, ext in ipairs({ "m", "oc" }) do
      local path = dir .. "/" .. word .. "." .. ext
      if vim.fn.filereadable(path) == 1 then
        vim.cmd("normal! m'")
        vim.cmd.edit(vim.fn.fnameescape(path))
        return
      end
    end
  end

  -- 3. fallback: gd nativo (variáveis locais)
  vim.cmd("normal! gd")
end

vim.keymap.set("n", "gd", goto_definition, {
  buffer = true,
  desc = "Ir para definição (Octave/MATLAB)",
})
