-- TESTS/first_cycle_spec.lua -- the Quick Start of the README: no cycle yet, create one, work with it.

return function(H)
  local eq, ok = H.eq, H.ok
  local root = H.tmpdir()
  local learn = require("learn_cli")

  local function screen()
    return table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  end

  H.notices(function()
    learn.setup({ exercises_path = root })
    eq(learn.get_progress().total_exercises, 0, "nothing to load yet")
    vim.cmd("LearnCLIDashboard")
    ok(screen():find("No exercise loaded", 1, true), "the open dashboard says so")
    vim.cmd("LearnCLICreateCycle cycle_01")
  end)

  eq(learn.get_progress().total_exercises, 2, "the exercises of the new cycle are loaded")
  eq(learn.get_progress().total_days, 7, "and its metadata")
  ok(screen():find("Basic Pattern Search", 1, true), "the open dashboard shows the first exercise")

  -- creating another cycle does not move the user
  H.notices(function()
    vim.cmd("LearnCLINext")
    vim.cmd("LearnCLICreateCycle cycle_02")
  end)
  eq(learn.get_progress().current_exercise, 2, "the position is kept")
  require("learn_cli.ui.dashboard").close()
end
