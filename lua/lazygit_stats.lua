local M = {}
local sessions = {}
local launch_dirs = setmetatable({}, { __mode = 'k' })
local ns = vim.api.nvim_create_namespace('lazygit_stats')

local function numstat(text)
  local result = { files = 0, added = 0, removed = 0 }
  local fields = vim.split(text, '\0', { plain = true })
  local i = 1
  while i <= #fields do
    local added, removed, path = fields[i]:match('^([^\t]+)\t([^\t]+)\t(.*)$')
    if added then
      result.files = result.files + 1
      result.added = result.added + (tonumber(added) or 0)
      result.removed = result.removed + (tonumber(removed) or 0)
      if path == '' then
        i = i + 2
      end
    end
    i = i + 1
  end
  return result
end

-- Cancellation owns every child process and suppresses already queued callbacks.
function M.collect(cwd, callback)
  local cancelled = false
  local jobs = {}
  local function cancel()
    cancelled = true
    for job in pairs(jobs) do
      job:kill(15)
    end
  end
  local function finish(err, stats)
    if cancelled then
      return
    end
    cancel()
    callback(err, stats)
  end
  local function run(args, done)
    if cancelled then
      return
    end
    local command = { 'git', '--no-optional-locks' }
    vim.list_extend(command, args)
    local job
    local ok, result = pcall(vim.system, command, { cwd = cwd, timeout = 10000 }, function(output)
      vim.schedule(function()
        jobs[job] = nil
        if not cancelled then
          done(output)
        end
      end)
    end)
    if not ok then
      finish(tostring(result))
      return
    end
    job = result
    jobs[job] = true
  end
  local function failure(result)
    return vim.trim(result.stderr or ''):gsub('[\r\n]+', ' ')
  end
  run({ 'rev-parse', '--show-toplevel' }, function(root)
    if root.code ~= 0 then
      finish(failure(root))
      return
    end
    cwd = root.stdout:gsub('\n$', '')
    run({ 'rev-parse', '--verify', '--quiet', 'HEAD' }, function(head)
      if head.code ~= 0 and head.code ~= 1 then
        finish(failure(head))
        return
      end
      local stats = { files = 0, added = 0, removed = 0, root = cwd }
      local unborn = head.code == 1
      local function untracked()
        local args = { 'ls-files', '-z', '--others', '--exclude-standard' }
        if unborn then
          vim.list_extend(args, { '--cached', '--deduplicate' })
        end
        run(args, function(list)
          if list.code ~= 0 then
            finish(failure(list))
            return
          end
          local paths = vim.split(list.stdout, '\0', { plain = true, trimempty = true })
          local next_path, active = 1, 0
          local function pump()
            if cancelled then
              return
            end
            while active < 4 and next_path <= #paths do
              local path = cwd .. '/' .. paths[next_path]
              next_path = next_path + 1
              active = active + 1
              run({
                'diff',
                '--no-ext-diff',
                '--no-textconv',
                '--no-index',
                '--numstat',
                '-z',
                '--',
                '/dev/null',
                path,
              }, function(diff)
                active = active - 1
                if diff.code ~= 0 and diff.code ~= 1 then
                  if unborn and not vim.uv.fs_lstat(path) then
                    pump()
                    return
                  end
                  finish(failure(diff))
                  return
                end
                local count = numstat(diff.stdout)
                stats.files = stats.files + count.files
                stats.added = stats.added + count.added
                stats.removed = stats.removed + count.removed
                pump()
              end)
            end
            if active == 0 and next_path > #paths then
              finish(nil, stats)
            end
          end
          pump()
        end)
      end
      if unborn then
        untracked()
      else
        run({
          'diff',
          '--no-ext-diff',
          '--no-textconv',
          '--numstat',
          '-z',
          vim.trim(head.stdout),
          '--',
        }, function(diff)
          if diff.code ~= 0 then
            finish(failure(diff))
            return
          end
          local count = numstat(diff.stdout)
          stats.files, stats.added, stats.removed = count.files, count.added, count.removed
          untracked()
        end)
      end
    end)
  end)
  return cancel
end

function M.detach(terminal)
  local state = sessions[terminal]
  if not state then
    return
  end
  sessions[terminal] = nil
  state.timer:stop()
  state.timer:close()
  if state.cancel then
    state.cancel()
  end
  vim.api.nvim_del_augroup_by_id(state.group)
  if vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
  if vim.api.nvim_buf_is_valid(state.buf) then
    vim.api.nvim_buf_delete(state.buf, { force = true })
  end
end

function M.attach(terminal)
  M.detach(terminal)
  local parent = terminal.win
  if not launch_dirs[terminal] then
    local cwd = (vim.b[terminal.buf].snacks_terminal or {}).cwd or vim.fn.getcwd()
    launch_dirs[terminal] = vim.fn.fnamemodify(cwd, ':p')
  end
  local cwd = launch_dirs[terminal]
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].filetype = 'lazygit_stats'
  vim.bo[buf].bufhidden = 'wipe'
  local function geometry()
    local config = vim.api.nvim_win_get_config(parent)
    return {
      relative = 'editor',
      row = math.max(0, config.row - 1),
      col = config.col,
      width = config.width,
      height = 1,
      style = 'minimal',
      focusable = false,
      zindex = (config.zindex or 50) + 1,
      border = 'none',
    }
  end
  local win = vim.api.nvim_open_win(buf, false, geometry())
  vim.wo[win].winhighlight = 'Normal:NormalFloat'
  local state = {
    win = win,
    buf = buf,
    timer = assert(vim.uv.new_timer()),
    group = vim.api.nvim_create_augroup('lazygit_stats_' .. buf, { clear = true }),
  }
  sessions[terminal] = state
  local function alive()
    return sessions[terminal] == state and vim.api.nvim_win_is_valid(parent)
  end
  local function render(chunks)
    if not alive() then
      return
    end
    local line = ''
    for _, chunk in ipairs(chunks) do
      line = line .. chunk[1]
    end
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { line })
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    local col = 0
    for _, chunk in ipairs(chunks) do
      vim.api.nvim_buf_set_extmark(buf, ns, 0, col, {
        end_col = col + #chunk[1],
        hl_group = chunk[2],
      })
      col = col + #chunk[1]
    end
    vim.bo[buf].modifiable = false
  end
  render({ { '…', 'Comment' } })
  local function refresh()
    if not alive() then
      if sessions[terminal] == state then
        M.detach(terminal)
      end
      return
    end
    state.cancel = M.collect(cwd, function(err, stats)
      if not alive() then
        return
      end
      state.cancel = nil
      if err then
        render({
          {
            ' Git: '
              .. (err ~= '' and err or 'не удалось получить статистику'),
            'DiagnosticWarn',
          },
        })
      else
        render({
          { stats.files .. ' files ', 'Comment' },
          { '+' .. stats.added, 'Added' },
          { ' ', 'NormalFloat' },
          { '-' .. stats.removed, 'Removed' },
        })
      end
      state.timer:start(2000, 0, vim.schedule_wrap(refresh))
    end)
  end
  vim.api.nvim_create_autocmd('VimResized', {
    group = state.group,
    callback = function()
      vim.schedule(function()
        if alive() and vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_set_config(win, geometry())
        end
      end)
    end,
  })
  vim.api.nvim_create_autocmd('WinClosed', {
    group = state.group,
    pattern = { tostring(parent), tostring(win) },
    callback = function()
      M.detach(terminal)
    end,
  })
  refresh()
end

return M
