return {
  -- CookCLI ships the language server: `cook lsp` (stdio).
  cmd = { 'cook', 'lsp' },

  -- Neovim maps `.cook` files to the `cook` filetype.
  filetypes = { 'cook' },

  -- Use the repository root so the server indexes the whole recipe folder.
  -- Without a matching marker the server still attaches (single file mode).
  root_markers = { '.git' },

  on_attach = function(client)
    -- `cook lsp` marks the whole `@ingredient{amount}` span as a single
    -- `variable` semantic token, which overrides the finer-grained treesitter
    -- captures (name, quantity, unit) and leaves the text looking uncolored.
    -- Removing the capability keeps treesitter highlighting in charge.
    client.server_capabilities.semanticTokensProvider = nil
  end,

  handlers = {
    -- cooklang-language-server 0.7.0 flags every timer unit (`minutes`,
    -- `hours`, `s`, ...) as unknown. The parser accepts them, so drop those
    -- diagnostics instead of showing false errors.
    ['textDocument/publishDiagnostics'] = function(err, result, ctx)
      if result and result.diagnostics then
        result.diagnostics = vim.tbl_filter(function(d)
          return not (d.message or ''):find('^Unknown timer unit', 1, false)
        end, result.diagnostics)
      end
      vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
    end,
  },
}
