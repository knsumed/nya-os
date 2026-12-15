#!/usr/bin/env python3
"""Write the Nya OS top bar (xfce4-panel) settings and its launchers.

    python3 tools/make-panel.py
Output goes to config/includes.chroot/etc/skel/.config/xfce4/.
"""
import os
import shutil

BASE = "config/includes.chroot/etc/skel/.config/xfce4"

# Label, command, icon. Short labels so the bar fits a 1024 px screen.
APPS = [
    ("Terminal", "xfce4-terminal", "utilities-terminal"),
    ("Notes", "nya-notes", "accessories-text-editor"),
    ("Calc", "galculator", "accessories-calculator"),
    ("Web", "firefox-esr", "firefox-esr"),
    ("Calendar", "nya-calendar", "x-office-calendar"),
    ("Docs", "abiword", "abiword"),
    ("Sheets", "gnumeric", "gnumeric"),
    ("Archive", "xarchiver", "xarchiver"),
    ("Player", "parole", "parole"),
    ("Packages", "nya-packages", "system-software-install"),
]


def main():
    shutil.rmtree(f"{BASE}/panel", ignore_errors=True)
    ids, plugins = [1], [
        '  <property name="plugin-1" type="string" value="applicationsmenu">',
        '   <property name="button-title" type="string" value="NYA"/>',
        '   <property name="show-button-title" type="bool" value="true"/>',
        '   <property name="show-button-icon" type="bool" value="false"/>',
        '  </property>',
    ]
    pid = 2

    def launcher(name, exe, icon):
        nonlocal pid
        folder = f"{BASE}/panel/launcher-{pid}"
        os.makedirs(folder)
        fname = f"nya-{name.lower()}.desktop"
        with open(f"{folder}/{fname}", "w") as fh:
            fh.write(f"[Desktop Entry]\nType=Application\nName={name}\nExec={exe}\nIcon={icon}\n")
        plugins.extend([
            f'  <property name="plugin-{pid}" type="string" value="launcher">',
            f'   <property name="items" type="array"><value type="string" value="{fname}"/></property>',
            '   <property name="show-label" type="bool" value="true"/>',
            '  </property>',
        ])
        ids.append(pid)
        pid += 1

    def plugin(kind, props=()):
        nonlocal pid
        plugins.append(f'  <property name="plugin-{pid}" type="string" value="{kind}">')
        plugins.extend(f"   {p}" for p in props)
        plugins.append("  </property>")
        ids.append(pid)
        pid += 1

    for app in APPS:
        launcher(*app)
    plugin("separator", ['<property name="expand" type="bool" value="true"/>',
                         '<property name="style" type="uint" value="0"/>'])
    plugin("systray", ['<property name="square-icons" type="bool" value="true"/>'])
    plugin("pulseaudio")
    plugin("clock", ['<property name="mode" type="uint" value="2"/>',
                     '<property name="digital-layout" type="uint" value="3"/>',
                     '<property name="digital-time-format" type="string" value="%a %b %d  %H:%M"/>'])
    launcher("Lock", "xflock4", "system-lock-screen")

    white = "".join('<value type="double" value="1"/>' for _ in range(4))
    xml = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<channel name="xfce4-panel" version="1.0">',
        ' <property name="configver" type="int" value="2"/>',
        ' <property name="panels" type="array">',
        '  <value type="int" value="1"/>',
        '  <property name="panel-1" type="empty">',
        '   <property name="position" type="string" value="p=6;x=0;y=0"/>',
        '   <property name="length" type="double" value="100"/>',
        '   <property name="position-locked" type="bool" value="true"/>',
        '   <property name="size" type="uint" value="30"/>',
        '   <property name="icon-size" type="uint" value="16"/>',
        '   <property name="background-style" type="uint" value="1"/>',
        f'   <property name="background-rgba" type="array">{white}</property>',
        '   <property name="plugin-ids" type="array">',
        *[f'    <value type="int" value="{i}"/>' for i in ids],
        '   </property>',
        '  </property>',
        ' </property>',
        ' <property name="plugins" type="empty">',
        *plugins,
        ' </property>',
        '</channel>',
    ]
    out = f"{BASE}/xfconf/xfce-perchannel-xml"
    os.makedirs(out, exist_ok=True)
    with open(f"{out}/xfce4-panel.xml", "w") as fh:
        fh.write("\n".join(xml) + "\n")


if __name__ == "__main__":
    main()
