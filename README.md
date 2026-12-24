# dotfiles

Environment setup notes for `~`: config, an install script and app choices. They let you rebuild a fresh machine (Ubuntu 24.04, GNOME 46/Mutter, Wayland) from this repo. `install.sh` symlinks the core configs. Standalone apps get setup notes under `tools/`. Claude Code skills live in a separate `skills` repo.

> [!note] Machine-specific config
> Machine-specific config lives in files named `*.local`. Populate and track these manually.

## Install

```bash
if [ -d ~/dotfiles/.git ]; then git -C ~/dotfiles pull --ff-only; else git clone https://github.com/sushantpadha/dotfiles ~/dotfiles; fi
~/dotfiles/install.sh
```

`install.sh` backs up existing files to `<file>.bak` before it links.

```bash
./install.sh            # symlink everything
./install.sh --dry-run  # preview only
./install.sh --revert   # remove symlinks, restore .bak files
```

## Layout

```
dotfiles/
|-- bash/             # modular bashrc, sourced by .bashrc
|   |-- aliases.sh
|   |-- apps.sh
|   |-- env.sh
|   `-- history.sh
|-- config/           # XDG app configs -> ~/.config/*
|   |-- btop/
|   |-- fastfetch/
|   |-- htop/
|   |-- i3/
|   |-- kitty/
|   |-- nvim/
|   |-- omp-themes/
|   |-- picom/
|   `-- yazi/
|-- git/
|   `-- gitconfig     # -> ~/.gitconfig
|-- ssh/
|   `-- config        # -> ~/.ssh/config
|-- tmux/
|   `-- tmux.conf     # -> ~/.tmux.conf
|-- tools/            # setup notes for standalone apps (not symlinked)
|   |-- lazyspotify/
|   |-- ncspot/
|   |-- oneko/
|   `-- shimeji/
|-- .bashrc           # -> ~/.bashrc
|-- install.sh
|-- pack-dotfiles.sh  # tars up just the dotfiles, for scp to a server with no GitHub access
`-- utils.md          # where misc non-packaged tools live locally
```

## Tools

These standalone apps aren't dotfiles-managed config. Each has a short setup note under `tools/`.

- **Music**: [`lazyspotify`](tools/lazyspotify/README.md) is in use, and [`ncspot`](tools/ncspot/README.md) was considered.
- **Desktop pets**: [`shimeji`](tools/shimeji/README.md) is in use, and [`oneko`](tools/oneko/README.md) was considered.
- **Emoji picker** uses Super+B on GNOME. [Setup](tools/emoji-picker/README.md)

[`utils.md`](utils.md) covers where other misc binaries and AppImages live locally.

## Claude skills

My custom Claude Code skills (`big-*`) are published in the separate `skills` repo, not here.

## Sync to a remote server

`install.sh` only touches the dotfiles themselves (`bash/`, `config/`, `git/`, `ssh/`, `tmux/`, `.bashrc`). It never pulls in `tools/`, `utils.md` or `CLAUDE.md`, because those are notes for this machine and a server's shell doesn't need them.

Method 1 goes through GitHub and needs internet access on the server:

```bash
ssh user@server "if [ -d ~/dotfiles/.git ]; then git -C ~/dotfiles pull --ff-only; else git clone https://github.com/sushantpadha/dotfiles ~/dotfiles; fi; ~/dotfiles/install.sh"
```

Method 2 copies a tarball with scp, for servers with no GitHub access:

```bash
./pack-dotfiles.sh                      # builds dotfiles.tar.gz from git HEAD, dotfiles only
scp dotfiles.tar.gz user@server:~/dotfiles.tar.gz
ssh user@server "mkdir -p ~/dotfiles && tar -xzf ~/dotfiles.tar.gz -C ~/dotfiles && ~/dotfiles/install.sh"
```

`pack-dotfiles.sh` archives `git HEAD`, so commit first. It warns if you have uncommitted edits, and it leaves them out of the archive.

We tested both methods and `install.sh` end to end on a live Ubuntu 18.04 box (`ssh websecy`) with a sandboxed `$HOME`. The tests covered:

- backing up and relinking pre-existing real files
- replacing a stale symlink
- `--dry-run`
- `--revert` restoring the original content
- idempotent re-runs

A second install used to clobber an existing `.bak`. It now falls back to a timestamped name instead.

On a server, `install.sh` links only what exists and skips missing apps. The symlinks still resolve once you install the app later.
