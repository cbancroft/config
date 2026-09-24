local function map_multiple(mode, keys, command, opts)
  for _, key in ipairs(keys) do
    vim.keymap.set(mode, key, command, opts)
  end
end


-- Better movement with wrapped text
vim.keymap.set("n", "j", function() return vim.v.count == 0 and "gj" or "j" end, { expr = true, silent = true, desc = "Down (wrap-aware)" })
vim.keymap.set("n", "k", function() return vim.v.count == 0 and "gk" or "k" end, { expr = true, silent = true, desc = "Up (wrap-aware)" })

vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })

-- Buffer navigation
vim.keymap.set("n", "<leader>bn", ":bnext<CR>", { desc = "Next Buffer" })
vim.keymap.set("n", "<leader>bp", ":bprev<CR>", { desc = "Prev Buffer" })

-- Window control
vim.keymap.set("n", "<leader>wsv", ":vsplit<CR>", { desc = "Split window vertically" })
vim.keymap.set("n", "<leader>wsh", ":split<CR>", { desc = "Split window horizontally" })

vim.keymap.set("v", "<", "<gv", { desc = "Indent left and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines and keep cursor position" })

-- Copy file path
vim.keymap.set("n", "<leader>up", function() local path = vim.fn.expand("%:p") vim.fn.setreg("+", path) end, { desc = "Copy current path" })

vim.keymap.set("n", "<leader>dt", function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end, { desc = "Toggle diagnostics" })

-- Buffers
vim.keymap.set('n', '<leader>`', '<C-^>', { desc = 'Alternate Buffers' })
vim.keymap.set('n', '<leader>bN', '<cmd>enew<cr>', { desc = 'New Buffer' })
map_multiple('n', { '<S-l>', '<leader>bn', ']b' }, '<cmd>bnext<cr>', {desc = 'Next buffer'} )
map_multiple('n', { '<S-h>', '<leader>bp', '[b' }, '<cmd>bprev<cr>', {desc = 'Prev buffer'} )
vim.keymap.set('n', '<leader>bq', '<cmd>bd %<cr>', { desc = 'Delete buffer' })
vim.keymap.set('n', '<leader>bo', function()
  local visible = {}
  for _, win in pairs(vim.api.nvim_list_wins()) do
    visible[vim.api.nvim_win_get_buf(win)] = true
  end
  for _, buf in pairs(vim.api.nvim_list_bufs()) do
    if not visible[buf] then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
end, {desc = 'Close all other buffers'})
vim.keymap.set('n', '<leader>by', function()
  local path = vim.fn.fnamemodify(vim.fn.expand('%'), ':.')
  vim.fn.setreg('+', path)
  vim.notify('Copied to clipboard: ' .. path, vim.log.levels.INFO)
end, { desc = 'Yank buffer filepath (relative)' })

vim.keymap.set('n', '<leader>bY', function()
  local path = vim.fn.expand('%:p')
  vim.fn.setreg('+', path)
  vim.notify('Copied to clipboard: ' .. path, vim.log.levels.INFO)
end, { desc = 'Yank buffer filepath (absolute)' })

-- Lists
local qf = require('quickfix')
qf.setup()
vim.keymap.set('n', '<leader>xq', '<cmd>copen<cr>', { desc = 'Quickfix List' })
vim.keymap.set('n', '<leader>xQ', '<cmd>cclose<cr>', { desc = 'Close Quickfix List' })
vim.keymap.set('n', '<leader>xl', '<cmd>lopen<cr>', { desc = 'Location List' })
vim.keymap.set('n', '<leader>xL', '<cmd>lclose<cr>', { desc = 'Close Location List' })
vim.keymap.set('n', '<leader>xc', function() vim.fn.setloclist(0, {}) end, {desc = 'Clear location list'})
vim.keymap.set('n', '<leader>xC', function() vim.fn.setqflist({}) end, {desc = 'Clear quickfix list'})
vim.keymap.set('n', '<leader>xx', function() qf.toggle_loclist() end, { desc = 'Toggle buffer diagnostics (loclist)', silent = true})
vim.keymap.set('n', '<leader>xX', function() qf.toggle_qflist() end, { desc = 'Toggle workspace diagnostics (quickfix)', silent = true})
vim.keymap.set('n', '[q', function() pcall(vim.cmd.cprev) end, { desc = 'Previous quickfix'})
vim.keymap.set('n', ']q', function() pcall(vim.cmd.cnext) end, { desc = 'Next quickfix'})
vim.keymap.set('n', '[l', function() pcall(vim.cmd.lprev) end, { desc = 'Previous location'})
vim.keymap.set('n', ']l', function() pcall(vim.cmd.lnext) end, { desc = 'Next location'})

-- Diagnostics
vim.keymap.set('n', '<leader>cd', vim.diagnostic.open_float, { desc = 'Line Diagnostics' })
vim.keymap.set('n', ']e', function()
  vim.diagnostic.jump({count = 1, severity = vim.diagnostic.severity.ERROR})
end, {desc = 'Next Error', silent = true})
vim.keymap.set('n', '[e', function()
  vim.diagnostic.jump({count = -1, severity = vim.diagnostic.severity.ERROR})
end, {desc = 'Prev Error', silent = true})
vim.keymap.set('n', ']w', function()
  vim.diagnostic.jump({count = 1, severity = vim.diagnostic.severity.WARN})
end, {desc = 'Next Warning', silent = true})
vim.keymap.set('n', '[w', function()
  vim.diagnostic.jump({count = -1, severity = vim.diagnostic.severity.WARN})
end, {desc = 'Prev Warning', silent = true})


vim.keymap.set( 'n', "<leader>uR", '<cmd>restart<cr>', {desc = 'Restart NVim'})
