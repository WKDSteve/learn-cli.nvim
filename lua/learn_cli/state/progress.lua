---@module 'learn_cli.state.progress'
---@brief Speichert und lädt Fortschritt

local M = {}

local read = require("lib.nvim.fs.read")
local may_replace = require("lib.nvim.fs.may_replace")
local fs_json = require("lib.nvim.fs.json")
local json = require("lib.nvim.json")
local strip_bom = require("lib.lua.strings.core").strip_bom

local storage_file = vim.fn.stdpath("data") .. "/learn-cli-progress.json"

--- Warum das letzte Laden scheiterte. Solange das gilt, wird die Datei nicht ersetzt: was darin steht, ist nicht im
--- Speicher und nirgends gesichert.
---@type string|nil
local blocked = nil

--- Die zuletzt gemeldete Sicherung. `load` läuft bei jeder Abfrage, gemeldet wird einmal.
---@type string|nil
local told = nil

--- Ergänzt, was in `data` fehlt. Alles andere bleibt, auch unbekannte Felder.
---@param data table
---@param defaults table
---@return boolean ok # false: ein Feld hat einen falschen Typ und wurde ersetzt
local function fill(data, defaults)
  local ok = true
  for key, default in pairs(defaults) do
    local value = data[key]
    if value == nil or value == vim.NIL then
      data[key] = default
    elseif type(value) ~= type(default) then
      data[key] = default
      ok = false
    elseif type(default) == "table" then
      ok = fill(value, default) and ok
    end
  end
  return ok
end

---@param raw string
---@return table|nil data
---@return boolean whole # alles darin ist brauchbar
local function decode(raw)
  local data = json.decode((strip_bom(raw)))
  if type(data) ~= "table" then
    return nil, false
  end
  return data, fill(data, M.init_empty())
end

--- Ob die Datei ersetzt werden darf. Eine beschädigte wird dafür daneben gesichert (`<Datei>.corrupt`, `.corrupt.2`).
---@return boolean safe
---@return string|nil err
local function secure()
  local safe, backup, err = may_replace(storage_file, function(raw)
    return (select(2, decode(raw)))
  end)
  if backup and backup ~= told then
    told = backup
    vim.notify(
      ("Die Fortschrittsdatei ist beschädigt. Ihr Inhalt ist gesichert: %s"):format(backup),
      vim.log.levels.WARN
    )
  end
  return safe, err
end

--- Lädt gespeicherten Fortschritt. Eine beschädigte Datei wird daneben gesichert, dann beginnt er leer.
---@return table
function M.load()
  local raw = read(storage_file)
  local data, whole
  if raw then
    data, whole = decode(raw)
  end
  if whole then
    blocked = nil
    return data
  end

  local safe, err = secure()
  local reason = not safe and tostring(err) or nil
  if reason and reason ~= blocked then
    vim.notify(
      ("Fortschritt nicht geladen, und er wird nicht gespeichert: %s"):format(reason),
      vim.log.levels.ERROR
    )
  end
  blocked = reason
  return data or M.init_empty()
end

--- Speichert Fortschritt
---@param data table
---@return boolean ok
function M.save(data)
  local err = blocked
  if not err then
    local safe, why = secure()
    err = not safe and tostring(why) or nil
  end
  if err then
    vim.notify("Fortschritt nicht gespeichert: " .. err, vim.log.levels.ERROR)
    return false
  end
  local ok, write_err = fs_json.write(storage_file, data)
  if not ok then
    vim.notify("Fehler beim Speichern des Fortschritts: " .. tostring(write_err), vim.log.levels.ERROR)
  end
  return ok
end

--- Initialisiert leeren Fortschritt
---@return table
function M.init_empty()
  return {
    cycles = {},
    exercises = {},
    achievements = {},
    statistics = {
      total_time = 0,
      exercises_completed = 0,
      perfect_scores = 0,
      streak = 0,
      last_activity = nil,
    },
    level = 1,
    xp = 0,
  }
end

--- Holt Cycle-Fortschritt
---@param cycle_id string
---@return table progress
function M.get_cycle_progress(cycle_id)
  local data = M.load()
  return data.cycles[cycle_id] or {
    current_iteration = 1,
    current_day = 1,
    current_exercise = 1,
    completed = false,
  }
end

--- Speichert Cycle-Fortschritt
---@param cycle_id string
---@param progress table
function M.save_cycle_progress(cycle_id, progress)
  local data = M.load()
  data.cycles[cycle_id] = progress
  M.save(data)
end

--- Speichert Exercise-Ergebnis
---@param result table
function M.save_exercise_result(result)
  local data = M.load()

  -- Exercise hinzufügen
  table.insert(data.exercises, result)

  -- Statistiken updaten
  data.statistics.exercises_completed = data.statistics.exercises_completed + 1
  data.statistics.total_time = data.statistics.total_time + result.duration

  if result.score.percentage >= 100 then
    data.statistics.perfect_scores = data.statistics.perfect_scores + 1
  end

  -- Streak updaten
  local today = os.date("%Y-%m-%d")
  if data.statistics.last_activity ~= today then
    local yesterday = os.date("%Y-%m-%d", os.time() - 86400)
    if data.statistics.last_activity == yesterday then
      data.statistics.streak = data.statistics.streak + 1
    else
      data.statistics.streak = 1
    end
    data.statistics.last_activity = today
  end

  -- XP hinzufügen
  data.xp = data.xp + 25

  -- Level-Up prüfen
  local new_level = math.floor(data.xp / 250) + 1
  if new_level > data.level then
    data.level = new_level
    require("learn_cli.utils.notify").success(
      string.format("Level Up! Du bist jetzt Level %d 🎉", new_level)
    )
  end

  M.save(data)
end

--- Holt aktuelle Statistiken
---@return table statistics
function M.get_statistics()
  local data = M.load()
  return data.statistics
end

--- Holt aktuellen Level und XP
---@return integer level, integer xp
function M.get_level()
  local data = M.load()
  return data.level, data.xp
end

--- Holt alle Exercise-Ergebnisse
---@return table[] exercises
function M.get_all_exercises()
  local data = M.load()
  return data.exercises
end

--- Holt Exercise-Ergebnisse für einen Cycle
---@param cycle_id string
---@return table[] exercises
function M.get_cycle_exercises(cycle_id)
  local data = M.load()
  local filtered = {}

  for _, ex in ipairs(data.exercises) do
    if ex.cycle_id == cycle_id then
      table.insert(filtered, ex)
    end
  end

  return filtered
end

--- Reset Progress (für Testing)
function M.reset()
  M.load() -- ob die Datei jetzt ersetzt werden darf
  if M.save(M.init_empty()) then
    vim.notify("Progress wurde zurückgesetzt", vim.log.levels.INFO)
  end
end

return M
