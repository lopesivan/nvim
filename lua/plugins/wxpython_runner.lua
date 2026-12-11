-- print("SPEC wxpython_runner.lua carregado")
-- wxpython_runner.lua
return {
  {
    name = "local-wxpython-runner",
    dir = string.format("%s/my/wxpython-runner", vim.fn.stdpath("config")),
    dev = true, -- Avisa ao Lazy para usar a pasta local sem checar commits remotos
    ft = "python",
    cmd = {
      "RunWxPython",
      "RunWxPythonFile",
    },
    keys = {
      {
        "<leader>rw",
        function()
          require("wxpython_runner").run_current_file()
        end,
        desc = "Executa script Python com wxPython",
        ft = "python", -- 🔴 isso resolve
      },
    },
    config = function()
      require("wxpython_runner").setup({
        pyenv_version = "NEOVIM",
        python_site_packages = "python3.10/site-packages/wx",
        notify = true,
      })
    end,
  },
}
