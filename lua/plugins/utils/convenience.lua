vim.pack.add({
	{ src = "https://github.com/vladdoster/remember.nvim", name = "remember" },
	{ src = "https://github.com/folke/flash.nvim", name = "flash" },
	{ src = "https://github.com/brenoprata10/nvim-highlight-colors", name = "nvim-highligt-colors" },
})

-- enable remember
require("remember").setup({})
require("nvim-highlight-colors").setup({
	render = "background",
	enable_hex = true,
	enable_short_hex = true,
	enable_rgb = true,
})
