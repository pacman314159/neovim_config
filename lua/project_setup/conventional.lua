-- Plain (non-PlatformIO) projects: compile and run in a floating terminal.
local function float(cmd)
  vim.cmd("write | FloatermNew! --position=topright --autoclose=0 --width=0.3 --height=0.4 " .. cmd)
end

local function run_python()
  float("python " .. vim.fn.shellescape(vim.fn.expand("%:p")))
end

local function compile_cpp()
  local name = vim.fn.expand("%:r")
  float(("g++ *.cpp -o %s.exe"):format(name))
end

local function run_cpp()
  local name = vim.fn.expand("%:r")
  float(("g++ *.cpp -o %s.exe & %s.exe"):format(name, name))
end

local function compile_c()
  local name = vim.fn.expand("%:r")
  float(("gcc *.c -o %s.exe"):format(name))
end

local function run_c()
  local name = vim.fn.expand("%:r")
  float(("gcc *.c -o %s.exe & %s.exe"):format(name, name))
end

return {
  compile_cpp = compile_cpp,
  run_cpp = run_cpp,
  compile_c = compile_c,
  run_c = run_c,
  run_python = run_python,
}
