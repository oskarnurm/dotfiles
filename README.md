# dotfiles

macOS (Apple Silicon) configs, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Each top-level folder is a package that mirrors `$HOME`.

## Install script

Sets up a fresh Mac. Safe to re-run.

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/oskarnurm/dotfiles/main/install.sh)"
```

It installs Xcode Command Line Tools, Homebrew, Rust and everything in `Brewfile`,
clones this repo to `~/dotfiles`, creates `~/.ssh/id_personal` and uploads it to GitHub
(as authentication and signing key), sets `ZDOTDIR` in `~/.zshenv` and applies `settings.sh`.

> [!NOTE]
> It does not link any configs. Use [Stow](#stow) for that.

## Stow

```bash
cd ~/dotfiles
stow zsh git ssh nvim tmux starship ghostty karabiner
```

Not stowed as packages: `scripts/` (on `PATH` via the zsh config), `colors/`, `raycast/`,
`mouseless/` and `.ripgreprc` (used through `RIPGREP_CONFIG_PATH`).

- **Conflict:** if stow refuses, a real file already exists at the target. Move it
  away (or merge it into the repo) and run `stow <package>` again.
- **Real directories:** `~/.ssh`, `~/.config/git` and `~/.config/zsh` must exist as
  real directories (the install script creates them). Otherwise stow links the whole
  directory into the repo and local files, keys included, end up inside it.

## Machine-local setup

Anything specific and sensitive to one machine stays untracked and the tracked configs include it.

| File                         | Contains                                         |
| ---------------------------- | ------------------------------------------------ |
| `~/.config/git/config.local` | Default identity, signing key and extra settings |
| `~/.ssh/config.d/<name>`     | Extra SSH hosts (`Include ~/.ssh/config.d/*`)    |
| `~/.ssh/id_<name>`           | Keys for those hosts                             |

Example `config.local`:

```ini
; Example work-only git settings. Untracked, local to a machine.
; Included from ~/.config/git/config. config-personal overrides the
; identity and signing below for the remotes it applies to
[user]
	name = Your Name
	email = work.email@example.com
	signingkey = <gpg-key-id>
[commit]
	gpgsign = true
[http]
	sslCert = /path/to/client.pem
	sslKey = /path/to/client-key.pem
```

**Git.** `git/.config/git/config` holds shared settings, then includes `config.local`, then
uses `includeIf` rules to apply `config-personal` (noreply email, SSH signing with
`~/.ssh/id_personal.pub`) to the remotes listed there. Check which identity a repo gets
with `git config user.email`.

**zsh.** zsh reads `~/.config/zsh/.zshrc` (via `ZDOTDIR` in `~/.zshenv`). `~/.zshrc` is a
decoy that installers append to and is never sourced. Now and then, move any lines you
want into `zsh/.config/zsh/.zshrc` and delete the rest. If a newly installed tool is
missing from your shell, check there first. Note however that some installers respect
`$ZDOTDIR` and edit the tracked file directly.
