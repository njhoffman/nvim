-- copilot-cmp calls client.is_stopped() without self, which Neovim 0.14 rejects with an error on
-- every attach. Replace the check before the plugin's autocommands use it.
require("copilot_cmp.source").is_available = function(self)
  return not self.client:is_stopped()
    and vim.lsp.buf_is_attached(vim.api.nvim_get_current_buf(), self.client.id)
end

require("copilot_cmp").setup()
