# nvim-zoxide

Change Neovim's working directory with [zoxide](https://github.com/ajeetdsouza/zoxide).
Pick a directory from a [snacks.nvim](https://github.com/folke/snacks.nvim)
picker, or jump straight to one with `:Zoxide {dir}`. Every directory you change to
is added to the zoxide database, just like running `z` in your shell.

## Requirements

- Neovim >= 0.11 (uses `vim.system()` and `vim.fs.abspath()`)
- [zoxide](https://github.com/ajeetdsouza/zoxide) on your `$PATH` (or set `exe`)
- [snacks.nvim](https://github.com/folke/snacks.nvim) with the `picker` enabled (only needed
  for the interactive picker; `:Zoxide {dir}` works without it)

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim) / LazyVim:

```lua
{
  "bryanmcnulty/nvim-zoxide",
  dependencies = { "folke/snacks.nvim" },
  cmd = "Zoxide",
  keys = {
    { "<leader>fz", function() require("zoxide").zoxide() end, desc = "Zoxide change directory" },
  },
  opts = {},
}
```

`opts` is passed to `require("zoxide").setup(opts)` by lazy.nvim, so `opts = {}` is
enough to use the defaults. See [`examples/lazyvim-spec.lua`](examples/lazyvim-spec.lua)
for a complete spec, including how to load a local checkout while developing.

## Usage

| Command         | Description                                                         |
| --------------- | ------------------------------------------------------------------- |
| `:Zoxide`       | Open the zoxide picker and change to the selected directory         |
| `:Zoxide {dir}` | Change to `{dir}` directly (tab-completes directories)              |

If you type something into the picker that doesn't match an entry, confirming
it changes to what you typed.

### Keymaps

No keys are bound by default. The plugin provides one `<Plug>` mapping,
`<Plug>(zoxide-pick)`, which opens the picker. `<Plug>` mappings must be recursive,
so remember `remap = true`:

```lua
vim.keymap.set("n", "<leader>fz", "<Plug>(zoxide-pick)", { remap = true, desc = "Zoxide change directory" })
```

Or skip `<Plug>` and call the function:

```lua
vim.keymap.set("n", "<leader>fz", function() require("zoxide").zoxide() end, { desc = "Zoxide change directory" })
```

## Configuration

Defaults:

```lua
require("zoxide").setup({
  exe = "zoxide", -- zoxide executable name or full path
  cd = "tcd",     -- "tcd" | "lcd" | "cd" | function(dir): boolean
})
```

| Option | Default    | Description                                                                 |
| ------ | ---------- | --------------------------------------------------------------------------- |
| `exe`  | `"zoxide"` | Name or path of the zoxide executable                                       |
| `cd`   | `"tcd"`    | How to change directory: `:tcd` (tab-local), `:lcd` (window-local), `:cd` (global), or a function |

When `cd` is a function it receives the directory and must return `true` on
success. It replaces the built-in behavior entirely, so the zoxide database is
**not** updated for you in that case.

## Lua API

```lua
local zoxide = require("zoxide")

zoxide.zoxide()          -- open the picker
zoxide.zoxide("~/code")  -- change directory directly
zoxide.cd("~/code", { cd = "lcd" }) -- change directory, overriding config for this call
```

`cd()` returns `true` on success and `false` on failure. Errors are reported with
`vim.notify()`.

## Troubleshooting

Run `:checkhealth zoxide` to verify the Neovim version, the zoxide executable,
your `cd` setting and the snacks picker.

## Help

Once installed, `:help zoxide` shows the full documentation.

## Layout

- `lua/zoxide/init.lua` – the module: `setup()`, `cd()`, `zoxide()`
- `lua/zoxide/health.lua` – `:checkhealth zoxide`
- `plugin/zoxide.lua` – registers `:Zoxide` and `<Plug>(zoxide-pick)`
- `doc/zoxide.txt` – `:help zoxide`
- `examples/lazyvim-spec.lua` – example lazy.nvim spec

## Testing

Tests use [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)'s busted runner.

```sh
make test                                          # clones plenary into .tests/ on first run
make test-file FILE=tests/zoxide/zoxide_spec.lua   # run a single spec
PLENARY_DIR=~/.local/share/nvim/lazy/plenary.nvim make test   # reuse an existing checkout
```
