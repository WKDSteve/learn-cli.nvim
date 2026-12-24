-- TESTS/dashboard_text_spec.lua -- a long description is wrapped between characters.

return function(H)
  local eq, ok = H.eq, H.ok
  local state = require("learn_cli.state")
  local dashboard = require("learn_cli.ui.dashboard")

  local function description(text)
    require("learn_cli.config").exercises_path = H.cycle("exercises:\n  - id: 1\n    title: A\n    description: " .. text .. "\n")
    state.reset_progress()
    dashboard.open()
    local out, inside = {}, false
    for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
      ok(vim.fn.strtrans(line) == line, "no broken character in: " .. vim.fn.strtrans(line))
      if inside and line:find("└", 1, true) == 1 then
        break
      elseif inside then
        out[#out + 1] = vim.trim((line:gsub("^│", ""):gsub("│$", "")))
      end
      inside = inside or line:find("Description:  ", 1, true) ~= nil and line:find("No description", 1, true) == nil
    end
    dashboard.close()
    return out
  end

  local text = "x" .. ("ä"):rep(60)
  local lines = description(text)
  eq(table.concat(lines), text, "umlauts: nothing is lost")
  eq(#lines, 2, "umlauts: 50 characters a line")

  text = ("a"):rep(100)
  lines = description(text)
  eq(table.concat(lines), text, "ascii: nothing is lost")
  eq(#lines, 2, "ascii: 50 characters a line")
end
