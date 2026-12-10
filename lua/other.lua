vim.pack.add({
  "https://github.com/romainl/vim-cool",
  "https://github.com/nmac427/guess-indent.nvim",
  "https://github.com/vladdoster/remember.nvim",
  "https://github.com/folke/which-key.nvim",
})

require("guess-indent").setup({})
require("remember").setup({})

vim.o.timeout = true
vim.o.timeoutlen = 300
require("which-key").setup({
  layout = { width = { max = 40 } },
})
