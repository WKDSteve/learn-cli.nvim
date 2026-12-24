-- TESTS/exercise_key_order_spec.lua -- an exercise starts at its `-`, whichever key comes first.

return function(H)
  local eq = H.eq
  local loader = require("learn_cli.loader")

  local function load(lines)
    require("learn_cli.config").exercises_path = H.cycle(table.concat(lines, "\n") .. "\n")
    local out = {}
    for _, ex in ipairs(loader.load_exercises("cycle_01", 1, 1) or {}) do
      out[#out + 1] = ("%s=%s"):format(tostring(ex.id), tostring(ex.title))
    end
    return table.concat(out, " ")
  end

  eq(load({ "exercises:", "  - id: 1", "    title: A", "  - id: 2", "    title: B" }), "1=A 2=B", "id first")
  eq(load({ "exercises:", "  - id: 1", "    title: A", "  - title: B", "    id: 2" }), "1=A 2=B", "mixed")
  eq(load({ "exercises:", "  - title: A", "    id: 1", "  - title: B", "    id: 2" }), "1=A 2=B", "title first")
  eq(load({ "exercises:", "- title: A", "  id: 1", "- title: Grid: 4" }), "1=A nil=Grid: 4", "no indentation, no id")
  eq(
    load({
      "topics:",
      "  - grep",
      "exercises:",
      "  - title: A",
      "    id: 1",
      "    hints:",
      '      - "one: two"',
      "      - grep: three",
      "  - id: 2",
      "    title: B",
    }),
    "1=A 2=B",
    "other lists are no exercises"
  )

  -- a list of maps under another top-level key holds no exercises either, at whatever indentation
  eq(load({ "topics:", "  - name: grep", "exercises:", "  - id: 1", "    title: A" }), "1=A", "a list before them")
  eq(
    load({
      "exercises:",
      "  - id: 1",
      "    title: A",
      "references:",
      "  - https://example.org",
      "  - id: 9",
      "    title: B",
    }),
    "1=A",
    "a list after them"
  )
  eq(load({ "- title: A", "  id: 1" }), "1=A", "a bare list without the `exercises` key")
  eq(load({ "exercises: 1", "tasks:", "  - id: 1", "    title: A" }), "1=A", "a count is not that key")
end
