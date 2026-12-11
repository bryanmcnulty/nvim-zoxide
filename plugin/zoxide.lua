if vim.g.loaded_zoxide_nvim then
	return
end
vim.g.loaded_zoxide_nvim = true

-- Commands live here (not in setup()) so lazy.nvim's `cmd` trigger can find them.
vim.api.nvim_create_user_command("Zoxide", function(args)
	require("zoxide").zoxide(args.fargs[1])
end, { nargs = "?", complete = "dir", desc = "Change to selected directory via Zoxide" })

-- <Plug> mapping; no default key is bound.
vim.keymap.set("n", "<Plug>(zoxide-pick)", function()
	require("zoxide").zoxide()
end, { desc = "Zoxide change directory" })
