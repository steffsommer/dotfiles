vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    require("util.lsp").setup_default_keybindings(ev)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "help" },
  callback = function()
    vim.api.nvim_set_keymap("n", "gd", "<C-]>", { noremap = true })
    vim.api.nvim_set_keymap("n", "q", ":q<CR>", { noremap = true })
    vim.opt.number = true
    vim.opt.relativenumber = true
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "go" },
  callback = function(opts)
    local keymap_opts = { buffer = opts.buf }
    vim.keymap.set("n", "<leader>rp", ":term go run .<CR>", keymap_opts)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "qf" },
  callback = function()
    vim.opt.relativenumber = false
  end,
})

-- close nvim-dap widget window with 'q'
vim.api.nvim_create_autocmd("FileType", {
  pattern = "dap-float",
  callback = function()
    vim.api.nvim_buf_set_keymap(0, "n", "q", "<cmd>close!<CR>", { noremap = true, silent = true })
  end,
})

-- fix gq not working in markdown files
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "markdown" then
      vim.bo[ev.buf].formatexpr = ""
    end
  end,
})
