-- Telescope helpers shared by the dashboard and the keymaps, so the
-- "cd into the file's directory on first use" behaviour exists once.
local M = {}

function M.oldfiles()
  local builtin = require("telescope.builtin")

  if not vim.g.oldfiles_first_time then
    builtin.oldfiles()
    return
  end

  builtin.oldfiles({
    attach_mappings = function(prompt_bufnr, map)
      local actions = require("telescope.actions")
      local pick = function(bufnr)
        local selection = require("telescope.actions.state").get_selected_entry()
        actions.close(bufnr)
        vim.cmd("edit " .. vim.fn.fnameescape(selection.path))
        vim.cmd("lcd " .. vim.fn.fnameescape(vim.fn.fnamemodify(selection.path, ":h")))
        vim.g.oldfiles_first_time = false
      end
      map("i", "<CR>", pick)
      map("n", "<CR>", pick)
      return true
    end,
  })
end

function M.file_browser(opts)
  require("telescope").extensions.file_browser.file_browser(opts or {})
end

return M
