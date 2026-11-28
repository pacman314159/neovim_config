-- User commands. Each body requires its module only when the command runs,
-- so nothing here costs startup time.
local cmd = vim.api.nvim_create_user_command

cmd("Google", function()
  require("utils").google()
end, { desc = "Open the web browser with a search query" })

-- Project type --------------------------------------------------------------
cmd("SelectProjectType", function()
  require("project_setup").select_type()
end, { desc = "Pick the active project type (used by F5..F8)" })

-- PlatformIO ----------------------------------------------------------------
-- These only exist when PlatformIO is actually used; the module tree (and the
-- telescope previewers it pulls in) is loaded on first call.
cmd("Pioinit", function()
  vim.g.project_type = "Platform IO"
  require("project_setup.platformio").pioinit()
end, { desc = "Create a new PlatformIO project" })

cmd("Piodb", function()
  require("project_setup.platformio").piodb()
end, { desc = "Browse PlatformIO boards" })

cmd("Piorun", function(opts)
  require("project_setup.platformio").piorun({ opts.args })
end, {
  nargs = "?",
  desc = "Run a PlatformIO target",
  complete = function()
    return { "upload", "uploadfs", "build", "clean" }
  end,
})

cmd("Piomon", function(opts)
  require("project_setup.platformio").piomon({ opts.args })
end, {
  nargs = "?",
  desc = "Open the serial monitor",
  complete = function()
    return { "4800", "9600", "19200", "57600", "115200" }
  end,
})

cmd("Piolib", function(opts)
  require("project_setup.platformio").piolib(vim.split(opts.args, " "))
end, { nargs = "+", desc = "Search the PlatformIO library registry" })

cmd("Piocmd", function(opts)
  require("project_setup.platformio").piocmd(vim.split(opts.args, " "))
end, { nargs = "*", desc = "Run a raw pio command" })

cmd("Piodebug", function()
  require("project_setup.platformio").piodebug()
end, { desc = "Start a PlatformIO debug session" })
