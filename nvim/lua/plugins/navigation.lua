return {
  {
    'alexghergh/nvim-tmux-navigation',
    event = 'VeryLazy',
    keys = {
      { '<M-h>', '<Cmd>NvimTmuxNavigateLeft<CR>', mode = { 'n', 'i', 'v', 't' } },
      { '<M-j>', '<Cmd>NvimTmuxNavigateDown<CR>', mode = { 'n', 'i', 'v', 't' } },
      { '<M-k>', '<Cmd>NvimTmuxNavigateUp<CR>', mode = { 'n', 'i', 'v', 't' } },
      { '<M-l>', '<Cmd>NvimTmuxNavigateRight<CR>', mode = { 'n', 'i', 'v', 't' } },
    },
    config = function()
      require('nvim-tmux-navigation').setup({
        disable_when_zoomed = true,
      })
    end,
  },
  {
    'folke/snacks.nvim',
    keys = {
      { '<leader>f', nil, desc = 'Find' },
      { '<leader>ff', function() require('snacks').picker.files() end, desc = 'Files' },
      { '<C-p>', function() require('snacks').picker.files() end, desc = 'Files' },
      { '<leader>fg', function() require('snacks').picker.grep() end, desc = 'Grep' },
      { '<leader>fb', function() require('snacks').picker.buffers() end, desc = 'Buffers' },
      { '<leader>fr', function() require('snacks').picker.recent() end, desc = 'Recent files' },
      { '<leader>fh', function() require('snacks').picker.help() end, desc = 'Help' },
      { '<leader>fs', function() require('snacks').picker.lsp_symbols() end, desc = 'Symbols' },
      { '<leader>fk', function() require('snacks').picker.keymaps() end, desc = 'Keymaps' },
    },
  },
}
