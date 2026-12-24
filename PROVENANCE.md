# PROVENANCE — origin of every artifact

Package: Hermes Agent — Windows Offline (GUI / webapp edition), version `1.0.8-win.2`.
Policy: **zero code changes** to upstream. Packaging additions only. No secrets, tokens, or credentials are embedded in any artifact.

## Upstream source

- Repository: https://github.com/NousResearch/hermes-agent
- Tag: `v1.0.8`
- Commit: `a6a705983d77be85fa50121eb5f7768f4f6c321d`
- License: MIT
- Downloaded as the official GitHub tag archive:
  `https://codeload.github.com/NousResearch/hermes-agent/tar.gz/refs/tags/v1.0.8`
- SHA-256 of that archive is recorded in `SHA256SUMS-source.txt` produced at build time.

## GUI renderer (the webapp)

- Built from the upstream tree itself with upstream's own build script:
  `apps/desktop/scripts/build-webapp.mjs` → output `apps/desktop/dist-webapp` (34 MB).
- Toolchain versions are the upstream-pinned ones read from `pm/lock.json`:
  Node.js `v26.15.1` (linux-x64 build used only on the build host) and pnpm `12.15.0`.
- The renderer is shipped prebuilt and served by upstream's packaged-bundle mechanism
  (`HERMES_WEBAPP_DIST`), which upstream documents as the packager/Nix path:
  "a packaged bundle … the packager builds it, so Hermes serves it as it is and never builds or marks it."
- Runtime therefore needs **no Node.js, no pnpm, and no network**.

## Python runtime and dependency wheels

- Interpreter: CPython `3.14.11` embeddable, amd64 — official python.org archive
  `https://www.python.org/ftp/python/3.14.11/python-3.14.11-embed-amd64.zip`.
- Dependencies: exact versions exported from upstream's own `uv.lock`
  (`uv export --frozen --no-dev --no-hashes --no-emit-project`), filtered for
  `sys_platform == win32` / `CPython 3.14` / `AMD64`, then downloaded as official wheels
  with `pip download --platform win_amd64 --python-version 3.14 --abi cp314 --only-binary=:all:`
  → 87 wheels (86 dependencies + pip). Offline installability verified with
  `pip install --dry-run --no-index --find-links wheels -r reqs-win.txt`.
- Wheels are preinstalled into `runtime/python/Lib/site-packages` at build time
  (cross-`--target` install with the same platform flags), so the installer does not run pip.

## Other bundled components

| Component | Source | Purpose |
| --- | --- | --- |
| MinGit `2.56.1` 64-bit | github.com/git-for-windows release `v2.56.1.windows.1` | git for the agent's VCS tools |
| `uv-x86_64-pc-windows-msvc.zip` (latest) | github.com/astral-sh/uv releases | runtime package manager used by upstream tooling |
| `vc_redist.x64.exe` (17.x) | https://aka.ms/vs/17/release/vc_redist.x64.exe | VC++ 2015–2022 redistributable, installed silently at Setup time |
| NSIS `3.11` (Debian `nsis` + `nsis-common` packages) | Debian archive | builds the installer on the Linux build host |

## Integrity

Every published artifact is hashed in `SHA256SUMS.txt` (release assets) and the build
records `SHA256SUMS-source.txt` for the upstream tag archive. Nothing in the payload
phones home during install: the install script only copies files and runs
`vc_redist.x64.exe /install /quiet /norestart`.
