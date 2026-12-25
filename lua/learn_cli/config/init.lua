---@module 'learn_cli.config'
---@brief Configuration management for learn_cli.nvim
---@description
--- Handles user configuration with defaults and validation.
--- No nested 'options' table - direct field access.

local M = {}

-- Default configuration values
M.exercises_path = vim.fn.stdpath('config') .. '/exercises'
M.auto_open_dashboard = false
M.notify_level = vim.log.levels.INFO

---@type table<string, string|false>|false
M.keymaps = {
  next_exercise = '<leader>ln',
  prev_exercise = '<leader>lp',
  toggle_dashboard = '<leader>ld',
}

--- The keys inside the plugin's own windows (buffer-local). `false` leaves a key unbound.
local window_defaults = {
  dashboard_keys = { close = 'q', next_exercise = 'n', prev_exercise = 'p' },
  exercise_keys = { refresh = 'r' },
}

---@type table<string, string|false>
M.dashboard_keys = vim.deepcopy(window_defaults.dashboard_keys)
---@type table<string, string|false>
M.exercise_keys = vim.deepcopy(window_defaults.exercise_keys)

--- Apply `dashboard_keys` / `exercise_keys`: a string moves a key, `false` drops it (or all of them).
--- An unknown name or a value that is no key is reported and leaves the default.
---@param option 'dashboard_keys'|'exercise_keys'
---@param user any
---@return nil
local function set_window_keys(option, user)
  if user == nil then
    return
  end

  local function warn(msg)
    vim.notify(msg, vim.log.levels.WARN, { title = 'Learn CLI' })
  end

  local defaults = window_defaults[option]
  local keys = vim.deepcopy(defaults)

  if user == false then
    for name in pairs(keys) do
      keys[name] = false
    end
  elseif type(user) == 'table' then
    for name, lhs in pairs(user) do
      if defaults[name] == nil then
        warn(string.format('%s: unknown name "%s"', option, tostring(name)))
      elseif lhs == false or (type(lhs) == 'string' and lhs ~= '') then
        keys[name] = lhs
      else
        warn(string.format('%s.%s must be a key or false', option, name))
      end
    end
  else
    warn(option .. ' must be a table or false')
  end

  M[option] = keys
end

--- Setup configuration with user options
---@param user_config? LearnCLI.UserConfig
---@return nil
function M.setup(user_config)
  if not user_config then
    return
  end

  -- Type guards
  if type(user_config) ~= 'table' then
    vim.notify(
      'learn_cli.setup() expects a table',
      vim.log.levels.ERROR,
      { title = 'Learn CLI' }
    )
    return
  end

  -- Merge user config
  if user_config.exercises_path then
    if type(user_config.exercises_path) == 'string' then
      -- `~` is expanded here: neither isdirectory() nor io.open() does it.
      M.exercises_path = vim.fs.normalize(user_config.exercises_path, { expand_env = false })
    end
  end

  if user_config.auto_open_dashboard ~= nil then
    if type(user_config.auto_open_dashboard) == 'boolean' then
      M.auto_open_dashboard = user_config.auto_open_dashboard
    end
  end

  if user_config.notify_level then
    M.notify_level = user_config.notify_level
  end

  if user_config.keymaps == false then
    M.keymaps = false -- no global keymaps, see user_actions/keymaps.lua
  elseif user_config.keymaps then
    if type(user_config.keymaps) == 'table' then
      M.keymaps = vim.tbl_extend('force', M.keymaps or {}, user_config.keymaps)
    end
  end

  set_window_keys('dashboard_keys', user_config.dashboard_keys)
  set_window_keys('exercise_keys', user_config.exercise_keys)

  -- Validate exercises path
  if vim.fn.isdirectory(M.exercises_path) == 0 then
    vim.notify(
      string.format('Exercises path does not exist: %s', M.exercises_path),
      vim.log.levels.WARN,
      { title = 'Learn CLI' }
    )
  end
end

--- Get full path to cycles directory
---@return string
function M.get_cycles_path()
  return M.exercises_path .. '/cycles'
end

--- Get full path to specific cycle
---@param cycle_name string
---@return string
function M.get_cycle_path(cycle_name)
  return M.exercises_path .. '/cycles/' .. cycle_name
end

--- Get full path to references directory
---@return string
function M.get_references_path()
  return M.exercises_path .. '/references'
end

return M
