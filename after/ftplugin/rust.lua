local interactions = require 'config.interactions'
local bufnr = vim.api.nvim_get_current_buf()

interactions.map('rust', 'n', '<leader>ca', function()
  vim.cmd.RustLsp 'codeAction' -- supports rust-analyzer's grouping
end, { silent = true, buffer = bufnr, desc = 'Rust code action' })

interactions.map('rust', 'n', 'K', function()
  vim.cmd.RustLsp { 'hover', 'actions' }
end, { silent = true, buffer = bufnr, desc = 'Rust hover actions' })

interactions.map('rust', 'n', '<leader>oc', function()
  vim.cmd.RustLsp 'openCargo'
end, { silent = true, buffer = bufnr, desc = '[O]pen [C]argo.toml' })
