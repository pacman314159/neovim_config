-- Project-aware build/run helpers.
-- This module is required on demand (see config/commands.lua and the F5..F8
-- keymaps); nothing here runs at startup.
local M = {}

M.types = { "Platform IO", "Python", "C", "C++" }

local function pio()
  return require("project_setup.platformio")
end

local function conventional()
  return require("project_setup.conventional")
end

local function active_type()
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

function M.build()
  local t = active_type()
  if t == "Platform IO" then
    pio().piorun({ "build" })
  elseif t == "C++" then
    conventional().compile_cpp()
  elseif t == "C" then
    conventional().compile_c()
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
