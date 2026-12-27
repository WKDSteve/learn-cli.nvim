-- TESTS/health_no_exercises_spec.lua -- `:checkhealth` does not report exercises for a file that holds none.

return function(H)
  local ok = H.ok
  local config = require("learn_cli.config")
  local health = require("learn_cli.health")

  local before = config.exercises_path
  local saved, lines = {}, {}
  for _, level in ipairs({ "start", "ok", "info", "warn", "error" }) do
    saved[level] = vim.health[level]
    vim.health[level] = function(msg)
      lines[#lines + 1] = level .. ": " .. msg
    end
  end
  local passed, err = pcall(function()
    for _, text in ipairs({ "", "# nothing yet\n" }) do
      lines = {}
      config.exercises_path = H.cycle(text)
      health.check()
      local report = table.concat(lines, "\n")
      ok(not report:find("ok: cycle_01 has exercises", 1, true), "no success:\n" .. report)
      ok(report:find("warn: no exercises to load", 1, true), "a warning:\n" .. report)
    end
  end)
  for level, fn in pairs(saved) do
    vim.health[level] = fn
  end
  config.exercises_path = before
  if not passed then
    error(err, 0)
  end
end
