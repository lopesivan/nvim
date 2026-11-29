-- lua/my/readline.lua
--
-- Atalhos inspirados no GNU Readline para a linha de comando do Neovim:
--
--   <C-a>       início da linha
--   <C-e>       fim da linha
--   <C-b>       caractere anterior
--   <C-f>       próximo caractere
--   <M-b>       palavra anterior
--   <M-f>       próxima palavra
--   <C-u>       corta até o início
--   <C-k>       corta até o fim
--   <C-w>       corta a palavra anterior
--   <M-BS>      corta a palavra anterior
--   <M-d>       corta a próxima palavra
--   <C-y>       cola o último texto cortado
--
-- Funciona nas linhas:
--
--   :comando
--   /pesquisa
--   ?pesquisa

local M = {}

local kill_buffer = ""

local function cmdline()
  return vim.fn.getcmdline()
end

local function cmdpos()
  -- Posição da linha de comando:
  --
  -- 1 = antes do primeiro caractere
  -- #linha + 1 = depois do último caractere
  return vim.fn.getcmdpos()
end

local function set_cmdline(line, position)
  vim.fn.setcmdline(line)

  local maximum = #line + 1
  position = math.max(1, math.min(position, maximum))

  vim.fn.setcmdpos(position)
end

local function save_kill(text)
  kill_buffer = text or ""
end

local function kill_to_beginning()
  local line = cmdline()
  local position = cmdpos()

  local killed = line:sub(1, position - 1)
  local remaining = line:sub(position)

  save_kill(killed)
  set_cmdline(remaining, 1)

  return ""
end

local function kill_to_end()
  local line = cmdline()
  local position = cmdpos()

  local remaining = line:sub(1, position - 1)
  local killed = line:sub(position)

  save_kill(killed)
  set_cmdline(remaining, position)

  return ""
end

local function previous_word_start(text)
  if text == "" then
    return 1
  end

  -- Ignora primeiro os espaços imediatamente anteriores ao cursor.
  local without_spaces = text:gsub("%s+$", "")

  if without_spaces == "" then
    return 1
  end

  -- Considera como palavra uma sequência de caracteres não brancos.
  local start = without_spaces:find("%S+$")

  return start or 1
end

local function next_word_end(text)
  if text == "" then
    return 0
  end

  -- Espaços imediatamente após o cursor.
  local spaces_start, spaces_end = text:find("^%s*")
  local offset = spaces_end or 0

  -- Palavra imediatamente posterior aos espaços.
  local word_start, word_end = text:find("%S+", offset + 1)

  if word_end then
    return word_end
  end

  return #text
end

local function kill_previous_word()
  local line = cmdline()
  local position = cmdpos()

  local left = line:sub(1, position - 1)
  local right = line:sub(position)

  if left == "" then
    return ""
  end

  local start = previous_word_start(left)
  local killed = left:sub(start)
  local remaining_left = left:sub(1, start - 1)

  save_kill(killed)
  set_cmdline(remaining_left .. right, #remaining_left + 1)

  return ""
end

local function kill_next_word()
  local line = cmdline()
  local position = cmdpos()

  local left = line:sub(1, position - 1)
  local right = line:sub(position)

  if right == "" then
    return ""
  end

  local finish = next_word_end(right)
  local killed = right:sub(1, finish)
  local remaining_right = right:sub(finish + 1)

  save_kill(killed)
  set_cmdline(left .. remaining_right, position)

  return ""
end

local function yank()
  if kill_buffer == "" then
    return ""
  end

  local line = cmdline()
  local position = cmdpos()

  local left = line:sub(1, position - 1)
  local right = line:sub(position)

  local result = left .. kill_buffer .. right
  local new_position = position + #kill_buffer

  set_cmdline(result, new_position)

  return ""
end

local function map(lhs, rhs, description)
  vim.keymap.set("c", lhs, rhs, {
    expr = true,
    silent = true,
    noremap = true,
    desc = description,
  })
end

function M.setup()
  ------------------------------------------------------------------
  -- Movimentação por caractere
  ------------------------------------------------------------------

  map("<C-a>", function()
    return "<Home>"
  end, "Readline: início da linha")

  map("<C-e>", function()
    return "<End>"
  end, "Readline: fim da linha")

  map("<C-b>", function()
    return "<Left>"
  end, "Readline: caractere anterior")

  map("<C-f>", function()
    return "<Right>"
  end, "Readline: próximo caractere")

  ------------------------------------------------------------------
  -- Movimentação por palavra
  ------------------------------------------------------------------

  map("<M-b>", function()
    return "<C-Left>"
  end, "Readline: palavra anterior")

  map("<M-f>", function()
    return "<C-Right>"
  end, "Readline: próxima palavra")

  ------------------------------------------------------------------
  -- Kill e yank
  ------------------------------------------------------------------

  map("<C-u>", kill_to_beginning, "Readline: cortar até o início")

  map("<C-k>", kill_to_end, "Readline: cortar até o fim")

  map("<C-w>", kill_previous_word, "Readline: cortar palavra anterior")

  map("<M-BS>", kill_previous_word, "Readline: cortar palavra anterior")

  map("<M-d>", kill_next_word, "Readline: cortar próxima palavra")

  map("<C-y>", yank, "Readline: colar último texto cortado")
end

return M
