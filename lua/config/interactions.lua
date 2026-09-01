local M = {}

local Registry = {}
Registry.__index = Registry

local function modes(mode)
  local requested = type(mode) == 'table' and mode or { mode }
  local expanded = {}
  for _, current in ipairs(requested) do
    if current == '' then
      vim.list_extend(expanded, { 'n', 'x', 's', 'o' })
    else
      table.insert(expanded, current)
    end
  end
  return expanded
end

local function scope(opts)
  if opts.buffer == nil or opts.buffer == false then
    return 'global'
  end
  return 'buffer:' .. tostring(opts.buffer == true and vim.api.nvim_get_current_buf() or opts.buffer)
end

function Registry:claim(owner, mode, lhs, opts)
  assert(type(owner) == 'string' and owner ~= '', 'interaction owner is required')
  opts = vim.tbl_extend('force', {}, opts or {})

  local replace = opts.replace == true
  opts.replace = nil

  local mapping_scope = scope(opts)
  for _, current_mode in ipairs(modes(mode)) do
    local key = table.concat({ mapping_scope, current_mode, lhs }, '\0')
    local existing = self.owners[key]
    if existing and existing ~= owner and not replace then
      error(string.format('interaction %s in %s mode is owned by %s, not %s', lhs, current_mode, existing, owner))
    end
    self.owners[key] = owner
  end

  return opts
end

function Registry:map(owner, mode, lhs, rhs, opts)
  opts = self:claim(owner, mode, lhs, opts)
  self.setter(mode, lhs, rhs, opts)
end

function M.new(setter)
  return setmetatable({ setter = setter, owners = {} }, Registry)
end

local default = M.new(vim.keymap.set)

function M.map(...)
  return default:map(...)
end

function M.claim(...)
  return default:claim(...)
end

function M.setup_global()
  M.map('terminal', 'n', '<leader>tt', ':split | term<CR>', { desc = '[T]erminal below' })
  M.map('clipboard', 'x', 'p', '"_dP', { desc = 'Paste (keep clipboard)' })
  M.map('search', 'n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlights' })
  M.map('diagnostics', 'n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
  M.map('diagnostics', 'n', '<leader>d', vim.diagnostic.open_float, { desc = 'Open [D]iagnostic' })
  M.map('windows', 'n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  M.map('windows', 'n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  M.map('windows', 'n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  M.map('windows', 'n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
end

return M
