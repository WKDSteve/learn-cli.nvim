-- TESTS/create_cycle_args_spec.lua -- which name and path :LearnCLICreateCycle hands to the generator.

return function(H)
  local eq = H.eq
  require("learn_cli.user_actions.commands").setup()

  -- The generator is replaced: this is about the arguments, and a wrong one would write to the root of the drive.
  local got
  require("learn_cli.template_generator").create_cycle_template = function(opts)
    got = opts
    return false, "not in this spec"
  end

  local function run(args)
    got = nil
    H.notices(function()
      vim.cmd("LearnCLICreateCycle " .. args)
    end)
    return got or {}
  end

  for _, case in ipairs({
    { "cycle_09", "cycle_09", nil, "a name alone" },
    { "cycle_09  ", "cycle_09", nil, "a space after the name is no path" },
    { "cycle_09 /data/ex", "cycle_09", "/data/ex", "name and path" },
    { "cycle_09   /data/my exercises ", "cycle_09", "/data/my exercises", "a path with a space" },
    { [[cycle_09 /data/my\ exercises]], "cycle_09", "/data/my exercises", "a path with an escaped space" },
    { [[cycle_09 C:\data\ex]], "cycle_09", [[C:\data\ex]], "a Windows path" },
  }) do
    local opts = run(case[1])
    eq(opts.cycle_name, case[2], case[4] .. ": name")
    eq(opts.path, case[3], case[4] .. ": path")
  end

  run("")
  eq(got, nil, "no name: the generator is not called")
end
