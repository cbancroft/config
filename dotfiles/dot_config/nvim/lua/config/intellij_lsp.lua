local M = {}

local function attach_keymaps(buf)
  local function call(module, method, ...)
    local args = { ... }
    return function() require('intellij-lsp.' .. module)[method](unpack(args)) end
  end
  local maps = {
    { 'r', 'Run', 'Run main class' },
    { 'd', call('run', 'run_at_cursor', false), 'Debug main class' },
    { 't', 'Test', 'Run nearest test' },
    { 'T', 'TestDebug', 'Debug nearest test' },
    { 'l', 'TestLast', 'Repeat last test run' },
    { 'b', call('debug', 'toggle_breakpoint'), 'Toggle breakpoint' },
    { 'B', call('debug', 'toggle_conditional_breakpoint'), 'Conditional breakpoint' },
    { 'c', call('debug', 'continue'), 'Continue' },
    { 'n', call('debug', 'step_over'), 'Step over' },
    { 'i', call('debug', 'step_into'), 'Step into' },
    { 'o', call('debug', 'step_out'), 'Step out' },
    { 'q', call('debug', 'stop'), 'Stop debugging' },
    { 'e', call('debug', 'evaluate_at_cursor'), 'Evaluate expression', { 'n', 'x' } },
    { 'w', call('debug', 'watch_at_cursor'), 'Watch expression', { 'n', 'x' } },
    { 'v', 'DebugPanel', 'Debug panel' },
    { 'O', 'Output', 'Build and program output' },
    { 'hs', 'TypeHierarchy subtypes', 'Subtypes' },
    { 'hu', 'TypeHierarchy supertypes', 'Supertypes' },
    { 'hi', 'CallHierarchy incoming', 'Incoming calls' },
    { 'ho', 'CallHierarchy outgoing', 'Outgoing calls' },
  }
  for _, map in ipairs(maps) do
    local rhs = type(map[2]) == 'string' and ('<cmd>IntellijLsp' .. map[2] .. '<cr>') or map[2]
    vim.keymap.set(map[4] or 'n', '<leader>lj' .. map[1], rhs, {
      buffer = buf,
      desc = 'IntelliJ: ' .. map[3],
    })
  end
end

function M.setup()
  if M.configured then return end
  vim.pack.add({
    { src = 'https://github.com/mfussenegger/nvim-dap' },
    { src = 'https://github.com/JetBrains/intellij-lsp.nvim' },
  })

  -- Upstream starts clients directly, bypassing vim.lsp.config('*'). Keep its
  -- protocol handlers and lifecycle, but advertise Blink's completion support.
  -- This adapter uses an internal API: review it when updating the locked plugin.
  local intellij_client = require('intellij-lsp.client')
  local original_config = intellij_client.config
  intellij_client.config = function(...)
    local config = original_config(...)
    config.capabilities = vim.tbl_deep_extend('force', config.capabilities,
      require('blink.cmp').get_lsp_capabilities())
    local original_attach = config.on_attach
    config.on_attach = function(client, buf)
      original_attach(client, buf)
      -- Upstream enables native completion even with autotrigger = false.
      -- Run after its attach callback so Blink alone owns completion menus.
      vim.lsp.completion.enable(false, client.id, buf)
      attach_keymaps(buf)
    end
    return config
  end
  M.configured = true

  -- Machine/project overrides can set server_path, default_sdk, or build_tool.
  -- Leave EULA, region, data sharing, and activation to the first-start UI.
  local opts = vim.tbl_deep_extend('force', {
    keymaps = false,
    references = false,
    autotrigger = false,
    word_triggers = false,
    enter_accepts_completion = false,
    completeopt = false,
    signature_help = false,
    colorscheme = false,
    folding = false,
    git = true,
    single_key_select = false,
    format_on_save = false,
    inlay_hints = true,
    decompiler = true,
    intellij_extensions = true,
    file_templates = true,
    run = true,
    test = true,
    debug = true,
  }, Config.intellij_lsp or {})
  require('intellij-lsp').setup(opts)

  -- Git views work in any filetype, independently of the language server.
  if opts.git then
    local maps = {
      { 's', 'Status', 'Git status' },
      { 'd', 'Diff', 'Git diff' },
      { 'l', 'Log', 'Git log' },
      { 'b', 'Branches', 'Git branches' },
    }
    for _, map in ipairs(maps) do
      vim.keymap.set('n', '<leader>ljg' .. map[1], '<cmd>IntellijGit' .. map[2] .. '<cr>', {
        desc = 'IntelliJ: ' .. map[3],
      })
    end
  end
end

return M
