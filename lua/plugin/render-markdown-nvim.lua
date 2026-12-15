return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-mini/mini.icons",
  },
  ft = { "markdown", "vimwiki" },
  config = function()
    require("render-markdown").setup({
      completions = {
        lsp = { enabled = true },
      },
      -- Snacks handles images, Mermaid blocks and math.
      link = { image = "", image_custom = false },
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
