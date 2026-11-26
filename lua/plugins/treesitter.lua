local parsers = {
    'c',
    'cpp',
    'go',
    'lua',
    'python',
    'rust',
    'toml',
    'tsx',
    'javascript',
    'typescript',
    'vimdoc',
    'vim',
    'bash',
    'markdown',
    'markdown_inline',
}

return {
    {
        'nvim-treesitter/nvim-treesitter',
        branch = 'main',
        lazy = false,
        build = function()
            local treesitter = require('nvim-treesitter')
            treesitter.install(parsers, { max_jobs = 2, summary = true }):wait(300000)
            treesitter.update(parsers, { max_jobs = 2, summary = true }):wait(300000)
        end,
        config = function()
            require('nvim-treesitter').setup()

            local group = vim.api.nvim_create_augroup('UserTreesitter', { clear = true })
            vim.api.nvim_create_autocmd('FileType', {
                group = group,
                pattern = {
                    'c',
                    'cpp',
                    'go',
                    'lua',
                    'python',
                    'rust',
                    'toml',
                    'typescript',
                    'typescriptreact',
                    'javascript',
                    'javascriptreact',
                    'vimdoc',
                    'vim',
                    'bash',
                    'markdown',
                    'sh',
                },
                callback = function()
                    vim.treesitter.start()
                    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end,
            })
        end,
    },
    {
        'nvim-treesitter/nvim-treesitter-textobjects',
        branch = 'main',
        dependencies = { 'nvim-treesitter/nvim-treesitter' },
        config = function()
            require('nvim-treesitter-textobjects').setup({
                select = { lookahead = true },
                move = { set_jumps = true },
            })

            local select = require('nvim-treesitter-textobjects.select')
            local move = require('nvim-treesitter-textobjects.move')
            local swap = require('nvim-treesitter-textobjects.swap')

            local function select_object(key, query)
                vim.keymap.set({ 'x', 'o' }, key, function()
                    select.select_textobject(query, 'textobjects')
                end)
            end

            select_object('aa', '@parameter.outer')
            select_object('ia', '@parameter.inner')
            select_object('af', '@function.outer')
            select_object('if', '@function.inner')
            select_object('ac', '@class.outer')
            select_object('ic', '@class.inner')

            local function move_to(key, query, method)
                vim.keymap.set({ 'n', 'x', 'o' }, key, function()
                    move[method](query, 'textobjects')
                end)
            end

            move_to(']m', '@function.outer', 'goto_next_start')
            move_to(']]', '@class.outer', 'goto_next_start')
            move_to(']M', '@function.outer', 'goto_next_end')
            move_to('][', '@class.outer', 'goto_next_end')
            move_to('[m', '@function.outer', 'goto_previous_start')
            move_to('[[', '@class.outer', 'goto_previous_start')
            move_to('[M', '@function.outer', 'goto_previous_end')
            move_to('[]', '@class.outer', 'goto_previous_end')

            vim.keymap.set('n', '<leader>fa', function()
                swap.swap_next('@parameter.inner')
            end, { desc = 'Swap parameter with next' })
            vim.keymap.set('n', '<leader>fA', function()
                swap.swap_previous('@parameter.inner')
            end, { desc = 'Swap parameter with previous' })
        end,
    },
}
