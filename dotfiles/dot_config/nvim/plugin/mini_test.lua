require('lazyload').on_vim_enter(function ()
  vim.pack.add({ 'https://github.com/nvim-mini/mini.test' })

  require('mini.test').setup {}
end)


