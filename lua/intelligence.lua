vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  {
    src = "https://github.com/saghen/blink.cmp",
    -- v2 of blink is under development so choose v1
    version = vim.version.range("1.*"),
  },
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

-- Disable colors from LSP. Treesitter is enough.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client then
      client.server_capabilities.semanticTokensProvider = nil
    end
  end,
})
