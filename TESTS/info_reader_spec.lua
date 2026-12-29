-- TESTS/info_reader_spec.lua -- the info reader is a module that opens and closes its window.

return function(H)
  local eq, ok = H.eq, H.ok
  local reader = require("learn_cli.ui.info_reader")
  eq(type(reader), "table", "require returns the module")

  local closed = 0
  reader.show("# Title", function()
    closed = closed + 1
  end)
  local win = reader.win
  ok(win and vim.api.nvim_win_is_valid(win), "show opens a window")
  eq(vim.api.nvim_buf_get_lines(reader.buf, 0, 1, false)[1], "# Title", "with the content")

  reader.close()
  ok(not vim.api.nvim_win_is_valid(win), "close closes it")
  eq(reader.win, nil, "and forgets it")
  vim.wait(2000, function()
    return closed > 0
  end, 10)
  eq(closed, 1, "the callback runs once")
end
