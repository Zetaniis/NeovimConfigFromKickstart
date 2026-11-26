return {
    {

        "ThePrimeagen/refactoring.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
            "nvim-telescope/telescope.nvim",
            "lewis6991/async.nvim",
        },
        lazy = false,
        opts = {},
        config = function()
            require('refactoring').setup({
                -- prompt_func_return_type = {
                --     go = false,
                --     java = false,
                --
                --     cpp = false,
                --     c = false,
                --     h = false,
                --     hpp = false,
                --     cxx = false,
                -- },
                -- prompt_func_param_type = {
                --     go = false,
                --     java = false,
                --
                --     cpp = false,
                --     c = false,
                --     h = false,
                --     hpp = false,
                --     cxx = false,
                -- },
                printf_statements = {},
                print_var_statements = {},
                show_success_message = false,
            })
            vim.keymap.set(
                { "n", "v", "x" },
                "<leader>rr",
                ":Refactor ",
                { desc = "[r]efactor...", noremap = true }
            )
        end
    }
}
