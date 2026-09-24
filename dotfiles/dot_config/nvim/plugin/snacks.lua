vim.pack.add({
  { src = "https://github.com/folke/snacks.nvim", version = vim.version.range('*') },
})

Snacks.setup({
  styles = {
    notification = {
      border = 'rounded',
      wo = { winblend = 0, wrap = false },
    },
    notification_history = {
      relative = 'editor',
      width = 0.9,
      height = 0.9,
    },
  },

dashboard = {
    enabled = true,
    preset = {
      keys = {
        { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
        { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
        -- { icon = " ", key = "s", desc = "Restore Session", action = ":lua require('persistence').load()" },
        { icon = " ", key = "c", desc = "Check for Updates", action = ":Pack check" },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
      header = [[
 .          .
 ';;,.        ::'
 ,:::;,,        :ccc,
,::c::,,,,.     :cccc,
,cccc:;;;;;.    cllll,
,cccc;.;;;;;,   cllll;
:cccc; .;;;;;;. coooo;
;llll;   ,:::::'loooo;
;llll:    ':::::loooo:
:oooo:     .::::llodd:
.;ooo:       ;cclooo:.
.;oc        'coo;.
 .'         .,.]],
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      function()
        return { text = ""}
        -- local entries = require("exrc").list()
        -- if #entries == 0 then
        --   return { text = "" }
        -- end
        -- local suffix = {
        --   trusted = "",
        --   modified = " (modified — re-run :trust)",
        --   denied = " (denied)",
        --   untrusted = " (untrusted — run :trust)",
        -- }
        -- local lines = {}
        -- for _, e in ipairs(entries) do
        --   table.insert(lines, "  " .. e.path .. (suffix[e.status] or ""))
        -- end
        -- return {
        --   text = table.concat(lines, "\n"),
        --   align = "center",
        --   hl = "Comment",
        --   padding = 1,
        -- }
      end,
      function()
        if not _G._nvim_startup_ms then
          _G._nvim_startup_ms = Config.nvim_start_time
              and string.format("%.2f", (vim.uv.hrtime() - Config.nvim_start_time) / 1e6)
            or "?"
        end
        local ms = _G._nvim_startup_ms
        local plugin_count = #vim.fn.glob(vim.fn.stdpath("data") .. "/site/pack/*/*/*", false, true)
        return {
          align = "center",
          text = {
            { "⚡ Neovim started with ", hl = "footer" },
            { tostring(plugin_count), hl = "special" },
            { " plugins in ", hl = "footer" },
            { ms .. "ms", hl = "special" },
          },
        }
      end,
    },
  },
  notifier = { enabled = true, timeout = 2000 },
  picker = {
    enabled = true,
    sources = {
      files = {
        hidden = true,
        ignored = false,
      },
    },
  },

  explorer = { enabled = true },
  lazygit = { 
    enabled = true,
    configure = true,
    config = {
      os = { editPreset = "nvim-remote" },
      gui = { nerdFontsVersion = "3" }, 
    },
    win = {
      keys = {
        esc_esc = {"<Esc><Esc>", "hide", mode = {"n", "t"}, desc = "Hide Lazygit" },
      },
    },
  },
  terminal = { enabled = true },
  quickfile = {enabled = true },
  zen = {
    enabled = true,
    toggles = {
      dim = false,
      git_signs = false,
      diagnostics = true,
    },
    win = { backdrop = { transparent = false } },
  },
  image = { enabled = true },
})

local function default_branch()
  return require('git').get_default_branch()
end

local exclude = {
  "*.pb.go",
  "**/.venv",
  ".mypy_cache/*",
  ".repro/*",
  "**/node_modules",
  ".sage/tools",
  ".pocket/tools",
}

local function floating_term()
  Snacks.terminal.toggle(nil, { cwd = vim.fn.getcwd() })
end

local keymap = {
  -- Top Pickers & Explorer
  { 
    "<leader><leader>",
    function() 
      Snacks.picker.smart({
        layout = { hidden = { "preview" } },
        multi = { 'buffers', 'files' },
        hidden = true,
        ignored = true,
        exclude = exclude,
        formatters = { file = { truncate = 100 } },
      })
    end,
    desc = "Smart Find Files" },
    { 
      "<leader>,",
      function() 
        Snacks.picker.buffers() 
      end,
      desc = "Buffers" 
    },
    { 
      "<leader>/",
      function() 
        Snacks.picker.grep({
          hidden = true,
          ignored = true,
          exclude = exclude,
        }) 
      end,
      desc = "Grep" 
    },
    { "<leader>:",              function() Snacks.picker.command_history() end,                         desc = "Command History" },
    { "<leader>e",              function() Snacks.explorer() end,                                       desc = "File Explorer" },
    { "<leader>E",              function() Snacks.explorer().reveal {hidden = true, ignored = true } end, desc = "File Explorer (reveal buffer)" },

    -- find
    { "<leader>fb",             function() Snacks.picker.buffers() end,                                 desc = "Buffers" },
    { "<leader>ff",             function() Snacks.picker.files() end,                                   desc = "Find Files" },

    -- git
    { "<leader>gb",             function() Snacks.picker.git_branches() end,                            desc = "Git Branches" },
    { "<leader>gF",            function() Snacks.picker.git_files() end,                                desc = "Git Files" },
    { "<leader>gB",             function() Snacks.gitbrowse() end,                                      desc = "Git Browse", mode = { "n", "v" } },
    { "<leader>gg",             function() Snacks.lazygit() end,                                        desc = "Lazygit" },
    { "<leader>gl",             function() Snacks.picker.git_log() end,                                 desc = "Git Log" },
    { "<leader>gL",             function() Snacks.picker.git_log_line() end,                            desc = "Git Log Line" },
    { "<leader>gs",             function() Snacks.picker.git_status() end,                              desc = "Git Status" },
    { "<leader>gS",             function() Snacks.picker.git_stash() end,                               desc = "Git Stash" },
    { "<leader>gd",             function() Snacks.picker.git_diff() end,                                desc = "Git Diff (Hunks)" },
    { "<leader>gf",             function() Snacks.picker.git_log_file() end,                            desc = "Git Log File" },

    -- search
    { '<leader>s"',             function() Snacks.picker.registers() end,                               desc = "Registers" },
    { '<leader>s/',             function() Snacks.picker.search_history() end,                          desc = "Search History" },
    { "<leader>sa",             function() Snacks.picker.autocmds() end,                                desc = "Autocmds" },
    { "<leader>sb",             function() Snacks.picker.lines() end,                                   desc = "Buffer Lines" },
    { "<leader>sB",             function() Snacks.picker.grep_buffers() end,                            desc = "Grep Open Buffers" },
    { "<leader>sc",             function() Snacks.picker.command_history() end,                         desc = "Command History" },
    { "<leader>sC",             function() Snacks.picker.commands() end,                                desc = "Commands" },
    { "<leader>sd",             function() Snacks.picker.diagnostics_buffer() end,                      desc = "Buffer Diagnostics" },
    { "<leader>sD",             function() Snacks.picker.diagnostics() end,                             desc = "Workspace Diagnostics" },
    { "<leader>sh",             function() Snacks.picker.help() end,                                    desc = "Help Pages" },
    { "<leader>sH",             function() Snacks.picker.highlights() end,                              desc = "Highlights" },
    { "<leader>si",             function() Snacks.picker.icons() end,                                   desc = "Icons" },
    { "<leader>sj",             function() Snacks.picker.jumps() end,                                   desc = "Jumps" },
    { "<leader>sk",             function() Snacks.picker.keymaps() end,                                 desc = "Keymaps" },
    { "<leader>sl",             function() Snacks.picker.loclist() end,                                 desc = "Location List" },
    { "<leader>sL",             function() Snacks.picker.neovim_logs() end,                             desc = "Neovim logs" },
    { "<leader>sm",             function() Snacks.picker.marks() end,                                   desc = "Marks" },
    { "<leader>sM",             function() Snacks.picker.man() end,                                     desc = "Man Pages" },
    { "<leader>sn",             function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Nvim Config File" },
    { "<leader>sN",             function() Snacks.picker.notifications() end,                           desc = "Notification History" },
    { "<leader>sp",             function() Snacks.picker.projects() end,                                desc = "Projects" },
    { "<leader>sq",             function() Snacks.picker.qflist() end,                                  desc = "Quickfix List" },
    { "<leader>sr",             function() Snacks.picker.recent() end,                                  desc = "Recent" },
    { "<leader>sR",             function() Snacks.picker.resume() end,                                  desc = "Resume" },
    { "<leader>st",             function() Snacks.picker.todo_comments() end,                           desc = "Todo" },
    { "<leader>su",             function() Snacks.picker.undo() end,                                    desc = "Undo History" },
    { "<leader>sw",             function() Snacks.picker.grep_word() end,                               desc = "Visual selection or word", mode = { "n", "x" } },
    { "<leader>uC",             function() Snacks.picker.colorschemes() end,                            desc = "Colorschemes" },

    -- LSP
    { 
      "gs",
      function() 
        vim.cmd('split')
        Snacks.picker.lsp_definitions() 
      end,
      desc = "Goto Definition (split)" 
    },
    { 
      "gv",
      function() 
        vim.cmd('vsplit')
        Snacks.picker.lsp_definitions() 
      end,
      desc = "Goto Definition (vertical split)" 
    },
    { "gd",                     function() Snacks.picker.lsp_definitions() end,                         desc = "Goto Definition" },
    { "gD",                     function() Snacks.picker.lsp_declarations() end,                        desc = "Goto Declaration" },
    { "gr",                     function() Snacks.picker.lsp_references() end,                          nowait = true,                     desc = "References" },
    { "gI",                     function() Snacks.picker.lsp_implementations() end,                     desc = "Goto Implementation" },
    { "gt",                     function() Snacks.picker.lsp_type_definitions() end,                    desc = "Goto Type Definition" },
    { "<leader>ss",             function() Snacks.picker.lsp_symbols() end,                             desc = "LSP Symbols" },
    { "<leader>sS",             function() Snacks.picker.lsp_workspace_symbols() end,                   desc = "LSP Workspace Symbols" },

    -- UI
    { "<leader>un",              function() Snacks.notifier.show_history() end,                         desc = "Notification History" },
    { "<leader>uz",              function() Snacks.zen() end,                                           desc = "Toggle Zen Mode" },
    { "<leader>uZ",              function() Snacks.zen.zoom() end,                                      desc = "Toggle Zoom" },

    -- Terminal
    { '<leader>ft',             function() Snacks.terminal() end,                                       desc = "Terminal" },
    { '<C-/>',                  floating_term,                                                          desc = 'Toggle floating terminal', mode = {"n", "v", "i", "t" }},
    { '<C-_>',                  floating_term,                                                          desc = 'Toggle floating terminal', mode = {"n", "v", "i", "t" }},
    { '<Esc><Esc>',             '<C-\\><C-n>',                                                          desc = 'Exit terminal mode', mode = {'t'}},

    -- Other
    { "<leader>.",              function() Snacks.scratch() end,                                        desc = "Toggle Scratch Buffer" },
    { "<leader>S",              function() Snacks.scratch.select() end,                                 desc = "Select Scratch Buffer" },
    { "<leader>bd",             function() Snacks.bufdelete() end,                                      desc = "Delete Buffer" },
    { "<leader>cR",             function() Snacks.rename.rename_file() end,                             desc = "Rename File" },
    -- { "<leader>gB",             function() Snacks.gitbrowse() end,                                      desc = "Git Browse",               mode = { "n", "v" } },
    -- { "<leader>gg",             function() Snacks.lazygit() end,                                        desc = "Lazygit" },
    { "<leader>uN",             function() Snacks.notifier.hide() end,                                  desc = "Dismiss All Notifications" },
    { "]]",                     function() Snacks.words.jump(vim.v.count1) end,                         desc = "Next Reference",           mode = { "n", "t" } },
    { "[[",                     function() Snacks.words.jump(-vim.v.count1) end,                        desc = "Prev Reference",           mode = { "n", "t" } },
    {
      "<leader>N",
      desc = "Neovim News",
      function()
        Snacks.win({
          file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
          width = 0.6,
          height = 0.6,
          wo = {
            spell = false,
            wrap = false,
            signcolumn = "yes",
            statuscolumn = " ",
            conceallevel = 3,
          },
        })
      end,
    }
  }

  for _, key in ipairs(keymap) do
    vim.keymap.set(key['mode'] or 'n', key[1], key[2], {desc = key['desc']})
  end



