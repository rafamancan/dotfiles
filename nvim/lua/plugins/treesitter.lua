-- LazyVim configures nvim-treesitter (highlight, indent, textobjects).
-- Only the extra parsers are listed here.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "lua", "bash",
        "javascript", "typescript", "tsx", "html", "css", "scss",
        "php", "php_only", "phpdoc", "blade",
        "json", "yaml", "markdown", "markdown_inline",
        "regex", "sql", "dockerfile", "gitignore",
      },
    },
  },
}
