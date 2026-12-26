# 🎓 learn-cli.nvim

Work through your own CLI exercise cycles directly in Neovim: a dashboard shows the exercises of a day, stored as YAML and Markdown files on disk. Scoring, hints, progress tracking and spaced repetition are planned and not active yet.

## Table of content

  - [✨ Features](#features)
  - [📦 Installation](#installation)
    - [Using [lazy.nvim](https://github.com/folke/lazy.nvim)](#using-lazynvimhttpsgithubcomfolkelazynvim)
    - [Using [packer.nvim](https://github.com/wbthomason/packer.nvim)](#using-packernvimhttpsgithubcomwbthomasonpackernvim)
  - [🚀 Quick Start](#quick-start)
  - [⚙️ Configuration](#configuration)
    - [Default Configuration](#default-configuration)
  - [🎮 Usage](#usage)
    - [Commands](#commands)
    - [Default Keymaps](#default-keymaps)
  - [📚 Creating Custom Exercises](#creating-custom-exercises)
  - [🔄 Creating Cycles](#creating-cycles)
  - [📊 Scoring System](#scoring-system)
  - [🎯 Difficulty Progression](#difficulty-progression)
  - [🧠 Learning Principles](#learning-principles)
    - [Spaced Repetition](#spaced-repetition)
    - [Progressive Difficulty](#progressive-difficulty)
    - [Active Recall](#active-recall)
    - [Deliberate Practice](#deliberate-practice)
  - [🔍 Built-in Exercises](#built-in-exercises)
  - [🤝 Contributing](#contributing)
  - [📝 License](#license)
  - [🙏 Acknowledgments](#acknowledgments)
  - [📮 Support](#support)

---

## ✨ Features

- 🎯 **Cycles**: exercises organised in iterations and days
- 🖥️ **Dashboard**: the current cycle, day and exercise; step through the exercises
- 📁 **Template generator**: scaffolds a cycle with exercises, info files and command references
- 🔧 **Customizable**: your own exercises, cycles and keys

Not active yet (code exists, no command reaches it): scoring, mastery levels, hints, adaptive
target times, exercise files and saved progress. [docs/FEATURES.md](docs/FEATURES.md) describes
what works.

## 📦 Installation

Requires [lib.nvim](https://github.com/StefanBartl/lib.nvim) — used for
reading and creating files, the keymaps and the reset dialog.

`:checkhealth learn_cli` reports whether Neovim, lib.nvim, the configuration and
the exercises folder are in order.

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  'StefanBartl/learn-cli.nvim',
  dependencies = { "StefanBartl/lib.nvim" },
  config = function()
    require('learn_cli').setup({
      -- Your configuration here
    })
  end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  'StefanBartl/learn-cli.nvim',
  requires = { "StefanBartl/lib.nvim" },
  config = function()
    require('learn_cli').setup()
  end
}
```

## 🚀 Quick Start

1. Install the plugin
2. Create your first cycle: `:LearnCLICreateCycle cycle_01`
3. Run `:LearnCLIDashboard` to open the dashboard
4. Navigate exercises with `:LearnCLINext` / `:LearnCLIPrev`
5. See the [Usage Guide](docs/users/USAGE-GUIDE.md) for the file layout

## ⚙️ Configuration

### Default Configuration

```lua
require('learn_cli').setup({
  -- Path to your exercises/cycles directory
  exercises_path = vim.fn.stdpath('config') .. '/exercises',

  -- Auto-open dashboard on startup
  auto_open_dashboard = false,

  -- Notification level
  notify_level = vim.log.levels.INFO,

  -- Keymaps
  keymaps = {
    next_exercise = '<leader>ln',
    prev_exercise = '<leader>lp',
    toggle_dashboard = '<leader>ld',
  },

  -- Keys inside the dashboard window
  dashboard_keys = {
    close = 'q',
    next_exercise = 'n',
    prev_exercise = 'p',
  },

  -- Keys inside the exercise view (not reachable by a command yet)
  exercise_keys = {
    refresh = 'r',
  },
})
```

## 🎮 Usage

### Commands

| Command | Description |
|---------|-------------|
| `:LearnCLIDashboard` | Toggle the dashboard |
| `:LearnCLINext` | Move to the next exercise |
| `:LearnCLIPrev` | Move to the previous exercise |
| `:LearnCLIInfo` | Show current cycle information |
| `:LearnCLIReset` | Go back to the first exercise of the first day (asks first) |
| `:LearnCLICreateCycle <name> [path]` | Generate a new cycle template with full directory structure |

See the [Usage Guide](docs/users/USAGE-GUIDE.md) for the generated file structure and programmatic API (`get_progress()`, `open_dashboard()`, `create_cycle()`).

### Default Keymaps

- `<leader>ld` - Toggle dashboard
- `<leader>ln` - Next exercise
- `<leader>lp` - Previous exercise

All three are configurable via `keymaps` in `setup()`.

Every keymap, command and window key in one reference: [Bindings cheatsheet](docs/BINDINGS.md).

Inside the dashboard, `q` closes it and `n` / `p` step through the exercises.
`dashboard_keys` moves these keys; `false` for one name (or for the whole table)
leaves it unbound. A key two actions ask for is bound once (the one you named
wins over a default) and reported.

## 📚 Creating Custom Exercises

Exercises live as YAML files inside a cycle's day folder (`exercises_path/cycles/<cycle>/iteration_N/day_NN/exercises.yaml`):

```yaml
# Day 1 Exercises
exercises:
  - id: 1
    title: "Basic Pattern Search"
    difficulty: easy
    command: grep
    description: "Search for a pattern in files"
    hints:
      - "Use grep with -r for recursive search"
      - "Use -n to show line numbers"
    solution: "grep -rn 'pattern' /path"
```

Each exercise is read as one `key: value` per line; nested lists such as `hints:` are not read yet. Learning material for a day goes into `info_a.md` through `info_d.md` in the same folder, and command references into `references/commands/<command>.md`; no window shows either of them yet.

## 🔄 Creating Cycles

Use the built-in template generator to scaffold a new cycle's full directory structure (metadata, iterations, days, exercise YAML, info files, and command references):

```vim
:LearnCLICreateCycle my_cycle [path]
```

Or programmatically:

```lua
local ok, err = require('learn_cli').create_cycle('my_cycle')
```

Then edit the generated `metadata.yaml` (name, description, iterations, days, topics) and `exercises.yaml` files to customize the cycle. See the [Usage Guide](docs/users/USAGE-GUIDE.md) for the full generated file layout.

## 📊 Scoring System

> Planned, not active: no command starts an exercise or records a score yet.

Your score for each exercise is calculated based on:

1. **Base Score**: 100 points (default)
2. **Hint Penalties**: -10 points per hint used
3. **Time Bonuses**: Up to +20 points for fast completion
4. **Time Penalties**: Up to -10 points for slow completion
5. **Completion Bonus**: +10 points for finishing

**Mastery Level** is calculated from your recent performance (last 5 attempts) and improves with:
- High scores
- Consistency (completing all recent attempts)
- Experience (total attempts)

## 🎯 Difficulty Progression

> Planned, not active.

Exercises are tagged with difficulty levels:

- 🟢 **Beginner**: Basic commands and simple flags
- 🟡 **Intermediate**: Combined flags and pipes
- 🟠 **Advanced**: Complex scenarios and edge cases
- 🔴 **Expert**: Optimization and advanced patterns

The plugin suggests difficulty progression based on your mastery level:
- ≥80% mastery → Suggested to move up
- <40% mastery → Suggested to review easier exercises

## 🧠 Learning Principles

> Planned, not active: these describe where the plugin is meant to go.

### Spaced Repetition
- Revisit exercises after intervals
- Reinforces memory through practice
- Tracks time since last attempt

### Progressive Difficulty
- Start with basics, build to advanced
- Prerequisites ensure proper foundation
- Adaptive timing adjusts to your pace

### Active Recall
- Practice in real terminal environment
- No passive reading - hands-on learning
- Immediate feedback on attempts

### Deliberate Practice
- Focused exercises on specific skills
- Measurable progress tracking
- Challenging but achievable targets

## 🔍 Built-in Exercises

None are loaded: create a cycle with `:LearnCLICreateCycle` and edit its files. A first set of
`grep` exercises lies in `lua/learn_cli/data/exercises/`, not yet used by the plugin.

## 🤝 Contributing

Contributions are welcome! Please check out the [Developer README](docs/devs/DEV-README.md) for guidelines on:

- Adding new exercises
- Improving the scoring algorithm
- Extending the UI
- Writing tests

## 📝 License

MIT License - see [LICENSE](LICENSE) for details

## 🙏 Acknowledgments

- Inspired by command-line learning tools and spaced repetition systems
- Built with Neovim's powerful Lua API
- Thanks to the Neovim community for feedback and contributions

## 📮 Support

- 🐛 [Report Issues](https://github.com/StefanBartl/learn-cli.nvim/issues)
- 💡 [Feature Requests](https://github.com/StefanBartl/learn-cli.nvim/issues)
- 📖 [Documentation](https://github.com/StefanBartl/learn-cli.nvim/wiki)

---

**Happy Learning! 🚀**
