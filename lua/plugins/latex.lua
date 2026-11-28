-- LaTeX. Phase 2 of the config work: the full compile/view/sync workflow is
-- designed against the report_oisp and pknu_latex projects.
--
-- Viewer note: this vimtex version has no "sumatra" method, so the general
-- viewer is used. SumatraPDF is not on PATH here, hence the explicit path.
return {
  {
    "lervag/vimtex",
    ft = { "tex", "plaintex", "bib" },
    init = function()
      vim.g.vimtex_view_method = "general"
      vim.g.vimtex_view_general_viewer = vim.fn.expand("$LOCALAPPDATA") .. "/SumatraPDF/SumatraPDF.exe"
      vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"
    end,
  },
}
