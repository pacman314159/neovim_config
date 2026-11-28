-- LaTeX backend: the three Zed tasks, ported.
--   compile -> one pdflatex pass, for fast iteration
--   build   -> the project's own build.ps1 (two passes + PDF archiving),
--              or latexmk twice-pass equivalent when there is no script
--   open    -> the produced PDF in SumatraPDF
local M = {}

local INFO = vim.log.levels.INFO
local WARN = vim.log.levels.WARN
local ERR = vim.log.levels.ERROR

local function notify(msg, level)
  vim.notify(msg, level or INFO, { title = "LaTeX" })
end

local function read_file(path)
  local fd = io.open(path, "r")
  if not fd then
    return nil
  end
  local body = fd:read("*a")
  fd:close()
  return body
end

-- A directory qualifies as a LaTeX project root when it holds the build script
-- or a .tex file that declares a document class.
local function is_project_root(dir)
  if vim.fn.filereadable(dir .. "/build.ps1") == 1 then
    return true
  end
  if vim.fn.filereadable(dir .. "/main.tex") == 1 then
    return true
  end
  for _, file in ipairs(vim.fn.glob(dir .. "/*.tex", false, true)) do
    local body = read_file(file)
    if body and body:find("\\documentclass", 1, true) then
      return true
    end
  end
  return false
end

-- Walk up from the current file until a project root appears.
local function project_root()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" then
    dir = vim.fn.getcwd()
  end

  while dir ~= "" do
    if is_project_root(dir) then
      return dir
    end
    local parent = vim.fn.fnamemodify(dir, ":h")
    if parent == dir then
      break
    end
    dir = parent
  end
end

-- build.ps1 is the source of truth when it exists: it declares the entry file
-- ($src) and the output name ($doc), which is what -jobname must match.
local function from_build_script(root)
  local body = read_file(root .. "/build.ps1")
  if not body then
    return nil
  end
  local src = body:match("%$src%s*=%s*'([^']+)'") or body:match('$src%s*=%s*"([^"]+)"')
  local doc = body:match("%$doc%s*=%s*'([^']+)'") or body:match('$doc%s*=%s*"([^"]+)"')
  return src, doc
end

local function detect_entry(root)
  local src, doc = from_build_script(root)
  if src then
    return src, doc or src
  end

  if vim.fn.filereadable(root .. "/main.tex") == 1 then
    return "main", "main"
  end

  -- Otherwise: the .tex file that actually declares a document class.
  for _, file in ipairs(vim.fn.glob(root .. "/*.tex", false, true)) do
    local body = read_file(file)
    if body and body:find("\\documentclass", 1, true) then
      local name = vim.fn.fnamemodify(file, ":t:r")
      return name, name
    end
  end
end

-- Public: root, entry name, output name for the current buffer.
function M.context()
  local root = project_root()
  if not root then
    return nil
  end
  local src, doc = detect_entry(root)
  if not src then
    return nil
  end
  return root, src, doc
end

-- pdflatex -file-line-error prints "file:line: message".
local function parse_errors(text)
  local items = {}
  for line in text:gmatch("[^\r\n]+") do
    local file, lnum, msg = line:match("^(.-):(%d+):%s*(.-)$")
    if file and msg ~= "" then
      table.insert(items, { filename = file, lnum = tonumber(lnum), text = msg })
    end
  end
  return items
end

local function report(res)
  local out = (res.stdout or "") .. "\n" .. (res.stderr or "")
  local items = parse_errors(out)

  if #items > 0 then
    vim.fn.setqflist({}, " ", { title = "LaTeX", items = items })
    vim.cmd("copen")
    notify(("%d LaTeX error(s)"):format(#items), ERR)
  elseif res.code ~= 0 then
    notify("LaTeX failed (exit " .. tostring(res.code) .. "). Check the .log file.", ERR)
  else
    notify("LaTeX OK")
  end
end

local function run(cmd, cwd)
  vim.system(cmd, { cwd = cwd, text = true }, function(res)
    vim.schedule(function()
      report(res)
    end)
  end)
end

-- Single pass. Fast, no archiving: use while writing.
function M.compile()
  local root, src, doc = M.context()
  if not root then
    notify("No LaTeX project here (expected build.ps1 or main.tex)", WARN)
    return
  end

  run({
    "pdflatex",
    "-synctex=1",
    "-interaction=nonstopmode",
    "-file-line-error",
    "-jobname=" .. doc,
    src .. ".tex",
  }, root)
end

-- Full build: delegate to the project's script so the versions\NNN_*.pdf
-- archive keeps working exactly as before.
function M.build()
  local root, src, doc = M.context()
  if not root then
    notify("No LaTeX project here (expected build.ps1 or main.tex)", WARN)
    return
  end

  local script = root .. "/build.ps1"
  if vim.fn.filereadable(script) == 1 then
    -- Same convention as the PlatformIO backend: long, noisy builds run in a
    -- visible floaterm. It also means a build is never silently killed by a
    -- quit -- you see it happen.
    local shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
    vim.cmd(("FloatermNew! --width=0.8 --height=0.8 %s -NoProfile -ExecutionPolicy Bypass -File %s")
      :format(shell, vim.fn.shellescape(script)))
    return
  end

  -- No script: latexmk settles references and the bibliography on its own.
  run({
    "latexmk",
    "-pdf",
    "-interaction=nonstopmode",
    "-synctex=1",
    "-jobname=" .. doc,
    src .. ".tex",
  }, root)
end

function M.open()
  local root, _, doc = M.context()
  if not root then
    notify("No LaTeX project here (expected build.ps1 or main.tex)", WARN)
    return
  end

  local pdf = root .. "/" .. doc .. ".pdf"
  if vim.fn.filereadable(pdf) == 0 then
    local found = vim.fn.glob(root .. "/*.pdf", false, true)
    if #found == 0 then
      notify("No PDF yet: compile first (<leader>r)", WARN)
      return
    end
    pdf = found[1]
  end

  if vim.fn.getfsize(pdf) == 0 then
    notify("PDF is empty: the last build was interrupted. Run <leader>b.", WARN)
    return
  end

  local sumatra = vim.fn.expand("$LOCALAPPDATA") .. "/SumatraPDF/SumatraPDF.exe"
  if vim.fn.executable(sumatra) == 1 then
    vim.fn.jobstart({ sumatra, "-reuse-instance", pdf }, { detach = true })
  else
    vim.ui.open(pdf)
  end
end

return M
