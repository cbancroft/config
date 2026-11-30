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
--
-- vim.keymap.set("n", "<M-j>", "<cmd>cnext<CR>")
-- vim.keymap.set("n", "<M-k>", "<cmd>cprev<CR>")

-- Drop the 's' keymap as I don't use it and it messes with some of the mini
-- and snacks commands
-- vim.keymap.set("n", 's', '<nop>')
-- require('config.lazy')

local augroup = vim.api.nvim_create_augroup("MyConfig", { clear = true })
-- Highlight when yanking text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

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

local job_id = 0

vim.keymap.set("n", "<leader>example", function()
  vim.fn.chansend(job_id, { "ls -al\r\n" })
end)

vim.keymap.set("n", "<leader>XXst", function()
  vim.cmd.vnew()
  vim.cmd.term()
  vim.cmd.wincmd("J")
  vim.api.nvim_win_set_height(0, 5)

  job_id = vim.bo.channel
end)

vim.keymap.set("n", "-", "<cmd>Oil<CR>")

-- Testing msvclsp
-- require("lazyload").on_vim_enter(function()
--   -- vim.opt.rtp:prepend("C:/Users/waaariko/Personal/msvclsp/nvim")
  -- vim.cmd("runtime plugin/msvclsp.lua")
  -- require("msvclsp").setup({})
-- end)
