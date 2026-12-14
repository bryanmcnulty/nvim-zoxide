local zoxide = require("zoxide")

-- Fake `zoxide` executable that logs its arguments to $ZOXIDE_TEST_LOG.
local tmp = vim.fn.tempname()
vim.fn.mkdir(tmp, "p")
local is_win = vim.fn.has("win32") == 1
local fake_exe = tmp .. (is_win and "/fake-zoxide.cmd" or "/fake-zoxide")
local log_file = tmp .. "/log"
vim.fn.writefile(
	is_win and { "@echo %*>>\"%ZOXIDE_TEST_LOG%\"" } or { "#!/bin/sh", 'printf "%s\\n" "$*" >> "$ZOXIDE_TEST_LOG"' },
	fake_exe
)
vim.fn.setfperm(fake_exe, "rwxr-xr-x")
vim.env.ZOXIDE_TEST_LOG = log_file

local function read_log()
	local lines = vim.fn.filereadable(log_file) == 1 and vim.fn.readfile(log_file) or {}
	return vim.tbl_map(function(l)
		return (l:gsub("\\", "/"):gsub("%s+$", "")) -- unverified: cmd.exe echo output on Windows
	end, lines)
end

describe("zoxide", function()
	local orig_cwd, orig_err, errors

	before_each(function()
		orig_cwd = vim.fn.getcwd()
		orig_err = zoxide.err
		errors = {}
		zoxide.err = function(msg)
			table.insert(errors, msg)
		end
		vim.fn.delete(log_file)
		zoxide.setup({ exe = fake_exe })
	end)

	after_each(function()
		zoxide.err = orig_err
		vim.cmd.cd(orig_cwd)
		package.loaded["snacks.picker"] = nil
	end)

	describe("setup()", function()
		it("uses defaults when called without options", function()
			zoxide.setup()
			assert.are.same(zoxide.defaults, zoxide.config)
		end)

		it("merges user options over defaults", function()
			zoxide.setup({ exe = fake_exe, cd = "lcd" })
			assert.are.equal(fake_exe, zoxide.config.exe)
			assert.are.equal("lcd", zoxide.config.cd)
		end)

		it("does not mutate defaults", function()
			zoxide.setup({ cd = "cd" })
			assert.are.equal("tcd", zoxide.defaults.cd)
		end)

		it("reports a missing executable", function()
			zoxide.setup({ exe = "definitely-not-a-real-zoxide" })
			assert.are.equal(1, #errors)
			assert.matches("not found", errors[1])
		end)
	end)

	describe("cd()", function()
		for _, cmd in ipairs({ "cd", "lcd", "tcd" }) do
			it("changes directory with " .. cmd .. " and adds it to the database", function()
				local ok = zoxide.cd(tmp, { cd = cmd })
				assert.is_true(ok)
				assert.are.same({}, errors)
				assert.are.equal(vim.fn.resolve(tmp), vim.fn.resolve(vim.fn.getcwd()))
				assert.is_true(vim.wait(2000, function()
					return #read_log() > 0
				end))
				assert.are.same({ (("add -- " .. vim.fs.abspath(tmp)):gsub("\\", "/")) }, read_log())
			end)
		end

		it("calls a custom cd function and returns its result", function()
			local got
			local ok = zoxide.cd(tmp, {
				cd = function(dir)
					got = dir
					return false
				end,
			})
			assert.is_false(ok)
			assert.are.equal(tmp, got)
		end)

		it("fails when the executable is missing", function()
			assert.is_false(zoxide.cd(tmp, { exe = "definitely-not-a-real-zoxide" }))
			assert.matches("not found", errors[1])
			assert.are.equal(orig_cwd, vim.fn.getcwd())
		end)

		it("rejects an invalid cd command", function()
			assert.is_false(zoxide.cd(tmp, { cd = "chdir" }))
			assert.matches("Invalid change directory command", errors[1])
		end)

		it("rejects an invalid cd type", function()
			assert.is_false(zoxide.cd(tmp, { cd = 42 }))
			assert.matches("Invalid type", errors[1])
		end)

		it("reports a nonexistent directory without touching the database", function()
			assert.is_false(zoxide.cd(tmp .. "/missing"))
			assert.are.equal(1, #errors)
			vim.wait(200)
			assert.are.same({}, read_log())
		end)
	end)

	describe("zoxide()", function()
		it("changes directory directly when given a path", function()
			assert.is_true(zoxide.zoxide(tmp))
			assert.are.equal(vim.fn.resolve(tmp), vim.fn.resolve(vim.fn.getcwd()))
		end)

		it("opens the snacks picker without a path and cds on confirm", function()
			local picker_opts
			package.loaded["snacks.picker"] = {
				zoxide = function(opts)
					picker_opts = opts
				end,
			}
			zoxide.zoxide()
			assert.is_function(picker_opts and picker_opts.confirm)

			local closed = false
			local picker = {
				close = function()
					closed = true
				end,
				filter = function()
					return { pattern = "" }
				end,
			}
			picker_opts.confirm(picker, { file = tmp })
			assert.is_true(closed)
			assert.are.equal(vim.fn.resolve(tmp), vim.fn.resolve(vim.fn.getcwd()))
		end)

		it("falls back to the typed pattern when no item is selected", function()
			local picker_opts
			package.loaded["snacks.picker"] = {
				zoxide = function(opts)
					picker_opts = opts
				end,
			}
			zoxide.zoxide("")
			picker_opts.confirm({
				close = function() end,
				filter = function()
					return { pattern = tmp }
				end,
			}, nil)
			assert.are.equal(vim.fn.resolve(tmp), vim.fn.resolve(vim.fn.getcwd()))
		end)
	end)

	describe(":Zoxide", function()
		it("is defined by plugin/zoxide.lua", function()
			assert.are.equal(2, vim.fn.exists(":Zoxide"))
		end)

		it("changes directory to its argument", function()
			vim.cmd("Zoxide " .. vim.fn.fnameescape(tmp))
			assert.are.equal(vim.fn.resolve(tmp), vim.fn.resolve(vim.fn.getcwd()))
		end)
	end)
end)
