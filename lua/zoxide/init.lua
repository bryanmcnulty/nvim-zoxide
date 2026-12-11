---@class Zoxide
local M = {}

---@class Zoxide.Config
---@field exe string Zoxide executable name or path (default: "zoxide")
---@field cd nil|"cd"|"lcd"|"tcd"|fun(dir: string):boolean Change directory method (default: "tcd")

---@type Zoxide.Config
M.defaults = {
	exe = "zoxide",
	cd = "tcd",
}

---Running configuration, replaced by `setup()`
---@type Zoxide.Config
M.config = vim.deepcopy(M.defaults)

---Change directory and save target path to Zoxide database
---@param dir string Directory to navigate to
---@param opts Zoxide.Config? Plugin configuration options
---@return boolean ok
function M.cd(dir, opts)
	opts = vim.tbl_extend("force", M.config, opts or {})
	if vim.fn.executable(opts.exe) ~= 1 then
		M.err("Zoxide executable not found: " .. opts.exe)
		return false
	end
	if type(opts.cd) == "function" then
		return opts.cd(dir)
	elseif type(opts.cd) == "string" then
		if vim.tbl_contains({ "cd", "lcd", "tcd" }, opts.cd) then
			local ok, err = pcall(vim.cmd[opts.cd], dir)
			if not ok then
				M.err(tostring(err))
				return false
			end
			vim.system({ opts.exe, "add", "--", vim.fs.abspath(dir) }, function(out)
				if out.code ~= 0 then
					vim.schedule(function()
						M.err("Zoxide executable returned non-zero exit code: " .. out.code)
					end)
				end
			end)
			return true
		end
		M.err("Invalid change directory command: " .. opts.cd)
	else
		M.err("Invalid type for field cd: " .. type(opts.cd))
	end
	return false
end

---Change directory and save target path to Zoxide database
---@param dir string? Directory to navigate to
---@param opts Zoxide.Config? Plugin configuration options
function M.zoxide(dir, opts)
	if dir and dir ~= "" then
		return M.cd(dir, opts)
	end
	require("snacks.picker").zoxide({
		confirm = function(picker, item)
			picker:close()
			dir = item and item.file ~= "" and item.file or picker:filter().pattern
			if dir and dir ~= "" then
				M.cd(dir, opts)
			end
		end,
	})
end

---Raise error notification
---@param msg string Error message
---@param title string? Error notification title
---@private
function M.err(msg, title)
	title = title or "Zoxide error"
	vim.notify(msg, "error", { title = title })
end

---Setup plugin
---@param opts Zoxide.Config? Plugin configuration
function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", {}, M.defaults, opts or {})
	if vim.fn.exepath(M.config.exe) == "" then
		M.err("Zoxide executable not found: " .. M.config.exe)
	end
end

return M
