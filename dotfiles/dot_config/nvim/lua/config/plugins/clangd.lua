return {
  'p00f/clangd_extensions.nvim',
  config = function()
    require('clangd_extensions').setup {
      inlay_hints = {
        inline = false,
      },
    }
  end,
}
