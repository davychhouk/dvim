return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-mini/mini.icons",
  },
  ft = { "markdown", "vimwiki" },
  config = function()
    require("render-markdown").setup({
      win_options = {
        wrap = { default = vim.o.wrap, rendered = true },
      },
      completions = {
        lsp = { enabled = true },
      },
      -- snacks.image renders mermaid blocks and math; leave them untouched
      code = { disable = { "mermaid" } },
      latex = { enabled = false },
    })
  end,
  keys = {
    {
      "<leader>mt",
      "<cmd>RenderMarkdown toggle<cr>",
      desc = "Toggle render markdown",
    },
  },
}
