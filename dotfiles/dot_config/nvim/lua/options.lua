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

-- Sync clipboard between OS and Neovim
--  Remove this option if you want your OS clipboard to remain separate.
--  See `:help clipboard`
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
