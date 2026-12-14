vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

if vim.g.neovide then
  vim.g.neovide_cursor_animation_length = 0.04
  vim.opt.guifont = { 'JetBrainsMono Nerd Font', 'Sarabun', ':h11' }
end

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.clipboard = 'unnamedplus' -- Sync clipboard between OS and Neovim.
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

-- Fix rex-rune no scroll speed
vim.o.mousescroll = 'ver:1,hor:2'

vim.filetype.add({
  extension = { templ = 'templ', alloy = 'hcl' },
  pattern = {
    ['%.env%.[%w_.-]+'] = 'sh',
    ['.*/hypr/.*%.conf'] = 'hyprlang',
    ['.*%.yaml%.tpl'] = 'helm',
    ['.*%.tfvars%.example'] = 'terraform',
    ['.*%.sql%.tpl'] = 'sql',
  },
  filename = {
    ['Tiltfile'] = 'tiltfile',
    ['.env'] = 'sh',
  },
})

vim.diagnostic.config({
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
    end,
  },
})

-- Machine-specific settings (lua/config/local.lua, not in git)
if vim.uv.fs_stat(vim.fn.stdpath('config') .. '/lua/config/local.lua') then
  require('config.local')
end

-- Over SSH, or where local.lua sets vim.g.osc52_clipboard (a machine used remotely through Rex),
-- copy with OSC 52 so it reaches the client's clipboard. Paste reads Neovim's own last yank;
-- paste from the client's clipboard with the terminal's paste key instead.
if vim.env.SSH_TTY or vim.g.osc52_clipboard then
  local osc52 = require('vim.ui.clipboard.osc52')
  local function paste()
    return { vim.fn.split(vim.fn.getreg(''), '\n'), vim.fn.getregtype('') }
  end
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = { ['+'] = osc52.copy('+'), ['*'] = osc52.copy('*') },
    paste = { ['+'] = paste, ['*'] = paste },
  }
end
