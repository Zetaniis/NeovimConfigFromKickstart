-- SETTINGS

-- Unified clipboard
vim.opt.clipboard = "unnamed,unnamedplus"

local is_ssh = os.getenv("SSH_CONNECTION") ~= nil or os.getenv("SSH_CLIENT") ~= nil
if is_ssh then
    vim.g.clipboard = {
      name = 'OSC 52',
      copy = {
        ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
        ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
      },
      paste = {
        ['+'] = function() return { {}, '' } end,
        ['*'] = function() return { {}, '' } end,  },
    }
end

-- Make line numbers default, with relative line distance to cursor
vim.wo.number = true
vim.wo.relativenumber = true

-- Enable the use of mouse in vim
vim.o.mouse = 'a'


vim.o.breakindent = true

-- Save undo history
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or capital in search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.wo.signcolumn = 'yes'

-- CursorHold and other idle-time features.
vim.o.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.ttimeoutlen = 100

-- Set completeopt to have a better completion experience
vim.o.completeopt = 'menuone,noselect'

-- NOTE: You should make sure your terminal supports this
vim.o.termguicolors = true


vim.o.tabstop = 4 -- A TAB character looks like 4 spaces
vim.o.softtabstop = 4 -- Number of spaces inserted instead of a TAB character
vim.o.shiftwidth = 4 -- Number of spaces inserted when indenting
vim.o.expandtab = true -- Pressing the TAB key will insert spaces instead of a TAB character


vim.opt.incsearch = true
-- Preview substitutions live, as you type!
vim.o.inccommand = 'split'


-- making some space on the end of the file
vim.opt.scrolloff = 8

-- open help command in the right vertical window
vim.cmd([[:cabbrev h vert bo help ]])

-- h and l wrap on ends of the line
vim.cmd([[set whichwrap+=h,l]])

-- vertsplit new window to the right
vim.opt.splitright = true

vim.g.have_nerd_font = false

-- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s)
vim.o.confirm = true


-- Autocompletion
vim.opt.completeopt = {"menu", "menuone", "noinsert"}


-- diagnostics
vim.diagnostic.config({
  virtual_text = { spacing = 2, source = "if_many" },
  float = {source = "if_many" },
  severity_sort = true,
})