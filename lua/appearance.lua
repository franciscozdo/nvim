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

-- MRU buffer list
local visit_seq = 0
local last_visit = {}

vim.api.nvim_create_autocmd("BufEnter", {
  callback = function(ev)
    if vim.bo[ev.buf].buflisted then
      visit_seq = visit_seq + 1
      last_visit[ev.buf] = visit_seq
    end
  end,
})

local function buffer_count()
  return "Bufs: " .. #vim.fn.getbufinfo({ buflisted = 1 })
end

local function top3_recent_buffers()
  local cur = vim.api.nvim_get_current_buf()
  local others = vim.tbl_filter(function(b)
    return b.bufnr ~= cur
  end, vim.fn.getbufinfo({ buflisted = 1 }))

  table.sort(others, function(a, b)
    local va, vb = last_visit[a.bufnr] or 0, last_visit[b.bufnr] or 0
    if va ~= vb then
      return va > vb
    end
    return a.lastused > b.lastused
  end)

  local names = {}
  for i = 1, math.min(3, #others) do
    local b = others[i]
    local name = b.name ~= "" and vim.fn.fnamemodify(b.name, ":t") or "[No Name]"
    if b.changed == 1 then
      name = name .. " [+]"
    end
    table.insert(names, name)
  end

  return table.concat(names, "  |  ")
end


-- Hide tabline when there is only 1 buffer.
local tabline_shown

vim.api.nvim_create_autocmd({ "VimEnter", "BufAdd", "BufEnter", "BufDelete", "BufWipeout" }, {
  callback = function()
    -- vim.schedule ensures BufDelete/BufWipeout finish before we count buffers
    vim.schedule(function()
      local show = #vim.fn.getbufinfo({ buflisted = 1 }) > 1
      if show ~= tabline_shown then
        tabline_shown = show
        require("lualine").hide({ place = { "tabline" }, unhide = show })
      end
    end)
  end,
})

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
  tabline = {
    lualine_y = { buffer_count, top3_recent_buffers },
  },
  winbar = {},
  inactive_winbar = {},
  extensions = {},
})
