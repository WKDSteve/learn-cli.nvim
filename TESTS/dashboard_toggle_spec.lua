-- TESTS/dashboard_toggle_spec.lua -- one toggle opens the dashboard, however it was closed before.

return function(H)
  local eq = H.eq
  require("learn_cli.config").exercises_path = H.cycle("exercises:\n  - id: 1\n    title: A\n")
  local dashboard = require("learn_cli.ui.dashboard")

  local function shown()
    local n = 0
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "learn_cli_dashboard" then
        n = n + 1
      end
    end
    return n
  end

  dashboard.toggle()
  eq(shown(), 1, "open")
  dashboard.toggle()
  eq(shown(), 0, "closed by the toggle")
  dashboard.toggle()
  eq(shown(), 1, "open again")
  vim.cmd("quit")
  eq(shown(), 0, "closed by :q")
  dashboard.toggle()
  eq(shown(), 1, "one toggle opens it after :q")
  dashboard.open()
  eq(shown(), 1, "open() twice is one window")
  dashboard.close()
  eq(shown(), 0, "closed")
end
