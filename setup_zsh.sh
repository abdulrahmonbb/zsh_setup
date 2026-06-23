#!/usr/bin/env bash

#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════╗
# ║        🔥 ULTIMATE ZSH SETUP — UserLAnd Ubuntu Android      ║
# ║        by Claude · Anthropic                                 ║
# ╚══════════════════════════════════════════════════════════════╝
# Run with: bash setup_zsh.sh

set -e

BOLD='\033[1m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
MAGENTA='\033[0;35m'
RED='\033[0;31m'
RESET='\033[0m'

info()    { echo -e "${CYAN}${BOLD}[INFO]${RESET} $1"; }
success() { echo -e "${GREEN}${BOLD}[OK]${RESET}   $1"; }
warn()    { echo -e "${YELLOW}${BOLD}[WARN]${RESET} $1"; }
step()    { echo -e "\n${MAGENTA}${BOLD}━━━ $1 ━━━${RESET}"; }

echo -e "${MAGENTA}${BOLD}"
cat <<'EOF'
  ██████╗ ██╗  ██╗    ███████╗███████╗████████╗██╗   ██╗██████╗ 
 ╚════██╗╚██╗██╔╝    ██╔════╝██╔════╝╚══██╔══╝██║   ██║██╔══██╗
  █████╔╝ ╚███╔╝     ███████╗█████╗     ██║   ██║   ██║██████╔╝
 ██╔═══╝  ██╔██╗     ╚════██║██╔══╝     ██║   ██║   ██║██╔═══╝ 
 ███████╗██╔╝ ██╗    ███████║███████╗   ██║   ╚██████╔╝██║     
 ╚══════╝╚═╝  ╚═╝    ╚══════╝╚══════╝   ╚═╝    ╚═════╝ ╚═╝     
           UserLAnd Ubuntu · Android Terminal
EOF
echo -e "${RESET}"

# ── 1. System packages ─────────────────────────────────────────
step "Installing system packages"
sudo apt-get update -qq
sudo apt-get install -y \
  zsh git curl wget unzip fontconfig \
  bat exa fd-find ripgrep fzf \
  neofetch htop tree ncdu \
  python3 python3-pip \
  lolcat figlet toilet \
  2>/dev/null || warn "Some optional packages may have failed — continuing"
success "Packages installed"

# Make bat/fd accessible by expected names
mkdir -p ~/.local/bin
[ -f /usr/bin/batcat ]  && ln -sf /usr/bin/batcat ~/.local/bin/bat   2>/dev/null || true
[ -f /usr/bin/fdfind ]  && ln -sf /usr/bin/fdfind ~/.local/bin/fd    2>/dev/null || true

# ── 2. Nerd Font (JetBrainsMono) ───────────────────────────────
step "Installing JetBrainsMono Nerd Font"
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/JetBrainsMono.zip"
info "Downloading font..."
curl -fsSL "$FONT_URL" -o /tmp/JetBrainsMono.zip 2>/dev/null \
  && unzip -qo /tmp/JetBrainsMono.zip -d "$FONT_DIR/JetBrainsMono" \
  && fc-cache -fq \
  && success "JetBrainsMono Nerd Font installed" \
  || warn "Font download failed (check network). Set font manually in your terminal app."
rm -f /tmp/JetBrainsMono.zip

# ── 3. Oh-My-Zsh ───────────────────────────────────────────────
step "Installing Oh-My-Zsh"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  success "Oh-My-Zsh installed"
else
  info "Oh-My-Zsh already present — skipping"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# ── 4. Plugins ─────────────────────────────────────────────────
step "Installing Zsh plugins"

clone_if_missing() {
  local name="$1" url="$2" dest="$3"
  if [ ! -d "$dest" ]; then
    git clone --depth=1 "$url" "$dest" -q && success "$name"
  else
    info "$name already installed"
  fi
}

clone_if_missing "zsh-autosuggestions" \
  https://github.com/zsh-users/zsh-autosuggestions \
  "$ZSH_CUSTOM/plugins/zsh-autosuggestions"

clone_if_missing "zsh-syntax-highlighting" \
  https://github.com/zsh-users/zsh-syntax-highlighting \
  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

clone_if_missing "zsh-history-substring-search" \
  https://github.com/zsh-users/zsh-history-substring-search \
  "$ZSH_CUSTOM/plugins/zsh-history-substring-search"

clone_if_missing "zsh-completions" \
  https://github.com/zsh-users/zsh-completions \
  "$ZSH_CUSTOM/plugins/zsh-completions"

clone_if_missing "fzf-tab" \
  https://github.com/Aloxaf/fzf-tab \
  "$ZSH_CUSTOM/plugins/fzf-tab"

# ── 5. Powerlevel10k theme ─────────────────────────────────────
step "Installing Powerlevel10k"
clone_if_missing "powerlevel10k" \
  https://github.com/romkatv/powerlevel10k \
  "$ZSH_CUSTOM/themes/powerlevel10k"

# ── 6. Write .zshrc ───────────────────────────────────────────
step "Writing .zshrc"
cat > ~/.zshrc <<'ZSHRC'
# ╔══════════════════════════════════════════════════════╗
# ║            🚀 .zshrc — Android · UserLAnd            ║
# ╚══════════════════════════════════════════════════════╝

# ── Powerlevel10k instant prompt (keep at top) ──────────
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ── Oh-My-Zsh core ──────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# History
HISTSIZE=50000
SAVEHIST=50000
HISTFILE=~/.zsh_history
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY EXTENDED_HISTORY

# Plugins
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-history-substring-search
  zsh-completions
  fzf-tab
  sudo
  colored-man-pages
  command-not-found
  z
  extract
  copypath
  dirhistory
)

source $ZSH/oh-my-zsh.sh

# ── PATH ────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

# ── Environment ─────────────────────────────────────────
export EDITOR="nano"
export VISUAL="nano"
export LANG="en_US.UTF-8"
export TERM="xterm-256color"
export COLORTERM="truecolor"

# ── Completion settings ─────────────────────────────────
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'exa -1 --color=always $realpath 2>/dev/null || ls $realpath'

# ── Key bindings ─────────────────────────────────────────
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^ ' autosuggest-accept          # Ctrl+Space → accept suggestion
bindkey '^[[1;5C' forward-word           # Ctrl+→
bindkey '^[[1;5D' backward-word          # Ctrl+←

# ── FZF ──────────────────────────────────────────────────
export FZF_DEFAULT_OPTS="
  --height 40%
  --layout=reverse
  --border=rounded
  --prompt='❯ '
  --pointer='▶'
  --marker='✓'
  --color=bg+:#1e2030,bg:#161622,spinner:#89b4fa,hl:#89b4fa
  --color=fg:#cdd6f4,header:#89b4fa,info:#cba6f7,pointer:#89b4fa
  --color=marker:#a6e3a1,fg+:#cdd6f4,prompt:#cba6f7,hl+:#89b4fa"
export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git 2>/dev/null || find . -type f"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git 2>/dev/null || find . -type d"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# ── Autosuggestions style ────────────────────────────────
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6c7086,bold"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20

# ── Syntax highlighting ──────────────────────────────────
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor)
ZSH_HIGHLIGHT_STYLES[command]='fg=#89b4fa,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#a6e3a1,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#cba6f7'
ZSH_HIGHLIGHT_STYLES[function]='fg=#89dceb'
ZSH_HIGHLIGHT_STYLES[path]='fg=#cdd6f4,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#f38ba8,bold'

# ── Aliases — Navigation ─────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# ── Aliases — ls → exa ──────────────────────────────────
alias ls='exa --icons --group-directories-first'
alias ll='exa -lh --icons --group-directories-first --git'
alias la='exa -lah --icons --group-directories-first --git'
alias lt='exa --tree --icons --level=2'
alias lta='exa --tree --icons --level=3 -a'

# ── Aliases — cat → bat ──────────────────────────────────
alias cat='bat --style=auto'
alias catt='/usr/bin/cat'          # original cat escape hatch

# ── Aliases — grep → ripgrep ────────────────────────────
alias grep='rg'
alias find='fd'

# ── Aliases — system ─────────────────────────────────────
alias update='sudo apt update && sudo apt upgrade -y'
alias install='sudo apt install -y'
alias remove='sudo apt remove -y'
alias cls='clear'
alias h='history | fzf'
alias ports='ss -tulnp'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias top='htop'
alias myip='curl -s ifconfig.me'
alias path='echo $PATH | tr ":" "\n"'
alias reload='source ~/.zshrc && echo "✅ .zshrc reloaded"'
alias zshrc='$EDITOR ~/.zshrc'
alias p10krc='$EDITOR ~/.p10k.zsh'

# ── Aliases — git ────────────────────────────────────────
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add .'
alias gc='git commit -m'
alias gca='git commit --amend'
alias gp='git push'
alias gpl='git pull'
alias gl='git log --oneline --graph --decorate --color'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'
alias gst='git stash'

# ── Aliases — fun ────────────────────────────────────────
alias matrix='cmatrix -s -C cyan'
alias pipes='pipes.sh'
alias banner='figlet -f slant'

# ── Functions ────────────────────────────────────────────

# Smart mkdir + cd
mkcd() { mkdir -p "$1" && cd "$1" }

# Extract anything
x() {
  if [ -f "$1" ]; then
    case "$1" in
      *.tar.bz2) tar xjf "$1" ;;
      *.tar.gz)  tar xzf "$1" ;;
      *.tar.xz)  tar xJf "$1" ;;
      *.zip)     unzip "$1"   ;;
      *.gz)      gunzip "$1"  ;;
      *.7z)      7z x "$1"   ;;
      *.rar)     unrar x "$1" ;;
      *)         echo "❌ Unknown format: $1" ;;
    esac
  else
    echo "❌ '$1' is not a file"
  fi
}

# FZF-powered cd
fcd() {
  local dir
  dir=$(fd --type d --hidden --exclude .git 2>/dev/null | fzf --preview 'exa --tree --level=1 --color=always {}') \
    && cd "$dir"
}

# FZF-powered file open
fopen() {
  local file
  file=$(fzf --preview 'bat --color=always --style=numbers {}') \
    && ${EDITOR:-nano} "$file"
}

# Search file contents with ripgrep + fzf
fsearch() {
  rg --color=always --line-number "${1:-.}" \
    | fzf --ansi --delimiter=: \
        --preview 'bat --color=always --highlight-line {2} {1}' \
        --preview-window 'right:50%:+{2}-5'
}

# Quick HTTP server
serve() { python3 -m http.server "${1:-8000}" }

# Weather
weather() { curl -s "wttr.in/${1:-}?format=3" }
weather-full() { curl "wttr.in/${1:-}" }

# Show sysinfo on new shell
sysinfo() {
  echo ""
  if command -v neofetch &>/dev/null; then
    neofetch
  else
    echo "  $(uname -srm)"
    echo "  Shell: $SHELL"
    echo "  Home:  $HOME"
  fi
}

# Countdown timer
countdown() {
  local secs="${1:-60}"
  while [ $secs -gt 0 ]; do
    printf "\r⏱  %02d:%02d remaining" $((secs/60)) $((secs%60))
    sleep 1
    ((secs--))
  done
  echo -e "\r✅ Done!                    "
}

# ── Zoxide (smart cd) ────────────────────────────────────
if command -v zoxide &>/dev/null; then
  eval "$(zoxide init zsh)"
  alias cd='z'
fi

# ── Load p10k config ─────────────────────────────────────
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

ZSHRC

success ".zshrc written"

# ── 7. Write p10k config ───────────────────────────────────────
step "Writing Powerlevel10k config (.p10k.zsh)"
cat > ~/.p10k.zsh <<'P10K'
# Generated Powerlevel10k config — Catppuccin Mocha palette
# Run `p10k configure` to regenerate interactively.

'builtin' 'local' '-a' 'p10k_config_opts'
[[ ! -o 'aliases'         ]] || p10k_config_opts+=('aliases')
[[ ! -o 'sh_glob'         ]] || p10k_config_opts+=('sh_glob')
[[ ! -o 'no_brace_expand' ]] || p10k_config_opts+=('no_brace_expand')
'builtin' 'setopt' 'no_aliases' 'no_sh_glob' 'brace_expand'

() {
  emulate -L zsh -o extended_glob

  unset -m '(POWERLEVEL9K_*|DEFAULT_USER)~POWERLEVEL9K_GITSTATUS_DIR'

  [[ $ZSH_VERSION == (5.<1->*|<6->.*) ]] || return

  # ── Prompt segments ──────────────────────────────────────
  typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
    os_icon           # Android icon
    dir               # current directory
    vcs               # git status
    newline
    prompt_char       # ❯
  )

  typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
    status            # exit code
    command_execution_time
    background_jobs
    virtualenv
    node_version
    python_version
    ram
    time
    newline
    battery
  )

  # ── Basic ─────────────────────────────────────────────────
  typeset -g POWERLEVEL9K_BACKGROUND=                           # transparent bg
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_{LEFT,RIGHT}_WHITESPACE=
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SUBSEGMENT_SEPARATOR=' '
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SEGMENT_SEPARATOR=
  typeset -g POWERLEVEL9K_VISUAL_IDENTIFIER_EXPANSION='${P9K_VISUAL_IDENTIFIER}'
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR='─'
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_FOREGROUND=238
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_SEPARATOR=0

  # ── OS icon ───────────────────────────────────────────────
  typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION='  '   # Nerd Font Android
  typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND=71

  # ── Prompt char ───────────────────────────────────────────
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=76
  typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=196
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIINS_CONTENT_EXPANSION='❯'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VICMD_CONTENT_EXPANSION='❮'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OVERWRITE_STATE=1
  typeset -g POWERLEVEL9K_PROMPT_CHAR_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL=
  typeset -g POWERLEVEL9K_PROMPT_CHAR_LEFT_PROMPT_FIRST_SEGMENT_START_SYMBOL=

  # ── Directory ─────────────────────────────────────────────
  typeset -g POWERLEVEL9K_DIR_FOREGROUND=39
  typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_unique
  typeset -g POWERLEVEL9K_SHORTEN_DELIMITER=
  typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND=103
  typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND=39
  typeset -g POWERLEVEL9K_DIR_ANCHOR_BOLD=true
  local anchor_files=(
    .bzr .citc .git .hg .node-version .python-version
    .ruby-version .shrc .terraform .tox .venv
    Cargo.toml composer.json go.mod package.json Makefile
  )
  typeset -g POWERLEVEL9K_SHORTEN_FOLDER_MARKER="(${(j:|:)anchor_files})"
  typeset -g POWERLEVEL9K_DIR_TRUNCATE_BEFORE_MARKER=false
  typeset -g POWERLEVEL9K_SHORTEN_DIR_LENGTH=1
  typeset -g POWERLEVEL9K_DIR_MAX_LENGTH=80
  typeset -g POWERLEVEL9K_DIR_MIN_COMMAND_COLUMNS=40
  typeset -g POWERLEVEL9K_DIR_MIN_COMMAND_COLUMNS_PCT=50
  typeset -g POWERLEVEL9K_DIR_HYPERLINK=false
  typeset -g POWERLEVEL9K_DIR_SHOW_WRITABLE=v3

  # ── VCS (git) ─────────────────────────────────────────────
  typeset -g POWERLEVEL9K_VCS_BRANCH_ICON='\uF126 '
  typeset -g POWERLEVEL9K_VCS_UNTRACKED_ICON='?'
  function my_git_formatter() {
    emulate -L zsh
    if [[ -n $P9K_CONTENT ]]; then
      typeset -g my_git_format=$P9K_CONTENT
      return
    fi
    local       meta='%f'
    local      clean='%76F'
    local   modified='%178F'
    local  untracked='%39F'
    local conflicted='%196F'

    local res
    local where
    if [[ -n $VCS_STATUS_LOCAL_BRANCH ]]; then
      res+="${clean}${(g::)POWERLEVEL9K_VCS_BRANCH_ICON}"
      res+="${clean}${VCS_STATUS_LOCAL_BRANCH//\%/%%}"
    elif [[ -n $VCS_STATUS_TAG ]]; then
      res+="${meta}#"
      res+="${clean}${VCS_STATUS_TAG//\%/%%}"
    else
      res+="${meta}@"
      res+="${clean}${VCS_STATUS_COMMIT[1,8]}"
    fi
    if [[ -n ${VCS_STATUS_REMOTE_BRANCH:#$VCS_STATUS_LOCAL_BRANCH} ]]; then
      res+="${meta}:${clean}${VCS_STATUS_REMOTE_BRANCH//\%/%%}"
    fi
    if [[ $VCS_STATUS_COMMITS_BEHIND -gt 0 ]]; then
      res+=" ${clean}⇣${VCS_STATUS_COMMITS_BEHIND}"
    fi
    if [[ $VCS_STATUS_COMMITS_AHEAD  -gt 0 ]]; then
      res+=" ${clean}⇡${VCS_STATUS_COMMITS_AHEAD}"
    fi
    if [[ $VCS_STATUS_PUSH_COMMITS_BEHIND -gt 0 ]]; then
      res+=" ${clean}⇠${VCS_STATUS_PUSH_COMMITS_BEHIND}"
    fi
    if [[ $VCS_STATUS_PUSH_COMMITS_AHEAD  -gt 0 ]]; then
      res+=" ${clean}⇢${VCS_STATUS_PUSH_COMMITS_AHEAD}"
    fi
    if [[ $VCS_STATUS_STASHES        -gt 0 ]]; then
      res+=" ${clean}*${VCS_STATUS_STASHES}"
    fi
    if [[ -n $VCS_STATUS_ACTION      ]]; then
      res+=" ${conflicted}${VCS_STATUS_ACTION//\%/%%}"
    fi
    if [[ $VCS_STATUS_NUM_CONFLICTED -gt 0 ]]; then
      res+=" ${conflicted}~${VCS_STATUS_NUM_CONFLICTED}"
    fi
    if [[ $VCS_STATUS_NUM_STAGED     -gt 0 ]]; then
      res+=" ${modified}+${VCS_STATUS_NUM_STAGED}"
    fi
    if [[ $VCS_STATUS_NUM_UNSTAGED   -gt 0 ]]; then
      res+=" ${modified}!${VCS_STATUS_NUM_UNSTAGED}"
    fi
    if [[ $VCS_STATUS_NUM_UNTRACKED  -gt 0 ]]; then
      res+=" ${untracked}${(g::)POWERLEVEL9K_VCS_UNTRACKED_ICON}${VCS_STATUS_NUM_UNTRACKED}"
    fi
    if [[ $VCS_STATUS_HAS_UNSTAGED == -1 ]]; then
      res+=" ${modified}─"
    fi
    typeset -g my_git_format=$res
  }
  functions -M my_git_formatter 2>/dev/null
  typeset -g POWERLEVEL9K_VCS_DISABLE_GITSTATUS_FORMATTING=true
  typeset -g POWERLEVEL9K_VCS_CONTENT_EXPANSION='${$((my_git_formatter(1)))+${my_git_format}}'
  typeset -g POWERLEVEL9K_VCS_LOADING_CONTENT_EXPANSION='${$((my_git_formatter(0)))+${my_git_format}}'
  typeset -g POWERLEVEL9K_VCS_{STAGED,UNSTAGED,UNTRACKED,CONFLICTED,COMMITS_AHEAD,COMMITS_BEHIND}_MAX_NUM=-1
  typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_COLOR=76
  typeset -g POWERLEVEL9K_VCS_LOADING_VISUAL_IDENTIFIER_COLOR=244
  typeset -g POWERLEVEL9K_VCS_PREFIX='%fon '

  # ── Status ────────────────────────────────────────────────
  typeset -g POWERLEVEL9K_STATUS_EXTENDED_STATES=true
  typeset -g POWERLEVEL9K_STATUS_OK=false
  typeset -g POWERLEVEL9K_STATUS_OK_FOREGROUND=76
  typeset -g POWERLEVEL9K_STATUS_ERROR=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND=196
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_FOREGROUND=196
  typeset -g POWERLEVEL9K_STATUS_VERBOSE_SIGNAME=false
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_FOREGROUND=196

  # ── Command execution time ───────────────────────────────
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=3
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PRECISION=0
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND=101
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FORMAT='d h m s'
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PREFIX='%ftook '

  # ── Time ─────────────────────────────────────────────────
  typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M}'
  typeset -g POWERLEVEL9K_TIME_FOREGROUND=66
  typeset -g POWERLEVEL9K_TIME_UPDATE_ON_COMMAND=false
  typeset -g POWERLEVEL9K_TIME_PREFIX='%fat '

  # ── RAM ──────────────────────────────────────────────────
  typeset -g POWERLEVEL9K_RAM_FOREGROUND=66

  # ── Battery ──────────────────────────────────────────────
  typeset -g POWERLEVEL9K_BATTERY_LOW_THRESHOLD=20
  typeset -g POWERLEVEL9K_BATTERY_LOW_FOREGROUND=196
  typeset -g POWERLEVEL9K_BATTERY_{CHARGING,CHARGED}_FOREGROUND=76
  typeset -g POWERLEVEL9K_BATTERY_DISCONNECTED_FOREGROUND=244
  typeset -g POWERLEVEL9K_BATTERY_STAGES=(
    $'\uf58d' $'\uf579' $'\uf57a' $'\uf57b' $'\uf57c'
    $'\uf57d' $'\uf57e' $'\uf57f' $'\uf580' $'\uf581' $'\uf578'
  )
  typeset -g POWERLEVEL9K_BATTERY_VERBOSE=false

  # ── Transient prompt ─────────────────────────────────────
  typeset -g POWERLEVEL9K_TRANSIENT_PROMPT=always

  # ── Instant prompt ───────────────────────────────────────
  typeset -g POWERLEVEL9K_INSTANT_PROMPT=verbose
  typeset -g POWERLEVEL9K_DISABLE_HOT_RELOAD=true

  (( ${#p10k_config_opts} )) && setopt ${p10k_config_opts[@]}
} always {
  'builtin' 'unsetopt' 'no_aliases' 'no_sh_glob' 'brace_expand'
  (( ${#p10k_config_opts} )) && 'builtin' 'setopt' ${p10k_config_opts[@]}
}
P10K
success ".p10k.zsh written"

# ── 8. Write .dircolors (Catppuccin) ───────────────────────────
step "Writing Catppuccin dir colors"
curl -fsSL \
  "https://raw.githubusercontent.com/catppuccin/dircolors/main/themes/mocha.dircolors" \
  -o ~/.dircolors 2>/dev/null \
  && success "Catppuccin Mocha dircolors installed" \
  || warn "dircolors fetch failed — using defaults"

# ── 9. Zoxide ─────────────────────────────────────────────────
step "Installing zoxide (smart cd)"
if ! command -v zoxide &>/dev/null; then
  curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash \
    && success "zoxide installed" \
    || warn "zoxide install failed"
else
  info "zoxide already installed"
fi

# ── 10. Set zsh as default shell ──────────────────────────────
step "Setting zsh as default shell"
ZSH_PATH=$(which zsh)
if [ "$SHELL" != "$ZSH_PATH" ]; then
  if grep -qx "$ZSH_PATH" /etc/shells 2>/dev/null; then
    chsh -s "$ZSH_PATH" && success "Default shell set to zsh"
  else
    echo "$ZSH_PATH" | sudo tee -a /etc/shells > /dev/null
    chsh -s "$ZSH_PATH" && success "Default shell set to zsh"
  fi
else
  info "zsh is already default shell"
fi

# ── Done ───────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}"
cat <<'EOF'
  ╔════════════════════════════════════════════╗
  ║   ✅  Setup complete! What's next:         ║
  ║                                            ║
  ║  1. In UserLAnd → Settings → Font:         ║
  ║     Set "JetBrainsMono Nerd Font"          ║
  ║     (or pick any Nerd Font in your app)    ║
  ║                                            ║
  ║  2. Restart your terminal / type:          ║
  ║     exec zsh                               ║
  ║                                            ║
  ║  3. Run `p10k configure` to                ║
  ║     customize the prompt interactively     ║
  ║                                            ║
  ║  4. Enjoy your elite Android terminal 🔥   ║
  ╚════════════════════════════════════════════╝
EOF
echo -e "${RESET}"

