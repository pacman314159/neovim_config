-- Code intelligence (coc.nvim). Loaded at startup on purpose: completion and
-- diagnostics should be ready before the first keypress.
return {
  {
    "neoclide/coc.nvim",
    branch = "release",
    config = function() end,
    init = function()
      vim.keymap.set("i", "<TAB>",
        'coc#pum#visible() ? coc#pum#confirm() : "<TAB>"',
        { silent = true, expr = true, replace_keycodes = false, desc = "Accept completion or tab" })

      vim.keymap.set("n", "<leader>rn", "<Plug>(coc-rename)", { silent = true, desc = "Rename symbol" })

      vim.keymap.set("n", "[g", "<Plug>(coc-diagnostic-prev)", { silent = true, desc = "Previous diagnostic" })
      vim.keymap.set("n", "]g", "<Plug>(coc-diagnostic-next)", { silent = true, desc = "Next diagnostic" })

      vim.keymap.set("n", "gd", "<Plug>(coc-definition)", { silent = true, desc = "Go to definition" })
      vim.keymap.set("n", "gy", "<Plug>(coc-type-definition)", { silent = true, desc = "Go to type definition" })
      vim.keymap.set("n", "gi", "<Plug>(coc-implementation)", { silent = true, desc = "Go to implementation" })
      vim.keymap.set("n", "gr", "<Plug>(coc-references)", { silent = true, desc = "References" })

      vim.keymap.set("n", "<A-s>", function()
        local word = vim.fn.expand("<cword>")
        if vim.tbl_contains({ "vim", "help" }, vim.bo.filetype) then
          vim.cmd("help " .. word)
        elseif vim.fn["coc#rpc#ready"]() == 1 then
          vim.fn.CocActionAsync("doHover")
        else
          vim.cmd("! " .. vim.o.keywordprg .. " " .. word)
        end
      end, { silent = true, desc = "Show documentation" })

      -- Highlight the symbol and its references while the cursor is idle.
      local group = vim.api.nvim_create_augroup("CocGroup", { clear = true })
      vim.api.nvim_create_autocmd("CursorHold", {
        group = group,
        command = "silent call CocActionAsync('highlight')",
        desc = "Highlight symbol under cursor",
      })
    end,
  },
}
