return {

    -- LSP plugings
    -- alternative plugin for LSP - LSP zero - supposedly easier to run with good defaults
    {
        -- configs
        'neovim/nvim-lspconfig',
        dependencies = {
            -- External tooling manager: LSPs, DAPs, linters, formatters
            'williamboman/mason.nvim',
            -- Connector for mason.nvim and nvim-lspconfig
            'williamboman/mason-lspconfig.nvim',

            { 'j-hui/fidget.nvim', opts = {} },

            -- LSP based completion, docs, help
            {
                "folke/lazydev.nvim",
                ft = "lua",
                opts = {},
            },

            'nvim-telescope/telescope.nvim',
        },
        config = function()
            -- [[ Configure LSP ]]
            --  This function gets run when an LSP connects to a particular buffer.
            --  if there is something compiling that is connected to treesitter it's probably beacuse of this function
            local on_attach = function(client, bufnr)
                -- NOTE: Remember that lua is a real programming language, and as such it is possible
                -- to define small helper and utility functions so you don't have to repeat yourself
                -- many times.
                --
                -- In this case, we create a function that lets us more easily define mappings specific
                -- for LSP related items. It sets the mode, buffer and description for us each time.
                local nmap = function(keys, func, desc, opts)
                    local mode = "n"
                    if opts then
                        mode = opts.mode or "n"
                    end
                    if desc then
                        desc = 'LSP: ' .. desc
                    end

                    vim.keymap.set(mode, keys, func, { buffer = bufnr, desc = desc })
                end


                nmap('<leader>rs', vim.lsp.buf.rename, '[r]ename [s]ymbol under cursor')
                -- TODO
                -- change the binding maybe
                nmap('<leader>ca', vim.lsp.buf.code_action, '[c]ode [a]ction', { mode = { "n", "v" } })

                nmap('gd', require('telescope.builtin').lsp_definitions, '[g]oto [d]efinition')
                -- below one uses raw nvim list, looks meh
                -- vim.keymap.set("n", "gd", vim.lsp.buf.definition, {})
                nmap('gr', require('telescope.builtin').lsp_references, '[g]oto [r]eferences')
                nmap('gI', require('telescope.builtin').lsp_implementations, '[g]oto [i]mplementation')
                nmap('gE', require('telescope.builtin').lsp_type_definitions, '[g]oto Type d[E]finition')
                nmap('<leader>ss', require('telescope.builtin').lsp_document_symbols, '[s]earch document [s]ymbols')
                nmap('<leader>sS', require('telescope.builtin').lsp_dynamic_workspace_symbols,
                    '[s]earch workspace [S]ymbols')

                nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
                nmap('<C-k>', vim.lsp.buf.signature_help, 'Signature Documentation')

                -- Lesser used LSP functionality
                nmap('gD', vim.lsp.buf.declaration, '[g]oto [d]eclaration')
                -- nmap('<leader>wa', vim.lsp.buf.add_workspace_folder, '[w]orkspace [a]dd folder')
                -- nmap('<leader>wr', vim.lsp.buf.remove_workspace_folder, '[w]orkspace [r]emove folder')
                -- nmap('<leader>wl', function()
                --     print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
                -- end, '[w]orkspace [l]ist folders')
                -- Create a command `:Format` local to the LSP buffer
                -- I have spc f as the format script, could probably delete this
                vim.api.nvim_buf_create_user_command(bufnr, 'Format', function(_)
                    vim.lsp.buf.format()
                end, { desc = 'Format current buffer with LSP' })

                -- this is from rust lsp config, not sure if I should run it or not
                -- require'completion'.on_attach(client)

                -- making esc work for hover buffer
                vim.keymap.set("n", "<Esc>", function()
                    -- Get the current window ID
                    local base_win_id = vim.api.nvim_get_current_win()
                    -- Iterate through all windows in the current tab page
                    for _, win_id in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                        -- Check if the window is a floating window created by LSP hover
                        if win_id ~= base_win_id then
                            local win_cfg = vim.api.nvim_win_get_config(win_id)
                            if win_cfg.relative == "win" and win_cfg.win == base_win_id then
                                -- Close the hover window
                                vim.api.nvim_win_close(win_id, {})
                                return
                            end
                        end
                    end
                end, { buffer = bufnr, desc = "Close hover window" })
            end

            -- class Solution:
            --     def twoSum(self, nums: List[int], target: int) -> List[int]:
            --        require('mason')

            -- Mason installs tools; native Neovim APIs configure and enable servers.
            require('mason').setup()

            -- Enable the following language servers.
            local servers = {
                -- gopls = {},
                -- ts_ls = { filetypes = { 'ts', 'js' } },
                -- typescript_language_server = {},
                -- html = { filetypes = { 'html', 'twig', 'hbs'} },
                bashls = { filetypes = { 'bash', 'sh', 'cmd' } },

                lua_ls = {
                    settings = {
                        Lua = {
                            workspace = { checkThirdParty = false },
                            telemetry = { enable = false },
                        },
                    },
                },

                rust_analyzer = {
                    settings = {
                        ["rust-analyzer"] = {
                            imports = {
                                granularity = {
                                    group = "module",
                                },
                                prefix = "self",
                            },
                            cargo = {
                                buildScripts = {
                                    enable = true,
                                },
                            },
                            procMacro = {
                                enable = true,
                            },
                        },
                    },
                },

                basedpyright = {},
                -- settings = {
                --     python = {
                --         analysis = {
                --             diagnosticMode = "workspace", -- Analyze the entire workspace
                --         },
                --     },
                -- },

                -- ast_grep = {
                --     filetypes = {"python"}
                -- },

                ruff = {},

                clangd = {},

                -- tsserver = {
                --     cmd = { "typescript-language-server", "--stdio" },
                --     filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx" },
                --     -- root_dir = function(fname)
                --     --     return util.root_pattern 'tsconfig.json' (fname)
                --     --         or util.root_pattern('package.json', 'jsconfig.json', '.git')(fname)
                --     -- end,
                -- }

            }

            -- nvim-cmp supports additional completion capabilities, so broadcast that to servers
            local capabilities = vim.lsp.protocol.make_client_capabilities()
            capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)

            vim.lsp.config('*', {
                capabilities = capabilities,
                on_attach = on_attach,
            })

            -- Ensure the servers above are installed. Server configuration and enablement
            -- are handled by Neovim's native LSP API below.
            local mason_lspconfig = require 'mason-lspconfig'

            mason_lspconfig.setup {
                ensure_installed = vim.tbl_keys(servers),
                automatic_enable = false,
            }

            for server_name, config in pairs(servers) do
                vim.lsp.config(server_name, config)
            end

            vim.lsp.enable(vim.tbl_keys(servers))
        end
    },
}
