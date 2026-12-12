return {
  -- 顶栏常驻当前函数/类上下文
  -- 其余编辑增强通过 lazyvim.json 启用 LazyVim extras：
  -- mini-surround(gsa/gsd/gsr/gsh)、yanky(y/p 历史)、neogen(<leader>cn)、inc-rename(<leader>cr)
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "LazyFile",
    opts = {
      max_lines = 3,
      multiline_threshold = 20,
    },
  },
}
