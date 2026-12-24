local function config()
  local lualine = require('lualine')
  local agent_tabs = require('agent_tabs.lualine')
  local lazygit_stats = require('lazygit_stats')

  local filename = {
    'filename',
    cond = function()
      local ft = vim.bo.filetype
      return vim.bo.buftype ~= 'terminal' and not ft:match('^snacks_picker')
    end,
    path = 1,
    separator = { left = '', right = '' },
    symbols = {
      modified = '',
      readonly = '',
      unnamed = 'untitled',
      newfile = 'untitled',
    },
    fmt = function(str)
      local devicons = require('nvim-web-devicons')
      local parts = vim.split(str, '/', { plain = true })
      local formatted_parts = {}

      for i, part in ipairs(parts) do
        if i == #parts then
          local icon, _ =
            devicons.get_icon(part, vim.fn.fnamemodify(part, ':e'), { default = true })
          table.insert(formatted_parts, (icon or '') .. ' ' .. part)
        elseif part == '' then
          table.insert(formatted_parts, '/')
        else
          table.insert(formatted_parts, '󰉋 ' .. part)
        end
      end

      return table.concat(formatted_parts, ' > ')
    end,
  }

  lualine.setup({
    options = {
      theme = function()
        return require('themes.ui').lualine()
      end,
      globalstatus = true,
      component_separators = '',
      section_separators = '',
      disabled_filetypes = {
        statusline = {
          'dapui_scopes',
          'dapui_breakpoints',
          'dapui_stacks',
          'dapui_watches',
          'dapui_console',
          'dap-repl',
        },
        winbar = {},
      },
    },
    sections = {
      lualine_a = {
        {
          'mode',
          fmt = function(str)
            return str:sub(1, 1)
          end,
        },
      },
      lualine_b = {},
      lualine_c = {
        '%=',
        filename,
        { lazygit_stats.component },
      },
      lualine_x = {},
      lualine_y = {},
      lualine_z = {
        {
          agent_tabs.component,
          color = agent_tabs.color,
        },
      },
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    },
    tabline = {},
    extensions = {},
  })
end

return {
  'nvim-lualine/lualine.nvim',
  event = 'UIEnter',
  dependencies = { 'nvim-tree/nvim-web-devicons', 'catvitalio/agent-tabs.nvim' },
  config = config,
}
