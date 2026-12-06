return {
  {
    'catvitalio/agent-tabs.nvim',
    event = 'UIEnter',
    cmd = {
      'AgentTabsToggle',
      'AgentTabsNew',
      'AgentTabsClose',
      'AgentTabsReopen',
      'AgentTabsNext',
      'AgentTabsPrevious',
    },
    keys = {
      {
        '<A-Space>',
        function()
          require('agent_tabs').toggle()
        end,
        desc = 'Toggle agents',
        mode = { 'n', 't' },
      },
      {
        '<A-S-w>',
        function()
          require('agent_tabs').reopen()
        end,
        desc = 'Reopen closed agent',
      },
    },
    config = function()
      require('agent_tabs').setup({
        agent_picker = { 'codex', 'kimi' },
      })
    end,
  },
}
