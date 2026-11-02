local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
package.path = table.concat({ root .. '/lua/?.lua', root .. '/lua/?/init.lua', package.path }, ';')

local failures = 0
local function test(name, run)
  local ok, err = pcall(run)
  if ok then
    print('ok - ' .. name)
  else
    failures = failures + 1
    print('not ok - ' .. name .. ': ' .. err)
  end
end

local function equal(actual, expected)
  assert(vim.deep_equal(actual, expected), 'expected ' .. vim.inspect(expected) .. ', got ' .. vim.inspect(actual))
end

test('language tools include servers and formatters', function()
  local languages = require 'config.languages'
  equal(languages.ensure_installed(), { 'lua_ls', 'stylua' })
end)

test('manual formatting policy disables automatic formatting', function()
  local languages = require 'config.languages'
  equal(languages.format_on_save 'c', nil)
  equal(languages.format_on_save 'lua', { timeout_ms = 500, lsp_format = 'fallback' })
end)

test('project resolution prefers the discovered root', function()
  local project = require 'config.project'
  equal(
    project.resolve('/work/repo/lua/init.lua', '/fallback', function()
      return '/work/repo'
    end),
    '/work/repo'
  )
end)

test('project resolution falls back when no root exists', function()
  local project = require 'config.project'
  equal(
    project.resolve('', '/fallback', function()
      return nil
    end),
    '/fallback'
  )
end)

test('interaction ownership rejects collisions', function()
  local calls = {}
  local registry = require('config.interactions').new(function(...)
    table.insert(calls, { ... })
  end)
  registry:map('windows', 'n', '<C-h>', 'left')
  local ok = pcall(function()
    registry:map('harpoon', 'n', '<C-h>', 'mark')
  end)
  equal(ok, false)
  equal(#calls, 1)
end)

test('interaction ownership permits explicit replacement', function()
  local calls = {}
  local registry = require('config.interactions').new(function(...)
    table.insert(calls, { ... })
  end)
  registry:map('lsp', 'n', 'K', 'hover')
  registry:map('rust', 'n', 'K', 'rust-hover', { replace = true })
  equal(#calls, 2)
end)

test('claimed interactions participate in collision detection', function()
  local registry = require('config.interactions').new(function() end)
  registry:claim('lazy-loader', 'n', '<leader>f')
  local ok = pcall(function()
    registry:map('other', 'n', '<leader>f', 'format')
  end)
  equal(ok, false)
end)

test('empty mode claims overlap normal and visual modes', function()
  local registry = require('config.interactions').new(function() end)
  registry:claim('lazy-loader', '', '<leader>f')
  for _, mode in ipairs { 'n', 'x', 's', 'o' } do
    local ok = pcall(function()
      registry:map('other', mode, '<leader>f', 'format')
    end)
    equal(ok, false)
  end
end)

test('terminal toggle preserves the session and recreates deleted buffers', function()
  require('config.interactions').setup_global()
  local toggle = vim.fn.maparg('<C-t>', 'n', false, true).callback
  equal(vim.fn.maparg('<C-t>', 't', false, true).callback, toggle)
  local editor = vim.api.nvim_get_current_buf()
  toggle()
  local terminal = vim.api.nvim_get_current_buf()
  local job = vim.b.terminal_job_id
  equal(vim.bo.buftype, 'terminal')
  toggle()
  equal(vim.fn.bufwinid(terminal), -1)
  equal(vim.api.nvim_get_current_buf(), editor)
  equal(vim.api.nvim_buf_is_valid(terminal), true)
  toggle()
  equal(vim.api.nvim_get_current_buf(), terminal)
  equal(vim.b.terminal_job_id, job)
  vim.api.nvim_buf_delete(terminal, { force = true })
  toggle()
  local replacement = vim.api.nvim_get_current_buf()
  assert(replacement ~= terminal)
  equal(vim.bo.buftype, 'terminal')
  vim.cmd 'only!'
  toggle()
  equal(vim.fn.bufwinid(replacement), -1)
  equal(vim.api.nvim_buf_is_valid(replacement), true)
  vim.api.nvim_buf_delete(replacement, { force = true })
end)

if failures > 0 then
  error(string.format('%d test(s) failed', failures))
end

print 'all tests passed'
