#!/bin/bash
# Set up a headless blade: shell, tmux, Neovim and a short list of tools.
#   git clone https://github.com/jwoodsiii/dotfiles ~/dotfiles
#   ~/dotfiles/blade/setup.sh
# Safe to run again.
set -euo pipefail

blade=~/dotfiles/blade
backup=~/dotfiles_backup

if [ ! -f "$blade/setup.sh" ]; then
  echo "Clone the repo to ~/dotfiles first; the configs expect that path." >&2
  exit 1
fi
if [ -e ~/.zshrc.local ]; then
  echo "Found .zshrc.local, so this looks like a Mac with your full setup." >&2
  echo "Stopping, so its tmux and Neovim configs aren't replaced." >&2
  exit 1
fi

# Point $2 at $1. A real file or folder already there is moved aside first.
link() {
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    mkdir -p "$backup"
    mv "$2" "$backup/$(basename "$2").$(date +%Y%m%d-%H%M%S)"
    echo "Moved the old $2 to $backup"
  fi
  ln -sfn "$1" "$2"
}

# Add one line to a file, once. ~/.zshrc stays a real file, so installers can
# add to it without changing this repo.
hook() {
  touch "$2"
  grep -qxF "$1" "$2" || printf '\n%s\n' "$1" >> "$2"
}

hook 'source ~/dotfiles/blade/zshenv' ~/.zshenv
hook 'source ~/dotfiles/blade/zshrc' ~/.zshrc
link "$blade/tmux" ~/.config/tmux
link "$blade/nvim" ~/.config/nvim
echo "Config linked."

if [ "$(uname)" != Darwin ]; then
  echo "Not a Mac: install the tools in $blade/Brewfile with this system's package manager."
  exit 0
fi

brew=/opt/homebrew/bin/brew
if [ ! -x "$brew" ]; then
  echo "Homebrew is missing. Install it from https://brew.sh, then run this again."
  exit 1
fi
# --no-upgrade: only add what's missing. Updating a server is its own step.
"$brew" bundle install --no-upgrade --file="$blade/Brewfile"
echo "Done. Run 'exec zsh' or reconnect."
