#!/usr/bin/env python3
"""Filter uv.lock-exported requirements for Windows AMD64 / CPython 3.14.

Reads reqs-all.txt (uv export output, may contain '# via' comment lines),
evaluates every requirement's environment markers against a win32/CP314/AMD64
environment, and writes the surviving exact-pinned requirements to reqs-win.txt.
"""
import sys
from packaging.markers import Marker
from packaging.requirements import Requirement

ENV = {
    "os_name": "nt",
    "sys_platform": "win32",
    "platform_release": "11",
    "platform_system": "Windows",
    "platform_version": "11",
    "python_version": "3.14",
    "python_full_version": "3.14.11",
    "platform_machine": "AMD64",
    "implementation_name": "cpython",
    "implementation_version": "3.14.11",
    "python_implementation": "CPython",
    "platform_python_implementation": "CPython",
    "sys.implementation.name": "cpython",
    "extra": "",
}

src, dst = sys.argv[1], sys.argv[2]
kept, dropped = [], []
with open(src, encoding="utf-8") as f:
    for raw in f:
        line = raw.split("#")[0].strip()
        if not line:
            continue
        req = Requirement(line)
        if req.marker is None or Marker(str(req.marker)).evaluate(ENV):
            pin = f"{req.name}=={list(req.specifier)[0].version}"
            kept.append(pin)
        else:
            dropped.append((req.name, str(req.marker)))

with open(dst, "w", encoding="utf-8") as f:
    f.write("\n".join(kept) + "\n")

print(f"kept {len(kept)} requirements; dropped {len(dropped)}:")
for name, m in dropped:
    print(f"  - {name}  [{m}]")
