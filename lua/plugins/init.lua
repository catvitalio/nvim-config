local root = vim.g.nix_lazy_root or (vim.fn.stdpath('data') .. '/lazy')
local lazypath = root .. '/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable',
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

local lazy = require('lazy')

lazy.setup({
  require('themes.ui').plugin(require('themes.obscure').plugin(), {
    active_color = '#6a8cbc',
  }),
  require('plugins.devicons'),
  require('plugins.session'),
  require('plugins.cmdline'),
  require('plugins.barbar'),
  require('plugins.bufstack'),
  require('plugins.lualine'),
  require('plugins.treesitter'),
  require('plugins.colorizer'),
  require('plugins.mini-diff'),
  require('plugins.git-blame'),
  require('plugins.snacks'),
  require('plugins.agent'),
  require('plugins.blink'),
  require('plugins.lsp'),
  require('plugins.format'),
  require('plugins.lint'),
  require('plugins.comment'),
  require('plugins.debug'),
  require('plugins.conflict'),
  require('plugins.scrollbar'),
  require('plugins.hlslens'),
  require('plugins.im-select'),
  require('plugins.review'),
}, {
  root = root,
  lockfile = vim.g.nix_lazy_lockfile,
  ui = {
    backdrop = 100,
    border = 'rounded',
  },
  performance = {
    cache = {
      enabled = true,
    },
    rtp = {
      reset = vim.g.nix_lazy_lockfile == nil,
      disabled_plugins = {
        'gzip',
        'tarPlugin',
        'tohtml',
        'tutor',
        'zipPlugin',
      },
    },
  },
})
