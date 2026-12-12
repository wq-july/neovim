# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

## 本机代理

更换代理端口时，编辑 [git-proxy.conf](git-proxy.conf) 中的 `proxy`。Git 每次访问 GitHub HTTPS 远程时都会读取它，因此 Neovim 和 Neovide 里的 `:Lazy update` 会在下一次运行时使用新端口。已经打开的 Zsh 终端运行一次 `proxy_on` 即可刷新已导出的代理变量。

在另一台机器安装此配置时，将该文件加入全局 Git 配置。Zsh 的 `proxy_on` 会读取同一地址，Sidekick 会在使用 ChatGPT 登录时读取它。

```sh
git config --global --add include.path ~/.config/nvim/git-proxy.conf
```
