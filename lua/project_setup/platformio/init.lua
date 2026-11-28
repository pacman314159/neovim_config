-- PlatformIO helpers.
-- Submodules are required inside the functions: the whole tree (and the
-- telescope previewers that pioinit needs) used to load at startup, which cost
-- about 200 ms for commands most sessions never use.
local M = {}

local function mod(name)
  return require("project_setup.platformio." .. name)
end

function M.pioinit()
  return mod("pioinit")()
end

function M.piodb()
  return mod("piodb")()
end

function M.piorun(args)
  return mod("piorun")(args)
end

function M.piomon(args)
  return mod("piomon")(args)
end

function M.piolib(args)
  return mod("piolib")(args)
end

function M.piocmd(args)
  return mod("piocmd")(args)
end

function M.piodebug()
  return mod("piodebug")()
end

return M
