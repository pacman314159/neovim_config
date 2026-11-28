-- Look and feel: themes, dashboard, status/tab lines, notifications, windows.
local home = vim.fn.expand("~")

-- Every user-specific location lives here, so this file stays portable.
local paths = {
  work_root = "D:/",
  projects = "D:/PACMAIN",
  university = "D:/OneDrive_MSFT/Univ",
  nvim_config = vim.fn.stdpath("config"),
  wezterm = home .. "/.wezterm.lua",
  powershell = home .. "/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1",
}

-- Open a file without caring about spaces or backslashes in its path.
local function edit_file(path)
  vim.cmd("edit " .. vim.fn.fnameescape(path))
end

local function find_files(cwd)
  return function()
    require("telescope.builtin").find_files({ cwd = cwd })
  end
end

local function browse(cwd)
  return function()
    require("config.telescope_actions").file_browser({ path = cwd })
  end
end

return {
  -- Themes ------------------------------------------------------------------
  -- sonokai has priority 1000 so it is available before anything else paints.
  -- The rest load only when :colorscheme asks for them.
  { "sainnhe/sonokai", priority = 1000, lazy = false },
  { "catppuccin/nvim", lazy = true },
  { "rose-pine/neovim", as = "rose-pine", lazy = true },
  { "GustavoPrietoP/doom-themes.nvim", lazy = true },
  { "NLKNguyen/papercolor-theme", lazy = true },
  { "folke/tokyonight.nvim", lazy = true },

  -- Icons (shared by the tree, the tab line and the status line) -----------
  "nvim-tree/nvim-web-devicons",

  -- Dashboard ---------------------------------------------------------------
  {
    "goolord/alpha-nvim",
    event = "VimEnter",
    cond = function()
      return vim.fn.argc() == 0
    end,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local dashboard = require("alpha.themes.dashboard")
      dashboard.section.buttons.val = {
        dashboard.button("x", "❌  Quit NVIM", ":qa<CR>"),
        dashboard.button("n", "🔨  Create Platform IO project", ":Pioinit<CR>"),

        dashboard.button("", ""),

        dashboard.button("d", "💿  Open D drive", browse(paths.work_root)),
        dashboard.button("p", "📂  Open PACMAIN folder", browse(paths.projects)),
        dashboard.button("u", "📂  Open University folder", browse(paths.university)),

        dashboard.button("", ""),

        dashboard.button("D", "🔍  Search in D drive", find_files(paths.work_root)),
        dashboard.button("P", "🔍  Search in PACMAIN folder", find_files(paths.projects)),
        dashboard.button("U", "🔍  Search in University folder", find_files(paths.university)),

        dashboard.button("", ""),

        dashboard.button("o", "💾  Recently opened files", function()
          require("config.telescope_actions").oldfiles()
        end),

        dashboard.button("c", "⚙   Vim config", find_files(paths.nvim_config)),
        dashboard.button("w", "⚙   Wezterm config", function() edit_file(paths.wezterm) end),
        dashboard.button("h", "⚙   O[h] My Posh config", function() edit_file(paths.powershell) end),
        dashboard.button("s", "🗑️   Delete shada (files history)", function()
          vim.fn.delete(vim.fn.stdpath("state") .. "/shada", "rf")
          vim.notify("Shada deleted. Restart Neovim to forget the file history.", vim.log.levels.INFO)
        end),
        dashboard.button("t", "🖍️   Change theme", ":silent Telescope colorscheme<CR>"),
      }

      require("alpha").setup(dashboard.config)
    end,
  },

  -- Status line / tab line --------------------------------------------------
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    config = function()
      require("lualine").setup({
        options = {
          icons_enabled = true,
          theme = "auto",
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
          globalstatus = false,
          refresh = { statusline = 1000, tabline = 1000, winbar = 1000 },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { function() return vim.fn.fnamemodify(vim.fn.getcwd(), ":~") end },
          lualine_c = {},
          lualine_x = { "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { "filename" },
          lualine_x = { "location" },
          lualine_y = {},
          lualine_z = {},
        },
      })
    end,
  },

  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      require("bufferline").setup({
        options = {
          mode = "tabs",
          diagnostics = "coc",
          offsets = {
            {
              filetype = "NvimTree",
              text = "File Explorer",
              text_align = "center",
              separator = true,
            },
          },
        },
      })
    end,
  },

  -- Messages / input -------------------------------------------------------
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
    config = function()
      require("noice").setup({
        lsp = {
          signature = { enabled = false },
          hover = { enabled = false },
        },
      })
    end,
  },

  {
    "rcarriga/nvim-notify",
    event = "VeryLazy",
    config = function()
      require("notify").setup({ render = "compact", top_down = false, stages = "static" })
    end,
  },

  {
    "stevearc/dressing.nvim",
    event = "VeryLazy",
    config = function()
      require("dressing").setup({
        input = { enabled = false },
        select = { enabled = true, backend = { "telescope" } },
      })
    end,
  },

  -- Inline decorations -----------------------------------------------------
  {
    "lukas-reineke/indent-blankline.nvim",
    event = "VeryLazy",
    config = function()
      require("ibl").setup({
        scope = { enabled = true },
        exclude = { filetypes = { "dashboard", "alpha" } },
      })
    end,
  },

  {
    "xiyaowong/nvim-transparent",
    event = "VeryLazy",
    config = function()
      require("transparent").setup({
        enable = true,
        groups = {
          "Normal", "NormalNC", "Comment", "Constant", "Special", "Identifier",
          "Statement", "PreProc", "Type", "Underlined", "Todo", "String", "Function",
          "Conditional", "Repeat", "Operator", "Structure", "NonText",
          "SignColumn", "CursorLine", "CursorLineNr", "StatusLine", "StatusLineNC",
          "EndOfBuffer",
        },
        extra_groups = {
          "TelescopeNormal", "TelescopeBorder", "TelescopePromptBorder",
          "FloatermBorder",
          "BufferLineTabClose", "BufferlineBufferSelected", "BufferLineFill",
          "BufferLineBackground", "BufferLineSeparator", "BufferLineIndicatorSelected",
        },
        exclude_groups = { "LineNr" },
      })
    end,
  },

  -- Outline (symbols in a side panel) --------------------------------------
  {
    "hedyhli/outline.nvim",
    cmd = "Outline",
    keys = { { "<leader>o", "<cmd>Outline<CR>", desc = "Outline" } },
    config = function()
      require("outline").setup({ outline_window = { auto_close = true } })
    end,
  },

  -- Floating terminal ------------------------------------------------------
  {
    "voldikss/vim-floaterm",
    cmd = {
      "FloatermNew",
      "FloatermToggle",
      "FloatermKill",
      "FloatermNext",
      "FloatermPrev",
      "FloatermUpdate",
    },
    keys = {
      { "<C-\\>", "<cmd>FloatermToggle<CR>", desc = "Toggle floating terminal" },
      { "<leader>Tn", "<cmd>FloatermNew<CR>", desc = "New floating terminal" },
      { "<leader>Tt", "<cmd>FloatermToggle<CR>", desc = "Toggle floating terminal" },
      { "<leader>Tk", "<cmd>FloatermKill!<CR>", desc = "Close floating terminals" },
    },
    config = function()
      vim.g.floaterm_titleposition = "center"
      vim.g.floaterm_shell = "powershell.exe"
      vim.g.floaterm_width = 0.8
      vim.g.floaterm_height = 0.8

      -- Terminal-mode navigation (only reachable once a floaterm is open).
      vim.keymap.set("t", "<C-\\>", "<C-\\><C-n>:FloatermToggle<CR>", { silent = true })
      vim.keymap.set("t", "<C-h>", [[<C-\><C-n><C-W>h]])
      vim.keymap.set("t", "<C-j>", [[<C-\><C-n><C-W>j]])
      vim.keymap.set("t", "<C-k>", [[<C-\><C-n><C-W>k]])
      vim.keymap.set("t", "<C-l>", [[<C-\><C-n><C-W>l]])
      vim.keymap.set("t", "<C-]>", "<C-\\><C-n>:FloatermNext<CR>", { silent = true })
      vim.keymap.set("t", "<C-[>", "<C-\\><C-n>:FloatermPrev<CR>", { silent = true })

      -- Resize / dock the current floaterm.
      vim.keymap.set("t", "<C-A-Down>",
        "<C-\\><C-n>:FloatermUpdate --wintype=split --position=botright --height=0.4 --width=0.99<CR>",
        { silent = true })
      vim.keymap.set("t", "<C-A-Left>",
        "<C-\\><C-n>:FloatermUpdate --wintype=float --position=center --height=0.8 --width=0.8<CR>",
        { silent = true })

      vim.api.nvim_set_hl(0, "Floaterm", { bg = "none" })
      vim.api.nvim_set_hl(0, "FloatermBorder", { bg = "none" })
    end,
  },
}
