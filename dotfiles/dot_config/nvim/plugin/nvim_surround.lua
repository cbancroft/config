require('lazyload').on_vim_enter(function()
  vim.pack.add({
    { src = "https://github.com/kylechui/nvim-surround", version = vim.version.range('*') },
  })

  -- Default keymaps:
  --   ys{motion}{char}  surround motion         ysiw"  ->  word  ->  "word"
  --   yss{char}         surround line
  --   yS{motion}{char}  surround, char on its own line
  --   ds{char}          delete surround         ds"    ->  "word" ->  word
  --   cs{old}{new}      change surround         cs"'   ->  "word" ->  'word'
  --   cS{old}{new}      change, contents on own line
  --   S{char}           (visual) surround selection
  --   <C-g>s{char}      (insert) surround cursor
  require('nvim-surround').setup({
    -- Flash the surrounded region briefly so it's obvious what changed
    highlight = { duration = 200 },
    move_cursor = 'begin',
  })
end)
