local M = {}

local session_root

local function directory(path)
  if not path or path == '' then
    return nil
  end
  local stat = vim.uv.fs_stat(path)
  return stat and stat.type == 'directory' and path or vim.fs.dirname(path)
end

function M.resolve(path, fallback, root_finder)
  local start = directory(path) or fallback
  local root = start and root_finder(start) or nil
  return root or fallback
end

function M.session_root()
  if not session_root then
    local cwd = assert(vim.uv.cwd(), 'current working directory is unavailable')
    session_root = M.resolve(cwd, cwd, function(start)
      return vim.fs.root(start, '.git')
    end)
  end
  return session_root
end

function M.for_buffer(bufnr)
  local cwd = assert(vim.uv.cwd(), 'current working directory is unavailable')
  local path = vim.api.nvim_buf_get_name(bufnr or 0)
  return M.resolve(path, cwd, function(start)
    return vim.fs.root(start, '.git')
  end)
end

function M.join(root, ...)
  return vim.fs.joinpath(root, ...)
end

function M.build_script(root)
  local script = M.join(root, 'scripts', 'build.sh')
  return vim.fn.filereadable(script) == 1 and script or nil
end

function M.specs(interactions)
  return {
    {
      'ThePrimeagen/99',
      config = function()
        local ai = require '99'
        local root = M.session_root()
        ai.setup {
          provider = ai.Providers.OpenCodeProvider,
          model = 'openai/gpt-6.1-sol',
          logger = {
            level = ai.DEBUG,
            path = M.join('/tmp', vim.fs.basename(root) .. '.99.debug'),
            print_on_error = true,
          },
          tmp_dir = M.join(root, 'tmp'),
          completion = {
            custom_rules = { vim.fn.expand '~/.cursor/skills/' },
            files = {},
            source = 'native',
          },
          md_files = { 'AGENT.md' },
        }

        interactions.map('ai', 'v', '<leader>9v', ai.visual, { desc = '[9]9 [V]isual prompt' })
        interactions.map('ai', 'n', '<leader>9x', ai.stop_all_requests, { desc = '[9]9 Cancel requests' })
        interactions.map('ai', 'n', '<leader>9s', ai.search, { desc = '[9]9 [S]earch' })
      end,
    },
    {
      'stevearc/overseer.nvim',
      config = function()
        local overseer = require 'overseer'
        overseer.setup {
          task_list = {
            direction = 'float',
            bindings = { ['<Esc>'] = 'Close' },
            float_opts = { border = 'rounded', win_opts = { winblend = 5 } },
          },
        }

        interactions.map('tasks', 'n', '<leader>or', '<cmd>OverseerRun<cr>', { desc = '[O]verseer [R]un' })
        interactions.map('tasks', 'n', '<leader>ot', '<cmd>OverseerToggle<cr>', { desc = '[O]verseer [T]oggle' })

        overseer.register_template {
          name = 'Build project script',
          generator = function(opts, cb)
            local fallback = M.for_buffer(0)
            local root = M.resolve(opts.dir, fallback, function(start)
              return vim.fs.root(start, '.git')
            end)
            local script = M.build_script(root)
            if not script then
              cb {}
              return
            end
            cb {
              {
                name = 'Run scripts/build.sh',
                builder = function()
                  return {
                    cmd = { script },
                    cwd = root,
                    components = { 'default', 'on_result_diagnostics' },
                  }
                end,
              },
            }
          end,
        }
      end,
    },
  }
end

return M
