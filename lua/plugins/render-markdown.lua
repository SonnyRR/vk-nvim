local M = {
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    ft = 'markdown',
    cmd = 'RenderMarkdown',
    keys = {
      {
        '<leader>mt',
        function()
          require('render-markdown').toggle()
        end,
        desc = '[M]arkdown [T]oggle rendering (global)',
      },
      {
        '<leader>mb',
        function()
          require('render-markdown').buf_toggle()
        end,
        desc = '[M]arkdown toggle [B]uffer rendering',
      },
      {
        '<leader>mp',
        function()
          require('render-markdown').preview()
        end,
        desc = '[M]arkdown [P]review to the side',
      },
    },
    opts = {
      -- Only parse the visible viewport and wait for a pause in scrolling/typing.
      debounce = 100,
      -- Skip rendering entirely for files larger than this (in MB).
      max_file_size = 10.0,
    },
  },
}

return M
-- vim: ts=2 sts=2 sw=2 et
