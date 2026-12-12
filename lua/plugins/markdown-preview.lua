return {
  -- 浏览器预览：图片/公式/宽表格在浏览器里看，不占终端
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    build = function()
      require("lazy").load({ plugins = { "markdown-preview.nvim" } })
      -- 官方构建脚本走 GitHub API 取 tag，内网下会 403；改从 releases/latest 的跳转里取
      local dir = require("lazy.core.config").plugins["markdown-preview.nvim"].dir
      local head = vim.fn.system({
        "curl",
        "-sI",
        "https://github.com/iamcco/markdown-preview.nvim/releases/latest",
      })
      local tag = head:match("releases/tag/([%w%.%-]+)")
      local cmd = { "bash", dir .. "/app/install.sh" }
      if tag then
        table.insert(cmd, tag)
      end
      local out = vim.fn.system(cmd)
      if vim.v.shell_error ~= 0 then
        error("markdown-preview install failed:\n" .. out)
      end
    end,
    init = function()
      -- 运行时没有 .mdx 映射，正文以 # 开头会被探测成 conf，这里显式注册
      vim.filetype.add({ extension = { mdx = "markdown.mdx" } })
      vim.treesitter.language.register("markdown", "markdown.mdx")
      -- 插件默认只给 markdown 注册 buffer 命令，把 mdx 也加进来
      vim.g.mkdp_filetypes = { "markdown", "markdown.mdx" }

      -- 覆盖插件默认值需给全量键，否则 hide_yaml_meta 等默认项会丢
      vim.g.mkdp_preview_options = {
        mkit = {},
        katex = {},
        uml = {},
        -- mermaid：中性配色 + 系统字体 + 更宽松的节点/连线间距
        maid = {
          theme = "base",
          themeVariables = {
            fontFamily = '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
            fontSize = "14px",
            primaryColor = "#f6f8fa",
            primaryTextColor = "#1f2328",
            primaryBorderColor = "#8c959f",
            secondaryColor = "#eef1f4",
            tertiaryColor = "#ffffff",
            lineColor = "#57606a",
            clusterBkg = "#f6f8fa",
            clusterBorder = "#d0d7de",
            edgeLabelBackground = "#ffffff",
          },
          flowchart = {
            curve = "basis",
            nodeSpacing = 40,
            rankSpacing = 50,
            padding = 10,
            useMaxWidth = true,
            htmlLabels = true,
          },
          sequence = {
            mirrorActors = false,
            actorMargin = 50,
            messageMargin = 35,
            useMaxWidth = true,
          },
        },
        disable_sync_scroll = 0,
        sync_scroll_type = "middle",
        hide_yaml_meta = 1,
        sequence_diagrams = {},
        flowchart_diagrams = {},
        content_editable = false,
        disable_filename = 0,
        toc = {},
      }
    end,
    keys = {
      {
        "<leader>cp",
        ft = { "markdown", "markdown.mdx" },
        "<cmd>MarkdownPreviewToggle<cr>",
        desc = "Markdown Preview (browser)",
      },
    },
    config = function()
      vim.cmd([[do FileType]])
    end,
  },
}
