require('lazyload').on_vim_enter(function()
  vim.pack.add({
    { src = "https://github.com/nvim-mini/mini.pairs", version = vim.version.range('*') },
  })

  require('mini.pairs').setup({})
end)
