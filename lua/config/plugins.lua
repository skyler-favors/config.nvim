local interactions = require 'config.interactions'

local M = {}

local function telescope_spec()
  return {
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      'nvim-telescope/telescope-ui-select.nvim',
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      local telescope = require 'telescope'
      local builtin = require 'telescope.builtin'
      telescope.setup {
        extensions = { ['ui-select'] = { require('telescope.themes').get_dropdown() } },
        pickers = { lsp_definitions = { jump_type = 'never' } },
      }
      pcall(telescope.load_extension, 'fzf')
      pcall(telescope.load_extension, 'ui-select')

      interactions.map('search', 'n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      interactions.map('search', 'n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      interactions.map('search', 'n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      interactions.map('search', 'n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
      interactions.map('search', 'n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      interactions.map('search', 'n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      interactions.map('search', 'n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      interactions.map('search', 'n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
      interactions.map('search', 'n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch recent files' })
      interactions.map('search', 'n', '<leader><leader>', builtin.buffers, { desc = 'Find existing buffers' })
      interactions.map('search', 'n', '<leader>/', function()
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown { winblend = 10, previewer = false })
      end, { desc = 'Fuzzily search current buffer' })
      interactions.map('search', 'n', '<leader>s/', function()
        builtin.live_grep { grep_open_files = true, prompt_title = 'Live Grep in Open Files' }
      end, { desc = '[S]earch open files' })
      interactions.map('search', 'n', '<leader>sn', function()
        builtin.find_files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[S]earch [N]eovim files' })
    end,
  }
end

local function harpoon_spec()
  return {
    'https://github.com/ThePrimeagen/harpoon.git',
    branch = 'harpoon2',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      local harpoon = require 'harpoon'
      harpoon:setup()
      interactions.map('marks', 'n', '<leader>ma', function()
        harpoon:list():add()
      end, { desc = '[M]arks [A]dd file' })
      interactions.map('marks', 'n', '<leader>mm', function()
        harpoon.ui:toggle_quick_menu(harpoon:list())
      end, { desc = '[M]arks [M]enu' })
      for index = 1, 4 do
        local mark = index
        interactions.map('marks', 'n', '<leader>m' .. index, function()
          harpoon:list():select(mark)
        end, { desc = '[M]arks select ' .. mark })
      end
      interactions.map('marks', 'n', '<leader>mp', function()
        harpoon:list():prev()
      end, { desc = '[M]arks [P]revious' })
      interactions.map('marks', 'n', '<leader>mn', function()
        harpoon:list():next()
      end, { desc = '[M]arks [N]ext' })
    end,
  }
end

local function completion_spec()
  return {
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (vim.fn.has 'win32' == 0 and vim.fn.executable 'make' == 1) and 'make install_jsregexp' or nil,
        opts = {},
      },
      'folke/lazydev.nvim',
    },
    opts = {
      keymap = { preset = 'default', ['<Tab>'] = {
        function()
          return '\t'
        end,
      } },
      appearance = { nerd_font_variant = 'mono' },
      completion = { documentation = { auto_show = false, auto_show_delay_ms = 500 } },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev' },
        providers = { lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 } },
      },
      snippets = { preset = 'luasnip' },
      fuzzy = { implementation = 'lua' },
      signature = { enabled = true },
    },
  }
end

local function core_specs()
  return {
    { 'NMAC427/guess-indent.nvim' },
    {
      'lewis6991/gitsigns.nvim',
      opts = {
        signs = {
          add = { text = '+' },
          change = { text = '~' },
          delete = { text = '_' },
          topdelete = { text = '‾' },
          changedelete = { text = '~' },
        },
        on_attach = function(bufnr)
          local gitsigns = require 'gitsigns'
          local function map(mode, lhs, rhs, desc, opts)
            opts = vim.tbl_extend('force', { buffer = bufnr, desc = desc }, opts or {})
            interactions.map('git-hunks', mode, lhs, rhs, opts)
          end

          map('n', ']c', function()
            if vim.wo.diff then
              return ']c'
            end
            vim.schedule(function()
              gitsigns.nav_hunk 'next'
            end)
            return '<Ignore>'
          end, 'Next Git hunk', { expr = true })
          map('n', '[c', function()
            if vim.wo.diff then
              return '[c'
            end
            vim.schedule(function()
              gitsigns.nav_hunk 'prev'
            end)
            return '<Ignore>'
          end, 'Previous Git hunk', { expr = true })

          map('n', '<leader>hs', gitsigns.stage_hunk, '[H]unk [S]tage')
          map('n', '<leader>hr', gitsigns.reset_hunk, '[H]unk [R]eset')
          map('v', '<leader>hs', function()
            gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
          end, '[H]unk [S]tage')
          map('v', '<leader>hr', function()
            gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
          end, '[H]unk [R]eset')
          map('n', '<leader>hS', gitsigns.stage_buffer, '[H]unks [S]tage buffer')
          map('n', '<leader>hu', gitsigns.undo_stage_hunk, '[H]unk [U]ndo stage')
          map('n', '<leader>hR', gitsigns.reset_buffer, '[H]unks [R]eset buffer')
          map('n', '<leader>hp', gitsigns.preview_hunk, '[H]unk [P]review')
          map('n', '<leader>hb', function()
            gitsigns.blame_line { full = true }
          end, '[H]unk [B]lame line')
          map('n', '<leader>hd', gitsigns.diffthis, '[H]unks [D]iff index')
          map('n', '<leader>hD', function()
            gitsigns.diffthis '~'
          end, '[H]unks [D]iff parent')
          map('n', '<leader>hQ', function()
            gitsigns.setqflist 'all'
          end, '[H]unks send all to [Q]uickfix')
          map('n', ']q', '<cmd>cnext<CR>', 'Next quickfix item')
          map('n', '[q', '<cmd>cprev<CR>', 'Previous quickfix item')
          map('n', '<leader>hq', '<cmd>copen<CR>', '[H]unks open [Q]uickfix')
          map('n', '<leader>tb', gitsigns.toggle_current_line_blame, '[T]oggle Git [B]lame')
          map('n', '<leader>td', gitsigns.toggle_deleted, '[T]oggle Git [D]eleted')
        end,
      },
    },
    {
      'folke/which-key.nvim',
      event = 'VimEnter',
      opts = {
        delay = 0,
        icons = {
          mappings = vim.g.have_nerd_font,
          keys = vim.g.have_nerd_font and {} or {
            Up = '<Up> ',
            Down = '<Down> ',
            Left = '<Left> ',
            Right = '<Right> ',
            C = '<C-...> ',
            M = '<M-...> ',
            D = '<D-...> ',
            S = '<S-...> ',
            CR = '<CR> ',
            Esc = '<Esc> ',
            ScrollWheelDown = '<ScrollWheelDown> ',
            ScrollWheelUp = '<ScrollWheelUp> ',
            NL = '<NL> ',
            BS = '<BS> ',
            Space = '<Space> ',
            Tab = '<Tab> ',
            F1 = '<F1>',
            F2 = '<F2>',
            F3 = '<F3>',
            F4 = '<F4>',
            F5 = '<F5>',
            F6 = '<F6>',
            F7 = '<F7>',
            F8 = '<F8>',
            F9 = '<F9>',
            F10 = '<F10>',
            F11 = '<F11>',
            F12 = '<F12>',
          },
        },
        spec = {
          { '<leader>s', group = '[S]earch' },
          { '<leader>t', group = '[T]oggle' },
          { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
          { '<leader>m', group = '[M]arks' },
          { '<leader>o', group = '[O]perations' },
          { '<leader>9', group = '[9]9' },
        },
      },
    },
    telescope_spec(),
    harpoon_spec(),
    completion_spec(),
    {
      'folke/tokyonight.nvim',
      priority = 1000,
      config = function()
        require('tokyonight').setup { styles = { comments = { italic = false } } }
        vim.cmd.colorscheme 'tokyonight-night'
      end,
    },
    { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },
    {
      'echasnovski/mini.nvim',
      config = function()
        require('mini.ai').setup { n_lines = 500 }
        require('mini.surround').setup()
        local statusline = require 'mini.statusline'
        statusline.setup { use_icons = vim.g.have_nerd_font }
        statusline.section_location = function()
          return '%2l:%-2v'
        end
      end,
    },
  }
end

function M.setup()
  local specs = core_specs()
  vim.list_extend(specs, require('config.languages').specs(interactions))
  vim.list_extend(specs, require('config.project').specs(interactions))
  require('lazy').setup(specs, {
    ui = {
      icons = vim.g.have_nerd_font and {} or {
        cmd = '⌘',
        config = '🛠',
        event = '📅',
        ft = '📂',
        init = '⚙',
        keys = '🗝',
        plugin = '🔌',
        runtime = '💻',
        require = '🌙',
        source = '📄',
        start = '🚀',
        task = '📌',
        lazy = '💤 ',
      },
    },
  })
end

return M
