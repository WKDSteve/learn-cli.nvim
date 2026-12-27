-- TESTS/bom_files_spec.lua -- a UTF-8 BOM (Windows editors) hides neither the first key nor the first exercise.

return function(H)
  local eq = H.eq
  local bom = string.char(0xEF, 0xBB, 0xBF)
  local config = require("learn_cli.config")
  local loader = require("learn_cli.loader")

  local before = config.exercises_path
  config.exercises_path = H.cycle(bom .. "- id: 1\n  title: A\n- id: 2\n  title: B\n", bom .. "days: 14\n")
  local exercises = loader.load_exercises("cycle_01", 1, 1)
  local metadata = loader.load_cycle_metadata("cycle_01")
  config.exercises_path = before

  eq(exercises and #exercises, 2, "the first exercise is there")
  eq(exercises and exercises[1].title, "A", "with its fields")
  eq(metadata and metadata.days, 14, "the key on the first line is read")
end
