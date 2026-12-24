# MODIFICATIONS — packaging-only additions

The upstream Hermes Agent source tree is shipped **byte-for-byte unchanged** (except for
the wholesale exclusion of dev-only directories listed below, which are simply not shipped).
Everything else in the payload is an ADDITION around the tree, never a change inside it.

## Not shipped (dev-only directories, excluded from payload/repo)

`.git`, `.github`, `.build`, `tests`, `tests-js`, `evals`, `website`, `contributors`,
`docker`, `nix`, `apps` (the browser renderer ships prebuilt instead), plus dev-only root
files (Dockerfile, flake.nix, justfile, lefthook.yml, .nvmrc, and similar).

## Added files (all outside the upstream tree)

| File | Role |
| --- | --- |
| `run_hermes.py` | Launcher: adds `repo` to `sys.path`, sets `HERMES_WEBAPP_DIST`, `HERMES_DISABLE_LAZY_INSTALLS=1`, PATH for bundled runtime, then imports upstream `hermes_bootstrap` + `hermes_cli.main:main` (the same entry point upstream's root `hermes` script uses) |
| `run_webapp.pyw` | GUI launcher (pythonw, no console): runs `run_hermes.py webapp` — upstream's `hermes webapp` command — output logged to `%USERPROFILE%\.hermes\webapp-launch.log` |
| `run_setup_lmcfg.py` | Optional LM Studio configuration wizard; writes `provider: lmstudio`, `base_url`, `model` into `%USERPROFILE%\.hermes\cli-config.yaml` (backup created if the file exists) |
| `VERSION.txt` | Version/provenance stamp |
| `hermes.ico` | Icon derived from upstream's own `apps/desktop/dist-webapp/hermes.png` |
| `webapp/renderer/` | Prebuilt upstream renderer (see PROVENANCE) |
| `runtime/…` | Python embeddable + wheels + MinGit + uv + vc_redist |
| `docs/…` | Persian documentation (README/INSTALL/LM-STUDIO/UNINSTALL) |
| `windows-packaging/…` | NSIS installer + build scripts (this directory) |

## Environment variables set at runtime (by the launchers only)

- `HERMES_WEBAPP_DIST` — upstream's official packaged-bundle path (Nix-packager mechanism).
- `HERMES_DISABLE_LAZY_INSTALLS=1` — prevents any runtime install attempt; the payload is complete and offline by contract.
- `PYTHONUTF8=1`, `PYTHONIOENCODING=utf-8` — consistent UTF-8 behavior.

## NSIS installer (new file, MIT, by this packaging project)

- `installer/HermesAgent-Setup.nsi`, `installer/uninstall.nsh`,
  `installer/uninstall-strings.nsh`, `installer/uninstall-pages.nsh`
- Farsi (default) + English UI, Unicode build, MUI2.
- The aggressive Complete-Cleanup uninstaller is implemented entirely in NSIS
  (registry enumeration, PATH rewriting, native `taskkill`/`sc.exe`/`schtasks` system
  tools invoked directly — no BAT/CMD/PowerShell scripts anywhere in install or uninstall).

## Not modified anywhere in the upstream tree

No upstream Python/JS/config file is edited, patched, or overridden. The product runs the
upstream CLI entry points through their own bootstrap (`hermes_bootstrap`), so all upstream
behavior — including `hermes webapp`, gateway serving, and LM Studio support — is upstream's.
