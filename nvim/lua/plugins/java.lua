return {
  "nvim-java/nvim-java",
  dependencies = {
    "MunifTanjim/nui.nvim",
    "mfussenegger/nvim-dap",
    -- spring boot support, pinned to the commit the nvim-java README verifies
    {
      "JavaHello/spring-boot.nvim",
      commit = "218c0c26c14d99feca778e4d13f5ec3e8b1b60f0",
    },
  },
  -- not lazy-loaded by filetype: setup() must register the jdtls config before
  -- the first java buffer attaches, and loading eagerly matches the upstream
  -- README and avoids the lazy-load dap autoconfig issue
  config = function()
    require("java").setup()
    vim.lsp.enable("jdtls")

    -- to pin a JDK, uncomment and point path at the jdk home (bin/java)
    -- vim.lsp.config("jdtls", {
    --   settings = {
    --     java = {
    --       configuration = {
    --         runtimes = {
    --           { name = "JavaSE-21", path = "/opt/jdk-21", default = true },
    --         },
    --       },
    --     },
    --   },
    -- })
  end,
}
