-- Example lazy.nvim / LazyVim plugin spec for nvim-zoxide.
--
-- Drop this in `lua/plugins/zoxide.lua` (LazyVim) or add it to your lazy.nvim spec.

return {
  {
    "<user>/nvim-zoxide", -- replace with the repository you installed this from
    dependencies = { "folke/snacks.nvim" },

    -- Lazy-load: nothing runs until the command or key is used.
    cmd = "Zoxide",
    keys = {
      {
        "<leader>fz",
        function()
          require("zoxide").zoxide()
        end,
        desc = "Zoxide change directory",
      },
    },

    -- Passed to require("zoxide").setup(opts) by lazy.nvim.
    -- These are the defaults, so `opts = {}` is equivalent.
    opts = {
      exe = "zoxide", -- executable name or full path
      cd = "tcd", -- "tcd" | "lcd" | "cd" | function(dir): boolean
    },
  },
}

-- Developing locally? Point lazy.nvim at your checkout instead of the repository:
--
-- return {
--   {
--     dir = vim.fn.expand("~/Data/nvim-zoxide"),
--     name = "nvim-zoxide",
--     main = "zoxide",
--     dependencies = { "folke/snacks.nvim" },
--     cmd = "Zoxide",
--     opts = {},
--   },
-- }
--
-- Or use lazy.nvim's `dev` option: set `dev = { path = "~/Data", patterns = { "<user>" } }`
-- in `require("lazy").setup()` and `dev = true` on the spec above.
