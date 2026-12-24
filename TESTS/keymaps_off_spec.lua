-- TESTS/keymaps_off_spec.lua -- `keymaps` moves one key, drops one key, or drops all of them.

return function(H)
  local eq = H.eq
  local root = H.cycle("exercises:\n  - id: 1\n    title: A\n")

  local function setup(keymaps)
    H.notices(function()
      require("learn_cli").setup({ exercises_path = root, keymaps = keymaps })
    end)
  end
  local function bound(lhs)
    return vim.fn.maparg(lhs, "n") ~= ""
  end

  setup(false)
  for _, lhs in ipairs({ "<leader>ld", "<leader>ln", "<leader>lp" }) do
    eq(bound(lhs), false, "keymaps = false: " .. lhs)
  end

  setup({ next_exercise = "<leader>xn", prev_exercise = false })
  eq(bound("<leader>xn"), true, "a moved key")
  eq(bound("<leader>ln"), false, "its default is not bound")
  eq(bound("<leader>lp"), false, "a dropped key")
  eq(bound("<leader>ld"), true, "the others keep their default")
end
