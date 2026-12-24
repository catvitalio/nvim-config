local M = {}

function M.hide_all(opts)
  opts = opts or {}

  if not opts.agent_tabs then
    local ui = package.loaded['agent_tabs.ui']
    if ui and ui.is_visible() then
      ui.hide()
    end
  end

  local snacks = _G.Snacks
  if not snacks then
    return
  end

  if snacks.terminal and snacks.terminal.list then
    for _, terminal in ipairs(snacks.terminal.list()) do
      if terminal.buf ~= opts.terminal_buf and terminal:valid() then
        terminal:hide()
      end
    end
  end

  if snacks.picker and snacks.picker.get then
    for _, picker in ipairs(snacks.picker.get()) do
      if picker ~= opts.picker then
        picker:close()
      end
    end
  end
end

function M.toggle_picker(source, open)
  local snacks = _G.Snacks
  local existing = snacks and snacks.picker and snacks.picker.get({ source = source }) or {}
  if #existing > 0 then
    for _, picker in ipairs(existing) do
      picker:close()
    end
    return
  end
  M.hide_all()
  open()
end

return M
