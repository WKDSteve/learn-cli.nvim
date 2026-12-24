-- TESTS/config_home_path_spec.lua -- `exercises_path = "~/..."` means the home directory.

return function(H)
  local eq = H.eq
  local config = require("learn_cli.config")
  local home = H.cycle("exercises:\n  - id: 1\n    title: T\n")
  vim.env.HOME, vim.env.USERPROFILE = home, home

  local said = H.notices(function()
    config.setup({ exercises_path = "~/" })
  end)
  eq(#said, 0, "the directory is found")
  eq(vim.fn.isdirectory(config.get_cycle_path("cycle_01")), 1, "the cycle is found")
  eq((require("learn_cli.state").init()), true, "the cycle is loaded")

  H.notices(function()
    config.setup({ exercises_path = home .. "/$x" })
  end)
  eq(config.exercises_path, home .. "/$x", "a dollar sign in a path is kept")
end
