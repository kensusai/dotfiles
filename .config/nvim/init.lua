-- options
vim.opt.shell = "/bin/zsh"
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.expandtab = true
vim.opt.textwidth = 0
vim.opt.autoindent = true
vim.opt.hlsearch = true
vim.opt.clipboard = "unnamed"
vim.opt.backspace = { "indent", "eol", "start" }
vim.opt.termguicolors = true

-- lazy.nvim (プラグインマネージャー。初回起動時に自動インストールされる)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    {
        "ntk148v/vim-horizon",
        priority = 1000,
        config = function()
            vim.cmd.colorscheme("horizon")
        end,
    },
    { "preservim/nerdtree" },
    { "junegunn/fzf", build = ":call fzf#install()" },
    { "neoclide/coc.nvim", branch = "release" },
    { "tpope/vim-fugitive" },
    { "tpope/vim-commentary" },
    { "airblade/vim-gitgutter" },
})

-- NERDTree
-- 引数なしで起動したときにNERDTreeを開く
vim.api.nvim_create_autocmd("StdinReadPre", {
    callback = function()
        vim.g.std_in = 1
    end,
})
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        if vim.fn.argc() == 0 and vim.g.std_in == nil then
            vim.cmd("NERDTree")
        end
    end,
})
vim.keymap.set("n", "<leader>n", ":NERDTreeFocus<CR>")
vim.keymap.set("n", "<C-n>", ":NERDTree<CR>")
vim.keymap.set("n", "<C-t>", ":NERDTreeToggle<CR>")
vim.keymap.set("n", "<C-f>", ":NERDTreeFind<CR>")
