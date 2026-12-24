local function config()
  -- python
  vim.lsp.enable('ty')
  -- lua
  vim.lsp.enable('lua_ls')
  -- go
  vim.lsp.enable('gopls')
  -- rust
  vim.lsp.enable('rust_analyzer')
  -- ts / js
  vim.lsp.config('vtsls', {
    settings = {
      typescript = {
        inlayHints = {
          parameterNames = { enabled = 'literals' },
          variableTypes = { enabled = true },
          returnTypes = { enabled = true },
        },
      },
      javascript = {
        inlayHints = {
          parameterNames = { enabled = 'literals' },
          variableTypes = { enabled = true },
          returnTypes = { enabled = true },
        },
      },
    },
  })
  vim.lsp.enable('vtsls')
  -- json
  vim.lsp.enable('jsonls')
  -- spell
  vim.lsp.enable('codebook')
  -- nix
  vim.lsp.config('nil_ls', {
    settings = {
      ['nil'] = {
        nix = {
          flake = {
            autoArchive = true,
          },
        },
      },
    },
  })
  vim.lsp.enable('nil_ls')
  -- swift
  vim.lsp.enable('sourcekit')

  vim.api.nvim_create_autocmd({ 'BufReadPost', 'LspAttach' }, {
    group = vim.api.nvim_create_augroup('ExternalDiagnostics', { clear = true }),
    callback = function(args)
      if require('utils.external').is_external(args.buf) then
        vim.diagnostic.enable(false, { bufnr = args.buf })
      end
    end,
  })
end

return {
  'neovim/nvim-lspconfig',
  event = { 'BufReadPre', 'BufNewFile', 'VimEnter' },
  keys = {
    {
      '<A-.>',
      function()
        vim.lsp.buf.code_action()
      end,
      desc = 'LSP Code Action',
    },
  },
  config = config,
}
