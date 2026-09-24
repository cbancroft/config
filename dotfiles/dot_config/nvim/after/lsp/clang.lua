---@type vim.lsp.Config
return {
  cmd = {
    'clangd',
    '--completion-style=detailed',
    '--function-arg-placeholders',
    '--fallback-style=llvm',
    '--header-insertion=iwyu',
    '--query-driver=C:\\Program Files\\Microsoft Visual Studio\\2022\\Professional\\VC\\Tools\\MSVC\\14.42.34433\\bin\\HostX64\\x64\\cl.exe',
  },

  init_options = {
    -- fallbackFlags = { '-std=c++17' },
    usePlaceholders = true,
    completeUnimported = true,
    clangdFileStatus = true,
  },
}
