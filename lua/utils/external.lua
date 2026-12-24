local M = {}

local patterns = {
  '/%.venv/',
  '/venv/',
  '/site%-packages/',
  '/dist%-packages/',
  '/uv/python/',
  '/typeshed/',
  '/Python%.framework/',
  '/usr/lib/python',
  '/node_modules/',
  '/%.cargo/registry/',
  '/%.rustup/',
  '/go/pkg/mod/',
  '/nix/store/',
}

function M.is_external(buf)
  buf = buf or 0
  if not vim.api.nvim_buf_is_valid(buf) then
    return false
  end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == '' then
    return false
  end
  local path = vim.uv.fs_realpath(name) or name
  for _, pattern in ipairs(patterns) do
    if name:find(pattern) or path:find(pattern) then
      return true
    end
  end
  return false
end

return M
