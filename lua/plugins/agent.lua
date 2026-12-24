return {
  {
    'catvitalio/agent-tabs.nvim',
    dir = vim.fn.expand('~/projects/agent-tabs'),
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
      })
    end,
  },
}
