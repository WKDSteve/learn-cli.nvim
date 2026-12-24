-- TESTS/no_shell_from_exercises_spec.lua -- an exercise file is data: nothing under lua/ can run a command from it.
-- The former core/validator.lua passed `validation.command` of an exercise to the shell; it was never wired and is
-- gone. Whoever brings a validator back has to ask the user before a command of an exercise runs.
-- Dialect `h` of testing.nvim: the function gets the assertion helpers (`eq`).

return function(H)
	local eq = H.eq

	local found = pcall(require, "learn_cli.core.validator")
	eq(found, false, "there is no validator module")

	local this = debug.getinfo(1, "S").source:sub(2)
	local root = vim.fn.fnamemodify(this, ":p:h:h")
	local files = vim.fn.globpath(root .. "/lua", "**/*.lua", false, true)
	eq(#files > 0, true, "the sources are found")

	local calls =
		{ "fn%.system", "fn%.systemlist", "fn%.jobstart", "fn%.termopen", "vim%.system", "io%.popen", "os%.execute" }
	local hits = {}
	for _, file in ipairs(files) do
		local text = table.concat(vim.fn.readfile(file), "\n")
		for _, pattern in ipairs(calls) do
			if text:find(pattern) then
				hits[#hits + 1] = vim.fn.fnamemodify(file, ":t") .. " " .. pattern
			end
		end
	end
	eq(table.concat(hits, ", "), "", "no source file starts a process")
end
