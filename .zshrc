# Kitty SSH compatibility: fall back when the remote host lacks Kitty terminfo.
if [[ "${TERM:-}" == "xterm-kitty" ]] && command -v infocmp >/dev/null 2>&1 &&
   ! infocmp -x xterm-kitty >/dev/null 2>&1; then
  export TERM=xterm-256color
fi

export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="fino"
plugins=(z zsh-history-substring-search git docker zsh-autosuggestions zsh-syntax-highlighting)
source "$ZSH/oh-my-zsh.sh"

export CONDA_CHANGEPS1=false
if [[ -x "$HOME/miniforge3/bin/conda" ]] &&
   __conda_setup="$("$HOME/miniforge3/bin/conda" shell.zsh hook 2>/dev/null)"; then
  eval "$__conda_setup"
elif [[ -f "$HOME/miniforge3/etc/profile.d/conda.sh" ]]; then
  source "$HOME/miniforge3/etc/profile.d/conda.sh"
elif [[ -d "$HOME/miniforge3/bin" ]]; then
  export PATH="$HOME/miniforge3/bin:$PATH"
fi
unset __conda_setup

if [[ -d /usr/local/cuda/bin ]]; then
  export PATH="/usr/local/cuda/bin:$PATH"
fi
if [[ -d /usr/local/cuda/lib64 ]]; then
  export LD_LIBRARY_PATH="/usr/local/cuda/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi

proxy_on() {
  local proxy_host="127.0.0.1"
  local proxy_port="${PROXY_PORT:-}"
  case $# in
    0)
      if [[ -z "$proxy_port" ]]; then
        local proxy_url
        if ! proxy_url=$(command git config --global --includes --get-urlmatch http.proxy https://github.com/); then
          print -u2 -- 'GitHub proxy is missing from the global Git config'
          return 2
        fi
        local proxy_addr="${proxy_url#http://}"
        proxy_host="${proxy_addr%:*}"
        proxy_port="${proxy_addr##*:}"
      fi
      ;;
    1) proxy_port="$1" ;;
    2) proxy_host="$1"; proxy_port="$2" ;;
    *) echo "Usage: proxy_on [port] | proxy_on <host> <port>" >&2; return 2 ;;
  esac

  if [[ "$proxy_port" != <-> || ${#proxy_port} -gt 5 ]]; then
    echo "Invalid proxy port: $proxy_port (expected 1-65535)" >&2
    return 2
  fi
  proxy_port=$((10#$proxy_port))
  if (( proxy_port < 1 || proxy_port > 65535 )); then
    echo "Invalid proxy port: $proxy_port (expected 1-65535)" >&2
    return 2
  fi
  local proxy_url="http://${proxy_host}:${proxy_port}"
  export http_proxy="$proxy_url" https_proxy="$proxy_url"
  export HTTP_PROXY="$proxy_url" HTTPS_PROXY="$proxy_url"
  export all_proxy="socks5h://${proxy_host}:${proxy_port}"
  export ALL_PROXY="$all_proxy"
  export no_proxy="localhost,127.0.0.1,::1,.local" NO_PROXY="localhost,127.0.0.1,::1,.local"

  if command -v curl >/dev/null 2>&1; then
    if curl -fsSIL --proxy "$proxy_url" --connect-timeout 3 --max-time 8 \
      https://pypi.org/simple/hermes-agent/ >/dev/null; then
      echo "Proxy enabled and reachable: $proxy_url"
    else
      echo "Proxy enabled, but connectivity check failed: $proxy_url" >&2
      return 1
    fi
  else
    echo "Proxy enabled: $proxy_url"
  fi
}

proxy_on_win() { proxy_on "$@"; }
proxy_off() {
  local mode=--restart-codex
  if (( $# )); then
    mode=$1
  fi
  if (( $# > 1 )) || [[ "$mode" != --restart-codex && "$mode" != --no-restart-codex ]]; then
    print -u2 -- 'Usage: proxy_off [--restart-codex|--no-restart-codex]'
    return 2
  fi
  unset -v http_proxy https_proxy all_proxy no_proxy ftp_proxy \
           HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY FTP_PROXY || return
  print -r -- 'Proxy disabled in this shell'
  if [[ "$mode" == --restart-codex ]]; then
    command codex app-server daemon restart
  fi
}

proxy_status() {
  local proxy_vars
  proxy_vars="$(env | grep -Ei '^(http|https|all|no|ftp)_proxy=' | sort)"
  if [[ -n "$proxy_vars" ]]; then
    print -r -- "$proxy_vars"
  else
    echo "Proxy is not set"
  fi
}

proxy_off --no-restart-codex >/dev/null

autoload -Uz vcs_info
setopt prompt_subst

precmd() {
  vcs_info
  if [[ -n "$CONDA_DEFAULT_ENV" ]]; then
    conda_env_msg=" %F{219}[${CONDA_DEFAULT_ENV:t}]%f"
  else
    conda_env_msg=""
  fi
}

zstyle ':vcs_info:*' formats '%F{yellow}[%b]%f'
zstyle ':vcs_info:*' actionformats '%F{yellow}[%b|%a]%f'
# Truncate the first line before the right margin to keep the corners aligned.
PROMPT='%F{green}╭─%-1<…<%n@%m%f:%F{blue}%~%f${conda_env_msg}${vcs_info_msg_0_:+ ${vcs_info_msg_0_}}%<<
%F{green}╰─|%f '

export PATH="$HOME/.cargo/bin:$PATH"
alias vi='nvim'
export EDITOR="${EDITOR:-nvim}"
export VISUAL="${VISUAL:-nvim}"

HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory SHARE_HISTORY

hist() {
  local selection
  if selection=$(history -n 0 | awk '!seen[$0]++' |
    fzf -e --reverse --no-sort --tac --height=50% --query "$LBUFFER"); then
    BUFFER="$selection"
    CURSOR=$#BUFFER
  fi
  zle redisplay
}
zle -N hist
bindkey '^r' hist

yy() {
  local tmp cwd
  tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
  yazi "$@" --cwd-file="$tmp"
  cwd="$(cat -- "$tmp" 2>/dev/null)"
  rm -f -- "$tmp"
  if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
    cd -- "$cwd"
  fi
}

[[ -f /etc/profile.d/env.sh ]] && source /etc/profile.d/env.sh

if [[ -x "$HOME/.local/bin/codex-strata" ]]; then
  unalias codex-strata 2>/dev/null || true
  codex-strata() { command "$HOME/.local/bin/codex-strata" "$@"; }
fi

if [[ -x "$HOME/.local/bin/codex-gpt" ]]; then
  unalias codex 2>/dev/null || true
  codex() { command "$HOME/.local/bin/codex-gpt" "$@"; }
fi

# QODER_DISPATCHER_PATH v1
path=("$HOME/.qoder/entry" ${path:#"$HOME/.qoder/entry"})
export PATH
# END QODER_DISPATCHER_PATH v1

source /opt/ros/jazzy/setup.zsh
