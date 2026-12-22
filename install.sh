#!/usr/bin/env bash
# Bootstrap a fresh Mac. Safe to re-run: every step skips work already done.
# Installs tools, sets up the personal SSH key and GitHub access, and applies
# macOS settings. It does NOT stow anything; link the configs you want with
# `stow <package>` afterwards (see README).
set -euo pipefail

DOTFILES_DIR="$HOME/dotfiles"
REPO_HTTPS="https://github.com/oskarnurm/dotfiles.git"
REPO_SSH="git@github.com:oskarnurm/dotfiles.git"
KEY_PATH="$HOME/.ssh/id_personal"

print_header() { printf '\n=== %s ===\n\n' "$1"; }

sudo -v

print_header "Xcode Command Line Tools"
if ! xcode-select -p &>/dev/null; then
  xcode-select --install || true
  echo "Waiting for the Command Line Tools installer to finish..."
  until xcode-select -p &>/dev/null; do sleep 5; done
fi
echo "Installed."

print_header "Homebrew"
if ! command -v brew &>/dev/null && [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install git gh stow

print_header "Dotfiles repo"
if [ ! -d "$DOTFILES_DIR/.git" ]; then
  # HTTPS works before any SSH key exists; switch to SSH for pushing later.
  git clone "$REPO_HTTPS" "$DOTFILES_DIR"
  git -C "$DOTFILES_DIR" remote set-url origin "$REPO_SSH"
else
  echo "Already cloned at $DOTFILES_DIR."
fi
EMAIL="$(git config -f "$DOTFILES_DIR/git/.config/git/config-personal" user.email)"

print_header "Rust"
if ! command -v cargo &>/dev/null && [ ! -x "$HOME/.cargo/bin/cargo" ]; then
  # --no-modify-path: the tracked zsh config already adds ~/.cargo/bin.
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi
export PATH="$HOME/.cargo/bin:$PATH"
echo "Installed."

print_header "Brewfile packages"
if ! brew bundle --file="$DOTFILES_DIR/Brewfile"; then
  echo "WARNING: some Brewfile entries failed; re-run 'brew bundle' later." >&2
fi

print_header "Directories for stow"
# Real directories, so stow links individual files into them instead of
# replacing the whole directory with a symlink into the repo.
mkdir -p "$HOME/.ssh/config.d" "$HOME/.config/git" "$HOME/.config/zsh"
chmod 700 "$HOME/.ssh" "$HOME/.ssh/config.d"
echo "Created ~/.ssh, ~/.ssh/config.d, ~/.config/git, ~/.config/zsh."

print_header "zsh (ZDOTDIR)"
ZDOTDIR_LINE='export ZDOTDIR="$HOME/.config/zsh"'
if ! grep -qsF "$ZDOTDIR_LINE" "$HOME/.zshenv"; then
  echo "$ZDOTDIR_LINE" >>"$HOME/.zshenv"
  echo "Added ZDOTDIR to ~/.zshenv."
else
  echo "ZDOTDIR already set in ~/.zshenv."
fi

print_header "Personal SSH key"
if [ ! -f "$KEY_PATH" ]; then
  echo "Generating $KEY_PATH (choose a passphrase; it is stored in the Keychain)."
  ssh-keygen -t ed25519 -C "$EMAIL" -f "$KEY_PATH"
else
  echo "$KEY_PATH already exists."
fi
ssh-add --apple-use-keychain "$KEY_PATH"

print_header "GitHub CLI"
SCOPES="admin:public_key,admin:ssh_signing_key"
if ! gh auth status -h github.com &>/dev/null; then
  gh auth login -w -h github.com -p ssh --skip-ssh-key -s "$SCOPES"
elif ! gh auth status -h github.com 2>&1 | grep -q "admin:ssh_signing_key"; then
  gh auth refresh -h github.com -s "$SCOPES"
else
  echo "Already authenticated with the required scopes."
fi

PUBKEY="$(cut -d' ' -f2 "$KEY_PATH.pub")"
TITLE="$(scutil --get ComputerName 2>/dev/null || hostname -s)"
KEYS="$(gh ssh-key list 2>/dev/null || true)"
for type in authentication signing; do
  if grep -F "$PUBKEY" <<<"$KEYS" | grep -q "$type"; then
    echo "Key already on GitHub as $type key."
  else
    gh ssh-key add "$KEY_PATH.pub" --type "$type" --title "$TITLE"
  fi
done

print_header "Git commit signing"
# Lets git verify SSH signatures locally (git log --show-signature).
printf '%s namespaces="git" %s\n' "$EMAIL" "$(cut -d' ' -f1,2 "$KEY_PATH.pub")" \
  >"$HOME/.config/git/allowed_signers"
echo "Wrote ~/.config/git/allowed_signers."

print_header "macOS settings"
"$DOTFILES_DIR/settings.sh"

print_header "Done"
cat <<EOF
Next, link the configs you want:

  cd ~/dotfiles
  stow zsh git ssh nvim tmux starship ghostty aerospace karabiner neru
  stow wezterm lazygit opencode gh vim bash   # optional

Then open a new terminal.
EOF
