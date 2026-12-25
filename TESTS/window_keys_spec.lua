-- TESTS/window_keys_spec.lua -- `dashboard_keys` and `exercise_keys` set the keys inside the windows.

return function(H)
  local eq, ok = H.eq, H.ok
  local root = H.cycle("exercises:\n  - id: 1\n    title: A\n")
  local dashboard = require("learn_cli.ui.dashboard")
  local view = require("learn_cli.ui.exercise_view")

  local function setup(opts)
    opts.exercises_path = root
    opts.keymaps = opts.keymaps or false
    return H.notices(function()
      require("learn_cli").setup(opts)
    end)
  end

  --- The buffer-local keys and the text of a freshly opened dashboard.
  local function open()
    dashboard.close()
    dashboard.open()
    local buf = vim.api.nvim_get_current_buf()
    local keys = {}
    for _, map in ipairs(vim.api.nvim_buf_get_keymap(buf, "n")) do
      keys[map.lhs] = true
    end
    return keys, table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
  end

  setup({})
  local keys, text = open()
  ok(keys.q and keys.n and keys.p, "the default keys")
  ok(text:find("q             - Close dashboard", 1, true), "the default row")
  eq(text:find("Toggle dashboard", 1, true), nil, "no row for a global key that is off")

  setup({ dashboard_keys = { close = "x", next_exercise = false }, keymaps = { toggle_dashboard = "<F5>" } })
  keys, text = open()
  eq(keys.x, true, "a moved key")
  eq(keys.q, nil, "its default is not bound")
  eq(keys.n, nil, "a dropped key")
  eq(keys.p, true, "the others keep their default")
  ok(text:find("x             - Close dashboard", 1, true), "the row names the moved key")
  eq(text:find("Next exercise", 1, true), nil, "no row for a dropped key")
  ok(text:find("<F5>          - Toggle dashboard", 1, true), "the row names the global key")

  setup({ dashboard_keys = false })
  keys = open()
  eq(next(keys), nil, "false: no key at all")

  local said = setup({ dashboard_keys = { quit = "x", close = 3 } })
  eq(#said, 2, "an unknown name and a wrong value are reported")
  keys = open()
  eq(keys.q, true, "the wrong value leaves the default")
  dashboard.close()

  -- two actions on one key: the one the user named keeps it, the other is reported and left unbound
  local function rhs_of(lhs)
    dashboard.close()
    dashboard.open()
    local map = vim.fn.maparg(lhs, "n", false, true)
    dashboard.close()
    local before, real = {}, vim.cmd
    local closed, real_close = false, dashboard.close
    vim.cmd = function(c)
      before[#before + 1] = c
    end
    dashboard.close = function()
      closed = true
    end
    map.callback()
    vim.cmd, dashboard.close = real, real_close
    return closed and "close" or before[1]
  end

  said = setup({ dashboard_keys = { close = "n" } })
  eq(#said, 1, "a taken key is reported")
  eq(rhs_of("n"), "close", "the key the user set wins over a default")
  text = select(2, open())
  eq(text:find("Next exercise", 1, true), nil, "no row for the action that lost its key")

  said = setup({ dashboard_keys = { prev_exercise = "q" } })
  eq(#said, 1, "taking the default of close is reported")
  eq(rhs_of("q"), "LearnCLIPrev", "... and the user's choice holds")

  said = setup({ dashboard_keys = { next_exercise = "<C-n>", prev_exercise = "<c-n>" } })
  eq(#said, 1, "two spellings of one key are one key")
  eq(rhs_of("<C-n>"), "LearnCLINext", "the first in order keeps it")

  said = setup({ dashboard_keys = { close = ("x"):rep(60) } })
  eq(#said, 1, "a key too long to map is reported")
  keys = open()
  eq(keys.q, true, "... and the default stays")

  setup({ dashboard_keys = { close = "\n" } })
  text = select(2, open())
  ok(text:find("<NL>", 1, true), "a control character is shown by its name")

  -- the global key may be a list: all of it is bound, so all of it is shown
  setup({ dashboard_keys = {}, keymaps = { toggle_dashboard = { "<F5>", "<F6>" } } })
  text = select(2, open())
  ok(text:find("<F5>, <F6>", 1, true), "the row names every global key")
  setup({})
  text = select(2, open())
  eq(text:find("Toggle dashboard", 1, true), nil, "no row once the global keys are off again")
  dashboard.close()

  local function view_keys()
    view.buf = vim.api.nvim_create_buf(false, true)
    view.setup_keymaps()
    local found = {}
    for _, map in ipairs(vim.api.nvim_buf_get_keymap(view.buf, "n")) do
      found[#found + 1] = map.lhs
    end
    vim.api.nvim_buf_delete(view.buf, { force = true })
    view.buf = nil
    return table.concat(found, " ")
  end

  setup({})
  eq(view_keys(), "r", "exercise view: the default")
  setup({ exercise_keys = { refresh = "R" } })
  eq(view_keys(), "R", "exercise view: moved")
  setup({ exercise_keys = false })
  eq(view_keys(), "", "exercise view: off")

  -- the config is shared by the specs: back to the defaults
  setup({ dashboard_keys = {}, exercise_keys = {} })
end
