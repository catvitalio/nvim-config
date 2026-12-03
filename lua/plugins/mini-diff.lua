return {
  'nvim-mini/mini.diff',
  event = { 'BufReadPre', 'BufNewFile' },
  keys = {
    {
      '<A-i>',
      function()
        require('mini.diff').toggle_overlay(0)
      end,
      desc = 'Git diff overlay',
    },
  },
  opts = {
    view = {
      style = 'sign',
      signs = { add = '│', change = '│', delete = '▁' },
    },
  },
}
