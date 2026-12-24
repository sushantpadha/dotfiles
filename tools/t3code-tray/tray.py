#!/usr/bin/python3
import datetime
import json
import os
import sqlite3
import subprocess
import sys
import threading
from contextlib import closing
from pathlib import Path
from urllib.parse import urlsplit
from urllib.request import urlopen

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("AyatanaAppIndicator3", "0.1")
from gi.repository import AyatanaAppIndicator3 as AppIndicator, GLib, Gtk

DATA = Path(os.environ.get("T3CODE_HOME", Path.home() / ".t3")) / "userdata"
RUNTIME = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")) / "t3code-tray"
USAGE = RUNTIME / "node_modules/.bin/ccusage"


def service_status():
    unit = subprocess.check_output(
        ["systemctl", "--user", "show", "t3code.service", "-p", "LoadState", "-p", "ActiveState",
         "-p", "ControlGroup"],
        text=True, timeout=3,
    ).splitlines()
    properties = dict(line.split("=", 1) for line in unit)
    if properties.get("LoadState") == "not-found":
        return "User service not installed"
    active = properties.get("ActiveState")
    group = properties.get("ControlGroup")
    if active in {"inactive", "failed"}:
        return "Failed" if active == "failed" else "Off"

    try:
        runtime = json.loads((DATA / "server-runtime.json").read_text())
        memberships = (Path("/proc") / str(int(runtime["pid"])) / "cgroup").read_text()
        origin = urlsplit(runtime["origin"])
        if origin.scheme != "http" or origin.hostname not in {"127.0.0.1", "::1", "localhost"}:
            return "Health check unavailable"
        with urlopen(f"{origin.scheme}://{origin.netloc}/api/auth/session", timeout=2) as response:
            if "authenticated" not in json.load(response):
                return "Waiting for backend"
        in_unit = any(path == group for _, _, path in
                      (line.split(":", 2) for line in memberships.splitlines()))
        return "Ready" if in_unit else "Waiting for desktop backend"
    except (OSError, ValueError, KeyError):
        return "Waiting for backend"


def thread_counts():
    with closing(sqlite3.connect((DATA / "statev2.sqlite").as_uri() + "?mode=ro",
                                 uri=True, timeout=1)) as connection:
        return connection.execute("""
            WITH running AS (
                SELECT DISTINCT thread_id
                FROM orchestration_v2_projection_provider_turns
                WHERE status = 'running' AND completed_at IS NULL
            ),
            waiting AS (
                SELECT DISTINCT thread_id
                FROM orchestration_v2_projection_runtime_requests
                WHERE resolved_at IS NULL
            )
            SELECT
                (SELECT count(*) FROM running WHERE thread_id NOT IN (SELECT thread_id FROM waiting)),
                (SELECT count(*) FROM waiting)
        """).fetchone()


def usage_today():
    today = datetime.date.today().strftime("%Y%m%d")
    report = json.loads(subprocess.check_output(
        [str(RUNTIME / "node"), str(USAGE), "daily", "--offline", "--json", "--since", today, "--until", today],
        text=True, stderr=subprocess.DEVNULL, timeout=30,
    ))
    return sum(day["totalTokens"] for day in report["daily"])


class Tray:
    def __init__(self):
        self.indicator = AppIndicator.Indicator.new(
            "t3code-service-tray", "t3code",
            AppIndicator.IndicatorCategory.APPLICATION_STATUS,
        )
        self.indicator.set_status(AppIndicator.IndicatorStatus.ACTIVE)
        menu = Gtk.Menu()
        self.status = self.add_item(menu, "T3 service: Checking…")
        self.running = self.add_item(menu, "Running threads: —")
        self.waiting = self.add_item(menu, "Waiting for input: —")
        self.usage = self.add_item(menu, "Tokens today (local CLI): Checking…")
        menu.append(Gtk.SeparatorMenuItem())
        self.add_item(menu, "Open T3 Code", lambda: subprocess.Popen(
            ["gtk-launch", "t3code"], start_new_session=True))
        self.add_item(menu, "Quit indicator", Gtk.main_quit)
        menu.show_all()
        self.indicator.set_menu(menu)
        self.refresh_status()
        self.refresh_usage()
        GLib.timeout_add_seconds(10, self.refresh_status)
        GLib.timeout_add_seconds(120, self.refresh_usage)

    @staticmethod
    def add_item(menu, label, callback=None):
        item = Gtk.MenuItem(label=label)
        item.set_sensitive(callback is not None)
        if callback:
            item.connect("activate", lambda _: callback())
        menu.append(item)
        return item

    def refresh_status(self):
        def work():
            try:
                status = service_status()
            except (ValueError, OSError, subprocess.SubprocessError):
                status = "Status unavailable"
            try:
                counts = thread_counts()
            except sqlite3.Error:
                counts = ("Unavailable", "Unavailable")
            GLib.idle_add(self.show_status, status, *counts)
        threading.Thread(target=work, daemon=True).start()
        return GLib.SOURCE_CONTINUE

    def show_status(self, status, running, waiting):
        self.status.set_label(f"T3 service: {status}")
        self.running.set_label(f"Running threads: {running}")
        self.waiting.set_label(f"Waiting for input: {waiting}")

    def refresh_usage(self):
        def work():
            try:
                value = f"{usage_today():,}"
            except (ValueError, KeyError, OSError, subprocess.SubprocessError):
                value = "Unavailable"
            GLib.idle_add(self.usage.set_label, f"Tokens today (local CLI): {value}")
        threading.Thread(target=work, daemon=True).start()
        return GLib.SOURCE_CONTINUE


if __name__ == "__main__":
    if sys.argv[1:] == ["--check"]:
        print(service_status(), thread_counts(), usage_today())
    else:
        Tray()
        Gtk.main()
