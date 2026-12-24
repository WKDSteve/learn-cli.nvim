-- TESTS/exercise_ids_spec.lua -- every exercise of a day can be reached, whatever its id is.

return function(H)
  local eq = H.eq
  local state = require("learn_cli.state")

  local function titles(yaml)
    require("learn_cli.config").exercises_path = H.cycle(yaml)
    state.reset_progress()
    local seen = {}
    repeat
      local ex = state.get_current_exercise()
      seen[#seen + 1] = ex and ex.title or "-"
    until not state.next_exercise()
    return table.concat(seen, " ")
  end

  eq(titles("exercises:\n  - id: 1\n    title: A\n  - id: 2\n    title: B\n"), "A B", "1, 2")
  eq(titles("exercises:\n  - id: 2\n    title: B\n  - id: 3\n    title: C\n"), "B C", "the first one was deleted")
  eq(titles("exercises:\n  - id: 10\n    title: A\n  - id: 20\n    title: B\n"), "A B", "ids with gaps")
  eq(titles('exercises:\n  - id: "1"\n    title: A\n  - id: find-1\n    title: B\n'), "A B", "ids that are text")
end
