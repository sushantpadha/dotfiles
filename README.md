# dotfiles

This public repo carries my day-to-day workflow to the machines I log into. `install.sh` links my shell, editor, and other user configs. `tools/` covers optional extras. Install system services where a workload needs them.

> [!note] Machine-specific setup
> Rebuild instructions live in my private `vault/OMEN` notes. Restore `*.local` files from the private backup.

## Install

```bash
if [ -d ~/dotfiles/.git ]; then git -C ~/dotfiles pull --ff-only; else git clone https://github.com/sushantpadha/dotfiles ~/dotfiles; fi
~/dotfiles/install.sh --dry-run
```

If the preview looks right, run `~/dotfiles/install.sh` to link the configs. The installer makes a `<file>.bak` before replacing an existing file. If that backup already exists, it makes a timestamped backup. `--revert` restores `.bak` files. Restore timestamped backups by hand.

```bash
./install.sh           # link the core configs
./install.sh --dry-run  # preview only
./install.sh --revert   # remove symlinks, restore .bak files
```

Install `ncdu` on machines you log into, including servers. On Ubuntu or Debian, run `sudo apt install ncdu`.

## Maintenance

From this checkout, run `git config --local core.hooksPath .githooks` to enable the pre-commit check. It catches staged local files and machine paths in shell config. Use the [maintenance prompt](maintenance.md) to review where settings belong.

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
|   |-- crazyspotify/
|   |-- oneko/
|   `-- shimeji/
|-- .bashrc           # -> ~/.bashrc
|-- install.sh
|-- pack-dotfiles.sh  # tars up just the dotfiles, for scp to a server with no GitHub access
`-- utils.md          # where misc non-packaged tools live locally
```

## Tools

These standalone apps aren't dotfiles-managed config. Each has a short setup note under `tools/`.

- **Music**: [`crazyspotify`](tools/crazyspotify/README.md), a lazyspotify clone, is in use.
- **Desktop pets**: [`shimeji`](tools/shimeji/README.md) is in use, and [`oneko`](tools/oneko/README.md) was considered.
- **Emoji picker** uses Super+B on GNOME. [Setup](tools/emoji-picker/README.md)
- **Markdown viewer**: [`mdcat`](tools/mdcat/README.md) renders Markdown in the terminal. Built with cargo, not apt.

[`utils.md`](utils.md) covers where other misc binaries and AppImages live locally.

## Sync to a remote server

Run `install.sh` on servers to link the core configs. The server tarball excludes `tools/`, `utils.md` and `CLAUDE.md`.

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
