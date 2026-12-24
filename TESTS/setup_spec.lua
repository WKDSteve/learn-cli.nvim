-- TESTS/setup_spec.lua -- the plugin loads and setup() brings up its commands, keymaps and first exercise.

return function(H)
  local eq, ok = H.eq, H.ok

  vim.g.loaded_learn_cli = nil
  vim.cmd.runtime("plugin/learn_cli.lua")
  eq(vim.g.loaded_learn_cli, 1, "plugin/learn_cli.lua is sourced")

  local root = H.cycle(table.concat({
    "exercises:",
    "  - id: 1",
    '    title: "First"',
    "    command: grep",
    "  - id: 2",
    '    title: "Second"',
    "    command: find",
    "",
  }, "\n"))

  local learn = require("learn_cli")
  local said = H.notices(function()
    learn.setup({ exercises_path = root })
  end)
  eq(#said, 0, "a setup() without a problem says nothing: " .. vim.inspect(said))

  for _, name in ipairs({ "Dashboard", "Next", "Prev", "Info", "Reset", "CreateCycle" }) do
    eq(vim.fn.exists(":LearnCLI" .. name), 2, ":LearnCLI" .. name .. " exists")
  end
  ok(vim.fn.maparg("<leader>ld", "n") ~= "", "the dashboard key is bound")

  eq(learn.get_progress().total_exercises, 2, "both exercises are loaded")
  eq(require("learn_cli.state").get_current_exercise().title, "First", "the first exercise is current")

  local problem = H.notices(function()
    learn.setup({ exercises_path = root .. "/missing" })
  end)
  ok(
    vim.iter(problem):any(function(n)
      return n.level == vim.log.levels.WARN
    end),
    "a problem is still warned about: " .. vim.inspect(problem)
  )
end
