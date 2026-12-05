local agentic = {
  src = "gh:carlos-algms/agentic.nvim",
  setup = function()
    require('agentic').setup({
      -- Uses the `opencode acp` CLI, so it reuses your existing opencode
      -- config, models, MCP servers and authentication.
      provider = 'opencode-acp',
    })
  end,
  keys = {
    { '<leader>aa', function() require('agentic').toggle() end, desc = 'Toggle Agentic Chat' },
    { '<leader>an', function() require('agentic').new_session() end, desc = 'New Agentic Session' },
    { '<leader>ar', function() require('agentic').restore_session() end, desc = 'Restore Agentic Session' },
    { '<leader>ac', function() require('agentic').add_selection_or_file_to_context() end, mode = { 'n', 'v' }, desc = 'Add File/Selection to Agentic Context' },
    { '<leader>ad', function() require('agentic').add_current_line_diagnostics() end, desc = 'Add Line Diagnostic to Agentic' },
    { '<leader>aD', function() require('agentic').add_buffer_diagnostics() end, desc = 'Add Buffer Diagnostics to Agentic' },
    { '<leader>as', function() require('agentic').switch_provider() end, desc = 'Switch Agentic Provider' },
    { '<leader>at', function() require('agentic').stop_generation() end, desc = 'Stop Agentic Generation' },
  },
}

return { agentic }
