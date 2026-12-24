-- TESTS/harness.lua -- small helpers shared by the spec files.
-- Handed to each spec by testing.nvim (dialect `h`).

local H = {}

--- Number of assertions executed so far. The runner reads and resets it per spec.
---@type integer
H.checks = 0

--- Assert equality; raises a descriptive error on mismatch (caught by the runner).
---@param a any # actual
---@param b any # expected
---@param msg string|nil
function H.eq(a, b, msg)
  H.checks = H.checks + 1
  if a ~= b then
    error(("FAIL %s: expected %q, got %q"):format(msg or "", tostring(b), tostring(a)), 2)
  end
end

--- Assert a truthy value.
---@param v any
---@param msg string|nil
function H.ok(v, msg)
  H.checks = H.checks + 1
  if not v then
    error(("FAIL %s: expected truthy, got %q"):format(msg or "", tostring(v)), 2)
  end
end

--- A fresh, empty directory below the temp dir, with forward slashes on every platform.
---@return string
function H.tmpdir()
  local dir = vim.fs.normalize(vim.fn.tempname())
  vim.fn.mkdir(dir, "p")
  return dir
end

--- Write `text` byte for byte; missing parent directories are created.
---@param path string
---@param text string
function H.write(path, text)
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local f = assert(io.open(path, "wb"))
  f:write(text)
  f:close()
end

--- The bytes of a file, or nil when it is not there.
---@param path string
---@return string|nil
function H.read(path)
  local f = io.open(path, "rb")
  if not f then
    return nil
  end
  local text = f:read("*a")
  f:close()
  return text
end

--- An exercises directory with one cycle (`cycle_01`), its metadata and its first day.
---@param exercises string # content of iteration_1/day_01/exercises.yaml
---@param metadata string|nil # content of metadata.yaml
---@return string root # what `exercises_path` takes
function H.cycle(exercises, metadata)
  local root = H.tmpdir()
  local cycle = root .. "/cycles/cycle_01"
  H.write(cycle .. "/metadata.yaml", metadata or "name: cycle_01\niterations: 3\ndays: 7\n")
  H.write(cycle .. "/iteration_1/day_01/exercises.yaml", exercises)
  for _, suffix in ipairs({ "a", "b", "c", "d" }) do
    H.write(cycle .. "/iteration_1/day_01/info_" .. suffix .. ".md", "# info\n")
  end
  return root
end

--- Run `fn` while `vim.notify` records instead of showing, and return what was said.
---@param fn fun()
---@return { msg: string, level: integer|nil }[]
function H.notices(fn)
  local said, real = {}, vim.notify
  ---@diagnostic disable-next-line: duplicate-set-field
  vim.notify = function(msg, level)
    said[#said + 1] = { msg = tostring(msg), level = level }
  end
  local ok, err = pcall(fn)
  vim.notify = real
  if not ok then
    error(err, 0)
  end
  return said
end

return H
