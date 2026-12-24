-- TESTS/yaml_values_spec.lua -- quotes and comments in metadata.yaml and exercises.yaml.

return function(H)
  local eq = H.eq
  local loader = require("learn_cli.loader")
  local config = require("learn_cli.config")

  for _, nl in ipairs({ "\n", "\r\n" }) do
    for _, case in ipairs({
      { [[Find "error"]], [[Find "error"]], "a quote at the end belongs to a plain value" },
      { [["Find 'x'"]], [[Find 'x']], "the other quotes inside" },
      { [["Find \"x\" in C:\\d"]], [[Find "x" in C:\d]], "escapes in double quotes" },
      { [['it''s']], [[it's]], "a doubled single quote" },
      { [["a # b"   # note]], "a # b", "a comment behind a quoted value" },
      { "grep # note", "grep", "a comment behind a plain value" },
      { "a#b", "a#b", "no comment without a space" },
      { [["x"  ]], "x", "spaces behind the value" },
      { [["a" and "b"]], [["a" and "b"]], "not one quoted value: kept as written" },
      { [["grep '\.txt' \n"]], [[grep '\.txt' \n]], "other backslashes are kept" },
      { "a: b", "a: b", "a colon in the value" },
      { "# note", "", "only a comment" },
      { "", "", "nothing" },
    }) do
      local yaml = "exercises:\n  - id: 1\n    title: " .. case[1] .. "\n    command: x\n"
      local meta = "description: " .. case[1] .. "\ndays: 5   # five\niterations: '2' # two\n"
      config.exercises_path = H.cycle((yaml:gsub("\n", nl)), (meta:gsub("\n", nl)))
      eq(assert(loader.load_exercises("cycle_01", 1, 1))[1].title, case[2], "exercise: " .. case[3])
      local data = assert(loader.load_cycle_metadata("cycle_01"))
      eq(data.description, case[2], "metadata: " .. case[3])
      eq(data.days, 5, "days with a comment")
      eq(data.iterations, 2, "quoted iterations with a comment")
    end
  end
end
