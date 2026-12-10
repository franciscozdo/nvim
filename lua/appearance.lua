vim.pack.add({
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://git.sr.ht/~p00f/alabaster.nvim",
})

-- Basic
vim.o.number = true
vim.o.cursorline = true
vim.o.showcmd = false
vim.o.colorcolumn = '100'
vim.o.list = true
vim.opt.listchars = {
  tab = '▸ ',
  trail = '·',
}

-- Line breaking
vim.o.wrap = true
vim.o.linebreak = true
vim.o.showbreak = 'ͱ'

-- Colorscheme
vim.cmd.colorscheme("alabaster")

-- lualine config
vim.o.showmode = false

require("lualine").setup({
  options = {
    icons_enabled = false,
    theme = "nord",
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    disabled_filetypes = {
      statusline = {},
      winbar = {},
    },
    ignore_focus = {},
    always_divide_middle = true,
    globalstatus = false,
    refresh = {
      statusline = 1000,
      tabline = 1000,
      winbar = 1000,
    },
  },
  sections = {
    lualine_a = { "mode", "selectioncount" },
    lualine_b = {
      {
        "filename",
        path = 1,
        shorting_target = 50,
        symbols = {
          modified = "+",
          readonly = "[ro]",
          unnamed = "[no name]",
          newfile = "[new]",
        },
      },
    },
    lualine_c = { "diagnostics" },
    lualine_x = {
      "encoding",
      "filetype",
      { "lsp_status", color = { fg = "lightblue" } },
      tabs,
      { spell, color = { fg = "lightgreen" } },
    },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = { "filename" },
    lualine_c = {},
    lualine_x = { "progress" },
    lualine_y = {},
    lualine_z = { "location" },
  },
  tabline = {},
  winbar = {},
  inactive_winbar = {},
  extensions = {},
})

-- lualine helpers
local function tabs()
  local expand = (vim.o.expandtab and "+" or "")
  return string.format("ts=%d%s", vim.o.tabstop, expand)
end

local function spell()
  if vim.o.spell then
    return "󰓆 "
  else
    return ""
  end
end
