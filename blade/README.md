# Blade setup

A small version of these dotfiles for headless Macs you reach over SSH. First one: `m1-blade`.

## Install

On the blade, with [Homebrew](https://brew.sh) already installed:

```bash
git clone https://github.com/jwoodsiii/dotfiles ~/dotfiles
~/dotfiles/blade/setup.sh
exec zsh
```

The repo is public, so the blade needs no GitHub sign-in. Edit and push from the Air, then run `bladesync` on the blade.

To undo it, delete the `source ~/dotfiles/blade/...` line from `~/.zshrc` and `~/.zshenv`, and the links `~/.config/tmux` and `~/.config/nvim`. Anything they replaced is in `~/dotfiles_backup`.

## Daily use

- `t` joins the `main` tmux session or starts it. It keeps running if SSH drops, but not through a reboot.
- From the Air, `ssh -t m1admin@m1-blade.local tmux new -A -s main` does the same in one step.
- Ctrl-Space controls tmux on the Air, Ctrl-B controls tmux on the blade. After the prefix, the shortcuts are the same, except that D leaves the session on a blade. To clear the screen, use Ctrl-B then Ctrl-K.
- Shortcuts without a prefix (the Cmd and Alt keys, Ctrl-X, Ctrl-Shift-arrows) go to the Air's tmux if you connect from inside it. From a plain Ghostty tab they reach the blade.
- After `bladesync`, press Ctrl-B then Shift-R to load tmux changes into a running session.
- `vms`, `vmstart` and `vmstop` manage the VMs, from the Air or the mini. From the Air, `avm` starts `agent-vm` if needed and opens it. The full list is in `.vm.aliases`.
- `something | c` copies to the clipboard of the Mac you're sitting at.
- If you run tmux on the Air too, add `set -s set-clipboard on` to `config/tmux/base.conf`, or it blocks that copy (and yanks from tmux and Neovim on the blade).

## Decisions

| Choice | Why | Tradeoff |
|---|---|---|
| Separate `blade/` folder in this repo | One repo to maintain, and `setup.sh` for the Air is untouched | Aliases are copied, so a change to `.aliases` doesn't reach blades by itself |
| One `source` line added to `~/.zshrc` | Installers often edit `~/.zshrc`; a link would put those edits in the repo | The file itself isn't tracked |
| PATH set in `.zshenv` as well as `.zshrc` | `ssh m1-blade 'tmux ls'` reads only `.zshenv` | It runs for scripts too, so it only sets PATH |
| Fall back to `xterm-256color` | Fixes Backspace on any blade without a setup step on the Air | Loses a few Ghostty extras; copying Ghostty's terminfo over keeps them |
| `bindkey -e` | zsh switches to vi keys when `$EDITOR` contains "vi" | None if you don't use vi keys in the shell |
| tmux with the Air's shortcuts and look, but no plugins or background scripts | The port watcher runs `lsof` about every 0.6 s while you're attached, and the plugin manager downloads code on first start | No agent or port indicators, and sessions aren't restored after a reboot. The bar layout is copied from `base.conf`, so a layout change there doesn't reach blades by itself; shortcuts and colors do |
| Hostname in the tmux bar | Tells the two bars apart when you connect from inside tmux on the Air | A little less room for window tabs |
| Neovim with your options and colors, no plugins | The full config downloads language servers that need Go and Node | No completion, Telescope or LSP. For real coding, edit from the Air |
| `brew bundle --no-upgrade` | Re-running setup can't change versions under a running service | Run `brew upgrade` yourself now and then |

## Left out

- AWS, Terraform, CloudGoat and Amp helpers: they need sign-ins the blade shouldn't have.
- `.curlrc`: it makes curl claim to be Internet Explorer 9, which can confuse downloads and API checks.
- `server`: it uses Python 2 syntax and opens a browser.
- Finder, Arc, iCloud and `afk` aliases: they need a desktop.
- Docker aliases load by themselves once the blade has a `docker` command.

## Linux VMs

The same clone and script work in a VM, but it only links the config. Install the tools with the VM's package manager and make zsh the login shell. Missing tools are skipped.
