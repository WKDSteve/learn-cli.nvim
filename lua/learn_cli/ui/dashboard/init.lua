---@module 'learn_cli.ui.dashboard'
---@brief Main dashboard UI for learn_cli.nvim

local M = {}

-- Forward declarations
local validate_handles
local keybinding_lines
local generate_content
local create_buffer
local create_window

-- State
---@type integer?
local buf = nil
---@type integer?
local win = nil
---@type boolean
local is_open = false

--- Validate and clean up invalid handles
---@return nil
validate_handles = function()
  if buf and not vim.api.nvim_buf_is_valid(buf) then
    buf = nil
  end

  if win and not vim.api.nvim_win_is_valid(win) then
    win = nil
  end

  if win and buf then
    local ok, win_buf = pcall(vim.api.nvim_win_get_buf, win)
    if not ok or win_buf ~= buf then
      win = nil
    end
  end

  -- The window may have been closed by `:q` or `<C-w>c` instead of M.close().
  is_open = win ~= nil
end

--- The global keys the dashboard toggle is really bound to: `keymaps` also takes a list.
---@return string|nil
local function toggle_keys()
  local found = {}
  for _, entry in ipairs(require('lib.nvim.bindings.keymap').registered('learn-cli')) do
    if entry.name == 'toggle_dashboard' and entry.bound then
      found[#found + 1] = entry.lhs
    end
  end
  return #found > 0 and table.concat(found, ', ') or nil
end

--- The cheat-sheet rows: the keys as configured, a dropped key has no row.
---@return string[]
keybinding_lines = function()
  local config = require('learn_cli.config')
  local rows = {
    { config.dashboard_keys.close, 'Close dashboard' },
    { config.dashboard_keys.next_exercise, 'Next exercise' },
    { config.dashboard_keys.prev_exercise, 'Previous exercise' },
    { toggle_keys(), 'Toggle dashboard' },
    { ':LearnCLIInfo', 'Show cycle info' },
    { ':LearnCLIReset', 'Reset progress' },
  }

  local lines = {}
  for _, row in ipairs(rows) do
    local key, desc = row[1], row[2]
    if type(key) == 'string' then
      -- A literal control character would break the line: show its name.
      if key:find('%c') then
        key = vim.fn.keytrans(vim.keycode(key))
      end
      -- Padded by display width: a key may be longer than the column.
      local head = ' ' .. key .. string.rep(' ', math.max(1, 14 - vim.fn.strdisplaywidth(key))) .. '- ' .. desc
      lines[#lines + 1] = '│' .. head .. string.rep(' ', math.max(0, 57 - vim.fn.strdisplaywidth(head))) .. '│'
    end
  end
  return lines
end

--- Generate dashboard content
---@return string[]
generate_content = function()
  local state = require('learn_cli.state')
  local info = state.get_cycle_info()
  local progress = state.get_progress()
  local exercise = state.get_current_exercise()

  local lines = {
    '╔══════════════════════════════════════════════════════════╗',
    '║                    LEARN CLI DASHBOARD                   ║',
    '╚══════════════════════════════════════════════════════════╝',
    '',
    '┌─ Cycle Information ─────────────────────────────────────┐',
    string.format('│ Name: %-49s │', info.name),
    string.format('│ Description: %-43s │', info.description),
    string.format('│ Difficulty: %-44s │', info.difficulty),
    '└─────────────────────────────────────────────────────────┘',
    '',
    '┌─ Progress ──────────────────────────────────────────────┐',
  }

  -- Progress bar
  local day_pct = progress.total_days > 0
    and (progress.current_day / progress.total_days)
    or 0
  local bar_width = 40
  local filled = math.floor(day_pct * bar_width)
  local bar = string.rep('━', filled) .. string.rep('─', bar_width - filled)

  table.insert(lines, string.format('│ Day: %d/%d %s │',
    progress.current_day,
    progress.total_days,
    bar
  ))
  table.insert(lines, string.format('│ Iteration: %d/%d %-41s │',
    progress.current_iteration,
    progress.total_iterations,
    ''
  ))
  table.insert(lines, string.format('│ Exercise: %d/%d %-42s │',
    progress.current_exercise,
    progress.total_exercises,
    ''
  ))
  table.insert(lines, '└─────────────────────────────────────────────────────────┘')
  table.insert(lines, '')

  -- Current exercise
  if exercise then
    table.insert(lines, '┌─ Current Exercise ──────────────────────────────────────┐')
    table.insert(lines, string.format('│ Title: %-49s │', exercise.title or 'Untitled'))
    table.insert(lines, string.format('│ Command: %-47s │', exercise.command or 'N/A'))
    table.insert(lines, string.format('│ Difficulty: %-44s │', exercise.difficulty or 'N/A'))
    table.insert(lines, '│                                                         │')
    table.insert(lines, '│ Description:                                            │')

    local desc = exercise.description or 'No description'
    -- Cut between characters: half of an umlaut would be shown as `<c3>`.
    for i = 0, vim.fn.strchars(desc) - 1, 50 do
      local chunk = vim.fn.strcharpart(desc, i, 50)
      table.insert(lines, string.format('│   %-52s │', chunk))
    end

    table.insert(lines, '└─────────────────────────────────────────────────────────┘')
  else
    table.insert(lines, '┌─ Current Exercise ──────────────────────────────────────┐')
    table.insert(lines, '│ No exercise loaded                                      │')
    table.insert(lines, '│                                                         │')
    table.insert(lines, '│ Create a cycle: :LearnCLICreateCycle cycle_01           │')
    table.insert(lines, '└─────────────────────────────────────────────────────────┘')
  end

  table.insert(lines, '')
  table.insert(lines, '┌─ Keybindings ───────────────────────────────────────────┐')
  vim.list_extend(lines, keybinding_lines())
  table.insert(lines, '└─────────────────────────────────────────────────────────┘')

  return lines
end

--- Create dashboard buffer
---@return integer
create_buffer = function()
  local b = vim.api.nvim_create_buf(false, true)

  vim.api.nvim_set_option_value('bufhidden', 'wipe', { buf = b })
  vim.api.nvim_set_option_value('buftype', 'nofile', { buf = b })
  vim.api.nvim_set_option_value('swapfile', false, { buf = b })
  vim.api.nvim_set_option_value('filetype', 'learn_cli_dashboard', { buf = b })
  vim.api.nvim_set_option_value('modifiable', false, { buf = b })

  -- Buffer-local keymaps
  local opts = { noremap = true, silent = true, buffer = b }
  local keys = require('learn_cli.config').dashboard_keys
  local actions = {
    close = function() M.close() end,
    next_exercise = function() vim.cmd('LearnCLINext') end,
    prev_exercise = function() vim.cmd('LearnCLIPrev') end,
  }
  for name, rhs in pairs(actions) do
    if keys[name] then
      vim.keymap.set('n', keys[name], rhs, opts)
    end
  end

  return b
end

--- Create dashboard window
---@param b integer Buffer handle
---@return integer
create_window = function(b)
  local width = 60
  local height = 30

  local w = vim.api.nvim_open_win(b, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    style = 'minimal',
    border = 'rounded',
  })

  vim.api.nvim_set_option_value('cursorline', true, { win = w })
  vim.api.nvim_set_option_value('wrap', false, { win = w })

  return w
end

--- Refresh dashboard content
---@return nil
function M.refresh()
  validate_handles()

  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  local lines = generate_content()

  vim.api.nvim_set_option_value('modifiable', true, { buf = buf })
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value('modifiable', false, { buf = buf })
end

--- Open dashboard
---@return nil
function M.open()
  validate_handles()

  if is_open and win and vim.api.nvim_win_is_valid(win) then
    return
  end

  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    buf = create_buffer()
  end

  win = create_window(buf)
  is_open = true

  M.refresh()
end

--- Close dashboard
---@return nil
function M.close()
  validate_handles()

  if win and vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_win_close, win, true)
  end

  win = nil
  is_open = false
end

--- Toggle dashboard
---@return nil
function M.toggle()
  validate_handles()

  if is_open then
    M.close()
  else
    M.open()
  end
end

return M
