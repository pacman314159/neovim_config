-- Editing engine: syntax highlighting, folds, jumps, auto-pairs.
return {
  -- Syntax highlighting + folding data -------------------------------------
  {
    "nvim-treesitter/nvim-treesitter",
    event = { "BufReadPre", "BufNewFile" },
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        highlight = { enable = true },
        indent = { enable = true },
        -- Install parsers explicitly (:TSInstall <lang>) instead of compiling
        -- silently the first time a filetype is opened.
        auto_install = false,
        ensure_installed = {
          "bash",
          "bibtex",
          "c",
          "cpp",
          "json",
          "latex",
          "lua",
          "markdown",
          "markdown_inline",
          "python",
          "query",
          "vim",
          "vimdoc",
          "yaml",
        },
      })
    end,
  },

  -- Folds (the only owner of foldexpr) -------------------------------------
  {
    "kevinhwang91/nvim-ufo",
    event = "VeryLazy",
    dependencies = "kevinhwang91/promise-async",
    config = function()
      vim.o.foldcolumn = "1"
      vim.o.foldenable = true

      -- Python #%% cells fold as one block each.
      local function python_cell_provider(bufnr)
        local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
        local folds = {}
        local start_line

        for i, line in ipairs(lines) do
          if line:match("^#%%") then
            if start_line then
              table.insert(folds, { startLine = start_line - 1, endLine = i - 2 })
            end
            start_line = i
          end
        end

        if start_line then
          table.insert(folds, { startLine = start_line - 1, endLine = #lines - 1 })
        end

        return folds
      end

      require("ufo").setup({
        provider_selector = function(_, filetype)
          if filetype == "python" then
            return function(bufnr)
              return python_cell_provider(bufnr)
            end
          end
          return { "treesitter", "indent" }
        end,
      })
    end,
  },

  -- Jump around the screen ------------------------------------------------
  {
    -- Upstream moved off GitHub (the old repo was emptied); keep the Codeberg
    -- URL so updates keep working. Its v2 API dropped create_default_mappings:
    -- the <Plug> mappings are defined by the plugin, so bind them directly.
    "https://codeberg.org/andyg/leap.nvim",
    event = "VeryLazy",
    config = function()
      local map = vim.keymap.set
      map({ "n", "x", "o" }, "s", "<Plug>(leap)", { desc = "Leap" })
      map({ "n", "x", "o" }, "S", "<Plug>(leap-from-window)", { desc = "Leap from window" })

      vim.api.nvim_set_hl(0, "LeapBackdrop", { fg = "#606060" })
      vim.api.nvim_set_hl(0, "LeapLabel", { fg = "#ff7f00" })
    end,
  },

  -- Bracket completion -----------------------------------------------------
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({
        disable_filetype = { "TelescopePrompt", "vim" },
      })
    end,
  },
}
