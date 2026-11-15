return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false, -- bcuz unsupported
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")

		ts.setup({})

		-- a.k.a `ensure_installed`
		ts.install({ "javascript", "typescript", "lua", "vim", "vimdoc", "query" })

		-- Parsers nvim-treesitter knows how to install. used by auto-install
		local available = {}
		for _, lang in ipairs(ts.get_available()) do
			available[lang] = true
		end

		local function is_installed(lang)
			return vim.list_contains(ts.get_installed(), lang)
		end

		-- Replaces `highlight = { enable = true }` and `indent = { enable = true }`.
		local function start(buf, lang)
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			if not pcall(vim.treesitter.start, buf, lang) then
				return -- parser failed to load; keep regex syntax
			end
			vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			-- additional_vim_regex_highlighting = false is the default behaviour of start()
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("aziznal_treesitter", { clear = true }),
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(args.match) or args.match

				if is_installed(lang) then
					start(args.buf, lang)
				elseif available[lang] then
					-- Replaces `auto_install = true`: install, then start when done.
					ts.install(lang):await(function(err)
						if err then
							return
						end
						vim.schedule(function()
							start(args.buf, lang)
						end)
					end)
				else
					-- Not a treesitter language (or not in nvim-treesitter); try a
					-- bundled parser and silently fall back to regex syntax.
					start(args.buf, lang)
				end
			end,
		})

		-- Replaces `incremental_selection`. nvim-treesitter main removed the module;
		-- Neovim 0.12 ships vim.treesitter.select() instead.
		vim.keymap.set({ "n", "x" }, "<C-space>", function()
			vim.treesitter.select("parent", vim.v.count1)
		end, { desc = "Treesitter: start / grow selection" })

		vim.keymap.set("x", "<BS>", function()
			vim.treesitter.select("child", vim.v.count1)
		end, { desc = "Treesitter: shrink selection" })
		-- scope_incremental = false: nothing to map.
	end,
}
