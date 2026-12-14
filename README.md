# nvim-zoxide

Change Neovim's working directory with [zoxide](https://github.com/ajeetdsouza/zoxide).
Pick a directory from a [snacks.nvim](https://github.com/folke/snacks.nvim) picker,
or jump straight to one with `:Zoxide {dir}`. Every directory you change to is added
to the zoxide database, like running `z` in your shell.

## Requirements

- Neovim >= 0.11
- `zoxide` on your `$PATH` (or set `exe`)
- snacks.nvim with `picker` enabled (only for the picker; `:Zoxide {dir}` works without it)

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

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

See [`examples/lazyvim-spec.lua`](examples/lazyvim-spec.lua) for a complete spec.

## Usage

- `:Zoxide` opens the picker. Typing something that matches no entry and confirming
  changes to what you typed.
- `:Zoxide {dir}` changes to `{dir}` directly.

No keys are bound by default. Use the `<Plug>(zoxide-pick)` mapping (needs `remap = true`)
or call `require("zoxide").zoxide()`.

## Configuration

```lua
require("zoxide").setup({
  exe = "zoxide", -- zoxide executable name or full path
  cd = "tcd",     -- "tcd" | "lcd" | "cd" | function(dir): boolean
})
```

A `cd` function replaces the built-in behavior entirely, so the zoxide database is
**not** updated in that case.

## Lua API

```lua
require("zoxide").zoxide()                     -- open the picker
require("zoxide").zoxide("~/code")             -- change directory directly
require("zoxide").cd("~/code", { cd = "lcd" }) -- override config for this call
```

`cd()` returns `true` on success, `false` on failure.

## Help

`:checkhealth zoxide` checks your setup. `:help zoxide` has the full docs.

## Testing

```sh
make test                                          # clones plenary into .tests/ on first run
make test-file FILE=tests/zoxide/zoxide_spec.lua   # one spec
```

CI runs on Linux, macOS and Windows.
