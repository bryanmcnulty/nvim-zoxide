local M = {}

---Run with `:checkhealth zoxide`
function M.check()
	local zoxide = require("zoxide")
	local config = zoxide.config
	local health = vim.health

	health.start("zoxide: Neovim")
	if vim.fn.has("nvim-0.11") == 1 then
		health.ok("Neovim >= 0.11")
	else
		health.error("Neovim >= 0.11 is required (vim.fs.abspath)", "Upgrade Neovim")
	end

	health.start("zoxide: executable")
	local exe = config.exe
	if type(exe) ~= "string" or exe == "" then
		health.error("`exe` must be a non-empty string, got: " .. vim.inspect(exe))
	elseif vim.fn.executable(exe) ~= 1 then
		health.error(
			"Executable not found: " .. exe,
			{ "Install zoxide: https://github.com/ajeetdsouza/zoxide", "Or set `exe` to its full path" }
		)
	else
		health.ok("Found " .. vim.fn.exepath(exe))
		local ok, res = pcall(function()
			return vim.system({ exe, "--version" }, { text = true }):wait(2000)
		end)
		if ok and res.code == 0 then
			health.ok(vim.trim(res.stdout))
		else
			health.warn("Could not read `" .. exe .. " --version`")
		end
	end

	health.start("zoxide: configuration")
	local cd = config.cd
	if type(cd) == "function" then
		health.ok("`cd` is a custom function")
		health.info("The zoxide database is not updated automatically with a custom `cd` function")
	elseif vim.tbl_contains({ "cd", "lcd", "tcd" }, cd) then
		health.ok("`cd` = " .. cd)
	else
		health.error(
			"Invalid `cd`: " .. vim.inspect(cd),
			'Use "tcd", "lcd", "cd", or a function(dir): boolean'
		)
	end

	health.start("zoxide: picker")
	if pcall(require, "snacks.picker") then
		health.ok("snacks.picker is available")
	else
		health.warn(
			"snacks.picker not found; `:Zoxide` without an argument will not work",
			{ 'Add "folke/snacks.nvim" to the plugin dependencies', ":Zoxide {dir} works without it" }
		)
	end
end

return M
