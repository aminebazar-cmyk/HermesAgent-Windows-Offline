#!/usr/bin/env python3
"""Assemble the GUI (Hermes Desktop) offline install tree.

Shell  : official Hermes Desktop (bundled variant) extracted from the
         upstream MSIX bundle (v1.0.8 channel), minus its giant payload.
Payload: rebuilt per the payload-backend contract with our offline
         components (embeddable CPython 3.14.11 + exact-pinned cp314
         wheels from upstream uv.lock + MinGit), including the real
         distlib launchers minted with the official patched stub.
"""
import json
import os
import shutil
import sys
import urllib.parse
import zipfile
from pathlib import Path

sys.path.insert(0, "/home/z/my-project/hermes-agent")
from scripts.build.launchers import render_wrapper  # noqa: E402

DL = Path("/home/z/my-project/build/dl")
REPO = Path("/home/z/my-project/hermes-agent")
WHEELS = Path("/home/z/my-project/build/wheels")
BUILD = Path("/home/z/my-project/build")
OUT = BUILD / "gui-install"
PAYLOAD = OUT / "resources" / "agent-payload"
PYTHON_REL = "tools/python-3.14.11-offline-win32-x64"
GIT_REL = "tools/git-2.56.1+1-win32-x64"

INERT = {".git", ".github", "tests", "tests-js", "website", "evals", "nix",
         "docker", "apps", "ui-tui", "web", "scripts", "contributors"}
KEEP_TREES = {"scripts/whatsapp-bridge"}
MSIX_SKIP = {"AppxManifest.xml", "AppxBlockMap.xml", "[Content_Types].xml",
             "AppxMetadata", "AppxSignature.p7x"}


def extract_shell(z: zipfile.ZipFile) -> None:
    shell = OUT
    n = 0
    for name in z.namelist():
        if name.startswith("app/resources/agent-payload/"):
            continue
        top = name.split("/")[0]
        if top in MSIX_SKIP or name.endswith(".pri"):
            continue
        if not name.startswith("app/") or name == "app/":
            continue
        rel = urllib.parse.unquote(name[len("app/"):])
        if rel.endswith("/"):
            (shell / rel).mkdir(parents=True, exist_ok=True)
            continue
        target = shell / rel
        if target.exists():
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        with z.open(name) as src, open(target, "wb") as dst:
            shutil.copyfileobj(src, dst, 8 * 1024 * 1024)
        n += 1
    print("shell files extracted:", n)


def extract_official_stamps(z: zipfile.ZipFile) -> tuple[dict, dict]:
    outer = json.loads(z.read("app/resources/install-stamp.json"))
    inner_name = "app/resources/agent-payload/hermes-agent/install-stamp.json"
    inner = json.loads(z.read(inner_name))
    return outer, inner


def snapshot_repo(dst: Path) -> None:
    dst.mkdir(parents=True, exist_ok=True)
    count = 0
    for item in REPO.iterdir():
        if item.name in INERT or item.name == "build":
            continue
        target = dst / item.name
        if item.is_dir():
            shutil.copytree(item, target,
                            ignore=shutil.ignore_patterns("__pycache__", "*.pyc", "*.egg-info"))
        else:
            shutil.copy2(item, target)
        count += 1
    # runtime tree hidden by an inert parent: scripts/whatsapp-bridge
    wb_src = REPO / "scripts/whatsapp-bridge"
    if wb_src.is_dir():
        shutil.copytree(wb_src, dst / "scripts/whatsapp-bridge",
                        ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
    print("repo snapshot items:", count)


def install_python(dst: Path) -> None:
    with zipfile.ZipFile(DL / "python-embed.zip") as z:
        z.extractall(dst)
    # remove ._pth so PYTHONPATH from the desktop env and normal sys.path
    # rules work for direct spawns too; launchers add repo/site themselves.
    (dst / "python314._pth").unlink(missing_ok=True)
    print("python installed at", dst)


def install_wheels(site: Path) -> None:
    site.mkdir(parents=True, exist_ok=True)
    n = 0
    for whl in sorted(WHEELS.glob("*.whl")):
        with zipfile.ZipFile(whl) as z:
            z.extractall(site)
        n += 1
    # minimal dist-info so importlib.metadata.version('hermes-agent') works
    di = site / "hermes_agent-1.0.8.dist-info"
    di.mkdir(parents=True, exist_ok=True)
    (di / "METADATA").write_text(
        "Metadata-Version: 2.1\nName: hermes-agent\nVersion: 1.0.8\n"
        "Summary: The self-improving AI agent (offline Windows payload)\n",
        encoding="utf-8")
    (di / "INSTALLER").write_text("hermes-offline-packager\n", encoding="utf-8")
    print("wheels unzipped:", n)


def mint_launcher(bin_dir: Path, stub: bytes, name: str, module: str, func: str,
                  repo_rel: str, site_rel: str) -> None:
    import io
    from zipfile import ZipFile, ZipInfo
    wrapper = render_wrapper(f"{module}:{func}", repo_rel, site_rel)
    shebang = f"#!<launcher_dir>\\..\\{PYTHON_REL.replace('/', '\\')}\\python.exe\n".encode()
    buf = io.BytesIO()
    with ZipFile(buf, "w") as zf:
        zf.writestr(ZipInfo("__main__.py"), wrapper)
    data = stub + shebang + buf.getvalue()
    bin_dir.mkdir(parents=True, exist_ok=True)
    (bin_dir / f"{name}.exe").write_bytes(data)
    print("minted", name + ".exe", len(data), "bytes")


def main() -> None:
    if OUT.exists():
        shutil.rmtree(OUT)
    OUT.mkdir(parents=True)

    with zipfile.ZipFile(DL / "Hermes-x64.msix") as z:
        extract_shell(z)
        outer, inner = extract_official_stamps(z)

    # adjust the outer stamp's runtime contract to OUR payload layout
    outer["runtime"]["storePython"] = f"{PYTHON_REL}/python.exe"
    (OUT / "resources" / "install-stamp.json").write_text(
        json.dumps(outer, indent=2) + "\n", encoding="utf-8")

    snapshot_repo(PAYLOAD / "hermes-agent")
    (PAYLOAD / "hermes-agent" / "install-stamp.json").write_text(
        json.dumps(inner, indent=2) + "\n", encoding="utf-8")

    install_python(PAYLOAD / PYTHON_REL)
    with zipfile.ZipFile(DL / "mingit.zip") as z:
        z.extractall(PAYLOAD / GIT_REL)
    install_wheels(PAYLOAD / "venv" / "Lib" / "site-packages")

    stub_data = (DL / "official-hermes.exe").read_bytes()
    stub = stub_data[: stub_data.find(b"#!<launcher_dir>")]
    print("stub bytes:", len(stub))
    shutil.copy2(DL / "vc_redist.x64.exe", PAYLOAD / "tools" / "vc_redist.x64.exe")
    mint_launcher(PAYLOAD / "bin", stub, "hermes", "hermes_cli.main", "main",
                  "hermes-agent", "venv/Lib/site-packages")
    mint_launcher(PAYLOAD / "bin", stub, "hermes-agent", "agent.legacy_cli", "main",
                  "hermes-agent", "venv/Lib/site-packages")
    mint_launcher(PAYLOAD / "bin", stub, "hermes-acp", "acp_adapter.entry", "main",
                  "hermes-agent", "venv/Lib/site-packages")

    print("install tree ready:", OUT)


if __name__ == "__main__":
    main()
