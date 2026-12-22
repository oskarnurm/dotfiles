# Tracked zsh config, read from $ZDOTDIR (set in ~/.zshenv).
# ~/.zshrc is an untracked decoy that installers append to. It is NOT
# sourced; review it now and then and move wanted lines here.

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups
unsetopt BEEP

eval "$(/opt/homebrew/bin/brew shellenv)"

export EDITOR='nvim'
export RIPGREP_CONFIG_PATH="$HOME/dotfiles/.ripgreprc"
export XDG_CONFIG_HOME="$HOME/.config"

# PATH. Later entries end up first. Optional toolchains are added only if
# installed on this machine.
path_prepend() { [[ -d "$1" ]] && export PATH="$1:$PATH"; }

if [[ -d /opt/homebrew/opt/openjdk@21 ]]; then
  export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
  path_prepend "$JAVA_HOME/bin"
fi
path_prepend "/Library/Frameworks/Python.framework/Versions/3.11/bin"
path_prepend "/opt/homebrew/opt/lld/bin"
path_prepend "/opt/homebrew/opt/llvm/bin"
path_prepend "$HOME/.cargo/bin"
if [[ -d "$HOME/.bun" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  path_prepend "$BUN_INSTALL/bin"
fi
path_prepend "$HOME/dotfiles/scripts"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
path_prepend "$HOME/.local/bin"
typeset -U path  # drop duplicate PATH entries

autoload -U colors && colors
autoload -Uz compinit && compinit

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
_comp_options+=(globdots)

bindkey -e  # Emacs keybinds
bindkey -s '^F' 'tw.sh\n'

alias v="nvim"
alias vi='NVIM_APPNAME=nvim-pack nvim'
alias vl='NVIM_APPNAME=nvim-lazy nvim'
alias lg="lazygit"
alias la='eza -lha --icons=auto --sort=name --group-directories-first' 
alias ls='eza -1 --icons=auto'
alias lt='eza --icons=auto --tree'
alias ..='cd ..'
alias ...='cd ../..'
alias rmdir='rm -rf'

function mkcd() {
  mkdir -p $@ && cd ${@:$#}
}

# Open (or switch to) a tmux session running `ssh vm`. Needs a "vm" host in
# ~/.ssh/config.d/.
function vm() {
  tmux new-session -d -s vm -c ~ 2>/dev/null
  tmux send-keys -t vm "ssh vm" Enter
  if [[ -n "$TMUX" ]]; then
    tmux switch-client -t vm
  else
    tmux attach -t vm
  fi
}

# # Set the prompt: dir:[branch] $
# autoload -Uz vcs_info
# precmd() {
#     # This ensures Zsh's internal directory stack is synced 
#     builtin cd . 2>/dev/null
#     vcs_info
# }
#
# # Version Control Styling
# zstyle ':vcs_info:*' check-for-changes true
# zstyle ':vcs_info:git:*' unstagedstr '*'
# zstyle ':vcs_info:git:*' formats ':[%F{9}%b%u%f]'
#
# setopt PROMPT_SUBST
# PS1='%B%F{cyan}%1~%f%b${vcs_info_msg_0_} %B$%b '

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
eval "$(fzf --zsh)"

source "$(brew --prefix)/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# conda (only if miniconda is installed)
if [[ -x /opt/homebrew/Caskroom/miniconda/base/bin/conda ]]; then
  __conda_setup="$('/opt/homebrew/Caskroom/miniconda/base/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
  if [ $? -eq 0 ]; then
    eval "$__conda_setup"
  elif [ -f "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh" ]; then
    . "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh"
  else
    export PATH="/opt/homebrew/Caskroom/miniconda/base/bin:$PATH"
  fi
  unset __conda_setup
fi

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# envman (only if installed)
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

# Handles OSC 7 dir change requests
function print_osc7() {
  printf '\033]7;file://%s\033\\' "$PWD"
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd print_osc7
