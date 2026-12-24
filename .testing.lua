-- .testing.lua -- configuration of testing.nvim for this project.
-- Every key is optional; the keys are documented in testing.nvim's docs/CONFIG.md. Loading this file
-- executes it (same trust as running the specs).
return {
  -- Lua module root of the project.
  plugin = "learn_cli",
  -- How the spec files are run: "h" = on the project's own TESTS/harness.lua.
  dialect = "h",
  -- Dependencies (directory names) put on the runtimepath: $<NAME>_DIR, .deps/<name>, ../<name>,
  -- stdpath('data')/lazy/<name>.
  deps = { "lib.nvim" },
  -- One nvim per spec file: setup() and the state module keep their values for the whole session.
  isolated = "file",
  timeouts = { case_ms = 30000, file_ms = 300000 },
  -- Guards (safety nets, see testing.nvim docs/GUARDS.md). The suite writes no files outside the temp
  -- dir, starts no processes, opens no connections and answers no prompts, so those are errors.
  guards = {
    fs = "error",
    scheduled_error = "error",
    prompt = "error",
    deprecation = "error",
    process_net = "error",
    state = "error",
  },
}
