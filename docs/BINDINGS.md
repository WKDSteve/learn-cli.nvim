# learn-cli.nvim — Binding Cheatsheet

Every keymap, user command and autocommand `learn-cli.nvim` defines.

## Global Keymaps

Installed by `setup()`, declared in
[`user_actions/keymaps.lua`](../lua/learn_cli/user_actions/keymaps.lua) through
[`lib.nvim.bindings.keymap`](https://github.com/StefanBartl/lib.nvim).

| lhs | mode | action | desc |
| --- | --- | --- | --- |
| `<leader>ld` | n | `toggle_dashboard` | toggle the dashboard |
| `<leader>ln` | n | `next_exercise` | next exercise |
| `<leader>lp` | n | `prev_exercise` | previous exercise |

`keymaps` in `setup()` overrides them by action name: a string moves a key,
`false` drops one, `keymaps = false` binds none.

```lua
require("learn_cli").setup({
  keymaps = { next_exercise = "<leader>xn", prev_exercise = false },
})
```

## User Commands

Registered by `setup()` in
[`user_actions/commands.lua`](../lua/learn_cli/user_actions/commands.lua).

| name | args | desc |
| --- | --- | --- |
| `:LearnCLIDashboard` | | Toggle the dashboard |
| `:LearnCLINext` | | Move to the next exercise of the day |
| `:LearnCLIPrev` | | Move to the previous exercise of the day |
| `:LearnCLIInfo` | | Show the current cycle and position |
| `:LearnCLIReset` | | Go back to the first exercise of the first day (asks first) |
| `:LearnCLICreateCycle` | `<name> [path]` | Create a cycle template; `<Tab>` offers `cycle_01` to `cycle_03` |

## Window Keymaps

Buffer-local, bound when the window is opened.

### Dashboard

Set by `dashboard_keys` in `setup()`; `false` for one name (or for the whole
table) leaves it unbound.

| lhs | mode | name | action |
| --- | --- | --- | --- |
| `q` | n | `close` | Close the dashboard |
| `n` | n | `next_exercise` | `:LearnCLINext` |
| `p` | n | `prev_exercise` | `:LearnCLIPrev` |

The confirmation of `:LearnCLIReset` is a `lib.nvim.ui.kit` dialog with that
library's keys.

### Exercise view and info reader

No command or keymap opens these two windows yet.

| window | lhs | mode | action |
| --- | --- | --- | --- |
| exercise view | `r` | n | Redraw (`exercise_keys.refresh`, `false` for none) |
| info reader | `<CR>` | n | Close |
| info reader | `q` / `<Esc>` | n | Close (from the `lib.nvim.ui.kit` viewer) |

The text of the exercise view also names `<leader>ls`, `<leader>lh`,
`<leader>lS` and `<leader>lq`. The plugin does not bind them.

## Autocommands

The plugin creates none of its own.
