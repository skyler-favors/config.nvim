-- [[ Configure Treesitter ]]
-- See `:help nvim-treesitter`
local ensure_installed = require('custom.installed_langs').treesitter

require('nvim-treesitter').setup()
require('nvim-treesitter').install(ensure_installed)

vim.api.nvim_create_autocmd('FileType', {
	pattern = ensure_installed,
	group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
	callback = function()
		pcall(vim.treesitter.start)
		vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end,
})

require('nvim-treesitter-textobjects').setup({
	select = {
		lookahead = true,
	},
	move = {
		set_jumps = true,
	},
})

local select = require('nvim-treesitter-textobjects.select').select_textobject
local move = require('nvim-treesitter-textobjects.move')
local swap = require('nvim-treesitter-textobjects.swap')
local textobjects = 'textobjects'

local select_maps = {
	aa = '@parameter.outer',
	ia = '@parameter.inner',
	af = '@function.outer',
	['if'] = '@function.inner',
	ac = '@class.outer',
	ic = '@class.inner',
}

for key, query in pairs(select_maps) do
	vim.keymap.set({ 'x', 'o' }, key, function()
		select(query, textobjects)
	end)
end

local move_maps = {
	[']m'] = { fn = move.goto_next_start, query = '@function.outer' },
	[']]'] = { fn = move.goto_next_start, query = '@class.outer' },
	[']M'] = { fn = move.goto_next_end, query = '@function.outer' },
	[']['] = { fn = move.goto_next_end, query = '@class.outer' },
	['[m'] = { fn = move.goto_previous_start, query = '@function.outer' },
	['[['] = { fn = move.goto_previous_start, query = '@class.outer' },
	['[M'] = { fn = move.goto_previous_end, query = '@function.outer' },
	['[]'] = { fn = move.goto_previous_end, query = '@class.outer' },
}

for key, spec in pairs(move_maps) do
	vim.keymap.set({ 'n', 'x', 'o' }, key, function()
		spec.fn(spec.query, textobjects)
	end)
end

vim.keymap.set('n', '<leader>a', function()
	swap.swap_next('@parameter.inner')
end)
vim.keymap.set('n', '<leader>A', function()
	swap.swap_previous('@parameter.inner')
end)
