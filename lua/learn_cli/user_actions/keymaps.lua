---@module 'learn_cli.user_actions.keymaps'
---@brief The global keymaps, declared as named actions.
---
--- Declared through `lib.nvim.bindings.keymap`'s registry, so each is an
--- individually overridable value: `keymaps = { next_exercise = "<leader>xn" }`
--- moves one, `= false` drops one, and a wrong *name* is reported instead of
--- silently binding nothing.
---
--- The dashboard's own keys (`q`, `n`, `p` inside its window) are not declared
--- here: they are buffer-local to a window this plugin opened and are bound
--- with it, which is lifecycle management rather than a preset a user rebinds.

local M = {}

--- Declare and bind the global keymaps.
---@param keymaps table<string, string>|false|nil
---@return Lib.Keymap.Registered[]|nil
function M.setup(keymaps)
	if keymaps ~= false and type(keymaps) ~= "table" then
		return
	end

	---@type Lib.Keymap.Spec
	local spec = {
		order = { "toggle_dashboard", "next_exercise", "prev_exercise" },
		actions = {
			toggle_dashboard = {
				default = "<leader>ld",
				rhs = function()
					require("learn_cli.ui.dashboard").toggle()
				end,
				desc = "toggle the dashboard",
			},
			next_exercise = {
				default = "<leader>ln",
				rhs = "<Cmd>LearnCLINext<CR>",
				desc = "next exercise",
			},
			prev_exercise = {
				default = "<leader>lp",
				rhs = "<Cmd>LearnCLIPrev<CR>",
				desc = "previous exercise",
			},
		},
	}

	return require("lib.nvim.bindings.keymap").register("learn-cli", spec, keymaps)
end

return M
