-- Minimal init for running the test suite headlessly.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
local plenary = vim.env.PLENARY_DIR or (root .. "/.tests/plenary.nvim")

vim.opt.runtimepath:prepend(root)
vim.opt.runtimepath:prepend(plenary)
vim.opt.swapfile = false

vim.cmd.runtime("plugin/plenary.vim")
vim.cmd.runtime("plugin/zoxide.lua")
