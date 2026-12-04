local set = vim.opt
local gset = vim.g

set.signcolumn = "yes:1"

-- Everything is UTF-8
vim.scriptencoding = 'utf-8'
set.encoding = 'utf-8'
set.fileencoding = 'utf-8'

gset.have_nerd_font = true

-- Line numbers always on (and relative!)
set.number = true
set.relativenumber = true

-- Enable mouse mode, useful for resizing splits and such
set.mouse = 'a'

-- Sync clipboard between OS and Neovim. In WSL, prefer the Windows clipboard
-- over a Linux display provider. See :help clipboard and :help clipboard-wsl.
if vim.fn.has('wsl') == 1 then
  if vim.fn.executable('win32yank.exe') == 1 then
    gset.clipboard = {
      name = 'Windows clipboard (win32yank)',
      copy = { ['+'] = { 'win32yank.exe', '-i', '--crlf' }, ['*'] = { 'win32yank.exe', '-i', '--crlf' } },
      paste = { ['+'] = { 'win32yank.exe', '-o', '--lf' }, ['*'] = { 'win32yank.exe', '-o', '--lf' } },
      cache_enabled = 0,
    }
  elseif vim.fn.executable('powershell.exe') == 1 then
    -- Explicit UTF-8 keeps non-ASCII text intact across the WSL process boundary.
    local copy = { 'powershell.exe', '-NoLogo', '-NoProfile', '-NonInteractive', '-Command',
      '[Console]::InputEncoding = [System.Text.UTF8Encoding]::new(); Set-Clipboard -Value ([Console]::In.ReadToEnd())' }
    local paste = { 'powershell.exe', '-NoLogo', '-NoProfile', '-NonInteractive', '-Command',
      '[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new(); [Console]::Write(([string](Get-Clipboard -Raw)).Replace("`r`n", "`n"))' }
    gset.clipboard = {
      name = 'Windows clipboard (PowerShell)',
      copy = { ['+'] = copy, ['*'] = copy },
      paste = { ['+'] = paste, ['*'] = paste },
      cache_enabled = 0,
    }
  end
end
set.clipboard = 'unnamedplus'

-- Enable break indent
set.autoindent = true
set.breakindent = true
set.smartindent = true

-- Save undo history
set.undofile = true

-- Case-insensitive search
set.ignorecase = true
set.smartcase = true

-- Decrease update time
set.updatetime = 250
set.timeoutlen = 300

-- Configure splits
set.splitright = true
set.splitbelow = true
set.splitkeep = 'cursor'

-- No file backups
set.backup = false
set.swapfile = false

-- Sets how neovim will display certain whitespace in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
set.list = true
set.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Live preview substitutions
set.inccommand = 'split'

-- Show which line your cursor is on
set.cursorline = true

-- Min number of lines to keep above and below the cursor
set.scrolloff = 10

-- Use the buffer name for the window title
set.title = true

-- Folding
set.foldlevel = 20
set.foldmethod = 'expr'
set.foldexpr = 'nvim_treesitter#foldexpr()'

-- Set highlight on search
set.hlsearch = true

-- Tab setup: Always 2 spaces
set.expandtab = true
set.shiftwidth = 2
set.tabstop = 2
set.wrap = false

-- backspace over indents and things
set.backspace = { 'start', 'eol', 'indent' }

-- Always ignore node_modules
set.wildignore:append { '*/node_modules/*' }

-- Add comment leaders when formatting
set.formatoptions:append { 'r' }
