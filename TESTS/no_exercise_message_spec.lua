-- TESTS/no_exercise_message_spec.lua -- with nothing loaded, next/prev do not claim an end of the day.

return function(H)
  local eq = H.eq
  local state = require("learn_cli.state")
  require("learn_cli.user_actions.commands").setup()

  local real = state.get_current_exercise
  local moves = { next = state.next_exercise, prev = state.prev_exercise }
  state.get_current_exercise = function()
    return nil
  end
  state.next_exercise = function()
    return false
  end
  state.prev_exercise = state.next_exercise
  local passed, err = pcall(function()
    for _, command in ipairs({ "LearnCLINext", "LearnCLIPrev" }) do
      local said = H.notices(function()
        vim.cmd(command)
      end)
      eq(said[1] and said[1].msg, "No exercise loaded", command)
      eq(said[1] and said[1].level, vim.log.levels.WARN, command .. " warns")
    end
  end)
  state.get_current_exercise = real
  state.next_exercise, state.prev_exercise = moves.next, moves.prev
  if not passed then
    error(err, 0)
  end
end
