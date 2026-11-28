local M = {}

-- Open a web search in the default browser.
-- vim.ui.open hands the URL to the OS, so spaces, &, # and ? survive intact
-- (the old "!start" version truncated the query and flashed a console).
function M.google()
  local prompt = vim.fn.input("Google: ")
  if prompt == "" then
    return
  end
  vim.ui.open("https://www.google.com/search?q=" .. vim.uri_encode(prompt))
end

return M
