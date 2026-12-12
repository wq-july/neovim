-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional global keymaps here.

-- AI workflow keymaps live in lua/plugins/sidekick.lua.

-- Resize Neovim splits/panels. Avoid Ctrl+arrow because macOS often reserves it.
-- Alt+h/j/k/l works well over SSH when Option is sent as Meta; <leader>r* is a normal-mode fallback.
local resize_opts = { silent = true }
local Terminal = require("config.terminal")

-- :resize / :vertical resize 会把相邻窗口一起缩放宽高，'winfixwidth'/'winfixheight'
-- 只拦自动调整，拦不住显式 resize。侧边 AI 终端被改动尺寸会产生 SIGWINCH，
-- CLI 重绘后滚动位置跳回顶部。这里在调整其他窗口时还原面板尺寸和阅读位置。
local function sidekick_panes()
  local wins = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.w[win].sidekick_session_id then
      wins[#wins + 1] = win
    end
  end
  return wins
end

local function keep_sidekick_panes(cmd)
  local current = vim.api.nvim_get_current_win()
  local saved = {}
  for _, win in ipairs(sidekick_panes()) do
    saved[win] = {
      width = vim.api.nvim_win_get_width(win),
      height = vim.api.nvim_win_get_height(win),
      view = vim.api.nvim_win_call(win, vim.fn.winsaveview),
    }
  end

  if type(cmd) == "function" then
    cmd()
  else
    vim.cmd(cmd)
  end

  if next(saved) == nil then
    return
  end

  for win, size in pairs(saved) do
    if win ~= current and vim.api.nvim_win_is_valid(win) then
      if vim.api.nvim_win_get_width(win) ~= size.width then
        pcall(vim.api.nvim_win_set_width, win, size.width)
      end
      if vim.api.nvim_win_get_height(win) ~= size.height then
        pcall(vim.api.nvim_win_set_height, win, size.height)
      end
    end
  end

  -- 等布局和终端重绘稳定后，把滚动位置放回去
  vim.defer_fn(function()
    for win, size in pairs(saved) do
      if vim.api.nvim_win_is_valid(win) then
        pcall(vim.api.nvim_win_call, win, function()
          vim.fn.winrestview(size.view)
        end)
      end
    end
  end, 60)
end



-- Ctrl+Space 在部分 SSH/tmux/终端链路里会被编码成 <Nul>/<C-@>。
-- 用普通 Neovim keymap 直接吞掉这些按键，避免它们 fallback 成终端控制字符/屏幕残影。
local function manual_blink_completion_or_docs()
  local ok, cmp = pcall(require, "blink.cmp")
  if not ok then
    return
  end
  if cmp.is_documentation_visible and cmp.is_documentation_visible() then
    cmp.hide_documentation()
    return
  end
  if cmp.is_menu_visible and cmp.is_menu_visible() then
    cmp.show_documentation()
    return
  end
  cmp.show()
end

for _, lhs in ipairs({ "<C-Space>", "<C-@>", "<Nul>" }) do
  vim.keymap.set({ "i", "s" }, lhs, manual_blink_completion_or_docs, {
    silent = true,
    desc = "Blink: manual completion/docs without Ctrl-Space fallback",
  })
end

vim.keymap.set({ "n", "i", "t" }, "<M-h>", function()
  keep_sidekick_panes("vertical resize -4")
end, vim.tbl_extend("force", resize_opts, { desc = "Decrease window width" }))
vim.keymap.set({ "n", "i", "t" }, "<M-l>", function()
  keep_sidekick_panes("vertical resize +4")
end, vim.tbl_extend("force", resize_opts, { desc = "Increase window width" }))
vim.keymap.set({ "n", "i", "t" }, "<M-k>", function()
  keep_sidekick_panes("resize -2")
end, vim.tbl_extend("force", resize_opts, { desc = "Decrease window height" }))
vim.keymap.set({ "n", "i", "t" }, "<M-j>", function()
  keep_sidekick_panes("resize +2")
end, vim.tbl_extend("force", resize_opts, { desc = "Increase window height" }))

-- LazyVim 默认的 Ctrl+方向键 resize；同上去掉对侧边 AI 终端的干扰。
vim.keymap.set("n", "<C-Left>", function()
  keep_sidekick_panes("vertical resize -2")
end, vim.tbl_extend("force", resize_opts, { desc = "Decrease Window Width" }))
vim.keymap.set("n", "<C-Right>", function()
  keep_sidekick_panes("vertical resize +2")
end, vim.tbl_extend("force", resize_opts, { desc = "Increase Window Width" }))
vim.keymap.set("n", "<C-Up>", function()
  keep_sidekick_panes("resize +2")
end, vim.tbl_extend("force", resize_opts, { desc = "Increase Window Height" }))
vim.keymap.set("n", "<C-Down>", function()
  keep_sidekick_panes("resize -2")
end, vim.tbl_extend("force", resize_opts, { desc = "Decrease Window Height" }))

vim.keymap.set("n", "<leader>rh", function()
  keep_sidekick_panes("vertical resize -4")
end, vim.tbl_extend("force", resize_opts, { desc = "Decrease window width" }))
vim.keymap.set("n", "<leader>rl", function()
  keep_sidekick_panes("vertical resize +4")
end, vim.tbl_extend("force", resize_opts, { desc = "Increase window width" }))
vim.keymap.set("n", "<leader>rk", function()
  keep_sidekick_panes("resize -2")
end, vim.tbl_extend("force", resize_opts, { desc = "Decrease window height" }))
vim.keymap.set("n", "<leader>rj", function()
  keep_sidekick_panes("resize +2")
end, vim.tbl_extend("force", resize_opts, { desc = "Increase window height" }))

vim.keymap.set({ "n", "t" }, "<C-/>", function()
  Terminal.toggle_bottom(LazyVim.root())
end, { silent = true, desc = "Bottom Terminal (Root Dir)" })
vim.keymap.set({ "n", "t" }, "<C-_>", function()
  Terminal.toggle_bottom(LazyVim.root())
end, { silent = true, desc = "Bottom Terminal (Root Dir)" })
vim.keymap.set("n", "<leader>ft", function()
  Terminal.toggle_bottom(LazyVim.root())
end, { silent = true, desc = "Bottom Terminal (Root Dir)" })
vim.keymap.set("n", "<leader>fT", function()
  Terminal.toggle_bottom((vim.uv or vim.loop).cwd())
end, { silent = true, desc = "Bottom Terminal (cwd)" })

vim.keymap.set("n", "<leader>tr", function()
  Terminal.open_right(LazyVim.root())
end, { silent = true, desc = "Move terminal to right" })
vim.keymap.set("n", "<leader>td", function()
  Terminal.open_bottom(LazyVim.root())
end, { silent = true, desc = "Move terminal to bottom" })
vim.keymap.set("n", "<leader>tt", function()
  Terminal.toggle_layout(LazyVim.root())
end, { silent = true, desc = "Toggle terminal right/bottom" })

-- tmux 里 Ctrl+方向键通常不稳定，补一组可靠的备用键来调终端 panel 尺寸。
-- 注意：不要在 Insert/Terminal 模式绑定 <leader> 开头的按键。
-- <leader> 是空格；一旦 Insert/Terminal 存在 <Space> 前缀映射，普通空格输入会等待 timeoutlen，造成明显延迟。
vim.keymap.set("n", "<leader>t-", function()
  keep_sidekick_panes(function()
    Terminal.resize(-4)
  end)
end, { silent = true, desc = "Shrink terminal panel" })
vim.keymap.set("n", "<leader>t=", function()
  keep_sidekick_panes(function()
    Terminal.resize(4)
  end)
end, { silent = true, desc = "Grow terminal panel" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_snacks_terminal_keymaps", { clear = true }),
  pattern = "snacks_terminal",
  callback = function(args)
    vim.keymap.set("t", "<C-l>", function()
      local job = vim.b[args.buf].terminal_job_id
      if job then
        vim.api.nvim_chan_send(job, "\12")
      end
    end, { buffer = args.buf, silent = true, desc = "Clear terminal" })
  end,
})

vim.api.nvim_create_user_command("TermRight", function()
  Terminal.open_right(LazyVim.root())
end, { desc = "Move terminal to right" })
vim.api.nvim_create_user_command("TermBottom", function()
  Terminal.open_bottom(LazyVim.root())
end, { desc = "Move terminal to bottom" })
vim.api.nvim_create_user_command("TermToggleLayout", function()
  Terminal.toggle_layout(LazyVim.root())
end, { desc = "Toggle terminal right/bottom" })


vim.keymap.set("i", "<C-l>", "<C-o>zz", {
  desc = "Center cursor line while inserting",
  silent = true,
})

-- Neovide font size shortcuts.
require("config.neovide_zoom")

-- System clipboard paste, including the : command line and Sidekick terminal.
require("config.paste")

-- 开关 LSP inlay hints（代码类型/参数提示）：全局切换。
-- nvim 0.12 的 vim.lsp.inlay_hint 只提供 get/is_enabled/enable，
-- 没有 set/toggle，因此按官方文档用 enable(not is_enabled()) 实现切换。
vim.api.nvim_create_user_command("ToggleInlayHints", function()
  local ok, enabled = pcall(function()
    return vim.lsp.inlay_hint.is_enabled()
  end)
  local current = ok and enabled
  vim.lsp.inlay_hint.enable(not current)
  local verb = not current and "开启" or "关闭"
  vim.notify(verb .. " LSP inlay hints（类型/参数提示）", vim.log.levels.INFO, {
    title = "Inlay Hints",
  })
end, { desc = "Toggle LSP inlay hints (type/arg hints)" })

vim.keymap.set("n", "<leader>ih", function()
  vim.cmd("ToggleInlayHints")
end, { silent = true, desc = "Toggle LSP inlay hints" })
