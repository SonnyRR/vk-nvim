local M = {
  'mfussenegger/nvim-dap',
  dependencies = {
    -- Single-window debugger UI (replaces nvim-dap-ui)
    'igorlfs/nvim-dap-view',

    -- Installs the debug adapters for you
    'mason-org/mason.nvim',
    'jay-babu/mason-nvim-dap.nvim',
  },
  keys = {
    {
      '<F5>',
      function()
        require('dap').continue()
      end,
      desc = 'Debug: Start/Continue',
    },
    {
      '<F11>',
      function()
        require('dap').step_into()
      end,
      desc = 'Debug: Step Into',
    },
    {
      '<F10>',
      function()
        require('dap').step_over()
      end,
      desc = 'Debug: Step Over',
    },
    {
      '<F12>',
      function()
        require('dap').step_out()
      end,
      desc = 'Debug: Step Out',
    },
    {
      '<leader>b',
      function()
        require('dap').toggle_breakpoint()
      end,
      desc = 'Debug: Toggle Breakpoint',
    },
    {
      '<leader>B',
      function()
        require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
      end,
      desc = 'Debug: Set Breakpoint Condition',
    },
    {
      '<F7>',
      function()
        require('dap-view').toggle()
      end,
      desc = 'Debug: Toggle Debug View',
    },
    {
      'K',
      function()
        if require('dap').session() then
          require('dap-view').hover()
        elseif vim.lsp.get_clients({ bufnr = 0 })[1] then
          vim.lsp.buf.hover()
        end
      end,
      desc = 'Hover: LSP docs / debugger variable',
    },
    {
      '<leader>K',
      function()
        if require('dap').session() then
          require('dap-view').hover()
        end
      end,
      desc = 'Debug: Hover variable (or selection)',
      mode = { 'n', 'x' },
    },
  },
  config = function()
    require('mason-nvim-dap').setup {
      -- Makes a best effort to setup the various debuggers with
      -- reasonable debug configurations
      automatic_installation = false,

      -- You can provide additional configuration to the handlers,
      -- see mason-nvim-dap README for more information
      handlers = {},
      ensure_installed = {
        'netcoredbg',
      },
    }

    -- nvim-dap-view puts every view behind one winbar, and the console can be
    -- merged into that same window: one small split instead of dap-ui's two.
    -- See |:help dap-view-configuration|.
    require('dap-view').setup {
      winbar = {
        -- Only the sections used day to day; kept short for laptop screens.
        sections = { 'watches', 'scopes', 'breakpoints', 'threads', 'repl', 'console' },
        default_section = 'scopes',
        controls = {
          enabled = true,
          position = 'right',
        },
      },
      windows = {
        position = 'below',
        size = 0.25,
      },
      -- Replaces the old dap.listeners open/close hooks.
      auto_toggle = true,
      -- easy-dotnet already adds inline .NET variable values; avoid duplicates.
      virtual_text = {
        enabled = false,
      },
    }

    vim.api.nvim_set_hl(0, 'DapBreak', { fg = '#e51400' })
    vim.api.nvim_set_hl(0, 'DapStop', { fg = '#ffcc00' })

    local breakpoint_icons = vim.g.have_nerd_font
        and {
          Breakpoint = '',
          BreakpointCondition = '',
          BreakpointRejected = '',
          LogPoint = '',
          Stopped = '',
        }
      or {
        Breakpoint = '●',
        BreakpointCondition = '⊜',
        BreakpointRejected = '⊘',
        LogPoint = '◆',
        Stopped = '⭔',
      }

    for type, icon in pairs(breakpoint_icons) do
      local tp = 'Dap' .. type
      local hl = (type == 'Stopped') and 'DapStop' or 'DapBreak'
      vim.fn.sign_define(tp, { text = icon, texthl = hl, numhl = hl })
    end

    -- UI-agnostic .NET variable viewer (works with nvim-dap-view).
    require('easy-dotnet.netcoredbg').register_dap_variables_viewer()
  end,
}

return M
-- vim: ts=2 sts=2 sw=2 et
