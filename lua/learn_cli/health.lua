---@module 'learn_cli.health'
---@brief :checkhealth learn_cli
---@description
--- Reads only: nothing is written, no process is started and nothing is fetched.
--- Works without setup() and without lib.nvim.

local M = {}

local MIN_NVIM = "0.11"

--- The lib.nvim modules the commands and keymaps run on, with what fails without each.
local LIB_MODULES = {
  { "lib.nvim.fs.read", "exercises, info files and cycle metadata cannot be read" },
  { "lib.nvim.fs.mkdirp", ":LearnCLICreateCycle cannot create the cycle folders" },
  { "lib.nvim.fs.create_exclusive", ":LearnCLICreateCycle cannot write the template files" },
  { "lib.nvim.bindings.keymap", "setup() cannot bind the global keymaps and the dashboard cannot be drawn" },
  { "lib.nvim.ui.kit", ":LearnCLIReset cannot ask for confirmation" },
}

--- The actions `keymaps` can name (see user_actions/keymaps.lua).
local KEYMAP_ACTIONS = { toggle_dashboard = true, next_exercise = true, prev_exercise = true }

---@return nil
local function check_nvim()
  if vim.fn.has("nvim-" .. MIN_NVIM) == 1 then
    vim.health.ok("Neovim >= " .. MIN_NVIM)
  else
    vim.health.error("Neovim " .. MIN_NVIM .. "+ required", { "Upgrade Neovim" })
  end
end

---@return nil
local function check_dependencies()
  local missing = false
  for _, entry in ipairs(LIB_MODULES) do
    local name, effect = entry[1], entry[2]
    if not pcall(require, name) then
      missing = true
      vim.health.error(("lib.nvim: %s cannot be loaded: %s"):format(name, effect), {
        'Install "StefanBartl/lib.nvim" and list it as a dependency of learn-cli.nvim',
      })
    end
  end
  if not missing then
    vim.health.ok("lib.nvim found")
  end

  if pcall(require, "lyaml") then
    vim.health.ok("lyaml found (optional YAML library)")
  else
    vim.health.info("lyaml not installed (optional): the built-in YAML parsing is used")
  end

  vim.health.ok("no external programs needed")
end

--- What is wrong with the options in effect. A value setup() rejected never gets here:
--- setup() keeps the default for it.
---@param config table
---@return string[]
local function config_problems(config)
  local problems = {}

  if type(config.exercises_path) ~= "string" or config.exercises_path == "" then
    problems[#problems + 1] = "exercises_path must be a path"
  end
  if type(config.auto_open_dashboard) ~= "boolean" then
    problems[#problems + 1] = "auto_open_dashboard must be true or false"
  end

  local level = config.notify_level
  if not vim.tbl_contains(vim.tbl_values(vim.log.levels), level) then
    problems[#problems + 1] = "notify_level must be one of vim.log.levels, got " .. vim.inspect(level)
  end

  if type(config.keymaps) == "table" then
    local names = vim.tbl_keys(config.keymaps)
    table.sort(names, function(a, b)
      return tostring(a) < tostring(b)
    end)
    for _, name in ipairs(names) do
      local lhs = config.keymaps[name]
      if not KEYMAP_ACTIONS[name] then
        problems[#problems + 1] = ('keymaps: unknown name "%s"'):format(tostring(name))
      elseif lhs ~= false and type(lhs) ~= "string" and type(lhs) ~= "table" then
        problems[#problems + 1] = ("keymaps.%s must be a key, a list of keys or false"):format(name)
      end
    end
  end

  return problems
end

---@return table|nil config
local function check_config()
  local loaded, config = pcall(require, "learn_cli.config")
  if not loaded then
    vim.health.error("learn_cli.config cannot be loaded: " .. tostring(config))
    return nil
  end

  local problems = config_problems(config)
  if #problems == 0 then
    vim.health.ok("configuration is valid")
  else
    for _, problem in ipairs(problems) do
      vim.health.error("configuration: " .. problem, { "Fix it in require('learn_cli').setup({ ... })" })
    end
  end

  if vim.fn.exists(":LearnCLIDashboard") == 2 then
    vim.health.ok("setup() has run (:LearnCLIDashboard is registered)")
  else
    vim.health.info("setup() has not run: the values checked here are the defaults")
  end

  return config
end

--- Whether `dir` can be written into, asked without writing: "ok", "missing" (not there yet,
--- but it can be created), "readonly" or "not_a_directory".
---@param dir string
---@return "ok"|"missing"|"readonly"|"not_a_directory"
local function folder_state(dir)
  local uv = vim.uv or vim.loop
  local path, stat = dir, uv.fs_stat(dir)
  while not stat do
    local parent = vim.fs.dirname(path)
    if not parent or parent == path then
      return "readonly"
    end
    path = parent
    stat = uv.fs_stat(path)
  end
  if stat.type ~= "directory" then
    return "not_a_directory"
  end
  if not uv.fs_access(path, "W") then
    return "readonly"
  end
  return path == dir and "ok" or "missing"
end

---@param label string
---@param dir string
---@param effect string what fails when it cannot be written
---@param create string|nil how a missing folder comes to be; nil: its absence is no problem
---@return "ok"|"missing"|"readonly"|"not_a_directory"
local function check_folder(label, dir, effect, create)
  local state = folder_state(dir)
  if state == "ok" then
    vim.health.ok(("%s is writable: %s"):format(label, dir))
  elseif state == "missing" and create then
    vim.health.warn(("%s does not exist yet: %s"):format(label, dir), { create })
  elseif state == "missing" then
    vim.health.info(("%s does not exist yet, it can be created: %s"):format(label, dir))
  elseif state == "readonly" then
    vim.health.warn(("%s is not writable: %s (%s)"):format(label, dir, effect))
  else
    vim.health.error(("%s is not a directory: %s (%s)"):format(label, dir, effect))
  end
  return state
end

---@param config table
---@return nil
local function check_files(config)
  if type(config.exercises_path) ~= "string" or config.exercises_path == "" then
    return -- reported with the configuration
  end

  local state = check_folder(
    "exercises_path",
    config.exercises_path,
    ":LearnCLICreateCycle cannot write there",
    "Run :LearnCLICreateCycle cycle_01"
  )
  check_folder("data folder", vim.fn.stdpath("data"), "the progress file cannot be saved")

  -- setup() loads this cycle; without it the dashboard has nothing to show.
  if state == "ok" then
    local first = config.get_cycle_path("cycle_01") .. "/iteration_1/day_01/exercises.yaml"
    local usable = vim.fn.filereadable(first) == 1
    local why = "cannot be read"
    -- A readable file may still hold nothing to load. Without lib.nvim (reported above) it is not parsed.
    if usable and pcall(require, "lib.nvim.fs.read") then
      local exercises, err = require("learn_cli.loader").load_exercises("cycle_01", 1, 1)
      usable, why = exercises ~= nil, tostring(err)
    end
    if usable then
      vim.health.ok("cycle_01 has exercises for its first day")
    else
      vim.health.warn(("no exercises to load: %s (%s)"):format(first, why), {
        "Run :LearnCLICreateCycle cycle_01, or add exercises to the file",
      })
    end
  end
end

---@return nil
function M.check()
  vim.health.start("learn_cli.nvim")

  check_nvim()
  check_dependencies()
  local config = check_config()
  if config then
    check_files(config)
  end
end

return M
