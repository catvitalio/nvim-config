return {
  {
    'catvitalio/agent-tabs.nvim',
    event = 'UIEnter',
    cmd = {
      'AgentTabsToggle',
      'AgentTabsNew',
      'AgentTabsFork',
      'AgentTabsClose',
      'AgentTabsReopen',
      'AgentTabsNext',
      'AgentTabsPrevious',
    },
    keys = {
      {
        '<A-Space>',
        function()
          local ui = package.loaded['agent_tabs.ui']
          if not (ui and ui.is_visible()) then
            require('utils.overlays').hide_all({ agent_tabs = true })
          end
          require('agent_tabs').toggle()
        end,
        desc = 'Toggle agents',
        mode = { 'n', 't' },
      },
    },
    config = function()
      require('agent_tabs').setup({
        default_agent = 'agy',
        agent_picker = { 'agy' },
        float = {
          width = 0.9,
          height = 0.96,
        },
        keymaps = { toggle = false },
      })
    end,
  },
}
