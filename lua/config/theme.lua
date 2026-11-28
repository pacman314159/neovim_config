-- The colorscheme lives here and is applied after the plugin manager ran,
-- because the theme plugin is not on the runtime path before that.
--
-- vim.g.theme is read by <leader>cb (background toggle) in config/keymaps.lua.
vim.g.theme = "dark"
vim.o.background = "dark"

if not pcall(vim.cmd.colorscheme, "sonokai") then
  -- Theme missing or failed: fall back to a builtin instead of erroring out
  -- of init.lua.
  pcall(vim.cmd.colorscheme, "habamax")
end
