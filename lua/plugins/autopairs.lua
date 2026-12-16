local M = {
  'windwp/nvim-autopairs',
  event = 'InsertEnter',
  config = function()
    require('nvim-autopairs').setup {}
  end,
}

return M
-- vim: ts=2 sts=2 sw=2 et
