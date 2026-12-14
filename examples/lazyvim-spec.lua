return {
  {
    "bryanmcnulty/nvim-zoxide",
    dependencies = { "folke/snacks.nvim" },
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
    -- Defaults shown; `opts = {}` is equivalent.
    opts = {
      exe = "zoxide",
      cd = "tcd", -- "tcd" | "lcd" | "cd" | function(dir): boolean
    },
  },
}
