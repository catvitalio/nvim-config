local function config()
  require('conform').setup({
    formatters_by_ft = {
      lua = { 'stylua' },
      python = { 'ruff_fix', 'ruff_format', 'ruff_organize_imports' },
      rust = { 'rustfmt', lsp_format = 'fallback' },
      go = { 'goimports', 'gofmt' },
      javascript = { 'prettierd', 'prettier', stop_after_first = true },
      typescript = { 'prettierd', 'prettier', stop_after_first = true },
      javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
      typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
      json = { 'prettierd', 'prettier', stop_after_first = true },
      toml = { 'taplo' },
      yaml = { 'prettierd', 'prettier', stop_after_first = true },
      swift = { 'swiftformat' },
      nix = { 'nixfmt' },
      xml = { 'xmllint' },
    },
  })

  vim.api.nvim_create_user_command('Format', function(args)
    if require('utils.external').is_external(0) then
      return
    end
    local range = nil
    if args.count ~= -1 then
      local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
      range = {
        start = { args.line1, 0 },
        ['end'] = { args.line2, end_line:len() },
      }
    end
    require('conform').format({ async = false, lsp_format = 'fallback', range = range })
  end, { range = true })
end

return {
  'stevearc/conform.nvim',
  keys = {
    { '<A-s>', ':Format<CR>:w<CR>', desc = 'Format and Save' },
  },
  config = config,
}
