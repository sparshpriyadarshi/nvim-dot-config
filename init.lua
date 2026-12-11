-- Bootstrap lazy.nvim
-- --------------------------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n", "ErrorMsg" }, { out, "WarningMsg" },
			{ "\nPress any key to exit..." } }, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
-- vim.g.mapleader = "\\" -- defaults
-- vim.g.maplocalleader = "\\"
vim.g.mapleader = " "
vim.g.maplocalleader = " "
-- --------------------------------------------------------------------------------------

vim.opt.number = true
vim.opt.cursorline = true
vim.opt.signcolumn = "number"
vim.opt.colorcolumn = "120" --"80" this is outrageous
vim.opt.relativenumber = false
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.winborder = "rounded"
vim.opt.list = true
-- vim.opt.listchars = { tab = ">> ", trail = "·", nbsp = "␣" }
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.cmdheight = 1 -- i feel like this at the moment...
vim.opt.scrolloff = 0

vim.g.netrw_liststyle = 3
vim.g.netrw_winsize = 20
vim.g.netrw_banner = 0
vim.opt.completeopt = "menu,popup,noselect" -- should have been default, shame
vim.opt.termguicolors = true                -- fixed colors in tmux along with tmux conf
vim.cmd("packadd nohlsearch")               -- auto nohl


-- Highlight when yanking (copying) text
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- open quickfix whenever its post ...
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
	pattern = "*grep*",
	command = "copen",
})

-- for _just_ helpgrep do below:
-- vim.api.nvim_create_autocmd("QuickFixCmdPost", {
--   pattern = "helpgrep",
--   command = "copen",
-- })


-- Escape out of terminal easily...
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>")

--#LSP------------------------------------
vim.lsp.config("*", {
	root_markers = { '.git' },
})

-- LUA
--  since using luarocks setup...
vim.lsp.config('lua_ls', {
	cmd = { 'lua-language-server' },
	filetypes = { 'lua' },
	root_markers = {
		".luarc.json",
		".luarc.jsonc",
		".luacheckrc",
		".stylua.toml",
		".git",
	},
	settings = {
		Lua = {
			runtime = {
				version = 'Lua 5.1',
				path = {
					'?.lua',
					'?/init.lua',
					vim.fn.expand '~/.luarocks/share/lua/5.1/?.lua',
					vim.fn.expand '~/.luarocks/share/lua/5.1/?/init.lua',
					'/usr/share/5.1/?.lua',
					'/usr/share/lua/5.1/?/init.lua'
				}
			},
			workspace = {
				library = {
					vim.fn.expand '~/.luarocks/share/lua/5.1',
					'/usr/share/lua/5.1',
					'/usr/local/share/lua/5.1', -- inspect etc rocks here...
					'/usr/local/lib/lua/5.1', -- happens to have luv.so here..
					'${3rd}/luv/library', -- steal type defs for luv from here...
					--#example how this is used...
					-- @type somelib -- see luaCATS
					-- local somelib = require("somelibalias")
					--#end example
					'${workspaceFolder}',
				}
			},
			diagnostics = {
				globals = { "vim" }, -- Keeps the LSP from complaining about the 'vim' global
			},
		}
	}
})


vim.lsp.enable("lua_ls")



-- GO
vim.lsp.config("gopls", {
	-- Command and arguments to start the server.
	cmd = { "gopls" }, -- gopls should be on path
	-- HOVERS are weird TODO fix me
	-- Filetypes to automatically attach to.
	filetypes = { "go", "gomod", "gowork", "gotmpl" },

	root_markers = { "go.mod", "go.work" },
	single_file_support = true,
	settings = {
		gopls = {
			analyses = {
				unusedparams = true,
			},
			staticcheck = true,
			gofumpt = true,
		},
	}
})

vim.lsp.enable("gopls", true)

-- JAVA
vim.lsp.config("jdtls", {
	cmd = { "jdtls" },                                      -- install this on your system first...
	filetypes = { "java" },
	root_markers = { "pom.xml", "build.gradle", "build.xml" }, --order matters
	settings = {
		java = {
			-- Custom eclipse.jdt.ls options go here
		},
	},
})
-- disabling auto start for now since it is
-- riddling workspace folders everywhere, todo find perm fix
vim.lsp.enable("jdtls", false)


-- WEB
vim.lsp.config("vscode-html-language-server", {
	cmd = { "vscode-html-language-server", "--stdio" },
	filetypes = { "html" },
})
-- vim.lsp.enable("vscode-html-language-server")

vim.lsp.config("vscode-css-language-server", {
	cmd = { "vscode-css-language-server", "--stdio" },
	filetypes = { "css" },
})
-- vim.lsp.enable("vscode-css-language-server")

vim.lsp.config("vscode-json-language-server", {
	cmd = { "vscode-json-language-server", "--stdio" },
	filetypes = { "json" },
})
-- vim.lsp.enable("vscode-json-language-server")

-- TODO FIX ESLINT
vim.lsp.config("vscode-eslint-language-server", {
	cmd = { "vscode-eslint-language-server", "--stdio" },
	filetypes = { "js" },
	root_markers = {},
})
-- vim.lsp.enable("vscode-eslint-language-server")


vim.lsp.config("clangd", {
	cmd = {
		'clangd',
		'--clang-tidy',
		'--background-index',
		'--offset-encoding=utf-8',
	},
	root_markers = { '.clangd', 'compile_commands.json' },
	filetypes = { 'c', 'cpp' },
	single_file_support = true
})
vim.lsp.enable("clangd", false)

vim.lsp.config("pyright", {
	cmd = { "pyright-langserver", "--stdio" },
	root_markers = {
		'pyproject.toml',
		'uv.lock',
		'setup.py',
		'setup.cfg',
		'requirements.txt',
		'Pipfile',
		'pyrightconfig.json',
		'.git'
	},
	filetypes = { "python" },
	before_init = function(_, config)
		local root = config.root_dir
		if root then
			local venv_python = root .. '/.venv/bin/python'
			-- Use '/.venv/Scripts/python.exe' if you are on Windows
			if vim.fn.executable(venv_python) == 1 then
				config.settings = config.settings or {}
				config.settings.python = config.settings.python or {}
				config.settings.python.pythonPath = venv_python
			end
		end
	end,
	python = {
		analysis = {
			-- -- Ignore all files for analysis to exclusively use Ruff for linting
			-- ignore = { "*" },

			typeCheckingMode = 'basic',
			autoSearchPaths = true,
			useLibraryCodeForTypes = true,
			diagnosticMode = 'openFilesOnly',
		},
	},
	pyright = {
		disableOrganizeImports = true,
	}
})
vim.lsp.enable("pyright", true)

-- temp fn for file formatting using ruff
local function ruffFormatFile()
	if vim.fn.executable("ruff") == 1 then
		vim.cmd([[%!ruff format -]])
	else
		vim.print("error: ruff wasn't found...")
	end
end
vim.keymap.set("n", "<leader>pyf", function() ruffFormatFile() end)
---------------------------------------------------------------beg-ruff
-- cant get this to behave with pyright, using shell ruff install for now as below
-- :%!ruff format -
--
--
-- vim.lsp.config('ruff', { -- mainly for linter
-- 	init_options = {
-- 		settings = {
-- 			-- Ruff language server settings go here
-- 		}
-- 	}
-- })
-- vim.lsp.enable('ruff', false)
-- vim.api.nvim_create_autocmd("LspAttach", {
--   group = vim.api.nvim_create_augroup('lsp_attach_disable_ruff_hover', { clear = true }),
--   callback = function(args)
--     local client = vim.lsp.get_client_by_id(args.data.client_id)
--     if client == nil then
--       return
--     end
--     if client.name == 'ruff' then
--       -- Disable hover in favor of Pyright
--       client.server_capabilities.hoverProvider = false
--     end
--   end,
--   desc = 'LSP: Disable hover capability from Ruff',
-- })
-------------------------------------------------------------end-ruff


vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("my.lsp", {}),
	callback = function(args)
		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
		if client:supports_method("textDocument/implementation") then
			-- Create a keymap for vim.lsp.buf.implementation ...
		end

		-- Enable auto-completion. Note: Use CTRL-Y to select an item. |complete_CTRL-Y|
		if client:supports_method("textDocument/completion") then
			-- Optional: trigger autocompletion on EVERY keypress. May be slow!
			-- local chars = {}; for i = 32, 126 do table.insert(chars, string.char(i)) end
			-- client.server_capabilities.completionProvider.triggerCharacters = chars
			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
		end

		--try using gq instead, vimionic
		--[[
			if client:supports_method("textDocument/formatting") then
				-- Create a keymap
				vim.keymap.set({ "n", "v" }, "<leader>lf", function()
					vim.lsp.buf.format({ bufnr = args.buf, id = client.id, timeout_ms = 1000 })
					print("INFO: lsp formatted")
				end, { buffer = args.buf })
			end

		-- dont want this..TODO
		-- Auto-format ("lint") on save.
		-- Usually not needed if server supports "textDocument/willSaveWaitUntil".
		if not client:supports_method("textDocument/willSaveWaitUntil")
			and client:supports_method("textDocument/formatting") then
			vim.api.nvim_create_autocmd("BufWritePre", {
				group = vim.api.nvim_create_augroup("my.lsp", { clear = false }),
				buffer = args.buf,
				callback = function()
					vim.lsp.buf.format({ bufnr = args.buf, id = client.id, timeout_ms = 1000 })
				end,
			})
		end
		--]]
		vim.diagnostic.config({ virtual_text = true, virtual_lines = false, float = true })
	end,
})


vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
-- this breaks at the moment...
-- vim.lsp.linked_editing_range.enable(not vim.lsp.linked_editing_range.is_enabled())

vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
vim.lsp.inline_completion.enable(not vim.lsp.inline_completion.is_enabled())

--#END-LSP------------------------------------

-- Setup lazy.nvim
require("lazy").setup({
	spec = { -- add your plugins here
		{
			"echasnovski/mini.nvim",
			enabled = true,
			config = function()
				local colors = require("mini.colors")
				colors.setup()
				local icons = require("mini.icons")
				icons.setup()
				local statusline = require("mini.statusline")
				statusline.setup()
				-- local tabline = require("mini.tabline")
				-- tabline.setup()
				local cmdline = require("mini.cmdline")
				cmdline.setup()
				local statuscolumn = require("mini.statuscolumn")
				statuscolumn.setup()
				local git = require("mini.git")
				git.setup()
				local minifuzzy = require('mini.fuzzy')
				minifuzzy.setup()
				-- local files = require("mini.files")
				-- files.setup()
				-- local trailspace = require("mini.trailspace")
				-- trailspace.setup()
				-- local map = require("mini.map")
				-- map.setup()
				local miniclue = require('mini.clue')
				miniclue.setup({
					triggers = {
						-- Leader triggers
						{ mode = { 'n', 'x' }, keys = '<Leader>' },

						-- `[` and `]` keys
						{ mode = 'n',          keys = '[' },
						{ mode = 'n',          keys = ']' },

						-- Built-in completion
						{ mode = 'i',          keys = '<C-x>' },

						-- `g` key
						{ mode = { 'n', 'x' }, keys = 'g' },

						-- Marks
						{ mode = { 'n', 'x' }, keys = "'" },
						{ mode = { 'n', 'x' }, keys = '`' },

						-- Registers
						{ mode = { 'n', 'x' }, keys = '"' },
						{ mode = { 'i', 'c' }, keys = '<C-r>' },

						-- Window commands
						{ mode = 'n',          keys = '<C-w>' },

						-- `z` key
						{ mode = { 'n', 'x' }, keys = 'z' },
					},

					clues = {
						-- Enhance this by adding descriptions for <Leader> mapping groups
						miniclue.gen_clues.square_brackets(),
						miniclue.gen_clues.builtin_completion(),
						miniclue.gen_clues.g(),
						miniclue.gen_clues.marks(),
						miniclue.gen_clues.registers(),
						miniclue.gen_clues.windows(),
						miniclue.gen_clues.z(),
					},
				})
			end
		},

		{
			"nvim-treesitter/nvim-treesitter",
			build = ":TSUpdate",
			lazy = false,

			config = function()
				-- ensure parsers are installed
				require("nvim-treesitter").install({
					"go", "c", "lua", "vim", "vimdoc", "query", "heex", "javascript", "html", "bash", "java",
					"python" })

				-- enable treesitter highlighting
				vim.api.nvim_create_autocmd("FileType", {
					callback = function(args)
						pcall(vim.treesitter.start, args.buf)
					end,
				})
			end,
		},
		{
			'nvim-telescope/telescope.nvim',
			version = '*',
			dependencies = {
				'nvim-lua/plenary.nvim',
				-- optional but recommended
				{ 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
			},
			config = function ()
				local builtin = require('telescope.builtin')
				vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
				vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
				vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
				vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
			end
		}
	}, -- end spec
	-- Configure any other settings here. See the documentation for more details.
	-- colorscheme that will be used when installing plugins.
	install = {
		colorscheme = { "default" } -- at the moment overridden by vim colorscheme i set
	},
	-- automatically check for plugin updates
	checker = {
		enabled = false
	}

})

vim.cmd.colorscheme("habamax")

print("init.lua")
