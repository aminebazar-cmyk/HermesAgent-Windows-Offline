#!/usr/bin/env python3
"""Assemble the offline Windows payload for Hermes Agent v1.0.8 (GUI/webapp edition).

Builds payload/ with:
  repo/               filtered upstream source tree (no .git, no dev-only dirs)
  webapp/renderer/    prebuilt browser-hosted Desktop renderer (dist-webapp)
  runtime/python/     CPython 3.14.11 embeddable + Lib/site-packages preinstalled
  runtime/git/        MinGit portable
  runtime/uv/         uv.exe
  runtime/vc_redist.x64.exe
  runtime/wheels/     all wheels (offline repair bundle)
  run_hermes.py, run_webapp.pyw, run_setup_lmcfg.py   launchers
"""
import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

WORK = Path("/home/z/my-project/work")
SRC = WORK / "hermes-agent"
PAYLOAD = WORK / "payload"
RUNTIME = PAYLOAD / "runtime"

EXCLUDE_TOP = {
    ".git", ".github", ".build", "tests", "tests-js", "evals", "website",
    "contributors", "docker", "nix", "apps",
}
EXCLUDE_FILES = {
    ".coderabbit.yaml", ".hadolint.yaml", ".mailmap", ".nvmrc", ".oxfmtrc.json",
    ".envrc", "Dockerfile", "docker-compose.yml", "docker-compose.windows.yml",
    "flake.lock", "flake.nix", "justfile", "lefthook.yml",
}
KEEP_TOP_LEVEL = {"run_hermes.py", "run_webapp.pyw", "run_setup_lmcfg.py"}


def copy_repo():
    dst = PAYLOAD / "repo"
    if dst.exists():
        shutil.rmtree(dst)
    dst.mkdir(parents=True)
    n_files = 0
    for root, dirs, files in os.walk(SRC):
        rel = Path(root).relative_to(SRC)
        top = rel.parts[0] if rel.parts else ""
        # prune excluded top-level dirs
        if top in EXCLUDE_TOP:
            dirs[:] = []
            continue
        # prune noise anywhere
        dirs[:] = [d for d in dirs if d not in (".build", "__pycache__", "node_modules", ".pytest_cache")]
        out_dir = dst / rel
        out_dir.mkdir(parents=True, exist_ok=True)
        for f in files:
            if top == "" and (f in EXCLUDE_FILES or f in KEEP_TOP_LEVEL):
                continue
            shutil.copy2(Path(root) / f, out_dir / f)
            n_files += 1
    # upstream LICENSE must stay at repo root
    print(f"repo: {n_files} files copied")


def copy_renderer():
    src = SRC / "apps" / "desktop" / "dist-webapp"
    dst = PAYLOAD / "webapp" / "renderer"
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst)
    assert (dst / "index.html").is_file()
    print(f"renderer: {(dst / 'index.html').stat().st_size} bytes index.html")


def make_python():
    dst = RUNTIME / "python"
    if dst.exists():
        shutil.rmtree(dst)
    dst.mkdir(parents=True)
    with zipfile.ZipFile(WORK / "py314-embed.zip") as z:
        z.extractall(dst)
    pth = dst / "python314._pth"
    pth.write_text(
        "# Embedded Python for Hermes Agent (offline payload)\n"
        "python314.zip\n"
        ".\n"
        "Lib\n"
        "Lib\\site-packages\n"
        "import site\n",
        encoding="utf-8",
    )
    site = dst / "Lib" / "site-packages"
    site.mkdir(parents=True)
    # pip itself (pure-python wheel) extracted straight into site-packages
    pip_whl = next((WORK / "wheels-win").glob("pip-*.whl"))
    with zipfile.ZipFile(pip_whl) as z:
        z.extractall(site)
    # all dependency wheels cross-installed for win_amd64/cp314
    subprocess.run(
        [sys.executable, "-m", "pip", "install", "--no-index", "--find-links",
         str(WORK / "wheels-win"), "--no-deps", "--only-binary=:all:",
         "--platform", "win_amd64", "--python-version", "3.14", "--abi", "cp314",
         "--implementation", "cp", "--no-compile",
         "--target", str(site), "-r", str(WORK / "reqs-win.txt")],
        check=True,
    )
    print(f"python: embeddable at {dst}; site-packages {sum(1 for _ in site.glob('*'))} entries")


def make_git_uv():
    git_dst = RUNTIME / "git"
    if git_dst.exists():
        shutil.rmtree(git_dst)
    git_dst.mkdir(parents=True)
    with zipfile.ZipFile(WORK / "mingingt.zip") as z:
        z.extractall(git_dst)
    uv_dst = RUNTIME / "uv"
    if uv_dst.exists():
        shutil.rmtree(uv_dst)
    uv_dst.mkdir(parents=True)
    with zipfile.ZipFile(WORK / "uv-win.zip") as z:
        for n in z.namelist():
            if n.endswith(".exe"):
                with z.open(n) as fsrc, open(uv_dst / Path(n).name, "wb") as fdst:
                    shutil.copyfileobj(fsrc, fdst)
    shutil.copy2(WORK / "vc_redist.x64.exe", RUNTIME / "vc_redist.x64.exe")
    # offline wheel bundle for repair
    w_dst = RUNTIME / "wheels"
    if w_dst.exists():
        shutil.rmtree(w_dst)
    shutil.copytree(WORK / "wheels-win", w_dst)
    print(f"git: {git_dst}; uv: {uv_dst}; wheels: {len(list(w_dst.glob('*.whl')))}")


def write_launchers():
    (PAYLOAD / "run_hermes.py").write_text(RUN_HERMES, encoding="utf-8")
    (PAYLOAD / "run_webapp.pyw").write_text(RUN_WEBAPP, encoding="utf-8")
    (PAYLOAD / "run_setup_lmcfg.py").write_text(RUN_LMCFG, encoding="utf-8")
    (PAYLOAD / "VERSION.txt").write_text(
        "Hermes Agent v1.0.8 (upstream commit a6a705983d77be85fa50121eb5f7768f4f6c321d)\n"
        "Windows offline payload - GUI (webapp) edition\n"
        "Python 3.14.11 embeddable, MinGit, uv, VC++ 2015-2022 redistributable\n",
        encoding="utf-8",
    )


RUN_HERMES = '''#!/usr/bin/env python3
"""Hermes Agent launcher for the offline Windows payload.

Runs upstream Hermes unchanged from the bundled source tree against the
bundled embedded Python. Adds the bundled runtime (git, uv) to PATH and
points HERMES_WEBAPP_DIST at the prebuilt renderer so the browser-hosted
Desktop (GUI) is served without any build step or download.
"""
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE / "repo"
RUNTIME = HERE / "runtime"

def _setup_env():
    python_dir = str(RUNTIME / "python")
    git_cmd = str(RUNTIME / "git" / "cmd")
    uv_dir = str(RUNTIME / "uv")
    path = os.environ.get("PATH", "")
    for p in (python_dir, git_cmd, uv_dir):
        if p not in path:
            path = p + os.pathsep + path
    os.environ["PATH"] = path
    os.environ["HERMES_WEBAPP_DIST"] = str(HERE / "webapp" / "renderer")
    # The payload is complete and offline: never try to install anything at runtime.
    os.environ.setdefault("HERMES_DISABLE_LAZY_INSTALLS", "1")
    os.environ.setdefault("PYTHONIOENCODING", "utf-8")
    os.environ.setdefault("PYTHONUTF8", "1")

if __name__ == "__main__":
    _setup_env()
    sys.path.insert(0, str(REPO))
    try:
        import hermes_bootstrap  # noqa: F401  (UTF-8 stdio + environment activation, upstream)
    except ModuleNotFoundError as exc:
        if exc.name != "hermes_bootstrap" and not exc.name.startswith("hermes_bootstrap."):
            raise
    from hermes_cli.main import main
    sys.exit(main())
'''

RUN_WEBAPP = '''# -*- coding: utf-8 -*-
r"""Hermes Agent GUI launcher (browser-hosted Desktop).

pythonw entry point: no console window. Starts `hermes webapp`, which turns
on the Webapp, starts the gateway serving the prebuilt renderer and opens
the user's browser with a one-use sign-in link. Output goes to
%USERPROFILE%\\.hermes\\webapp-launch.log for diagnosis.
"""
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CREATE_NO_WINDOW = 0x08000000

def main():
    home = Path(os.environ.get("USERPROFILE", str(Path.home())))
    log_dir = home / ".hermes"
    try:
        log_dir.mkdir(parents=True, exist_ok=True)
        log = open(log_dir / "webapp-launch.log", "ab", buffering=0)
        log.write(b"\\r\\n=== Hermes webapp launch ===\\r\\n")
    except OSError:
        log = None
    python = HERE / "runtime" / "python" / "python.exe"
    cmd = [str(python), str(HERE / "run_hermes.py"), "webapp"]
    try:
        subprocess.run(
            cmd,
            cwd=str(HERE),
            stdout=log if log else subprocess.DEVNULL,
            stderr=subprocess.STDOUT,
            creationflags=CREATE_NO_WINDOW,
            timeout=600,
        )
        if log:
            log.write(b"=== launch finished ===\\r\\n")
    except subprocess.TimeoutExpired:
        if log:
            log.write(b"=== launch timed out after 600s (gateway may still be starting) ===\\r\\n")
    except Exception as exc:  # never crash the silent launcher
        if log:
            log.write(f"=== launcher error: {exc} ===\\r\\n".encode())

if __name__ == "__main__":
    main()
'''

RUN_LMCFG = '''#!/usr/bin/env python3
r"""LM Studio configuration wizard for the offline Windows payload.

Detects the local LM Studio server (default http://127.0.0.1:1234/v1),
lists the models it has loaded/available, and writes the chosen model into
%USERPROFILE%\\.hermes\\cli-config.yaml with provider: lmstudio.
No network access beyond the local LM Studio endpoint.
"""
import json
import os
import shutil
import sys
import urllib.error
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
DEFAULT_BASE = "http://127.0.0.1:1234/v1"

def _setup_env():
    python_dir = str(HERE / "runtime" / "python")
    path = os.environ.get("PATH", "")
    if python_dir not in path:
        os.environ["PATH"] = python_dir + os.pathsep + path

def list_models(base):
    req = urllib.request.Request(base.rstrip("/") + "/models", headers={"Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=5) as r:
        data = json.loads(r.read().decode("utf-8"))
    return [m.get("id", "") for m in data.get("data", [])]

def main():
    _setup_env()
    print("Hermes Agent - LM Studio configuration")
    print("-" * 50)
    base = input(f"LM Studio base URL [{DEFAULT_BASE}]: ").strip() or DEFAULT_BASE
    try:
        models = list_models(base)
    except (urllib.error.URLError, OSError, json.JSONDecodeError) as exc:
        print(f"Could not reach LM Studio at {base}: {exc}")
        print("Start LM Studio, load a model, enable the local server, then retry.")
        return 1
    if not models:
        print("LM Studio answered but exposes no models. Load a model first.")
        return 1
    print("Available models:")
    for i, m in enumerate(models, 1):
        print(f"  {i}. {m}")
    choice = input("Model number [1]: ").strip() or "1"
    try:
        model = models[int(choice) - 1]
    except (ValueError, IndexError):
        print("Invalid choice.")
        return 1
    home = Path(os.environ.get("USERPROFILE", str(Path.home()))) / ".hermes"
    home.mkdir(parents=True, exist_ok=True)
    cfg = home / "cli-config.yaml"
    text = (
        "# Written by Hermes Agent LM Studio configuration wizard\\n"
        "model:\\n"
        "  provider: \\"lmstudio\\"\\n"
        "  base_url: \\"%s\\"\\n"
        "  default: \\"%s\\"\\n" % (base, model)
    )
    if cfg.exists():
        backup = cfg.with_suffix(".yaml.bak")
        shutil.copy2(cfg, backup)
        print(f"Existing config backed up to {backup}")
    cfg.write_text(text, encoding="utf-8")
    print(f"Saved {cfg}")
    print(f"provider: lmstudio  base_url: {base}  model: {model}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
'''

if __name__ == "__main__":
    PAYLOAD.mkdir(parents=True, exist_ok=True)
    copy_repo()
    copy_renderer()
    make_python()
    make_git_uv()
    write_launchers()
    print("payload assembled")
