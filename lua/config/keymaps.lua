-- General keymaps. Every entry carries a desc so :map listings and
-- completion stay readable.
local map = vim.keymap.set
local cmd = vim.cmd

-- Files, tabs, windows ------------------------------------------------------
-- Copy the buffer number instead of pasting a path: no escaping problems and
-- no :x side effect (the old version wrote the file to open a tab).
map("n", "<leader>tn", function()
  cmd("tab sbuffer " .. vim.api.nvim_get_current_buf())
end, { desc = "Open current buffer in a new tab" })

-- Tabs. <C-]> and <C-[> are used as tab keys, as before; this shadows the
-- tag-jump mapping for <C-]>.
map("n", "<C-]>", ":tabnext<CR>", { desc = "Next tab", remap = true, silent = true })
map("n", "<C-[>", ":tabprevious<CR>", { desc = "Previous tab", remap = true, silent = true })

map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Scrolling and centering ---------------------------------------------------
-- Personal schema: J/K scroll by 13 lines, q re-centres. This shadows Vim's
-- J (join lines), K (help popup), q (macro recording) and the t motion --
-- intentional, restored on request.
map({ "n", "v" }, "J", "13j", { desc = "Scroll down 13 lines", remap = true })
map({ "n", "v" }, "K", "13k", { desc = "Scroll up 13 lines", remap = true })
map({ "n", "v" }, "q", "zz", { desc = "Re-centre", remap = true })
map({ "n", "v" }, "<A-k>", "<C-u>zz", { desc = "Scroll up, cursor centred" })
map({ "n", "v" }, "<A-j>", "<C-d>zz", { desc = "Scroll down, cursor centred" })

-- Moving lines --------------------------------------------------------------
map("n", "<C-A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("i", "<C-A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("v", "<C-A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("n", "<C-A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("i", "<C-A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("v", "<C-A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })

-- Commenting ----------------------------------------------------------------
map("n", "<leader>/", "gcc", { desc = "Toggle comment", remap = true })
map("v", "<leader>/", "gc", { desc = "Toggle comment", remap = true })

-- Folds ---------------------------------------------------------------------
-- t toggles a fold, as before. This shadows the t motion (dt, ct), which is
-- intentional.
map("n", "t", "za", { desc = "Toggle fold", remap = true })

-- Directories ---------------------------------------------------------------
map("n", "<leader>ccd", function()
  cmd("cd " .. vim.fn.fnameescape(vim.fn.expand("%:p:h")))
end, { desc = "Change to the current file's directory", silent = true })

map("n", "<leader>cud", function()
  vim.fn.chdir(vim.fn.fnamemodify(vim.fn.getcwd(), ":h"))
end, { desc = "Change to the parent directory", silent = true })

-- Theme ---------------------------------------------------------------------
map("n", "<leader>cb", function()
  if vim.g.theme == "light" then
    cmd("set background=dark")
    vim.g.theme = "dark"
  else
    cmd("set background=light")
    vim.g.theme = "light"
  end
end, { desc = "Toggle background", silent = true })

-- Saving and quitting -------------------------------------------------------
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write file", silent = true })
map("n", "<leader>x", "<cmd>xit<cr>", { desc = "Write and close", silent = true })
map("n", "<leader>X", "<cmd>wqall!<cr>", { desc = "Write all and quit", silent = true })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Close window", silent = true })
map("n", "<leader>Q", "<cmd>qall!<cr>", { desc = "Quit all", silent = true })

-- Terminal ------------------------------------------------------------------
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })
map("i", "<A-BS>", "<C-w>", { desc = "Delete word backwards" })

-- Projects ------------------------------------------------------------------
local project = function(name)
  return function() require("project_setup")[name]() end
end

-- <leader>r / b / m are the three actions you reach for most; they route by
-- project type (a .tex buffer counts as LaTeX on its own).
map("n", "<leader>r", project("compile"), { desc = "Compile project" })
map("n", "<leader>b", project("build"), { desc = "Build project" })
map("n", "<leader>m", project("open"), { desc = "Open result (PDF / serial monitor)" })

-- F5..F8 cover every action without a leader-prefix collision.
map("n", "<F5>", project("build"), { desc = "Build project" })
map("n", "<F6>", project("upload"), { desc = "Upload project" })
map("n", "<F7>", project("monitor"), { desc = "Monitor device output" })
map("n", "<F8>", project("upload_monitor"), { desc = "Upload and monitor" })
map("n", "<leader>R", project("build"), { desc = "Build project" })
