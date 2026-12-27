---@module 'blink.cmp'
---@type blink.cmp.Config
local opts = {
  keymap = {
    preset = 'none',

    ["<CR>"] = { 'accept', 'fallback' },

    ["<Tab>"] = { 'accept', 'fallback' },
    ["<S-Tab>"] = { 'select_prev', 'fallback' },

    ["<C-p>"] = { 'snippet_backward', 'fallback_to_mappings' },
    ["<C-n>"] = { 'snippet_forward', 'fallback_to_mappings' },

    ["<Left>"] = { 'snippet_backward', 'fallback' },
    ["<Right>"] = { 'snippet_forward', 'fallback' },

    ["<Up>"] = { 'select_prev', 'fallback' },
    ["<Down>"] = { 'select_next', 'fallback' },

    ["<C-k>"] = { 'select_prev', 'fallback_to_mappings' },
    ["<C-j>"] = { 'select_next', 'fallback_to_mappings' },

    ["<C-y>"] = { 'accept', 'fallback' },
    ["<C-e>"] = { 'hide', 'fallback_to_mappings' },

    ["<C-d>"] = { 'show_documentation', 'hide_documentation', 'fallback' },

    ["<C-b>"] = { 'scroll_documentation_up', 'fallback' },
    ["<C-f>"] = { 'scroll_documentation_down', 'fallback' },
  },

  completion = {
    list = { selection = { auto_insert = false } },
    documentation = { auto_show = true, auto_show_delay_ms = 1000 },
    menu = {
      draw = {
        columns = { { 'kind_icon' }, { 'label', gap = 1 } },
        components = {
          label = {
            text = function(ctx)
              return require('colorful-menu').blink_components_text(ctx)
            end,
            highlight = function(ctx)
              return require('colorful-menu').blink_components_highlight(ctx)
            end,
          },
        },
      },
    },
  },

  sources = { default = { 'lsp', 'path', 'snippets' } },
  fuzzy = { sorts = { 'exact', 'score', 'sort_text' } },
  signature = { enabled = true },

  cmdline = {
    keymap = {
      preset = 'inherit',
      ["<Tab>"] = { 'show_and_insert_or_accept_single', 'select_next' },
      ["<S-Tab>"] = { 'show_and_insert_or_accept_single', 'select_prev' },
    },
  },
}

---@type LazySpec
return { 'saghen/blink.cmp', version = '1.*', lazy = false, opts = opts }
