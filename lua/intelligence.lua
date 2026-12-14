-- Telecope: hook to build fzf.
-- Must be before 'nvim-telescope/telescope-fzf-native.nvim' install.
vim.api.nvim_create_autocmd("PackChanged", {
  desc = "Build telescope-fzf-native on install/update",
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if name == "telescope-fzf-native.nvim" and (kind == "install" or kind == "update") then
      local res = vim.system({ "make" }, { cwd = ev.data.path }):wait()
      if res.code ~= 0 then
        vim.notify("Failed to build telescope-fzf-native:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
      end
    end
  end,
})

vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  {
    src = "https://github.com/saghen/blink.cmp",
    -- v2 of blink is under development so choose v1
    version = vim.version.range("1.*"),
  },
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/nvim-telescope/telescope-fzf-native.nvim",
})

require("blink.cmp").setup({
  keymap = {
    preset = "none",
    ["<C-k>"] = { "select_prev", "fallback_to_mappings" },
    ["<C-j>"] = { "select_next", "fallback_to_mappings" },
    ["<C-l>"] = { "select_and_accept", "fallback" },
    ["<C-p>"] = { "scroll_documentation_up", "fallback" },
    ["<C-n>"] = { "scroll_documentation_down", "fallback" },
    ["<C-h>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-e>"] = { "hide", "fallback" },
    ["<Tab>"] = { "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "snippet_backward", "fallback" },
  },
  appearance = {
    nerd_font_variant = "mono",
  },
  completion = {
    documentation = {
      auto_show = false,
      window = { border = "single" },
    },
    menu = {
      draw = {
        columns = { { "kind_icon" }, { "label" } },
      },
    },
    ghost_text = {
      enabled = true,
      show_without_selection = true,
    },
  },
  signature = {
    enabled = true,
    window = {
      border = "single",
      show_documentation = false,
    },
  },
  sources = {
    default = { "lsp", "buffer", "snippets", "path" },
    providers = {
      buffer = {
        min_keyword_length = 4,
        max_items = 6,
      },
    },
  },
})

vim.lsp.enable("rust_analyzer")
vim.lsp.enable("clangd")
vim.lsp.enable("zls")
vim.lsp.enable("pylsp")
vim.lsp.enable("gopls")

vim.diagnostic.config({ virtual_text = true })

local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview

---@diagnostic disable-next-line: duplicate-set-field
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  opts = opts or {}
  opts.border = "bold"
  opts.max_width = 90
  opts.max_height = 16
  return orig_util_open_floating_preview(contents, syntax, opts, ...)
end

vim.keymap.set("n", "gw", vim.diagnostic.open_float, { desc = "vim.diagnostic.buf.open_float" })
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "vim.lsp.buf.definition()" })

local function toggle_inlay_hints()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end
vim.keymap.set("n", "<leader>i", toggle_inlay_hints, { desc = "Toggle LSP inlay hints" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client then
      -- Disable colors from LSP. Treesitter is enough.
      client.server_capabilities.semanticTokensProvider = nil
    end

    local map = function(lhs, fn, desc)
      vim.keymap.set("n", lhs, fn, { buffer = ev.buf, desc = desc })
    end

    -- Use telescope builtins instead of default nvim bindings
    local builtin = require('telescope.builtin')
    map("gd",  builtin.lsp_definitions,      "LSP definitions (Telescope)")
    map("gri", builtin.lsp_implementations,  "LSP implementations (Telescope)")
    map("grt", builtin.lsp_type_definitions, "LSP type definitions (Telescope)")
    map("grr", builtin.lsp_references,       "LSP references (Telescope)")

  end,
})

local telescope = require("telescope")
telescope.setup({
  extensions = {
    fzf = {
      fuzzy = true,
      override_generic_sorter = true,
      override_file_sorter = true,
      case_mode = "smart_case",
    },
  },
})
pcall(telescope.load_extension, "fzf")

-- Telescope: keymaps
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })

vim.keymap.set("n", "<leader>fb", function()
      local actions = require("telescope.actions")
      builtin.buffers({
        sort_mru = true, -- most recently used first
        -- ignore_current_buffer = true,
        attach_mappings = function(_, map)
          map("i", "<C-d>", actions.delete_buffer)
          map("n", "dd", actions.delete_buffer)
          -- keep default mappings (<CR>, <C-v>, <C-x>, <C-t>)
          return true
        end,
      })
    end, { desc = "Telescope buffers" })

-- Telescope: open when no file is being opened (i.e. on `nvim` or `nvim <dir>` command)
local startup_group = vim.api.nvim_create_augroup("TelescopeStartup", { clear = true })
local reading_stdin = false

vim.api.nvim_create_autocmd("StdinReadPre", {
  group = startup_group,
  callback = function()
    reading_stdin = true
  end,
})

local function open_project_files(dir)
  local builtin = require("telescope.builtin")
  local git = vim.system({ "git", "-C", dir, "rev-parse", "--is-inside-work-tree" }):wait()
  if git.code == 0 then
    -- Search only git files if in git repo.
    builtin.git_files({ cwd = dir, show_untracked = true })
  else
    builtin.find_files({ cwd = dir })
  end
end

vim.api.nvim_create_autocmd("VimEnter", {
  group = startup_group,
  once = true,
  callback = function()
    if reading_stdin or #vim.api.nvim_list_uis() == 0 then
      return
    end

    local argc = vim.fn.argc()
    local target_dir

    if argc == 0 then
      -- Skip if a session or `-c` command already opened a named file
      if vim.api.nvim_buf_get_name(0) ~= "" then
        return
      end
      target_dir = vim.fn.getcwd()
    elseif argc == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
      target_dir = vim.fn.fnamemodify(vim.fn.argv(0), ":p")
      vim.cmd.cd(target_dir)
    else
      return
    end

    vim.schedule(function()
      open_project_files(target_dir)
    end)
  end,
})
