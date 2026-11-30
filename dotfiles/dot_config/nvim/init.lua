-- Much borrowed from the awesome lazy loaded vim.pack implementation by Fredrik Averpil
-- https://fredrikaverpil.github.io/blog/2026/04/15/from-lazy.nvim-to-vim.pack/

local nvim_start_time = vim.uv.hrtime()

-- Enable experimental Lua module loader
vim.loader.enable()

-- Container for config state data
_G.Config = {
  nvim_start_time = nvim_start_time,

  -- treesitter
  use_treesitter_parser = true,
  use_nvim_treesitter = true,

  treesitter = {
    custom_parsers = {
      sleep = {
        filetype = "sleep",
        install_info = {
          url = "https://github.com/Henkru/tree-sitter-sleep",
          branch = "main",
          generate = false,
          queries = "queries"
        }
      }
    }
  },

  -- diffing
  use_codediff = true,

  -- lsp

  -- other
  use_sln2cc = true
}

vim.env.DOTFILES = vim.env.DOTFILES or vim.fs.normalize("~/.dotfiles")

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require('options')
require('keymap')

require("vim._core.ui2").enable()

-- vim.keymap.set("n", "<leader><leader>x", "<cmd>source %<CR>")
-- vim.keymap.set("n", "<leader>x", ":.lua<CR>")
-- vim.keymap.set("v", "<leader>x", ":lua<CR>")


local augroup = vim.api.nvim_create_augroup("MyConfig", { clear = true })
-- Highlight when yanking text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
-- Restore cursor pos on load
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  desc = "Restore last cursor position",
  callback = function()
    if vim.o.diff then -- just not in diff mode
      return
    end

    local last_pos = vim.api.nvim_buf_get_mark(0, '"') -- {line, col}
    local last_line = vim.api.nvim_buf_line_count(0)

    local row = last_pos[1]
    if row < 1 or row > last_line then
      return
    end

    pcall(vim.api.nvim_win_set_cursor, 0, last_pos)
  end,
})

vim.api.nvim_create_autocmd('TermOpen', {
  group = vim.api.nvim_create_augroup('custom-term-open', { clear = true }),
  callback = function()
    vim.opt.number = false
    vim.opt.relativenumber = false
  end,
})

vim.keymap.set("n", "-", "<cmd>Oil<CR>")

-- Testing msvclsp
-- require("lazyload").on_vim_enter(function()
--   -- vim.opt.rtp:prepend("C:/Users/waaariko/Personal/msvclsp/nvim")
  -- vim.cmd("runtime plugin/msvclsp.lua")
  -- require("msvclsp").setup({})
-- end)
