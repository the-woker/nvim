vim.pack.add({
	{ src = "https://github.com/ficcdaf/ashen.nvim", name = "ashen" },
	{ src = "https://github.com/tadaa/vimade", name = "vimade" },
})

require("ashen").setup({
	transparent = true,
})
require("vimade").setup({
	recipe = { "minimalist", { animate = true } },
	fadelevel = 0.8,
})
