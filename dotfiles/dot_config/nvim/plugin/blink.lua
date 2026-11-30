-- Top-level so blink.cmp is on the rtp before any on_vim_enter runs.
-- Other plugins like lsp.lua require it to be on the rtp
vim.pack.add {
  { src = 'https://github.com/Saghen/blink.cmp', version = vim.version.range('1.*') },
  { src = 'https://github.com/rafamadriz/friendly-snippets' },
}

require('lazyload').on_vim_enter(function()
  local default_sources = {'lsp', 'path', 'snippets', 'buffer', 'lazydev' }

  local providers = {
    snippets = {
      opts = {
        friendly_snippets = true,
      },
    },
    lazydev = {
      name = 'LazyDev',
      module = 'lazydev.integrations.blink',
      score_offset = 100,
    },
  }

  if Config.use_treesitter_parser then
  end

  require('blink.cmp').setup {
    keymap = {
      ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
      ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
    },
    cmdline = { 
      enabled = true,
      completion = {
        menu = { auto_show = true },
        ghost_text = { enabled = true },
        list = {
          selection = {
            preselect = false,
            auto_insert = true,
          },
        },
      },
      keymap = {
        ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
      },
    },
    completion = {
      trigger = {
        prefetch_on_insert = false,
        show_on_keyword = true,
      },
      list = {
        selection = {
          preselect = false,
          auto_insert = false,
        },
      },
      documentation = {auto_show = true },
      accept = {
        auto_brackets = {
          enabled = true,
        }
      },
      menu = {
        draw = {
          treesitter = { 'lsp' },
        },
      },
    },
    signature = { enabled = true },
    appearance = {
      kind_icons = require('icons').kinds,
    },
    sources = {
      default = default_sources,
      providers = providers
    },
  }
end)
