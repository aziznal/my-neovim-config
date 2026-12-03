return {
  settings = {
    basedpyright = {
      analysis = {
        -- basedpyright defaults to "recommended", which is far stricter than
        -- pyright and very loud about third-party code. "standard" matches
        -- pyright's own default.
        typeCheckingMode = "standard",
        diagnosticMode = "openFilesOnly",
        autoImportCompletions = true,
      },
    },
  },
}
