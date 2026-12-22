# dotfiles

Configured on/for macOS Apple Silicon. Copy at your own discretion.

Managed with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level
folder is a package that mirrors `$HOME`. Machine-specific settings live in
small untracked files that the tracked configs include (see
[Machine-local files](#machine-local-files)).

## Install (fresh Mac)

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/oskarnurm/dotfiles/main/install.sh)"
```

`install.sh` takes no arguments and is safe to re-run. It:

- installs Xcode Command Line Tools, Homebrew, Rust and everything in `Brewfile`
- clones this repo to `~/dotfiles`
- creates `~/.ssh/id_personal`, uploads it to GitHub as an authentication and
  a signing key, and writes `~/.config/git/allowed_signers`
- sets `ZDOTDIR` in `~/.zshenv`
- applies macOS settings from `settings.sh`

It does not link any configs. Do that yourself:

```bash
cd ~/dotfiles
stow zsh git ssh nvim tmux starship ghostty aerospace karabiner neru
```

## Packages

| Package     | Links                                          |
| ----------- | ---------------------------------------------- |
| `zsh`       | `~/.config/zsh/.zshrc`                         |
| `git`       | `~/.config/git/{config,config-personal,ignore}` |
| `ssh`       | `~/.ssh/config`                                |
| `nvim`      | `~/.config/{nvim,nvim-pack,nvim-lazy}`         |
| `tmux`      | `~/.tmux.conf`                                 |
| `starship`  | `~/.config/starship.toml`                      |
| `ghostty`   | `~/.config/ghostty`                            |
| `aerospace` | `~/.aerospace.toml`                            |
| `karabiner` | `~/.config/karabiner`                          |
| `neru`      | `~/.config/neru`                               |
| `wezterm`   | `~/.config/wezterm`                            |
| `lazygit`   | `~/.config/lazygit/config.yml`                 |
| `opencode`  | `~/.config/opencode`                           |
| `gh`        | `~/.config/gh/config.yml` (never `hosts.yml`)  |
| `vim`       | `~/.vimrc`                                     |
| `bash`      | `~/.bashrc`                                    |

Not stow packages: `scripts/` (on `PATH` via the zsh config), `colors/`,
`raycast/`, `mouseless/`, `.ripgreprc` (used via `RIPGREP_CONFIG_PATH`).

If a target already exists as a real file, stow refuses to link it. Move the
file away (or merge it into the repo) and run `stow <package>` again.

`~/.ssh`, `~/.config/git` and `~/.config/zsh` must be real directories (the
install script creates them). Otherwise stow links the whole directory into
the repo, and keys or local files written there end up inside it.

## zsh

zsh reads its config from `$ZDOTDIR/.zshrc` (`~/.config/zsh/.zshrc`), set in
the untracked `~/.zshenv`. `~/.zshrc` is a decoy: installers that hardcode it
append there, and it is never sourced. Every now and then, look at
`~/.zshrc`, move the lines you want into `zsh/.config/zsh/.zshrc`, and delete
the rest. If a newly installed tool seems missing from your shell, check
there first.

Some installers respect `$ZDOTDIR` and edit the tracked file directly;
`git status` shows when that happens.

## Git identity and signing

- `git/.config/git/config`: shared settings, then `include` of
  `config.local`, then `includeIf` rules for GitHub and KTH remotes.
- `config-personal`: noreply identity and SSH commit signing with
  `~/.ssh/id_personal.pub`. Applied to any repo with a GitHub or KTH remote.

Check which identity a repo gets with `git config user.email`.

## Machine-local files

These are untracked. A personal Mac needs none of them. A work Mac adds:

| File                          | Contains                                                      |
| ----------------------------- | ------------------------------------------------------------- |
| `~/.config/git/config.local`  | Default identity and signing key for non-GitHub repos, extra `[http]` settings |
| `~/.ssh/config.d/<name>`      | Extra SSH hosts (picked up by `Include ~/.ssh/config.d/*`)    |
| `~/.ssh/id_<name>`            | Keys for those hosts                                          |

Example `~/.config/git/config.local`:

```ini
[user]
	name = Your Name
	email = you@company.example
	signingkey = <gpg-key-id>
[commit]
	gpgsign = true
```

Example `~/.ssh/config.d/work`:

```
Host company-git
  HostName git.company.example
  User git
  IdentityFile ~/.ssh/id_work
  IdentitiesOnly yes
```

## Keys

One key per purpose, never copied between machines: `id_personal` (GitHub,
also used for commit signing), `id_kth` (KTH), plus any machine-local keys.

## Syncing

Plain `git pull` / `git push` in `~/dotfiles` on either machine.
