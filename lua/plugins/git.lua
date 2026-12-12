return {
  -- 冲突标记高亮与三窗格解决（:GitConflictListQf 等）
  {
    "akinsho/git-conflict.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- 生成当前行/选区对应的远端链接
  {
    "linrongbin16/gitlinker.nvim",
    keys = {
      {
        "<leader>gy",
        function()
          require("gitlinker").link()
        end,
        mode = { "n", "x" },
        desc = "Git Link",
      },
    },
    opts = {
      -- 内网 GitHub Enterprise：默认模板只认 github.com，这里补一份
      router = {
        browse = {
          ["^github%.pluscn%.cn"] = "https://github.pluscn.cn/"
            .. "{_A.ORG}/{_A.REPO}/blob/{_A.REV}/{_A.FILE}"
            .. "#L{_A.LSTART}"
            .. "{(_A.LEND > _A.LSTART and ('-L' .. _A.LEND) or '')}",
        },
        blame = {
          ["^github%.pluscn%.cn"] = "https://github.pluscn.cn/"
            .. "{_A.ORG}/{_A.REPO}/blame/{_A.REV}/{_A.FILE}"
            .. "#L{_A.LSTART}"
            .. "{(_A.LEND > _A.LSTART and ('-L' .. _A.LEND) or '')}",
        },
        default_branch = {
          ["^github%.pluscn%.cn"] = "https://github.pluscn.cn/"
            .. "{_A.ORG}/{_A.REPO}/blob/{_A.DEFAULT_BRANCH}/{_A.FILE}"
            .. "#L{_A.LSTART}"
            .. "{(_A.LEND > _A.LSTART and ('-L' .. _A.LEND) or '')}",
        },
        current_branch = {
          ["^github%.pluscn%.cn"] = "https://github.pluscn.cn/"
            .. "{_A.ORG}/{_A.REPO}/blob/{_A.CURRENT_BRANCH}/{_A.FILE}"
            .. "#L{_A.LSTART}"
            .. "{(_A.LEND > _A.LSTART and ('-L' .. _A.LEND) or '')}",
        },
      },
    },
  },
}
