return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup()

    require("nvim-treesitter").install({
      "lua",
      "markdown",
      "markdown_inline",
      "json",
      "yaml",
      "bash",
      "python",
      "kotlin",
      "typescript",
      "tsx",
      "javascript",
      "go",
      "gomod",
    })

    vim.api.nvim_create_autocmd("FileType", {
      callback = function()
        pcall(vim.treesitter.start)
      end,
    })
  end,
}
