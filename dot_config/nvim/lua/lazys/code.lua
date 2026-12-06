local language = require("language").language

return {
  {
    "windwp/nvim-autopairs",
    dependencies = {},
    config = function()
      local npairs = require("nvim-autopairs")
      npairs.setup({
        check_ts = true,
      })
    end,
    event = "VeryLazy",
  },

  {
    "nvim-treesitter/nvim-treesitter",
    event = { "VeryLazy" },
    cmd = { "TSUpdate", "TSInstall", "TSLog", "TSUninstall" },
    config = function()
      require("nvim-treesitter")
          .install({
            "rust",
            "javascript",
            "zig",
            "json",
            "html",
            "lua",
            "vim",
            "bash",
            "typespec",
            "vimdoc",
            "typescript",
            "tsx",
            "vue",
            "java",
            "yaml",
            "go",
            "markdown",
            "markdown_inline",
            "dart",
            "http",
          })
          :wait(300000)
    end,
    enabled = true,
  },

  -- 跳转引用
  {
    "mawkler/refjump.nvim",
    event = "LspAttach", -- Uncomment to lazy load
    opts = {
      keymaps = {
        enable = true,
        next = "<M-n>", -- Keymap to jump to next LSP reference
        prev = "<M-p>", -- Keymap to jump to previous LSP reference
      },
      highlights = {
        enable = true,     -- Highlight the LSP references on jump
        auto_clear = true, -- Automatically clear highlights when cursor moves
      },
    },
  },

  -- 注释
  {
    "numToStr/comment.nvim",
    dependencies = {
      {
        "JoosepAlviste/nvim-ts-context-commentstring",
        enabled = true,
        opts = { enable_autocmd = false },
      },
    },
    config = function()
      require("config.comment")
    end,
    event = { "VeryLazy" },
  },
  -- 线
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    config = function()
      require("ibl").setup({
        exclude = {
          filetypes = {
            "help",
            "dashboard",
            "lazy",
          },
        },
      })
    end,
    event = { "VeryLazy" },
  },

  ---- 折叠
  {
    "kevinhwang91/nvim-ufo",
    dependencies = {
      "kevinhwang91/promise-async",
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("config.ufo")
    end,
    lazy = false
  },

  {
    "stevearc/conform.nvim",
    config = function()
      require("config.conform")
    end,
    event = "VeryLazy",
  },

  {
    "edolphin-ydf/goimpl.nvim",
    enabled = false,
    requires = {
      { "nvim-lua/plenary.nvim" },
      { "nvim-lua/popup.nvim" },
      { "nvim-telescope/telescope.nvim" },
      { "nvim-treesitter/nvim-treesitter" },
    },
    config = function()
      require("telescope").load_extension("goimpl")
      vim.api.nvim_set_keymap(
        "n",
        "<leader>mi",
        [[<cmd>lua require'telescope'.extensions.goimpl.goimpl{}<CR>]],
        { noremap = true, silent = true }
      )
    end,
    ft = "go",
  },

  {
    "windwp/nvim-ts-autotag",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    ft = language,
    config = function()
      require("nvim-ts-autotag").setup({})
    end,
  },
  {
    "folke/todo-comments.nvim",
    -- FIX this is a
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
    },
  },
}
