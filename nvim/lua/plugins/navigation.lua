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
}
