return {
  "obsidian-nvim/obsidian.nvim",
  version = "*", -- recommended, use latest release instead of latest commit
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
  },
  -- event = {
  --   "BufReadPre " .. vim.fn.expand("~") .. "/vaults/**.md",
  --   "BufNewFile " .. vim.fn.expand("~") .. "/vaults/**.md",
  -- },
  opts = {
    workspaces = {
      {
        name = "steffs_notes",
        path = "~/vaults/steffs_vault",
      },
    },
    legacy_commands = false,
    completion = {
      min_chars = 2,
    },
  },
  mappings = {
    ["gd"] = {
      action = function()
        return require("obsidian").util.gf_passthrough()
      end,
      opts = { noremap = false, expr = true, buffer = true },
    },
    ["<cr>"] = {
      action = function()
        return require("obsidian").util.smart_action()
      end,
      opts = { buffer = true, expr = true },
    },
  },
}
