-- PHP / Laravel on top of lazyvim.plugins.extras.lang.php (intelephense).

--- Project root of a buffer (directory with composer.json).
local function php_root(buf)
  return vim.fs.root(buf, { "composer.json" })
end

local function exists(path)
  return vim.uv.fs_stat(path) ~= nil
end

return {
  -- LSP: Intelephense (premium licence)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        intelephense = {
          init_options = {
            licenceKey = vim.fn.expand("~/.config/intelephense/licence.txt"),
          },
          settings = {
            intelephense = {
              stubs = {
                "apache", "bcmath", "Core", "curl", "date", "dom", "fileinfo", "filter", "gd", "hash",
                "iconv", "json", "libxml", "mbstring", "mysqli", "openssl", "pcre", "PDO", "pdo_mysql",
                "Phar", "SimpleXML", "soap", "sockets", "sodium", "SPL", "standard", "superglobals",
                "tokenizer", "xml", "xmlreader", "xmlwriter", "zip", "zlib",
                "laravel", ".stubs/laravel-helpers.php",
              },
              files = {
                maxSize = 1000000,
                associations = { "*.php", "*.phtml" },
                exclude = {
                  "**/.git/**", "**/.worktrees/**", "**/.claude/worktrees/**", "**/node_modules/**", "**/.history/**", "**/storage/**", "**/cache/**",
                  "**/vendor/**/Tests/**", "**/vendor/**/tests/**", "**/vendor/**/test/**",
                  "**/vendor/**/*Test.php", "**/vendor/**/docs/**", "**/vendor/**/doc/**",
                  "**/vendor/**/examples/**", "**/vendor/**/example/**",
                },
              },
              diagnostics = { enable = true, run = "onSave", embeddedLanguages = true },
              format = { enable = false }, -- conform handles formatting
              environment = { phpVersion = "8.2.0", includePaths = { "vendor" } },
              telemetry = { enabled = false },
              completion = {
                triggerParameterHints = true,
                insertUseDeclaration = true,
                fullyQualifyGlobalConstantsAndFunctions = false,
              },
            },
          },
        },
      },
    },
  },

  -- Format (<leader>cf): the project's own tool.
  --   .php-cs-fixer(.dist).php in the root -> phpcbf PSR12 (indentation, if vendor/bin/phpcbf exists)
  --                                           + php-cs-fixer (project rules)
  --   otherwise                             -> Laravel Pint
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      local util = require("conform.util")
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.php = function(buf)
        local root = php_root(buf)
        if root and (exists(root .. "/.php-cs-fixer.php") or exists(root .. "/.php-cs-fixer.dist.php")) then
          local chain = exists(root .. "/vendor/bin/phpcbf") and { "phpcbf" } or {}
          table.insert(chain, "php_cs_fixer")
          return chain
        end
        return { "pint" }
      end
      opts.formatters = opts.formatters or {}
      local cwd = util.root_file({ "composer.json" })
      opts.formatters.pint = { cwd = cwd }
      opts.formatters.phpcbf = { cwd = cwd, prepend_args = { "--standard=PSR12" } }
      -- php-cs-fixer refuses PHP newer than it supports (local PHP is 8.6).
      opts.formatters.php_cs_fixer = { env = { PHP_CS_FIXER_IGNORE_ENV = "1" } }
    end,
  },

  -- Lint: PHPStan on save, only when the project has a phpstan config and vendor/bin/phpstan.
  -- (phpcs from the LazyVim extra is turned off.)
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.php = {}

      vim.api.nvim_create_autocmd("BufWritePost", {
        group = vim.api.nvim_create_augroup("php_phpstan", { clear = true }),
        pattern = "*.php",
        callback = function(ev)
          local root = vim.fs.root(ev.buf, { "phpstan.neon", "phpstan.neon.dist" })
          local bin = root and root .. "/vendor/bin/phpstan"
          if not bin or vim.fn.executable(bin) == 0 then
            return
          end
          local lint = require("lint")
          lint.linters.phpstan.cmd = bin
          lint.try_lint("phpstan", { cwd = root })
        end,
      })
    end,
  },

  -- Laravel: pickers via Snacks. Loads only inside a Laravel project.
  {
    "adalessa/laravel.nvim",
    dependencies = { "MunifTanjim/nui.nvim", "nvim-lua/plenary.nvim", "nvim-neotest/nvim-nio" },
    ft = { "php", "blade" },
    event = { "BufEnter composer.json" },
    cond = function()
      return vim.fn.filereadable("artisan") == 1
    end,
    keys = {
      { "<leader>ll", function() Laravel.pickers.laravel() end, desc = "Laravel: Picker" },
      { "<leader>la", function() Laravel.pickers.artisan() end, desc = "Laravel: Artisan" },
      { "<leader>lr", function() Laravel.pickers.routes() end, desc = "Laravel: Routes" },
      { "<leader>lm", function() Laravel.pickers.related() end, desc = "Laravel: Related files" },
      { "<leader>lk", function() Laravel.pickers.make() end, desc = "Laravel: Make" },
    },
    opts = {
      features = { pickers = { provider = "snacks" } },
    },
  },
}
