# The parts of .aliases and .functions that make sense over SSH.

# --- Files ---------------------------------------------------------------
if (( $+commands[eza] )); then
  alias ls='eza --icons'
  alias la='eza -la --icons'
  alias ll='eza -l --icons'
  alias tree='eza --tree --icons'   # lsd on the Air; eza does it too
else
  alias la='ls -la' ll='ls -l'
fi
alias ..='cd ..' ...='cd ../..' ....='cd ../../..'
alias ws='cd ~/workspace'
alias grep='grep --color=auto'

mkcdir() { mkdir -p -- "$1" && cd -- "$1" }

# Size of the given files, or of everything here
fs() { if (( $# )); then du -sh -- "$@"; else du -sh -- *(DN); fi }

# --- Shell ---------------------------------------------------------------
alias zshc='$EDITOR ~/.zshrc'
alias zshs='exec zsh'

# Get the latest blade config from GitHub and apply it
bladesync() { git -C ~/dotfiles pull --ff-only && ~/dotfiles/blade/setup.sh && exec zsh }

# Join the "main" tmux session, or start it. Survives a dropped connection.
alias t='tmux new-session -A -s main'

# Copy to the clipboard of the Mac you're sitting at: `cat key.pub | c`.
# pbcopy would fill the blade's own clipboard, so ask the terminal instead.
c() { printf '\e]52;c;%s\a' "$(tr -d '\n' | base64 | tr -d '\n')" > /dev/tty }

# --- Git (read-only: edits are made and pushed from the Air) -------------
alias gstatus='git status'
alias glog='git --no-pager log -n 10'
alias glogo='git log --oneline --graph'
alias ggraph='git log --oneline --graph --all'

# --- Network -------------------------------------------------------------
alias ip='dig +short myip.opendns.com @resolver1.opendns.com'
if [[ $OSTYPE == darwin* ]]; then
  # The interface in use, not always en0: on a Mac mini that's Ethernet, so
  # the Air's version prints nothing while the mini is on Wi-Fi.
  localip() { ipconfig getifaddr "$(route -n get default | awk '/interface:/ {print $2}')" }
else
  unalias ip   # it would hide Linux's own ip command
fi

digga() { dig +nocmd "$1" any +multiline +noall +answer }

# Names on a site's TLS certificate
getcertnames() {
  openssl s_client -connect "$1:443" -servername "$1" </dev/null 2>/dev/null |
    openssl x509 -noout -text | grep -E 'Subject:|DNS:'
}
