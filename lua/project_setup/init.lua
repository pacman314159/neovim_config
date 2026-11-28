-- Project-aware build/run helpers.
-- Required on demand (config/commands.lua and the keymaps); nothing here runs
-- at startup.
local M = {}

M.types = { "Platform IO", "LaTeX", "Python", "C", "C++" }

local function pio()
  return require("project_setup.platformio")
end

local function conventional()
  return require("project_setup.conventional")
end

local function latex()
  return require("project_setup.latex")
end

-- A .tex buffer is LaTeX regardless of what was picked globally; otherwise the
-- project type picked with :SelectProjectType decides.
local function active_type()
  local ft = vim.bo.filetype
  if ft == "tex" or ft == "plaintex" then
    return "LaTeX"
  end

  local t = vim.g.project_type
  if not t then
    vim.notify("No project type selected: run :SelectProjectType", vim.log.levels.WARN)
  end
  return t
end

function M.select_type()
  vim.ui.select(M.types, { prompt = "Project type:" }, function(choice)
    if choice then
      vim.g.project_type = choice
      vim.notify("Project type: " .. choice, vim.log.levels.INFO)
    end
  end)
end

-- <leader>r: one pass / quick compile.
function M.compile()
  local t = active_type()
  if t == "LaTeX" then
    latex().compile()
  elseif t == "Platform IO" then
    pio().piorun({ "build" })
  elseif t == "C++" then
    conventional().compile_cpp()
  elseif t == "C" then
    conventional().compile_c()
  end
end

-- <leader>b (also <leader>R and F5): full build.
function M.build()
  local t = active_type()
  if t == "LaTeX" then
    latex().build()
  elseif t == "Platform IO" then
    pio().piorun({ "build" })
  elseif t == "C++" then
    conventional().compile_cpp()
  elseif t == "C" then
    conventional().compile_c()
  end
end

-- <leader>m: show the result (PDF for LaTeX, serial output for embedded).
function M.open()
  local t = active_type()
  if t == "LaTeX" then
    latex().open()
  elseif t == "Platform IO" then
    pio().piomon({ "" })
  end
end

function M.upload()
  local t = active_type()
  if t == "Platform IO" then
    pio().piorun({ "" })
  elseif t == "C++" then
    conventional().run_cpp()
  elseif t == "C" then
    conventional().run_c()
  elseif t == "Python" then
    conventional().run_python()
  end
end

function M.monitor()
  if active_type() == "Platform IO" then
    pio().piomon({ "" })
  end
end

function M.upload_monitor()
  if active_type() == "Platform IO" then
    pio().piorun({ "uploadmon" })
  end
end

return M
