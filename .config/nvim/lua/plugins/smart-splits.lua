return {
  'smart-splits-nvim/smart-splits.nvim',
  version = '^3.0.0',
  -- must not be lazy loaded: it sets the IS_NVIM user var kitty relies on
  lazy = false,
  dependencies = {
    {
      'smart-splits-nvim/backend-kitty',
      main = 'smart-splits-backend-kitty',
      opts = {},
    },
  },
  opts = {
    mux = { backend = 'smart-splits-backend-kitty' },
  },
  keys = {
    { '<A-h>', function() require('smart-splits').resize_left() end,  desc = 'Resize left' },
    { '<A-j>', function() require('smart-splits').resize_down() end,  desc = 'Resize down' },
    { '<A-k>', function() require('smart-splits').resize_up() end,    desc = 'Resize up' },
    { '<A-l>', function() require('smart-splits').resize_right() end, desc = 'Resize right' },
    { '<C-h>', function() require('smart-splits').move_cursor_left() end,  mode = { 'n', 't' }, desc = 'Move left' },
    { '<C-j>', function() require('smart-splits').move_cursor_down() end,  mode = { 'n', 't' }, desc = 'Move down' },
    { '<C-k>', function() require('smart-splits').move_cursor_up() end,    mode = { 'n', 't' }, desc = 'Move up' },
    { '<C-l>', function() require('smart-splits').move_cursor_right() end, mode = { 'n', 't' }, desc = 'Move right' },
  },
}
