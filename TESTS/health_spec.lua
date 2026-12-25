-- TESTS/health_spec.lua -- `:checkhealth learn_cli` with everything there, without lib.nvim and with a bad configuration.

return function(H)
  local eq, ok = H.eq, H.ok
  local config = require("learn_cli.config")
  local health = require("learn_cli.health")

  --- The report of one run as "level: message" lines.
  local function run()
    local saved, lines = {}, {}
    for _, level in ipairs({ "start", "ok", "info", "warn", "error" }) do
      saved[level] = vim.health[level]
      vim.health[level] = function(msg)
        lines[#lines + 1] = level .. ": " .. msg
      end
    end
    local passed, err = pcall(health.check)
    for level, fn in pairs(saved) do
      vim.health[level] = fn
    end
    ok(passed, err)
    return table.concat(lines, "\n")
  end

  local function has(report, text)
    ok(report:find(text, 1, true), ("the report says %q:\n%s"):format(text, report))
  end

  local function clean(report)
    eq(report:find("error: ", 1, true), nil, "no error:\n" .. report)
    eq(report:find("warn: ", 1, true), nil, "no warning:\n" .. report)
  end

  -- without setup()
  local default_path = config.exercises_path
  config.exercises_path = H.tmpdir() .. "/not/there/yet"
  local report = run()
  has(report, "info: setup() has not run")
  has(report, "warn: exercises_path does not exist yet")
  eq(vim.fn.isdirectory(config.exercises_path), 0, "the check creates nothing")
  config.exercises_path = default_path

  -- everything there
  local root = H.cycle("exercises:\n  - id: 1\n    title: A\n")
  H.notices(function()
    require("learn_cli").setup({ exercises_path = root })
  end)
  report = run()
  clean(report)
  has(report, "ok: Neovim >= 0.11")
  has(report, "ok: lib.nvim found")
  has(report, "ok: configuration is valid")
  has(report, "ok: setup() has run")
  has(report, "ok: exercises_path is writable")
  has(report, "ok: cycle_01 has exercises")

  -- lib.nvim is missing
  local names = {
    "lib.nvim.fs.read",
    "lib.nvim.fs.mkdirp",
    "lib.nvim.fs.create_exclusive",
    "lib.nvim.bindings.keymap",
    "lib.nvim.ui.kit",
  }
  local loaded = {}
  for _, name in ipairs(names) do
    loaded[name], package.loaded[name] = package.loaded[name], nil
    package.preload[name] = function()
      error("not installed")
    end
  end
  report = run()
  for _, name in ipairs(names) do
    package.preload[name], package.loaded[name] = nil, loaded[name]
    has(report, "error: lib.nvim: " .. name .. " cannot be loaded")
  end
  eq(report:find("ok: lib.nvim found", 1, true), nil, "lib.nvim is not reported as found")

  -- a bad configuration
  local file = H.tmpdir() .. "/a_file"
  H.write(file, "x")
  H.notices(function()
    require("learn_cli").setup({
      exercises_path = file,
      notify_level = "loud",
      keymaps = { next_exercize = "<F6>", prev_exercise = 5 },
    })
  end)
  report = run()
  has(report, "error: configuration: notify_level")
  has(report, 'error: configuration: keymaps: unknown name "next_exercize"')
  has(report, "error: configuration: keymaps.prev_exercise must be")
  has(report, "error: exercises_path is not a directory")
end
