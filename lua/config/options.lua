-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 降低 <Space> leader 组合键的等待感。LazyVim 默认通常是 300ms；这里保持可用性但更跟手。
vim.opt.timeoutlen = 200
vim.opt.ttimeoutlen = 30

-- Keep format-on-save disabled by default. Use <leader>mf for manual formatting,
-- or :FormatEnable when automatic formatting is explicitly needed.
vim.g.autoformat = false

-- Neovim 0.11+ 的统一浮窗边框：补全、hover、signature、诊断等未单独配置的窗口都走圆角。
pcall(function()
  vim.o.winborder = "rounded"
end)

-- Keep popups opaque; rounded borders are configured separately.
vim.opt.winblend = 0
vim.opt.pumblend = 0

-- Let Noice own the command line UI. Keeping this global avoids depending on
-- whether remote GUI clients expose vim.g.neovide/NVIM_GUI inside the server.
vim.opt.cmdheight = 0
vim.opt.showcmd = false

-- Windows Neovide -> SSH remote Nvim: keep the bottom UI compact.
-- Without this, the global lualine/statusline can appear to float above one or
-- two empty rows caused by the command area and/or GUI padding.
local function is_neovide_gui()
  return vim.g.neovide or vim.env.NVIM_GUI == "neovide"
end

if is_neovide_gui() then
  vim.g.neovide_padding_top = 0
  vim.g.neovide_padding_bottom = 0
  vim.g.neovide_padding_left = 0
  vim.g.neovide_padding_right = 0
  vim.opt.linespace = 0

  -- 字体：主字体 JetBrainsMono Nerd Font；上下标回退 DejaVu Sans Mono（∑ᵢ₌₁ⁿ，等宽不留空隙）
  -- 和 Noto Sans Math（𝑎𝒜 等数学字母），中文回退 AI楷；h13 为字号（嫌大改小）。
  vim.o.guifont = "JetBrainsMono Nerd Font,DejaVu Sans Mono,Noto Sans Math,AI楷:h13"
  -- 初始窗口 grid（列 x 行）；Neovide 据此推算初始窗口像素尺寸。
  vim.o.columns = 160
  vim.o.lines = 45

  vim.g.neovide_hide_mouse_when_typing = true
  -- false：每次按上面的 columns/lines 开窗，尺寸稳定；改 true 则记住手动调整后的尺寸。
  vim.g.neovide_remember_window_size = false

  -- 刷新率匹配当前显示器（两块屏现在都是 60Hz；笔记本屏切到 165Hz 后再调高）。
  vim.g.neovide_refresh_rate = 60
  vim.g.neovide_scroll_animation_length = 0.12

  -- 默认光标动画 0.15s + 最大拖尾，连按 j/k 时拖尾会一直“追”光标，往上移动尤其明显。
  -- 现在用 100ms 动画；trail_size=1.0（最大值）让光标头部立即到位，拖尾残影随动画时长拉长。
  vim.g.neovide_cursor_animation_length = 0.1
  vim.g.neovide_cursor_short_animation_length = 0.04
  vim.g.neovide_cursor_trail_size = 1.0
  vim.g.neovide_cursor_animate_in_insert_mode = false
  vim.g.neovide_cursor_animate_command_line = false

  vim.g.neovide_confirm_quit = true
end

local function configure_clipboard()
  -- On SSH, OSC52 writes yanks to the clipboard of the local terminal/GUI.
  -- Do not treat local tmux sessions as remote: they can use the normal provider.
  if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
    vim.g.clipboard = "osc52"
  else
    vim.g.clipboard = nil
  end

  vim.opt.clipboard = "unnamedplus"
end

configure_clipboard()

vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  callback = configure_clipboard,
})

vim.opt.colorcolumn = "100"
