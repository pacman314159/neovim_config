-- REPL integration for Python (ipython). Loaded on the first Python buffer.
return {
  {
    "Vigemus/iron.nvim",
    ft = "python",
    config = function()
      local view = require("iron.view")
      local bracketed_paste_python = require("iron.fts.common").bracketed_paste_python

      require("iron.core").setup({
        config = {
          values = { close_window_on_exit = true },
          scratch_repl = true,
          repl_definition = {
            python = {
              command = { "ipython", "--no-autoindent" },
              format = bracketed_paste_python,
              block_dividers = { "# %%", "#%%" },
              env = { PYTHON_BASIC_REPL = "1" }, -- needed from python 3.13
            },
          },
          repl_filetype = function(_, ft)
            return ft
          end,
          repl_open_cmd = {
            view.split.vertical.rightbelow("%30"),
            view.split.rightbelow("%25"),
          },
        },
        keymaps = {
          toggle_repl = "<leader>rr",
          toggle_repl_with_cmd_1 = "<leader>rv",
          toggle_repl_with_cmd_2 = "<leader>rh",
          restart_repl = "<leader>rR",
          visual_send = "<leader>sc",
          send_file = "<leader>sf",
          send_line = "<leader>sl",
          send_paragraph = "<leader>sp",
          send_until_cursor = "<leader>su",
          send_code_block = "<leader>sb",
          send_code_block_and_move = "<leader>sn",
          cr = "<leader>s<cr>",
          interrupt = "<leader>s<leader>",
          exit = "<leader>sq",
          clear = "<leader>cl",
        },
        highlight = { italic = true },
        ignore_blank_lines = true,
      })
    end,
  },
}
