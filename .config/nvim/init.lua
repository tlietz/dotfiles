----------------------------------------------------------------------------
-- Mappings and general configs
---------------------------------------------------------------------------

vim.g.mapleader = " "
vim.wo.relativenumber = true
vim.wo.number = true

vim.opt.shiftwidth = 4 -- Size of an indent
vim.opt.tabstop = 4    -- Number of spaces tabs count for

vim.api.nvim_create_autocmd("FileType", {
	pattern = "sh",              -- "sh" is the filetype for bash/zsh scripts
	callback = function()
		vim.opt_local.expandtab = true -- Use spaces instead of tabs
		vim.opt_local.shiftwidth = 2 -- Size of an indent
		vim.opt_local.tabstop = 2 -- Number of spaces tabs count for
		vim.opt_local.softtabstop = 2 -- Number of spaces a tab counts for while editing,
	end,
})

-- Enable list and set listchars for tabs
vim.o.list = true
vim.o.listchars = 'trail:◦,nbsp:+,tab:│ '
vim.filetype.add({
	pattern = {
		[".*%.go%.tpl"] = "go",
	},
})

local group = vim.api.nvim_create_augroup("Ruff", { clear = true })
vim.api.nvim_create_autocmd("bufWritePost", {
	pattern = "*.py",
	command = "silent !ruff format %",
	group = group,
})

vim.api.nvim_create_autocmd('FileType', {
	pattern = { "java", "python", "go", "sh" },
	callback = function()
		vim.treesitter.start()
	end,
})

-- Diagnostics
vim.keymap.set("n", "<leader>fd", ":lua vim.diagnostic.setqflist()<CR>")

----------------------------------------------------------------------------
-- Plugin manager
----------------------------------------------------------------------------

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	-- LSP Support
	{ 'williamboman/mason.nvim' },
	{ 'williamboman/mason-lspconfig.nvim' },
	{
		'VonHeikemen/lsp-zero.nvim',
		branch = 'v3.x'
	},
	{
		'neovim/nvim-lspconfig',
		-- This ensures the plugin loads as soon as Neovim starts
		lazy = false,
		dependencies = {
			-- Optional: ensures these load in the right order
			{ 'williamboman/mason-lspconfig.nvim' },
		},
	},
	{ 'hrsh7th/cmp-nvim-lsp' },
	{ 'hrsh7th/cmp-nvim-lua' },
	{ 'hrsh7th/nvim-cmp' },
	{ 'hrsh7th/cmp-buffer' },
	{ 'hrsh7th/cmp-path' },
	{ 'hrsh7th/cmp-cmdline' },
	{ 'saadparwaiz1/cmp_luasnip' },
	{ "towolf/vim-helm",         ft = "helm" },

	-- Snippets
	{
		"L3MON4D3/LuaSnip",
		-- follow latest release.
		version = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
		-- install jsregexp (optional!).
		-- build = "make install_jsregexp"
		dependencies = { "rafamadriz/friendly-snippets" },
	},

	-- Syntax highlighting
	{
		'nvim-treesitter/nvim-treesitter',
		build = ':TSUpdate',
		config = function()
			-- This is your configuration that was causing the error at the bottom
			require('nvim-treesitter').setup({
				ensure_installed = { "lua" },
				sync_install = false,
				auto_install = true,
				autotag = {
					enable = true,
					filetypes = {
						'html', 'javascript', 'typescript', 'javascriptreact', 'typescriptreact',
						'svelte', 'vue', 'tsx', 'jsx', 'rescript',
						'xml', 'php', 'markdown', 'astro', 'glimmer', 'handlebars', 'hbs',
						'elixir', 'heex',
					}
				},
				highlight = {
					enable = true,
					additional_vim_regex_highlighting = false,
				},
			})
		end
	},
	{ 'nvim-treesitter/nvim-treesitter-context' },

	-- File, text finder, and undo tree
	{
		"nvim-telescope/telescope.nvim",
		version = '0.1.*',
		dependencies = {
			"nvim-lua/plenary.nvim",
			"debugloop/telescope-undo.nvim",
		},
		config = function()
			require("telescope").setup({
				-- the rest of your telescope config goes here
				extensions = {
					undo = {
						-- telescope-undo.nvim config, see below
					},
					-- other extensions:
					-- file_browser = { ... }
				},
			})
			require("telescope").load_extension("undo")
			vim.keymap.set("n", "<leader>fu", "<cmd>Telescope undo<cr>")
		end,
	},
	-- Git Integration
	{ 'tpope/vim-fugitive' },

	-- Colorscheme
	{
		"catppuccin/nvim",
		name = "catppuccin",
		priority = 1000
	},

	-- QOL
	{ "windwp/nvim-ts-autotag" },
	{
		"nvim-telescope/telescope-file-browser.nvim",
		dependencies = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" }
	},
	{
		"ThePrimeagen/harpoon",
		branch = "harpoon2",
		dependencies = { "nvim-lua/plenary.nvim" }
	},
	{
		"nvim-tree/nvim-tree.lua",
		version = "*",
		lazy = false,
		dependencies = {
			-- "nvim-tree/nvim-web-devicons",
		},
	},
	{
		'MeanderingProgrammer/render-markdown.nvim',
		dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.nvim' }, -- if you use the mini.nvim suite
		-- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.icons' },        -- if you use standalone mini plugins
		-- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' }, -- if you prefer nvim-web-devicons
		---@module 'render-markdown'
		---@type render.md.UserConfig
		opts = {},
	},
	{
		'nvim-java/nvim-java',
		config = function()
			require('java').setup()
			vim.lsp.enable('jdtls')
		end,
	},
	{
		"folke/trouble.nvim",
		opts = {}, -- for default options, refer to the configuration section for custom setup.
		cmd = "Trouble",
		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<cr>",
				desc = "Diagnostics (Trouble)",
			},
			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
				desc = "Buffer Diagnostics (Trouble)",
			},
			{
				"<leader>cs",
				"<cmd>Trouble symbols toggle focus=false<cr>",
				desc = "Symbols (Trouble)",
			},
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP Definitions / references / ... (Trouble)",
			},
			{
				"<leader>xL",
				"<cmd>Trouble loclist toggle<cr>",
				desc = "Location List (Trouble)",
			},
			{
				"<leader>xQ",
				"<cmd>Trouble qflist toggle<cr>",
				desc = "Quickfix List (Trouble)",
			},
		},
	}

})

-----------------------------------------------------------------------------
--- Harpoon
-----------------------------------------------------------------------------
local harpoon = require("harpoon")

-- REQUIRED
harpoon:setup()
-- REQUIRED

vim.keymap.set("n", "<leader>a", function() harpoon:list():append() end)
vim.keymap.set("n", "<leader>h", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)

vim.keymap.set("n", "<C-h>", function() harpoon:list():select(1) end)
vim.keymap.set("n", "<C-t>", function() harpoon:list():select(2) end)
vim.keymap.set("n", "<C-n>", function() harpoon:list():select(3) end)
vim.keymap.set("n", "<C-s>", function() harpoon:list():select(4) end)

-- Toggle previous & next buffers stored within Harpoon list
vim.keymap.set("n", "<C-p>", function() harpoon:list():prev() end)
vim.keymap.set("n", "<C-n>", function() harpoon:list():next() end)

harpoon:setup({})

-- basic telescope configuration
-- local conf = require("telescope.config").values
-- local function toggle_telescope(harpoon_files)
--     local file_paths = {}
--     for _, item in ipairs(harpoon_files.items) do
--         table.insert(file_paths, item.value)
--     end
--
--     require("telescope.pickers").new({}, {
--         prompt_title = "Harpoon",
--         finder = require("telescope.finders").new_table({
--             results = file_paths,
--         }),
--         previewer = conf.file_previewer({}),
--         sorter = conf.generic_sorter({}),
--     }):find()
-- end

-- vim.keymap.set("n", "<C-e>", function() toggle_telescope(harpoon:list()) end,
--     { desc = "Open harpoon window" })

-----------------------------------------------------------------------------
--- Nvim Tree
-----------------------------------------------------------------------------
--- disable netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.termguicolors = true

require("nvim-tree").setup({
	sort = {
		sorter = "case_sensitive",
	},
	actions = {
		open_file = { quit_on_open = true },
	},
	view = {
		relativenumber = true,
		width = 50,
	},
	renderer = {
		group_empty = false,
		indent_markers = {
			enable = true,
		},
		icons = {
			show = {
				file = false,
				folder = false,
				folder_arrow = false,
			}
		}
	},
	filters = {
		dotfiles = false,
	},
	update_focused_file = {
		enable = true,
	},
})

vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>')

----------------------------------------------------------------------------
-- Builtin Terminal Emulator
----------------------------------------------------------------------------
-- Open terminal in various splits
vim.keymap.set('n', '<leader>ts', ':sp|term<CR>')
vim.keymap.set('n', '<leader>tt', ':vsp|term<CR>')
vim.keymap.set('n', '<leader>tn', ':tabnew|term<CR>')

-- Map <Esc> to exit terminal-mode
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')

-- simulates i CTRL-R (pasting a buffer) in terminal-mode
local function charinput()
	return '<C-\\><C-N>"' .. vim.fn.nr2char(vim.fn.getchar()) .. 'pi'
end
vim.keymap.set('t', '<C-R>', charinput, { expr = true })

----------------------------------------------------------------------------
-- Colorscheme
----------------------------------------------------------------------------

vim.o.termguicolors = true
vim.cmd.colorscheme "catppuccin"

----------------------------------------------------------------------------
-- File finder
----------------------------------------------------------------------------
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, {})
vim.keymap.set('n', '<leader>fg', builtin.live_grep, {})
vim.keymap.set('n', '<leader>fb', builtin.buffers, {})
vim.keymap.set('n', '<leader>fh', builtin.help_tags, {})

vim.api.nvim_set_keymap(
	"n",
	"<leader>fe",
	":Telescope file_browser<CR>",
	{ noremap = true }
)

----------------------------------------------------------------------------
-- Fugitive
----------------------------------------------------------------------------
vim.keymap.set('n', '<leader>g', ":Git<CR>", { noremap = true })

----------------------------------------------------------------------------
-- LSP support
----------------------------------------------------------------------------
local function in_qmk_keyboard_dir()
	local current_path = vim.api.nvim_buf_get_name(0)
	return string.find(current_path, "qmk-keyboards", 1, true) ~= nil
end

local lsp_zero = require('lsp-zero')

lsp_zero.on_attach(function(client, bufnr)
	local opts = { buffer = bufnr, remap = false }

	vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
	vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
	vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
	vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float({ focusable = true }) end, opts)
	vim.keymap.set("n", "[d", function() vim.diagnostic.goto_next() end, opts)
	vim.keymap.set("n", "]d", function() vim.diagnostic.goto_prev() end, opts)
	vim.keymap.set("n", "<leader>vca", function() vim.lsp.buf.code_action() end, opts)
	vim.keymap.set("n", "<leader>vrr", function() vim.lsp.buf.references() end, opts)
	vim.keymap.set("n", "<leader>vrn", function() vim.lsp.buf.rename() end, opts)
	vim.keymap.set("i", "<C-h>", function() vim.lsp.buf.signature_help() end, opts)
	lsp_zero.buffer_autoformat()

	if in_qmk_keyboard_dir() then
		vim.diagnostic.enable(false)

		-- show syntax highlighting even with undefined macros
		for _, group in ipairs(vim.fn.getcompletion("@lsp", "highlight")) do
			vim.api.nvim_set_hl(0, group, {})
		end
	end
end)

-- to learn how to use mason.nvim with lsp-zero
-- read this: https://github.com/VonHeikemen/lsp-zero.nvim/blob/v3.x/doc/md/guides/integrate-with-mason-nvim.md
require('mason').setup({})
require('mason-lspconfig').setup({
	ensure_installed = {
		'lua_ls'
	},
	handlers = {
		-- Default handler for all servers not specifically listed below
		lsp_zero.default_setup,

		jdtls = function() end, -- nvim-java manages jdtls

		-- Custom handler for lua_ls
		lua_ls = function()
			local lua_opts = lsp_zero.nvim_lua_ls()

			vim.lsp.config('lua_ls', lua_opts)
			vim.lsp.enable('lua_ls')
		end,
		-- Custom handler for tailwindcss
		tailwindcss = function()
			vim.lsp.config('tailwindcss', {
				-- capabilities are usually handled by lsp-zero defaults,
				-- but you can explicitly define them here if needed
				filetypes = { "html", "elixir", "eelixir", "heex" },
				init_options = {
					userLanguages = {
						elixir = "html-eex",
						eelixir = "html-eex",
						heex = "html-eex",
					},
				},
				settings = {
					tailwindCSS = {
						experimental = {
							classRegex = {
								'class[:]\\s*"([^"]*)"',
							},
						},
					},
				},
			})
			vim.lsp.enable('tailwindcss')
		end,

		-- Custom handler for emmet_ls
		emmet_ls = function()
			vim.lsp.config('emmet_ls', {
				filetypes = { "html", "css", "elixir", "eelixir", "heex" },
			})
			vim.lsp.enable('emmet_ls')
		end,
	},

})

-- Set Treesitter context styles
vim.api.nvim_exec([[ hi TreesitterContextLineNumber guifg=NONE guibg=Grey gui=NONE guisp=NONE ]], false)
vim.api.nvim_exec([[ hi TreesitterContext guifg=NONE guibg=#4e4f4f gui=NONE guisp=NONE ]], false)
vim.api.nvim_set_hl(0, '@lsp.type.comment.c', {})
vim.api.nvim_set_hl(0, '@lsp.type.comment.cpp', {})

----------------------------------------------------------------------------
-- Autocomplete
----------------------------------------------------------------------------

local cmp = require('cmp')
local cmp_select = { behavior = cmp.SelectBehavior.Select }

-- this is the function that loads the extra snippets to luasnip
-- from rafamadriz/friendly-snippets
local ls = require "luasnip"
require('luasnip.loaders.from_vscode').lazy_load()

local s = ls.snippet
local t = ls.text_node

ls.setup({
	load_ft_func =
		require("luasnip.extras.filetype_functions").extend_load_ft({
			markdown = { "lua", "json" },
			html = { "javascript" }
		})
})

ls.filetype_extend("heex", { "html" })
ls.filetype_extend("elixir", { "html" })

ls.add_snippets("elixir", {
	-- IO.inspect() binding() with easy to search for label
	s("iib", {
		t('IO.inspect(binding(), label: "asdf", limit: :infinity)'),
	}),
	s("pii", {
		t('|> IO.inspect(label: "asdf", limit: :infinity)'),
	}),
	s("dbg", {
		t('dbg(limit: :infinity)'),
	}),
	s("pdbg", {
		t('|> dbg(limit: :infinity)'),
	}),
})


cmp.setup({
	sources = {
		{ name = 'path' },
		{ name = 'nvim_lsp' },
		{ name = 'luasnip', keyword_length = 1 },
		{ name = 'nvim_lua' },
		{ name = 'buffer',  keyword_length = 3 },
	},
	formatting = lsp_zero.cmp_format(),
	mapping = cmp.mapping.preset.insert({
		['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
		['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
		-- <C-i> is recognized as <Tab>
		['<Tab>'] = cmp.mapping.select_next_item(cmp_select),
		['<C-y>'] = cmp.mapping.confirm({ select = true }),
		['<C-c>'] = cmp.mapping.complete(),
		['<C-e>'] = cmp.mapping.abort(),
	}),
})
