-- TESTS/info_files_spec.lua -- a day with fewer than four info files is normal and says nothing.

return function(H)
  local eq = H.eq
  local config = require("learn_cli.config")
  local loader = require("learn_cli.loader")
  config.exercises_path = H.cycle("exercises:\n  - id: 1\n    title: A\n")
  assert(os.remove(config.exercises_path .. "/cycles/cycle_01/iteration_1/day_01/info_c.md"))

  local files
  local said = H.notices(function()
    files = loader.load_info_files("cycle_01", 1, 1)
  end)
  eq(files.a, "# info\n", "the files that are there are loaded")
  eq(files.c, nil, "the missing one is not")
  eq(#said, 0, "no message at the default notify_level")

  config.notify_level = vim.log.levels.DEBUG
  said = H.notices(function()
    loader.load_info_files("cycle_01", 1, 1)
  end)
  eq(#said, 1, "one message with notify_level = DEBUG")
end
