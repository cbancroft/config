require('lazyload').on_vim_enter(function ()
  vim.pack.add {
    { src = 'https://github.com/mrcjkb/rustaceanvim', version = vim.version.range('^9') },
  }

  vim.keymap.set('n', '<leader>lrd', '<cmd>RustLsp debuggables<cr>', {desc = 'Rust Debuggables'})
  vim.keymap.set('n', '<leader>lrr', '<cmd>RustLsp run<cr>', {desc = 'Rust Run'})
  vim.keymap.set('n', '<leader>lrt', '<cmd>RustLsp testables<cr>', { desc = "Rust Test"})
  vim.keymap.set('n', '<leader>lrc', '<cmd>RustLsp openCargo<cr>', { desc = "Rust Open Cargo"})
end)
