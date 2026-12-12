-- ============================================================
-- Requirements check (vim.lsp.config / vim.lsp.enable need 0.11+)
-- ============================================================
if vim.fn.has("nvim-0.11") == 0 then
    vim.notify("This config requires Neovim 0.11+", vim.log.levels.ERROR)
    return
end

-- ============================================================
-- Options
-- ============================================================
vim.g.mapleader = " "

vim.cmd("syntax on")
vim.cmd("filetype plugin indent on")

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.number = true
vim.opt.relativenumber = true   -- hybrid: absolute number on the cursor line
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.showmode = false        -- lualine already shows INSERT / NORMAL
vim.opt.guicursor = "n-v-c-i:block" -- block cursor in insert mode too

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.mouse = "a"
vim.opt.scrolloff = 8

-- Nerd Font glyphs, built from code points so nothing gets mangled when pasting
local nf = vim.fn.nr2char
local icons = {
    error = nf(0xf057) .. " ", -- circled x
    warn  = nf(0xf071) .. " ", -- triangle
    info  = nf(0xf05a) .. " ",
    hint  = nf(0xf0eb) .. " ", -- light bulb
}

-- ============================================================
-- Plugin manager (lazy.nvim bootstraps itself on first launch)
-- ============================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim (is git installed?):\n", "ErrorMsg" },
            { out, "WarningMsg" },
        }, true, {})
        return
    end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

    -- File tree on the left
    {
        "nvim-tree/nvim-tree.lua",
        version = "*",
        lazy = false,
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
            view = { width = 30, side = "left" },
            renderer = { group_empty = true },
            filters = { dotfiles = false },
            git = { enable = true },
        },
    },

    -- Colourscheme: Oxocarbon (the theme nyoom.nvim uses)
    {
        "nyoom-engineering/oxocarbon.nvim",
        lazy = false,
        priority = 1000,
        build = false,
    },

    { "nvim-tree/nvim-web-devicons", lazy = true },

    -- Breadcrumb (the "ƒ spawn_ping_worker" part of the statusline)
    {
        "SmiteshP/nvim-navic",
        opts = { highlight = false },
    },

    -- Statusline
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons", "SmiteshP/nvim-navic" },
        opts = function()
            local navic = require("nvim-navic")
            return {
                options = {
                    theme = "auto", -- follows the active colourscheme
                    -- powerline arrows
                    section_separators = { left = nf(0xe0b0), right = nf(0xe0b2) },
                    component_separators = { left = nf(0xe0b1), right = nf(0xe0b3) },
                },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = {
                        "branch",
                        {
                            "diagnostics",
                            sources = { "nvim_diagnostic" },
                            symbols = {
                                error = icons.error, warn = icons.warn,
                                info = icons.info, hint = icons.hint,
                            },
                        },
                    },
                    lualine_c = {
                        { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
                        { "filename", path = 1 }, -- relative path: src/ping_worker.rs
                        {
                            function() return navic.get_location() end,
                            cond = function() return navic.is_available() end,
                        },
                    },
                    lualine_x = {},
                    lualine_y = { "progress" },
                    lualine_z = { "location" },
                },
            }
        end,
    },

    -- Tabline: per-buffer diagnostics, shifted right of the file tree
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
            options = {
                diagnostics = "nvim_lsp",
                diagnostics_indicator = function(_, _, diag)
                    local out = {}
                    if diag.error then out[#out + 1] = icons.error .. diag.error end
                    if diag.warning then out[#out + 1] = icons.warn .. diag.warning end
                    return table.concat(out, " ")
                end,
                indicator = { style = "icon", icon = "▎" },
                separator_style = "thin",
                always_show_bufferline = true,
                offsets = {
                    { filetype = "NvimTree", text = "Files", highlight = "Directory", separator = true },
                },
            },
        },
    },

    -- Indent guides, with the current scope highlighted
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",
        opts = {
            indent = { char = "│" },
            scope = { show_start = false, show_end = false },
        },
    },
})

-- ============================================================
-- Colourscheme (pcall so a failed first-time plugin install can't break startup)
-- ============================================================
vim.opt.background = "dark"
pcall(vim.cmd.colorscheme, "oxocarbon")

-- ============================================================
-- Keymaps
-- ============================================================
vim.keymap.set("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file tree" })
vim.keymap.set("n", "<leader>E", "<cmd>NvimTreeFileFind<cr>", { desc = "Reveal current file in tree" })

-- ============================================================
-- Diagnostics: icons in the sign column + "●" inline messages
-- ============================================================
vim.diagnostic.config({
    virtual_text = { prefix = "●", spacing = 4 },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = icons.error,
            [vim.diagnostic.severity.WARN]  = icons.warn,
            [vim.diagnostic.severity.INFO]  = icons.info,
            [vim.diagnostic.severity.HINT]  = icons.hint,
        },
    },
    underline = true,
    severity_sort = true,
})

-- ============================================================
-- Language servers (only enabled when the binary is installed)
-- ============================================================
vim.lsp.config("clangd", {
    cmd = { "clangd" },
    filetypes = { "c", "cpp" },
    root_markers = { "compile_commands.json", ".git" },
})

vim.lsp.config("rust_analyzer", {
    cmd = { "rust-analyzer" }, -- rustup: `rustup component add rust-analyzer`
    filetypes = { "rust" },
    root_markers = { "Cargo.toml", "rust-project.json", ".git" },
})

-- server name -> executable. Add more here (e.g. basedpyright, lua_ls) after
-- giving them a vim.lsp.config(...) block above.
local servers = {
    clangd = "clangd",
    rust_analyzer = "rust-analyzer",
}
for name, bin in pairs(servers) do
    if vim.fn.executable(bin) == 1 then
        vim.lsp.enable(name)
    end
end

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client then return end

        -- breadcrumbs for the statusline
        if client.server_capabilities.documentSymbolProvider then
            require("nvim-navic").attach(client, args.buf)
        end

        -- inline hints like `future:` and `start: Instant`
        if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
        end
    end,
})
