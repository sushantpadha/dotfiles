# T3 Code tray

Install the T3 Code desktop package, the `t3` CLI, and Node.js 22 or later with npm. On Ubuntu GNOME, run these commands from the dotfiles checkout.

```bash
sudo apt install python3-gi python3-websockets gir1.2-ayatanaappindicator3-0.1 gnome-shell-extension-appindicator
./install.sh --t3-tray
```

The tray starts at graphical login. It reads thread counts from T3's local database and daily local token totals from `ccusage`. Every two minutes it reads five-hour quotas for enabled agents from the local T3 backend using an in-memory session with read-only scope. It shows `Unavailable` when T3 has no five-hour data for an agent.

Run `systemctl --user restart t3code-tray.service` to load code changes. Rerun the installer after upgrading Node.js or changing the npm dependencies. Read logs with `journalctl --user -u t3code-tray.service`.

The tray reports the separately managed `t3code.service` status and has a menu item that restarts it. Restarting also stops any agent session running under that service. Update the backend with `t3 update <version>` when work is idle and update the desktop with the official `.deb`.

Run `./install.sh --t3-tray --revert` to remove the tray service and restore any legacy autostart entry the installer backed up. The npm dependencies stay on disk for reuse.
