return {
    {
        "savq/melange-nvim",
        priority = 1000,
        config = function()
            vim.cmd.colorscheme("melange")
        end,
    },
    {
        "numToStr/Comment.nvim",
        opts = {},
    },
    {
        "lewis6991/gitsigns.nvim",
        opts = {
            signs = {
                add = { text = "+" },
                change = { text = "~" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
            },
        },
    },
    {
        "echasnovski/mini.nvim",
        config = function()
            require("mini.ai").setup({
                n_lines = 500
            })

            require("mini.surround").setup()

            require("mini.statusline").setup({
                use_icons = vim.g.have_nerd_font,
            })
        end,
    },
}
