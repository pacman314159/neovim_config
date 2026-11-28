-- Only the automatic rules Neovim does not already have.
-- (commentstring per filetype, last-cursor-position restore, filetype
-- detection, etc. are built in -- do not re-add them here.)
local aug = vim.api.nvim_create_augroup("user_core", { clear = true })

-- Opt-in: leave the cursor at the end of the yanked text. Off by default
-- because it breaks the usual yank-then-paste flow. Turn it on with
--   vim.g.yank_to_end = true
-- in a project-local .nvim.lua, or flip this file.
if vim.g.yank_to_end then
  vim.api.nvim_create_autocmd("TextYankPost", {
    group = aug,
    callback = function()
      local ev = vim.v.event
      if ev.operator == "y" and (ev.regname == "" or ev.regname == '"') then
        local pos = vim.fn.getpos("']")
        vim.api.nvim_win_set_cursor(0, { pos[2], pos[3] - 1 })
      end
    end,
  })
end
