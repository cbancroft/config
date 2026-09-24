require('lazyload').on_vim_enter(function ()
  vim.pack.add({
    { src = 'https://github.com/folke/sidekick.nvim', version = vim.version.range('*') },
  })

  require('sidekick').setup {
    cli = {
      win = {
        split = {
          width = 120,
        },
      },

      ---@type table<string, sidekick.cli.Config|{}>
      tools = {
        claude = {
          cmd = {
            "claude",
            "--allowedTools=Bash(*)",
            "--allowedTools=RunBash(*)",
            "--allowedTools=Read(D:/Code/**)",
          },
      },
    },
  },
}

-- Keymaps
local map = vim.keymap.set

map({'n', 't', 'i', 'x'}, '<c-.>', function ()
  require('sidekick.cli').toggle()
end, {desc = 'Sidekick Toggle'} )

map({'n'}, '<leader>aa', function ()
  require('sidekick.cli').toggle()
end, {desc = 'Sidekick Toggle CLI'} )

map({'n'}, '<leader>as', function ()
  require('sidekick.cli').select()
end, {desc = 'Sidekick Select CLI'} )

map({'n'}, '<leader>ad', function ()
  require('sidekick.cli').close()
end, {desc = 'Detach a CLI Session'} )

map({'n', 'x'}, '<leader>at', function ()
  require('sidekick.cli').send({ msg = '{this}' })
end, {desc = 'Send This'} )

map({'n'}, '<leader>af', function ()
  require('sidekick.cli').send({ msg = '{file}' })
end, {desc = 'Send File'} )

map({'x'}, '<leader>av', function ()
  require('sidekick.cli').send({ msg = '{selection}' })
end, {desc = 'Send Visual Selection'} )

map({'n', 'x'}, '<leader>ap', function ()
  require('sidekick.cli').prompt()
end, {desc = 'Sidekick Select Prompt'} )

map({'n'}, '<leader>ac', function ()
  require('sidekick.cli').toggle({ name = 'claude', focus = true})
end, {desc = 'Sidekick Toggle Claude'} )

end)
