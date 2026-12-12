-- 荧光/霓虹配色选择器
-- 命令 :NeonPick 弹出候选列表，手动选择即时切换；不影响启动默认（vscode）。
--
-- 关于「发光」：Neovide 没有真·光晕（bloom）渲染，那需要 VSCode 的 CSS text-shadow
-- 或 Neovide 未来的 wgpu 渲染器（issue #850 仍未实现）。fluoromachine 的 glow 选项
-- 用「比前景略亮的背景块」模拟发光，是 Neovim 里最接近 YouTube 那种效果的方案。

local function load_fluoromachine(theme)
  require("lazy").load({ plugins = { "fluoromachine.nvim" } })
  require("fluoromachine").setup({
    glow = true, -- 模拟发光
    theme = theme, -- fluoromachine / retrowave
    transparent = false, -- 保留偏黑背景（透明交给 Neovide opacity）
  })
  vim.cmd.colorscheme("fluoromachine")
end

local candidates = {
  {
    label = "vscode 默认（恢复）",
    apply = function()
      vim.cmd("ColorschemeRestore")
    end,
  },
  {
    label = "fluoromachine · 荧光发光",
    apply = function()
      load_fluoromachine("fluoromachine")
    end,
  },
  {
    label = "fluoromachine · retrowave",
    apply = function()
      load_fluoromachine("retrowave")
    end,
  },
  {
    label = "synthwave84 · 霓虹复古",
    apply = function()
      require("lazy").load({ plugins = { "synthwave84.nvim" } })
      pcall(function()
        require("synthwave84").setup({})
      end)
      vim.cmd.colorscheme("synthwave84")
    end,
  },
  {
    label = "cyberdream · 彩色霓虹",
    apply = function()
      require("lazy").load({ plugins = { "cyberdream.nvim" } })
      vim.cmd.colorscheme("cyberdream")
    end,
  },
}

vim.api.nvim_create_user_command("NeonPick", function()
  vim.ui.select(candidates, {
    prompt = "选择荧光/霓虹配色：",
    format_item = function(item)
      return item.label
    end,
  }, function(choice)
    if not choice then
      return
    end
    local ok, err = pcall(choice.apply)
    if ok then
      vim.notify("已切换配色：" .. choice.label, vim.log.levels.INFO)
    else
      vim.notify("切换失败：" .. tostring(err), vim.log.levels.ERROR)
    end
  end)
end, { desc = "弹出荧光/霓虹配色候选" })

return {
  { "maxmx03/fluoromachine.nvim", lazy = true },
  { "LunarVim/synthwave84.nvim", lazy = true },
  { "scottmckendry/cyberdream.nvim", lazy = true },
}