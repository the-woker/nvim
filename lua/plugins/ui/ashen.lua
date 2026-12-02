vim.pack.add({
	{ src = "https://github.com/ficcdaf/ashen.nvim", name = "ashen" },
})

require("ashen").setup({
	transparent = true,
})
require("vimade").setup({
	recipe = { "minimalist", { animate = true } },
	fadelevel = 0.8,
})
