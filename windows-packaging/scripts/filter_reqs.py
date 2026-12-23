#!/usr/bin/env python3
"""Filter uv-export requirements to a target environment (Windows / py3.14).

pip download does not re-evaluate environment markers against --platform,
so we pre-evaluate them ourselves with packaging.Markers.
"""
import re
import sys

from pip._vendor.packaging.markers import Marker

TARGET = {
    "python_full_version": "3.14.11",
    "python_version": "3.14",
    "sys_platform": "win32",
    "platform_system": "Windows",
    "platform_machine": "AMD64",
    "os_name": "nt",
    "implementation_name": "cpython",
    "platform_python_implementation": "CPython",
    "implementation_version": "3.14.11",
    "platform_release": "10",
    "platform_version": "10.0.19045",
    "extra": "",
}

src, dst = sys.argv[1], sys.argv[2]
out, kept, dropped = [], 0, 0
for line in open(src, encoding="utf-8"):
    stripped = line.strip()
    if not stripped or stripped.startswith("#"):
        out.append(line)
        continue
    # requirement lines look like: name==ver ; markers  (possibly wrapped)
    m = re.match(r"^([A-Za-z0-9_.\[\]-]+(?:\s*[<>=!~]=?[^\s;]+)*)\s*(?:;\s*(.*))?$", stripped)
    if not m:
        out.append(line)
        continue
    req, marker_str = m.group(1), m.group(2)
    if marker_str:
        if not Marker(marker_str).evaluate(TARGET):
            dropped += 1
            continue
        req = f"{req}"
    kept += 1
    out.append(req + "\n")

with open(dst, "w", encoding="utf-8") as f:
    f.writelines(out)
print(f"kept={kept} dropped={dropped}")
