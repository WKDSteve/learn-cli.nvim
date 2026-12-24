-- TESTS/template_keeps_files_spec.lua -- creating a cycle that exists adds what is missing and keeps what is there.

return function(H)
  local eq, ok = H.eq, H.ok
  local root = H.tmpdir()
  local create = require("learn_cli.template_generator").create_cycle_template
  local opts = { cycle_name = "cycle_01", path = root, iterations = 1, days_per_iteration = 2 }

  eq(create(opts), true, "the first run")
  local cycle = root .. "/cycles/cycle_01"
  local mine = {
    [cycle .. "/metadata.yaml"] = "name: Mine\r\ndays: 2",
    [cycle .. "/iteration_1/day_01/exercises.yaml"] = "exercises:\n  - id: 1\n    title: My own\n",
    [cycle .. "/iteration_1/day_01/info_a.md"] = "",
    [root .. "/references/commands/grep.md"] = "my grep notes",
  }
  for path, text in pairs(mine) do
    H.write(path, text)
  end
  assert(os.remove(cycle .. "/iteration_1/day_02/info_b.md"))

  eq(create(opts), true, "the second run")
  for path, text in pairs(mine) do
    eq(H.read(path), text, "kept: " .. path:sub(#root + 1))
  end
  ok((H.read(cycle .. "/iteration_1/day_02/info_b.md") or ""):find("Day 2", 1, true), "a missing file is added")

  -- a file that cannot be made is still an error
  H.write(root .. "/file", "x")
  eq(create({ cycle_name = "c", path = root .. "/file" }), false, "a path below a file")
end
