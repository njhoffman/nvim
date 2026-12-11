-- Server capability names shown by the LSP capabilities view.

local display_keys = {
  "callHierarchyProvider",
  "codeActionProvider",
  "codeLensProvider",
  "colorProvider",
  "completionProvider",
  "declarationProvider",
  "definitionProvider",
  "diagnosticProvider",
  "documentFormattingProvider",
  "documentHighlightProvider",
  "documentRangeFormattingProvider",
  "documentSymbolProvider",
  "hoverProvider",
  "implementationProvider",
  "referencesProvider",
  "renameProvider",
  "signatureHelpProvider",
  "typeDefinitionProvider",
  "workspace",
  "workspaceSymbolProvider",
  -- "executeCommandProvider",
  -- 'semanticTokensProvider',
}

-- :lua print(vim.inspect(vim.tbl_keys(vim.lsp.handlers)))
-- - callHierarchy/incomingCalls
-- - callHierarchy/outgoingCalls
-- - textDocument/codeAction
-- - textDocument/completion
-- - textDocument/declaration*
-- - textDocument/definition
-- - textDocument/diagnostic
-- - textDocument/documentHighlight
-- - textDocument/documentSymbol
-- - textDocument/formatting
-- - textDocument/hover
-- - textDocument/implementation*
-- - textDocument/inlayHint
-- - textDocument/publishDiagnostics
-- - textDocument/rangeFormatting
-- - textDocument/references
-- - textDocument/rename
-- - textDocument/semanticTokens/full
-- - textDocument/semanticTokens/full/delta
-- - textDocument/signatureHelp
-- - textDocument/typeDefinition*
-- - window/logMessage
-- - window/showMessage
-- - window/showDocument
-- - window/showMessageRequest
-- - workspace/applyEdit
-- - workspace/configuration
-- - workspace/executeCommand
-- - workspace/inlayHint/refresh
-- - workspace/symbol
-- - workspace/workspaceFolders

return { display_keys = display_keys }
