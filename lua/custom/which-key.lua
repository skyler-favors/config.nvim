local wk = require('which-key')

wk.add({
	{ '<leader>c', group = 'cellular automaton' },
	{ '<leader>cr', '<cmd>CellularAutomaton make_it_rain<cr>', desc = 'Make it rain!' },
	{ '<leader>cg', '<cmd>CellularAutomaton game_of_life<cr>', desc = 'Game of Life' },
	{ '<leader>cs', '<cmd>CellularAutomaton scramble<cr>', desc = 'Scramble' },

	{ '<leader>d', group = 'diff / diagnostics' },
	{ '<leader>dp', '<cmd>diffput<cr>', desc = 'Diff Put' },

	{ '<leader>p', group = 'python' },
	{ '<leader>pf', '<cmd>!yapf -i %:p<cr>', desc = 'Format Current Python File' },

	{ '<leader>r', group = 'tabs' },
	{ '<leader>rt', '<cmd>set tabstop=2 shiftwidth=2 expandtab | retab<cr>', desc = 'Set Tabs 2' },
	{ '<leader>rr', '<cmd>set tabstop=4 shiftwidth=4 expandtab | retab<cr>', desc = 'Set Tabs 4' },
})
