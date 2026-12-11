return {

  {
    "akinsho/nvim-bufferline.lua",
    event = "BufReadPre",
    config = function()
      require("my.bufferline").setup()
    end,
  },
}
