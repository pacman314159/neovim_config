-- Fuzzy finding: files, text, help, colorschemes, directory browsing.
return {
  {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.8",
    cmd = "Telescope",
    keys = {
      {
        "<leader>ff",
        function() require("telescope.builtin").find_files() end,
        desc = "Find files",
      },
      {
        "<leader>fg",
        function() require("telescope.builtin").live_grep() end,
        desc = "Live grep",
      },
      {
        "<leader>fh",
        function() require("telescope.builtin").help_tags() end,
        desc = "Help tags",
      },
      {
        "<leader>fo",
        function() require("config.telescope_actions").oldfiles() end,
        desc = "Old files (cd on first use)",
      },
      {
        "<leader>fb",
        function() require("config.telescope_actions").file_browser({ path = vim.fn.getcwd() }) end,
        desc = "File browser",
      },
      {
        "<leader>fp",
        function()
          require("config.telescope_actions").file_browser({
            path = vim.fn.expand("%:p:h"),
            select_buffer = true,
          })
        end,
        desc = "File browser at current file",
      },
      {
        "<leader>vc",
        function() require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") }) end,
        desc = "Open Vim config",
      },
      {
        "<leader>cs",
        function() require("telescope.builtin").colorscheme() end,
        desc = "Colorscheme",
      },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-file-browser.nvim",
    },
    config = function()
      local telescope = require("telescope")
      local fb_actions = require("telescope._extensions.file_browser.actions")
      local actions = require("telescope.actions")

      telescope.setup({
        extensions = {
          file_browser = {
            path = vim.uv.cwd(),
            cwd = vim.uv.cwd(),
            cwd_to_path = false,
            grouped = true,
            files = true,
            add_dirs = true,
            depth = 1,
            auto_depth = false,
            select_buffer = false,
            hidden = { file_browser = false, folder_browser = false },
            respect_gitignore = vim.fn.executable("fd") == 1,
            follow_symlinks = false,
            hide_parent_dir = false,
            collapse_dirs = false,
            prompt_path = false,
            quiet = true,
            dir_icon = "",
            dir_icon_hl = "Default",
            display_stat = { date = true, size = true, mode = true },
            hijack_netrw = false,
            use_fd = true,
            git_status = true,
            mappings = {
              ["i"] = {
                ["<S-CR>"] = fb_actions.create_from_prompt,
                ["<A-c>"] = fb_actions.create,
                ["<A-r>"] = fb_actions.rename,
                ["<A-m>"] = fb_actions.move,
                ["<A-y>"] = fb_actions.copy,
                ["<A-d>"] = fb_actions.remove,
                ["<C-o>"] = fb_actions.open,
                ["<C-g>"] = fb_actions.goto_parent_dir,
                ["<C-t>"] = actions.select_tab,
                ["<C-e>"] = fb_actions.goto_home_dir,
                ["<C-w>"] = fb_actions.goto_cwd,
                ["<C-d>"] = fb_actions.change_cwd,
                ["<C-f>"] = fb_actions.toggle_browser,
                ["<C-h>"] = fb_actions.toggle_hidden,
                ["<C-s>"] = fb_actions.toggle_all,
                ["<bs>"] = fb_actions.backspace,
              },
              ["n"] = {
                ["c"] = fb_actions.create,
                ["r"] = fb_actions.rename,
                ["m"] = fb_actions.move,
                ["y"] = fb_actions.copy,
                ["d"] = fb_actions.remove,
                ["o"] = fb_actions.open,
                ["g"] = fb_actions.goto_parent_dir,
                ["e"] = fb_actions.goto_home_dir,
                ["w"] = fb_actions.goto_cwd,
                ["t"] = fb_actions.change_cwd,
                ["f"] = fb_actions.toggle_browser,
                ["h"] = fb_actions.toggle_hidden,
                ["s"] = fb_actions.toggle_all,
              },
            },
          },
        },
      })

      telescope.load_extension("file_browser")

      -- First time "recent files" is used, cd into the chosen file's folder.
      vim.g.oldfiles_first_time = true

      vim.api.nvim_set_hl(0, "TelescopeBorder", { bg = "none" })
      vim.api.nvim_set_hl(0, "TelescopePromptBorder", { bg = "none" })
    end,
  },
}
