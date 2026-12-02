#! /usr/bin/env zsh

# Let Linuxbrew initialize first (which prepends it to the front)
if [ -d "/home/linuxbrew/.linuxbrew" ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

    # Reassert Fedora core paths ahead of Linuxbrew to ensure system binaries take precedence
    path=(
        "$HOME/.local/bin"
        "$HOME/.cargo/bin"
        "$HOME/.npm-global/bin"
        "$HOME/.config/emacs/bin"
        "$HOME/.zig/bin"
        "$HOME/go/bin"
        "$HOME/.bun/bin"
        "$HOME/.dotnet/tools"
        /usr/local/bin
        /usr/local/sbin
        /usr/bin
        /usr/sbin
        /bin
        /sbin
        /home/linuxbrew/.linuxbrew/bin
        /home/linuxbrew/.linuxbrew/sbin
        $path
    )

    # Remove duplicates while preserving order
    typeset -U path

else
    # If Linuxbrew is not installed, just set the PATH to the default Fedora paths
    path=(
        "$HOME/.local/bin"
        "$HOME/.cargo/bin"
        "$HOME/.npm-global/bin"
        "$HOME/.zig/bin"
        "$HOME/go/bin"
        "$HOME/.bun/bin"
        "$HOME/.dotnet/tools"
        /usr/local/bin
        /usr/local/sbin
        /usr/bin
        /usr/sbin
        /bin
        /sbin
    )
fi

unalias br 2>/dev/null

# # 2. Capture whatever Brew/Snaps/Flatpaks did, and force the final recommended order
# # This ensures User -> Local -> DNF -> Everything Else (including Brew)
# export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$HOME/.config/emacs/bin:$HOME/.cargo/bin:$HOME/bin:/usr/local/bin:/usr/local/sbin:/usr/bin:/usr/sbin:/bin:/sbin:$PATH"
#
# # 3. Remove duplicate entries to keep the PATH clean (Optional but recommended)
# export PATH="$(echo "$PATH" | awk -v RS=':' '!a[$0]++ {if (NR>1) printf ":"; printf "%s", $0}')"

# default browser
export BROWSER=/usr/bin/firefox

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

export GPG_TTY=$(tty)
export PINENTRY_USER_DATA="USE_TTY=1"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# zstyle ':omz:update' frequency 7

DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

plugins=(
  ansible
  archlinux
  aws
  # brew - fights with broot for `br`
  # bun
  colorize
  # common-aliases
  # composer
  # conda
  cp
  direnv
  docker
  docker-compose
  dnf
  extract
  fzf
  gem
  git
  git-auto-fetch
  # git-flow
  gitignore
  golang
  helm
  hoard
  httpie
  jj
  k9s
  kubectl
  # laravel
  man
  mani
  minikube
  mvn
  node
  npm
  nvm
  opentofu
  pass
  # perl
  # podman
  pre-commit
  python
  rust
  spring
  ssh
  starship
  sudo
  systemd
  tmux
  toolbox
  uv
  zoxide
  zsh-autosuggestions
)

source "$ZSH"/oh-my-zsh.sh

export EDITOR='nvim'
export VISUAL='neovide'

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Standard aliases
alias bigvim="nvim -u ~/.dotfiles/.config/nvim/large-file.vim"
alias cargup="cargo install-update -a"
alias cargup="rustup update; cargo install-update -a"
alias clr="clear"
# alias psh="podman run -it --entrypoint /bin/sh"
alias dsh="docker run -it --entrypoint /bin/sh"
alias gcn="git commit --no-verify"
alias gcoo="git checkout --ours ."
alias gcot="git checkout --theirs ."
alias l='lsd -l'
alias la='lsd -a'
alias lla='lsd -la'
alias lofi="mpv \"https://www.youtube.com/watch?v=rFZHOHl-L8A\" --no-video"
alias ls="lsd"
alias lt='lsd --tree'
alias makessh="ssh-keygen -t ed25519 -C \"omaryscott@gmail.com\""
alias md="minikube delete --all --purge"
alias ms="minikube start"
alias rm="rip"
alias vibe="mpv \"https://music.youtube.com/playlist?list=PLIwxj45VjSXUJr34vOVE2q0EUFqO7OO-3\" --no-video --loop-playlist"
alias zshconfig="nvim ~/.zshrc"
alias zzz="exit"

type dewey >/dev/null 2>&1 && alias dew="dewey"
type labrador >/dev/null 2>&1 && alias lab="labrador"

# Conditional aliases
type nala >/dev/null 2>&1 && alias se="nala search"
type nala >/dev/null 2>&1 && alias in="sudo nala install"
type nala >/dev/null 2>&1 && alias up="flatpak update -y; \
  sudo nala upgrade --assume-yes;"

# type pacman >/dev/null 2>&1 && alias upp="sudo pacman -Syyu; npm update -g; cargo install-update -a; brew up; brew upgrade; ya pkg upgrade; flatpak update;"
type pacman >/dev/null 2>&1 && alias se="pacman -Ss"
type pacman >/dev/null 2>&1 && alias in="sudo pacman -S"

# type dnf >/dev/null 2>&1 && alias upp="sudo dnf -y update --refresh; cargo install-update -a; brew up; brew upgrade; ya pkg upgrade; flatpak update; codex update; agy update; pi update --extensions; npm update -g; fd "mise.toml" -X sh -c 'for f; do (cd "$(dirname "$f")" && mise upgrade --bump); done' _ {};"
type dnf >/dev/null 2>&1 && alias se="dnf search"
type dnf >/dev/null 2>&1 && alias in="sudo dnf -y install"

type tree >/dev/null 2>&1 && alias treee="find . -print | sed -e 's;[^/]*/;|____;g;s;____|; |;g'"

type uv >/dev/null 2>&1 && alias uvr="uv export --no-emit-workspace --no-dev --no-annotate --no-header --no-hashes --output-file src/requirements.txt"

type wl-paste >/dev/null 2>&1 && alias ggit='git clone $(wl-paste)'
type wl-copy >/dev/null 2>&1 && alias clipkey="wl-copy < ~/.ssh/id_ed25519.pub"
type wl-paste >/dev/null 2>&1 && alias vid='mpv $(wl-paste)'
type wl-paste >/dev/null 2>&1 && alias novid='$(wl-paste) --no-video'

type navi >/dev/null 2>&1 && alias cheat="navi --cheatsh"

type uv >/dev/null 2>&1 && alias uvr="uv export --no-emit-workspace --no-dev --no-annotate --no-header --no-hashes --output-file src/requirements.txt"

type speedtest-cli >/dev/null 2>&1 && alias fast="speedtest-cli --simple"

type neovide >/dev/null 2>&1 && alias nvd="neovide --fork"

type pi-bolt >/dev/null 2>&1 && alias ppi="pi-bolt --tui-mode fullscreen"
type pi-bolt >/dev/null 2>&1 && alias ppc="pi-bolt --continue --tui-mode fullscreen"
type pi >/dev/null 2>&1 && type pi-bolt >/dev/null 2>&1 && alias pup="pi update && pi update --extensions && pi-bolt update && pi-bolt update --extensions && pi-bolt compile || curl -fsSL https://pi-bolt.opensec.in/install.sh | sh"

# pi-bolt compile/update AOT-compiles every installed extension; several bundled dists exceed Bun's 256 KB
# per-module bytecode cap, which aborts the build (pi-bolt docs/PLUGINS.md, row "the build stopped").
export BUN_JSC_maximumAOTCandidateBytecodeSize=2000000

function upp() {
  if type dnf >/dev/null 2>&1; then
    sudo dnf -y update --refresh
  elif type pacman >/dev/null 2>&1; then
    sudo pacman -Syyu
  fi
  cargo install-update -a
  if type brew >/dev/null 2>&1; then
    brew up
    brew upgrade
  fi
  ya pkg upgrade
  flatpak update
  codex update
  agy update
  pi update --extensions
  npm update -g
  fd "mise.toml" -X sh -c 'for f; do (cd "$(dirname "$f")" && mise upgrade --bump); done' _ {}
}

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd" || exit
	fi
	rm -f -- "$tmp"
}

function b() {
    local cmd cmd_file code
    cmd_file=$(mktemp)
    if broot --outcmd "$cmd_file" "$@"; then
        cmd=$(<"$cmd_file")
        command rm -f "$cmd_file"
        eval "$cmd"
    else
        code=$?
        command rm -f "$cmd_file"
        return "$code"
    fi
}

function spf() {
	local spf_last_dir="${XDG_STATE_HOME:-$HOME/.local/state}/superfile/lastdir"
	command spf "$@"
	if [ -f "$spf_last_dir" ]; then
		source "$spf_last_dir"
		rm -f -- "$spf_last_dir" > /dev/null
	fi
}

if [[ -f ~/.cht ]]; then
  alias cht="cat ~/.cht"
fi

function jcrsd() {
  aws sso login --profile jcrsd
  export AWS_PROFILE=jcrsd
  echo "jcrsd SSO login successful. AWS_PROFILE set to jcrsd"
}

function octi() {
  export AWS_PROFILE=octi
  echo "AWS_PROFILE set to octi"
}

function fwup() {
  fwupdmgr refresh --force
  fwupdmgr get-devices
  fwupdmgr get-updates
  fwupdmgr update
}

function agyls() {
  sqlite3 -header -column ~/.gemini/antigravity-cli/conversation_summaries.db \
    "SELECT conversation_id, datetime(last_modified_time, 'localtime') AS modified, title, \
      replace(replace(replace(workspace_uris, '[\"file://', ''), '\"]', ''), '\"',
    '') AS workspace FROM conversation_summaries ORDER BY last_modified_time DESC LIMIT 10;"
}

bindkey '^ ' autosuggest-accept

export FZF_CTRL_R_OPTS="
  --reverse
  --cycle
  --info=right
  --color header:italic
  --header 'alt+s (pet new)'
  --preview 'echo {}' --preview-window down:3:hidden:wrap
  --bind '?:toggle-preview'
  --bind 'alt-s:execute(pet new --tag {2..})+abort'"
export PATH="$PATH:$HOME/.rvm/bin"
export PATH="$HOME/.cargo/bin:$PATH"
export AWS_VAULT_BACKEND=pass
# export GEMINI_API_KEY="$(pass gemini_api_key_framework)"

# chafa
export CHAFA_PRESET="symbols"

# OpenLore: drive agy through the permission-tolerant wrapper (see ~/.local/bin/agy-openlore)
export ANTIGRAVITY_CLI="$HOME/.local/bin/agy-openlore"

# Antigravity CLI model modes: Argon for planning, Hydrogen for implementation
alias agy-plan="agy --mode plan --model gemini-4-argon-medium"
alias agy-impl="agy --mode auto --model gemini-4-hydrogen-medium"

# bun completions
[ -s "/home/omary/.bun/_bun" ] && source "/home/omary/.bun/_bun"

# # bun
# export BUN_INSTALL="$HOME/.bun"
# export PATH="$BUN_INSTALL/bin:$PATH"

# # Added by Antigravity CLI installer
# export PATH="/home/omary/.local/bin:$PATH"
#
# # User Global NPM & Pi
# export PATH="/home/omary/.npm-global/bin:$PATH"

# Fallback to rootless Podman socket only when native Docker is not installed
if ! command -v docker >/dev/null 2>&1; then
  _podman_sock="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/podman/podman.sock"
  if [ -S "$_podman_sock" ]; then
    export DOCKER_HOST="unix://$_podman_sock"
  fi
  unset _podman_sock
fi
# eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
eval "$(/home/omary/.local/bin/mise activate zsh)"
eval "$(navi widget zsh)"
eval "$(hoard shell-config -s zsh)"

# opencode
export PATH=/home/omary/.opencode/bin:$PATH
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
