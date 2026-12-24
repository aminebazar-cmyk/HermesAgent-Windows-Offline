# TEST-RESULTS — honest test log (19-item plan)

Rule: no result may be fabricated. Anything not verified on a real clean Windows VM is
marked `UNTESTED` with the exact reason. Tests that CAN run on the Linux build host are
marked with their real outcome.

Build host of record: Linux x86-64 sandbox (Debian), Node 26.15.1, Python 3.12 (build host),
NSIS 3.11 cross-targeting Windows x86-unicode. Date of build: 2026-12-24.

## A. Tests executed on the build host

| # | Test | Result |
| --- | --- | --- |
| A1 | Upstream tag archive for `v1.0.8` downloads and extracts (commit `a6a70598…`) | PASS |
| A2 | Webapp renderer builds with upstream's own script (`build-webapp.mjs`) and pinned toolchain (Node 26.15.1 / pnpm 12.15.0) → `dist-webapp` with `index.html` + `renderer-manifest.json` | PASS |
| A3 | `uv export --frozen` of upstream `uv.lock` yields exact pins (86 win32-relevant requirements) | PASS |
| A4 | All 86 wheels + pip download as cp314/win_amd64 binary wheels | PASS (87 wheels) |
| A5 | Offline resolvability: `pip install --dry-run --no-index --find-links wheels -r reqs-win.txt` resolves the full set | PASS |
| A6 | Wheels preinstalled cross-platform into `runtime/python/Lib/site-packages` (194 top-level entries) | PASS |
| A7 | Python 3.14.11 embeddable + custom `python314._pth` staged (`import site` enabled, site-packages listed) | PASS |
| A8 | MinGit + uv + vc_redist staged into payload | PASS |
| A9 | Launcher scripts byte-compile (`py_compile` on run_hermes.py / run_webapp.pyw / run_setup_lmcfg.py) | PASS |
| A10 | NSIS installer compiles clean (x86-unicode, MUI2, Farsi + English) → `HermesAgent-Setup.exe` (~275 MB, zlib) | PASS |
| A11 | Uninstaller compiles with all 15 detection/removal slots, typed-confirmation page, second-scan report page | PASS (compile-level) |
| A12 | `SHA256SUMS.txt` generated for all release artifacts | PASS |

## B. Requires a real Windows machine — UNTESTED (must not be claimed)

| # | Test | Status |
| --- | --- | --- |
| B1 | Setup.exe runs on clean Windows 10/11 VM, wizard completes, files land in `C:\Program Files\HermesAgent` | UNTESTED (no Windows VM available in the build sandbox) |
| B2 | VC++ redistributable silent install during Setup | UNTESTED |
| B3 | Shortcuts launch GUI (`pythonw run_webapp.pyw` → gateway → browser opens at 127.0.0.1:9120) | UNTESTED |
| B4 | `hermes doctor` / CLI passes inside payload python | UNTESTED |
| B5 | LM Studio wizard against a live LM Studio server on 127.0.0.1:1234 | UNTESTED |
| B6 | GUI actually renders and chat works end-to-end on Windows | UNTESTED |
| B7 | Uninstaller: component detection page lists installed components; typed REMOVE gate blocks wrong input | UNTESTED |
| B8 | Uninstaller: aggressive removal of system Python / Node / Git / VC++ / LM Studio + weights on a VM where they exist | UNTESTED |
| B9 | Uninstaller: second verification scan + report file contents | UNTESTED |
| B10 | Uninstaller: explicit-backup checkbox copies `.hermes` to Desktop | UNTESTED |

## Known design-level risks (documented, not hidden)

1. `hermes webapp` upstream behavior on Windows when started via pythonw (no console) is
   expected to work (browser open + detached gateway), but is not yet verified on Windows (B3/B6).
2. `taskkill /IM python.exe` kills ALL python processes when the Python/system component is
   selected — this is intended under the user's explicit aggressive-removal authorization and
   is displayed on the component page; practical impact on other apps must be observed (B8).
3. The uninstaller writes PATH back as `REG_EXPAND_SZ` on both HKCU and HKLM Environment —
   standard practice, but untested live (B8).
4. Renderer freshness is bypassed via `HERMES_WEBAPP_DIST` (packaged-bundle path), which
   upstream marks as never-rebuilt; `hermes webapp --force-build` will deliberately refuse —
   this is upstream's designed behavior for packaged bundles, not a bug.
