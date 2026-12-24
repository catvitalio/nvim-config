local function config()
  require('lint').linters_by_ft = {
    lua = { 'selene' },
    python = { 'ruff' },
    rust = { 'clippy' },
    go = { 'golangcilint' },
    javascript = { 'eslint' },
    typescript = { 'eslint' },
    swift = { 'swiftlint' },
    json = { 'eslint' },
  }

  vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost' }, {
    callback = function(args)
      if require('utils.external').is_external(args.buf) then
        return
      end
      require('lint').try_lint()
    end,
  })
end

return {
  'mfussenegger/nvim-lint',
  config = config,
}
