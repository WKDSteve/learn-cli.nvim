-- TESTS/progress_file_spec.lua -- the progress file: a damaged one is kept beside it and said once, one that can neither
-- be read nor kept is not written over, and valid JSON without some of the fields is no error and loses nothing.

return function(H)
  local eq, ok = H.eq, H.ok
  local data_home = H.tmpdir()
  local real_home = vim.env.XDG_DATA_HOME
  vim.env.XDG_DATA_HOME = data_home
  local dir = vim.fs.normalize(vim.fn.stdpath("data"))
  local file = dir .. "/learn-cli-progress.json"
  vim.fn.mkdir(dir, "p")

  --- The module of a fresh session.
  local function session()
    package.loaded["learn_cli.state.progress"] = nil
    return require("learn_cli.state.progress")
  end
  local function backups()
    local out = {}
    for name in vim.fs.dir(dir) do
      if vim.startswith(name, "learn-cli-progress.json.corrupt") then
        out[#out + 1] = dir .. "/" .. name
      end
    end
    table.sort(out)
    return out
  end
  local function clean()
    vim.fn.delete(file, "rf")
    for _, path in ipairs(backups()) do
      vim.fn.delete(path, "rf")
    end
  end
  local result = { cycle_id = "cycle_01", duration = 5, score = { percentage = 100 } }

  local passed, err = pcall(function()
    -- no file: empty, without a word
    local progress = session()
    local said = H.notices(function()
      eq(progress.get_statistics().exercises_completed, 0, "a missing file is an empty progress")
    end)
    eq(#said, 0, "a missing file says nothing")

    -- damaged: kept, said once, then a new beginning
    local broken = '{"xp": 900, "level": 4, "exercises": ['
    H.write(file, broken)
    said = H.notices(function()
      progress.get_level()
      progress.get_statistics()
      progress.save_exercise_result(result)
      progress.get_level()
    end)
    eq(#backups(), 1, "one backup")
    eq(H.read(backups()[1]), broken, "with the bytes of the damaged file")
    eq(#said, 1, "said once")
    ok(said[1].msg:find(vim.fs.basename(backups()[1]), 1, true), "with the name of the backup")
    eq(select(2, progress.get_level()), 25, "the new progress is saved")

    -- the same damaged file in the next session, and another one: neither backup is lost
    clean()
    H.write(file, broken)
    H.notices(session().load)
    H.notices(session().load)
    eq(#backups(), 1, "no second backup of the same bytes")
    H.write(file, "other")
    H.notices(session().load)
    eq(#backups(), 2, "another content has its own")
    eq(H.read(file .. ".corrupt"), broken, "the first is untouched")

    -- the backup fails: nothing is written over the file
    clean()
    H.write(file, broken)
    package.loaded["lib.nvim.fs.may_replace"] = function()
      return false, nil, "no space"
    end
    progress = session()
    package.loaded["lib.nvim.fs.may_replace"] = nil
    said = H.notices(function()
      progress.load()
      progress.load()
      eq(#H.notices(function()
        progress.save_exercise_result(result)
        progress.reset()
      end), 2, "each refused save says so, and no reset is claimed")
    end)
    eq(#said, 1, "the reason is said once")
    eq(H.read(file), broken, "the file is as it was")

    -- cannot be read (a folder stands there): the same
    clean()
    vim.fn.mkdir(file, "p")
    progress = session()
    said = H.notices(function()
      progress.save_exercise_result(result)
    end)
    ok(said[#said].msg:find("nicht gespeichert", 1, true), "a file that cannot be read is not replaced")
    eq(vim.fn.isdirectory(file), 1, "what stands there stays")
    eq(#backups(), 0, "no backup of nothing")

    -- valid JSON without some fields
    clean()
    H.write(file, '{"xp": 240, "own": "note", "cycles": {"a": {"current_day": 3}}, "achievements": null}')
    progress = session()
    H.notices(function()
      eq(progress.get_cycle_progress("a").current_day, 3, "what is there is read")
      progress.save_exercise_result(result)
    end)
    eq(#backups(), 0, "not taken for damaged")
    local saved = vim.json.decode(H.read(file))
    eq(saved.xp, 265, "the points go on")
    eq(saved.own, "note", "an unknown field stays")
    eq(saved.cycles.a.current_day, 3, "the cycle stays")
    eq(saved.statistics.exercises_completed, 1, "a missing field begins empty")

    -- a field of the wrong type: kept in a backup, the rest is used
    clean()
    H.write(file, '{"xp": 10, "statistics": "gone"}')
    progress = session()
    said = H.notices(function()
      progress.save_exercise_result(result)
    end)
    eq(#said, 1, "said once")
    eq(#backups(), 1, "the file is kept")
    eq(select(2, progress.get_level()), 35, "the valid field is used")
  end)
  vim.env.XDG_DATA_HOME = real_home
  package.loaded["learn_cli.state.progress"] = nil
  if not passed then
    error(err, 0)
  end
end
