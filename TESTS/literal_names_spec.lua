-- TESTS/literal_names_spec.lua -- a check runs in the working directory of the exercise, also when a folder is
-- really called `$NAME` while a variable of that name is set. A typed "~" or "$VAR" is resolved, once. No process is
-- started: `vim.fn.system` is replaced.
-- Dialect `h` of testing.nvim: the function gets the assertion helpers (`eq`).

return function(H)
  local eq = H.eq
  local VAR = "LEARN_CLI_LITERAL_NAME"
  local validate = require("learn_cli.core.validator").validate
  local start = vim.uv.cwd()

  local root = vim.fn.tempname()
  vim.fn.mkdir(root, "p")
  root = vim.uv.fs_realpath(root):gsub("\\", "/")
  local literal, other = root .. "/$" .. VAR, root .. "/val"
  vim.fn.mkdir(literal .. "/sub", "p")
  vim.fn.mkdir(other .. "/sub", "p")
  vim.fn.writefile({ "mine" }, literal .. "/mine.txt")
  vim.fn.writefile({ "foreign" }, other .. "/foreign.txt")
  vim.env[VAR], vim.env[VAR .. "_BASE"] = "val", literal

  ---@return string
  local function cwd()
    return (vim.uv.cwd():gsub("\\", "/"))
  end

  local real_system, ran_in = vim.fn.system, {}
  ---@diagnostic disable-next-line: duplicate-set-field
  vim.fn.system = function()
    ran_in[#ran_in + 1] = cwd()
    return ""
  end

  local ok, err = pcall(function()
    -- the working directory
    eq(validate({ type = "file_exists", file = "mine.txt" }, literal).success, true, "its own file is found")
    eq(validate({ type = "file_exists", file = "foreign.txt" }, literal).success, false, "the other folder's is not")
    validate({ type = "command_success", command = "true" }, literal)
    eq(ran_in[1], literal, "the command runs in the folder called $NAME")

    -- the way back
    vim.uv.chdir(literal .. "/sub")
    validate({ type = "file_exists", file = "foreign.txt" }, other)
    eq(cwd(), literal .. "/sub", "afterwards Neovim is where it was")
    vim.uv.chdir(start)

    -- what was typed
    eq(validate({ type = "file_exists", file = "mine.txt" }, "$" .. VAR .. "_BASE").success, true, "$VAR, once")
    ran_in = {}
    validate({ type = "command_success", command = "true" }, "~")
    eq(ran_in[1], (vim.uv.fs_realpath(vim.fs.normalize("~")):gsub("\\", "/")), "~")
    vim.fn.delete(literal, "rf")
    eq(validate({ type = "file_exists", file = "foreign.txt" }, literal).success, true, "$VAR in the middle")

    -- a relative folder, and checks in it
    vim.uv.chdir(root)
    local nested = { type = "multi", checks = { { type = "file_exists", file = "foreign.txt" } } }
    eq(validate(nested, "val").success, true, "the checks of a check run in the same folder")
    eq(cwd(), root, "and back")

    eq(validate({ type = "file_exists", file = "x" }, root .. "/missing").success, false, "a missing folder is an error")
    eq(cwd(), root, "and nothing moved")
  end)
  vim.fn.system = real_system
  vim.env[VAR], vim.env[VAR .. "_BASE"] = nil, nil
  vim.uv.chdir(start)
  vim.fn.delete(root, "rf")
  if not ok then
    error(err, 0)
  end
end
