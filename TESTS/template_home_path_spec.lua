-- TESTS/template_home_path_spec.lua -- a cycle created below "~/..." lands in the home directory.

return function(H)
  local eq = H.eq
  local home, cwd = H.tmpdir(), H.tmpdir()
  vim.env.HOME, vim.env.USERPROFILE = home, home
  -- a literal "~" directory would be created below the current directory
  vim.cmd.cd({ vim.fn.fnameescape(cwd), magic = { file = false } })

  local made = require("learn_cli.template_generator").create_cycle_template({
    cycle_name = "c1",
    path = "~/my exercises",
    iterations = 1,
    days_per_iteration = 1,
  })
  eq(made, true, "created")
  eq(vim.fn.filereadable(home .. "/my exercises/cycles/c1/metadata.yaml"), 1, "below the home directory")
  eq(#vim.fn.readdir(cwd), 0, "nothing in the current directory")
end
