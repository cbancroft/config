require('lazyload').on_vim_enter(function()
  vim.pack.add({
    { src = "https://github.com/nvim-mini/mini.ai", version = vim.version.range('*') },
  })

  require('mini.ai').setup({n_lines = 500})
end)
