local function config()
  require('snacks').setup({
    image = { enabled = true },
    lazygit = {
      enabled = true,
      configure = true,
      theme = {
        activeBorderColor = { fg = 'SnacksPickerMatch', bold = true },
        searchingActiveBorderColor = { fg = 'SnacksPickerMatch', bold = true },
        selectedLineBgColor = { bg = 'SnacksPickerListCursorLine' },
      },
      config = {
        os = {
          edit = 'nvim --server "$NVIM" --remote-send "<Esc><cmd>q<cr><cmd>e {{filename}}<cr>"',
        },
        git = {
          paging = {
            colorArg = 'always',
            pager = require('themes.delta').pager(),
          },
        },
        gui = {
          showNumstatInFilesView = true,
          showBottomLine = false,
          showCommandLog = false,
        },
      },
      win = {
        border = 'none',
        width = 0.9999,
        row = 0,
        height = function()
          return math.max(1, vim.o.lines - vim.o.cmdheight - 1)
        end,
        on_win = function(terminal)
          require('lazygit_stats').attach(terminal)
        end,
        on_close = function(terminal)
          require('lazygit_stats').detach(terminal)
        end,
        style = {
          backdrop = false,
        },
      },
    },
    indent = {
      enabled = true,
      animate = {
        enabled = false,
      },
    },
    bigfile = {
      enabled = true,
      size = 10 * 1024 * 1024,
      line_length = 10000,
    },
    words = {
      enabled = true,
      debounce = 1,
    },
    picker = {
      enabled = true,
      sources = {
        explorer = {
          layout = { preset = 'default', preview = true },
          auto_close = true,
          jump = { close = true },
          diagnostics = false,
          hidden = true,
          ignored = true,
          exclude = { '.git' },
        },
        smart = {
          filter = { cwd = true },
        },
      },
      layouts = {
        default = {
          layout = { backdrop = false },
        },
      },
    },
    terminal = {
      enabled = true,
      auto_insert = true,
      win = {
        keys = {
          term_normal = false,
          terminal_normal = {
            '<A-Esc>',
            function()
              vim.cmd.stopinsert()
            end,
            mode = 't',
            desc = 'Terminal normal mode',
          },
        },
      },
    },
  })
end

local float_win = {
  style = 'float',
  border = 'rounded',
  backdrop = false,
}

local function term_keys()
  local keys = {}
  for i = 1, 10 do
    local n = i % 10
    table.insert(keys, {
      '<M-S-' .. n .. '>',
      function()
        local existing = Snacks.terminal.get(nil, { count = i, create = false })
        require('utils.overlays').hide_all({ terminal_buf = existing and existing.buf })
        Snacks.terminal.toggle(nil, {
          count = i,
          win = vim.tbl_extend(
            'force',
            float_win,
            { title = ' Terminal ' .. i .. ' ', title_pos = 'center' }
          ),
        })
      end,
      desc = 'Terminal ' .. i,
      mode = { 'n', 't' },
    })
  end
  return keys
end

return {
  'folke/snacks.nvim',
  lazy = false,
  priority = 1000,
  keys = vim.list_extend(term_keys(), {
    {
      '<A-e>',
      function()
        require('utils.overlays').toggle_picker('explorer', function()
          Snacks.picker.explorer()
        end)
      end,
      desc = 'File explorer',
      mode = { 'n', 't' },
    },
    {
      '<A-p>',
      function()
        require('utils.overlays').toggle_picker('smart', function()
          Snacks.picker.smart()
        end)
      end,
      desc = 'Find files (smart)',
      mode = { 'n', 't' },
    },
    {
      '<A-f>',
      function()
        require('utils.overlays').toggle_picker('grep', function()
          Snacks.picker.grep()
        end)
      end,
      desc = 'Live grep',
      mode = { 'n', 't' },
    },
    {
      'gr',
      function()
        require('utils.overlays').hide_all()
        Snacks.picker.lsp_references()
      end,
      desc = 'LSP references',
    },
    {
      'gd',
      function()
        require('utils.overlays').hide_all()
        Snacks.picker.lsp_definitions()
      end,
      desc = 'LSP definitions',
    },
    {
      '<A-g>',
      function()
        local existing = Snacks.terminal.get({ 'lazygit' }, { create = false })
        require('utils.overlays').hide_all({ terminal_buf = existing and existing.buf })
        Snacks.lazygit()
      end,
      desc = '[g]it',
      mode = { 'n', 't' },
    },
    {
      '<A-G>',
      function()
        local line = vim.fn.line('.')
        local file = vim.fn.expand('%:p')
        local out = vim.fn.system(
          ('git blame -L %d,%d --porcelain -- %s'):format(line, line, vim.fn.shellescape(file))
        )
        local hash = out:match('^(%x+)')
        if not hash or hash:match('^0+$') then
          vim.notify('Line not committed yet', vim.log.levels.WARN)
          return
        end
        require('utils.overlays').hide_all()
        Snacks.lazygit({ args = { '--filter', file } })
        vim.schedule(function()
          vim.api.nvim_chan_send(vim.b.terminal_job_id, '/' .. hash .. '\r')
        end)
      end,
      desc = '[B]lame commit in lazygit',
    },
  }),
  config = config,
}
