-- vim-fugitive.lua

local function terminal_command(argv)
  local command = table.concat(vim.tbl_map(vim.fn.shellescape, argv), " ")

  vim.cmd("vsplit")
  vim.cmd.terminal(command)
  vim.cmd("startinsert")
end

local function git_terminal(args)
  terminal_command(vim.list_extend({ "git" }, vim.deepcopy(args)))
end

local function current_file()
  local file = vim.fn.expand("%:p")
  if file == "" then
    vim.notify("Buffer sem arquivo associado.", vim.log.levels.WARN)
    return nil
  end
  return file
end
return {
  {
    "tpope/vim-fugitive",
    lazy = false,
    dependencies = {
      "tpope/vim-rhubarb",
    },

    config = function()
      local augroup =
        vim.api.nvim_create_augroup("Group_Fugitive", { clear = true })

      local function notify(msg, level)
        vim.notify(msg, level or vim.log.levels.INFO)
      end

      local function input_required(prompt, msg)
        local value = vim.fn.input(prompt)
        if value == nil or value == "" then
          notify(
            msg or "Valor obrigatório não informado.",
            vim.log.levels.WARN
          )
          return nil
        end
        return value
      end

      local function git_app(args)
        git_terminal(args)
      end

      local function current_branch()
        local branch =
          vim.fn.systemlist({ "git", "rev-parse", "--abbrev-ref", "HEAD" })[1]
        if not branch or branch == "" or branch == "HEAD" then
          return nil
        end
        return branch
      end

      local function git_root()
        local root =
          vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]
        if not root or root == "" then
          return nil
        end
        return root
      end

      local function relative_file()
        local root = git_root()
        if not root then
          notify("Fora de um repositório Git.", vim.log.levels.WARN)
          return nil
        end

        local filepath = vim.fn.expand("%:p")
        return filepath:sub(#root + 2)
      end

      vim.api.nvim_create_autocmd("BufWinEnter", {
        group = augroup,
        pattern = "*",
        callback = function()
          if vim.bo.ft ~= "fugitive" then
            return
          end

          local bufnr = vim.api.nvim_get_current_buf()

          vim.keymap.set("n", "<leader>cp", function()
            local branch = vim.fn.input("[branch] > ")
            if branch == "" then
              print(
                "Não informou o nome da branch. Nenhuma ação foi executada."
              )
              return
            end
            git_terminal({ "cherry-pick", branch })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "🍒:cherry-pick",
          })

          vim.keymap.set("n", "<leader>nb", function()
            local branch = input_required(
              "[Nova branch] > ",
              "Nome da branch não informado."
            )
            if not branch then
              return
            end

            notify("Criando branch: " .. branch)
            git_terminal({ "checkout", "-b", branch })
          end, {
            desc = "🌿 Criar nova branch",
            buffer = bufnr,
            remap = false,
          })

          vim.keymap.set("n", "<leader>nw", function()
            local path = input_required(
              "[Path da nova worktree] > ",
              "Caminho da worktree não informado."
            )
            if not path then
              return
            end

            local branch = input_required(
              "[Branch para a worktree] > ",
              "Nome da branch não informado."
            )
            if not branch then
              return
            end

            notify(
              ("Criando worktree: %s para branch: %s"):format(path, branch)
            )
            git_terminal({ "worktree", "add", path, branch })
          end, {
            desc = "🔧 Criar nova worktree",
            buffer = bufnr,
            remap = false,
          })

          -- vim.keymap.set("n", "<leader>p", function()
          --   git_terminal({ "push" })
          -- end, {
          --   buffer = bufnr,
          --   remap = false,
          --   desc = "🚀 git push",
          -- })

          vim.keymap.set("n", "<leader>P", function()
            local branch = current_branch()
            if not branch then
              return notify(
                "Branch atual não encontrada.",
                vim.log.levels.WARN
              )
            end
            git_terminal({ "push", "--set-upstream", "origin", branch })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "🚀 git push --set-upstream origin <current>",
          })
          vim.keymap.set("n", "<leader>ci", function()
            local message =
              input_required("[message] > ", "Mensagem de commit vazia.")
            if not message then
              return
            end

            git_terminal({ "commit", "-m", message })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "📝 Commit",
          })

          vim.keymap.set("n", "<leader>dry0", function()
            git_app({ "clean", "-ndfx" })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "❌ dry-run clean -dfx",
          })

          vim.keymap.set("n", "<leader>dry1", function()
            git_app({ "clean", "-ndf" })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "❌ dry-run clean -df",
          })

          vim.keymap.set("n", "<leader>ls0", function()
            git_app({ "for-each-ref", "--sort=-committerdate", "refs/heads/" })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "📂 ls-ref",
          })

          vim.keymap.set("n", "<leader>ls1", function()
            git_app({ "--no-pager", "reflog" })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "📂 ls-head",
          })

          vim.keymap.set("n", "<leader>ls2", function()
            git_app({
              "ls-files",
              "--others",
              "--ignored",
              "--exclude-standard",
            })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "📂 ls-ignored",
          })

          vim.keymap.set("n", "<leader>ls3", function()
            git_app({ "ls-files", "--others", "--exclude-standard" })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "📂 ls-untracked",
          })

          vim.keymap.set("n", "<leader>ls4", function()
            git_app({ "ls-files", "--deleted" })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "📂 ls-deleted-files",
          })

          vim.keymap.set("n", "<leader>r0", function()
            git_terminal({
              "restore",
              "--source=HEAD",
              "--staged",
              "--worktree",
              ".",
            })
          end, {
            buffer = bufnr,
            remap = false,
            desc = "📝 git restore --source=HEAD --staged --worktree .",
          })
        end,
      })
    end,

    keys = {
      {
        "<m-a>",
        "<CMD>Git add %:p<CR>",
        desc = "➕ Git add buffer",
      },
      {
        "<m-u>",
        "<CMD>Git rm --cached -f %<CR>",
        desc = "➖ Git uadd buffer",
      },
      { "<m-r>", "<CMD>Gread<CR>", desc = "📖 Git read" },
      { "<m-w>", "<CMD>Gwrite<CR>", desc = "💾 Git write" },

      { "<leader>gs", "<CMD>Git<CR>", desc = "📂 Git status" },

      {
        "<leader>gf",
        function()
          require("my.telescope").buffer_git_files()
        end,
        desc = "🔍 Git files (Telescope)",
      },

      {
        "<leader>ga",
        function()
          local file = current_file()
          if file then
            git_terminal({ "add", "--", file })
          end
        end,
        desc = "➕ Git add buffer",
      },
      {
        "<leader>gu",
        "<CMD>Git rm --cached -f %<CR>",
        desc = "➖ Git un-add buffer",
      },

      {
        "<leader>gc",
        function()
          local msg = vim.fn.input("[commit msg] > ")
          if msg == "" then
            return vim.notify("Commit vazio.", vim.log.levels.WARN)
          end

          git_terminal({ "commit", "-m", msg })
        end,
        desc = "📝 Git commit",
      },

      {
        "<leader>gC",
        "<cmd>lua require('my.telescope').git_commits()<cr>",
        desc = "🔍 Ver commits (Telescope)",
      },

      {
        "<leader>gp",
        function()
          git_terminal({ "push" })
        end,
        desc = "🚀 git push",
      },

      {
        "<leader>gww",
        function()
          require("my.git_worktree").pick_worktree()
        end,
        desc = "🔍 Worktrees (Telescope)",
      },

      {
        "<leader>gnw",
        function()
          local path = vim.fn.input("[Path da nova worktree] > ")
          if path == "" then
            return vim.notify("Caminho não informado.", vim.log.levels.WARN)
          end

          local branch = vim.fn.input("[Branch para a worktree] > ")
          if branch == "" then
            return vim.notify("Branch não informada.", vim.log.levels.WARN)
          end

          git_terminal({ "worktree", "add", path, branch })
        end,
        desc = "🔧 Criar nova worktree",
      },

      {
        "<leader>gnb",
        function()
          local name = vim.fn.input("[branch name] > ")
          if name == "" then
            return vim.notify("Nome da branch vazio.", vim.log.levels.WARN)
          end

          git_terminal({ "checkout", "-b", name })
        end,
        desc = "🌿 Criar nova branch (checkout -b)",
      },

      {
        "<leader>gb",
        "<cmd>lua require('my.telescope').git_branches()<cr>",
        desc = "🔍 Listar branches (Telescope)",
      },

      {
        "<leader>gr0",
        function()
          local file = current_file()
          if file then
            git_terminal({ "checkout", "--", file })
          end
        end,
        desc = "♻️ Restaurar arquivo atual",
      },

      {
        "<leader>gr3",
        function()
          local level = vim.fn.input("[HEAD~n] > ")

          if level == "" then
            local file = current_file()
            if file then
              git_terminal({ "checkout", "HEAD", "--", file })
            end
            return
          end

          local n = tonumber(level)
          if not n then
            return vim.notify("Nível inválido.", vim.log.levels.WARN)
          end

          local file = current_file()
          if file then
            git_terminal({ "checkout", ("HEAD~%d"):format(n), "--", file })
          end
        end,
        desc = "🔙 Restaurar arquivo de HEAD~n",
      },

      {
        "<leader>gr2",
        function()
          local filepath = vim.fn.expand("%:p")
          local git_root =
            vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]

          if not git_root or git_root == "" then
            return vim.notify("Fora do repositório.", vim.log.levels.WARN)
          end

          local relative = filepath:sub(#git_root + 2)
          local branch = vim.fn.input("[branch name] > ")

          if branch == "" then
            git_terminal({ "checkout", "--", relative })
          else
            git_terminal({ "checkout", branch, "--", relative })
            vim.notify(("Sobrescrevendo %s com %s"):format(relative, branch))
          end
        end,
        desc = "🔄 Substitui arquivo pelo de branch",
      },

      {
        "<leader>gr1",
        function()
          local branch = vim.fn.input("[branch name] > ")

          if branch == "" then
            git_terminal({ "checkout", "--", "." })
          else
            git_terminal({ "checkout", branch, "--", "." })
          end
        end,
        desc = "📂 Checkout todos arquivos (branch)",
      },

      {
        "<leader>gmcat0",
        function()
          local filepath = vim.fn.expand("%:p")
          local git_root =
            vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]

          if not git_root or git_root == "" then
            return vim.notify("Fora do repositório.", vim.log.levels.WARN)
          end

          local relative = filepath:sub(#git_root + 2)
          local branch = vim.fn.input("Branch (vazio = staged): ")
          if branch == nil then
            return
          end

          local git_ref = branch == "" and (":" .. relative)
            or (branch .. ":" .. relative)
          git_terminal({ "cat-file", "-p", git_ref })
        end,
        desc = "📋 Mostrar arquivo de branch ou staged",
      },

      {
        "<leader>gmcat1",
        function()
          local filepath = vim.fn.expand("%:p")
          local git_root =
            vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]

          if not git_root or git_root == "" then
            return vim.notify("Fora do repositório.", vim.log.levels.WARN)
          end

          local relative = filepath:sub(#git_root + 2)
          local level = vim.fn.input("[HEAD~n] > ")

          local args = { "cat-file", "-p", ":" .. relative }

          if level ~= "" then
            local n = tonumber(level)
            if not n then
              return vim.notify("Nível inválido.", vim.log.levels.WARN)
            end

            args = { "cat-file", "-p", ("HEAD~%d:%s"):format(n, relative) }
          end

          git_terminal(args)
        end,
        desc = "📋 Mostrar arquivo de HEAD~n",
      },

      -- NOTE:
      -- Estou escrevendo que no projeto fiz a DD no meu arquivo main.c. E na
      -- sequência modifiquei main.c e criei os arquivos file1.txt e
      -- file2.txt. Fiz add novamente, adicionando file1.txt, file2.txt e
      -- também main.c. Agora eu aplico git stash e os arquivos file1.txt e
      -- file2.txt, e o main.c voltou o seu valor inicial.
      --
      --[[

NOTE:
**O que mudei/adicionei:**

1. **`gx1` renomeado** de `"📦 Stash"` (ambíguo) para `"📦 Stash push (sem
   mensagem)"` — mais claro que ele difere do `gx0` só pela ausência de
   mensagem. Também troquei `{ "stash" }` por `{ "stash", "push" }` —
   equivalentes na prática, mas explícito é mais legível e evita ambiguidade
   com subcomandos futuros.

2. **`gx2` (pop)** — agora pede o índice do stash (`stash@{N}`), com default
   `0` (o mais recente) se você só apertar Enter. Antes só fazia pop do topo
   sempre, sem opção de escolher.

3. **`gx4` (novo) — Stash show**: mostra o diff completo (`-p`) de um stash
   específico, sem aplicá-lo. Útil pra conferir o que tem dentro antes de
   decidir pop/apply/drop.

4. **`gx5` (novo) — Stash apply**: igual ao pop, mas não remove o stash da
   pilha depois de aplicar (você mantém o stash salvo, só aplica as mudanças).

5. **`gx6` (novo) — Stash drop**: remove um stash específico da pilha sem
   aplicar. Adicionei confirmação (`y/N`) porque é destrutivo e irreversível.

6. **`gx7` (novo) — Stash clear**: apaga **todos** os stashes de uma vez.
   Também com confirmação, por ser bem mais destrutivo ainda.

Ficou `gx0`-`gx7` (8 comandos); `gx8`/`gx9` livres se quiser adicionar algo
depois (ex: `stash branch` para criar uma branch a partir de um stash — me
        avisa se quiser que eu inclua isso também).
]]
      {
        "<leader>gx0",
        function()
          local msg = vim.fn.input("[stash msg] > ")
          if msg == "" then
            return vim.notify("Stash vazio.", vim.log.levels.WARN)
          end
          git_terminal({ "stash", "push", "-m", msg })
        end,
        desc = "📦 Stash save (com mensagem)",
      },
      {
        "<leader>gx1",
        function()
          git_terminal({ "stash", "push" })
        end,
        desc = "📦 Stash push (sem mensagem)",
      },
      {
        "<leader>gx2",
        function()
          local idx = vim.fn.input("[stash index] > ", "0")
          git_terminal({ "stash", "pop", ("stash@{%s}"):format(idx) })
        end,
        desc = "📦 Stash pop",
      },
      {
        "<leader>gx3",
        function()
          git_terminal({ "stash", "list" })
        end,
        desc = "📦 Stash list",
      },
      {
        "<leader>gx4",
        function()
          local idx = vim.fn.input("[stash index] > ", "0")
          git_terminal({ "stash", "show", "-p", ("stash@{%s}"):format(idx) })
        end,
        desc = "📦 Stash show (diff)",
      },
      {
        "<leader>gx5",
        function()
          local idx = vim.fn.input("[stash index] > ", "0")
          git_terminal({ "stash", "apply", ("stash@{%s}"):format(idx) })
        end,
        desc = "📦 Stash apply",
      },
      {
        "<leader>gx6",
        function()
          local idx = vim.fn.input("[stash index] > ", "0")
          local confirm = vim.fn.input(
            ("Confirma drop de stash@{%s}? [y/N] > "):format(idx)
          )
          if confirm:lower() ~= "y" then
            return vim.notify("Cancelado.", vim.log.levels.INFO)
          end
          git_terminal({ "stash", "drop", ("stash@{%s}"):format(idx) })
        end,
        desc = "📦 Stash drop",
      },
      {
        "<leader>gx7",
        function()
          local confirm =
            vim.fn.input("Confirma limpar TODOS os stashes? [y/N] > ")
          if confirm:lower() ~= "y" then
            return vim.notify("Cancelado.", vim.log.levels.INFO)
          end
          git_terminal({ "stash", "clear" })
        end,
        desc = "📦 Stash clear (apaga tudo)",
      },

      {
        "<leader>gd0",
        function()
          local file = vim.fn.expand("%")
          local level = vim.fn.input("[HEAD~n] > ")

          local args = { "diff", "--cached", file }

          if level ~= "" then
            local n = tonumber(level)
            if not n then
              return vim.notify("Nível inválido.", vim.log.levels.WARN)
            end

            if n == 0 then
              args = { "diff", "--cached", "HEAD", file }
            elseif n == 1 then
              args = { "diff", "--cached", "HEAD~", file }
            else
              args = { "diff", "--cached", ("HEAD~%d"):format(n), file }
            end
          end

          local Job = require("plenary.job")
          local float =
            require("plenary.window.float").percentage_range_window(0.9, 0.8)
          local count = 0

          for _, key in ipairs({ "q", "<Esc>", "<CR>" }) do
            vim.keymap.set("n", key, "<CMD>close!<CR>", {
              buffer = float.bufnr,
              noremap = true,
              silent = true,
            })
          end

          Job:new({
            command = "git",
            args = args,

            on_stdout = vim.schedule_wrap(function(_, data)
              if data and data ~= "" then
                vim.api.nvim_buf_set_lines(
                  float.bufnr,
                  count,
                  count,
                  false,
                  { data }
                )
                count = count + 1
              end
            end),

            on_stderr = vim.schedule_wrap(function(_, data)
              if data and data ~= "" then
                vim.notify(data, vim.log.levels.ERROR)
              end
            end),

            on_exit = vim.schedule_wrap(function(self, code)
              if code ~= 0 then
                local result = vim.deepcopy(self:result())
                vim.list_extend(result, self:stderr_result())
                vim.fn.setqflist(result, "r")
              end

              vim.bo[float.bufnr].readonly = true
              vim.bo[float.bufnr].buftype = "nofile"
              vim.bo[float.bufnr].modifiable = false
              vim.bo[float.bufnr].modified = false
              vim.opt_local.wrap = false
            end),
          }):start()
        end,
        desc = "🔍 Diff staged vs HEAD~n",
      },

      {
        "<leader>gm0",
        function()
          local branch = vim.fn.input("[branch] > ")
          if branch == "" then
            return vim.notify("Branch não informada.", vim.log.levels.WARN)
          end

          local msg = vim.fn.input("[commit msg] > ")
          if msg == "" then
            msg = "join ..."
          end

          local merge = table.concat(
            vim.tbl_map(vim.fn.shellescape, {
              "git",
              "merge",
              "--no-ff",
              branch,
              "--no-commit",
            }),
            " "
          )
          local commit = table.concat(
            vim.tbl_map(vim.fn.shellescape, {
              "git",
              "commit",
              "-m",
              msg,
            }),
            " "
          )

          terminal_command({
            vim.o.shell,
            vim.o.shellcmdflag,
            merge .. " && " .. commit,
          })
        end,
        desc = "🤝 Merge no-ff com commit",
      },

      {
        "<leader>gh0",
        function()
          local level = vim.fn.input("[HEAD level] > ")
          if level == "" then
            return vim.notify("HEAD vazio.", vim.log.levels.WARN)
          end

          local n = tonumber(level)
          if not n then
            return vim.notify("Nível inválido.", vim.log.levels.WARN)
          end

          local relative = relative_file()
          if relative then
            git_terminal({ "show", ("HEAD~%d:%s"):format(n, relative) })
          end
        end,
        desc = "🕹️ Gedit HEAD~<n>:% (arquivo antigo)",
      },

      {
        "<leader>gi",
        function()
          local dir = vim.fn.input("[dir name] > ")
          if dir == "" then
            return vim.notify("Diretório vazio.", vim.log.levels.WARN)
          end

          git_terminal({ "init", dir })
        end,
        desc = "🆕 Git init em pasta",
      },

      {
        "<leader>gdry0",
        function()
          git_terminal({ "clean", "-ndfx" })
        end,
        desc = "⚠️⚠️ dry-run clean -ndfx",
      },

      {
        "<leader>gdry1",
        function()
          git_terminal({ "clean", "-ndf" })
        end,
        desc = "⚠️ dry-run clean -ndf",
      },
      {
        "<leader>gdry2",
        function()
          git_terminal({ "clean", "-dfx" })
        end,
        desc = "❌ dry-run clean -dfx",
      },

      {
        "<leader>gdry3",
        function()
          git_terminal({ "clean", "-df" })
        end,
        desc = "❌ dry-run clean -df",
      },

      {
        "<leader>gls",
        function()
          git_terminal({ "ls-files", "--others", "--exclude-standard" })
        end,
        desc = "📂 Arquivos untracked",
      },

      {
        "<leader>gr4",
        function()
          local reflog = { "git", "reflog", "--pretty=%h %gs" }
          require("telescope").extensions.advanced_git_search.checkout_reflog(
            reflog
          )
        end,
        desc = "🔍 Reflog (Telescope)",
      },
    },
  },
}
