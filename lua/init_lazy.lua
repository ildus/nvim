local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

local osc52 = require('vim.ui.clipboard.osc52')

-- Over SSH the OSC 52 paste query waits on a reply that often never arrives,
-- which stalls startup and `p`. Remember the last yank instead, so `p` still
-- works, while copy still emits OSC 52 to the local terminal.
local ssh_yank = { ['+'] = {}, ['*'] = {} }

local function copy(reg)
  local send = osc52.copy(reg)
  return function(lines, regtype)
    if os.getenv('SSH_TTY') ~= nil then
      ssh_yank[reg] = lines
    end
    send(lines, regtype)
  end
end

local function paste(reg)
  if os.getenv('SSH_TTY') ~= nil then
    return function()
      return ssh_yank[reg]
    end
  end
  return osc52.paste(reg)
end

vim.g.clipboard = {
  name = 'OSC 52',
  copy = {
    ['+'] = copy('+'),
    ['*'] = copy('*'),
  },
  paste = {
    ['+'] = paste('+'),
    ['*'] = paste('*'),
  },
}

if vim.g.loaded_clipboard_provider then
  vim.g.loaded_clipboard_provider = nil
  vim.cmd('runtime autoload/provider/clipboard.vim')
end

require("lazy").setup({
  'ressu/vim-xdg-cache',
  'ntpeters/vim-better-whitespace',
  'plasticboy/vim-markdown',
  "ibhagwan/fzf-lua",
  "dlyongemallo/diffview-plus.nvim",
  {
    'embear/vim-localvimrc',
    dependencies = { 'nvim-lua/plenary.nvim' }
  },
  {
    'folke/which-key.nvim',
    init = function()
      require("setup_wk")
    end
  },
  {
    "dhananjaylatkar/cscope_maps.nvim",
    dependencies = {
      "folke/which-key.nvim",
      "ibhagwan/fzf-lua",
    },
    opts = {
      skip_input_prompt = true,

      cscope = {
        picker = "fzf-lua",
        -- "true" does not open picker for single result, just JUMP
        skip_picker_for_single_result = true,
      }
    },
  },
  'justinmk/vim-syntax-extra',
  {
    'neovim/nvim-lspconfig',
    init = function()
      require("setup_lsp")
    end
  },
})
