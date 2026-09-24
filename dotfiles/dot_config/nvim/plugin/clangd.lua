require('lazyload').on_vim_enter(function() 
  vim.pack.add( {
    { src = 'https://github.com/p00f/clangd_extensions.nvim', version = 'main' },
  })

  require('clangd_extensions').setup {
    inlay_hints = {
      inline = false,
    }
  }

end)
