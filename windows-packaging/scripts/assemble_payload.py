#!/usr/bin/env python3
"""Assemble the offline payload for the Windows installer."""
import os
import shutil
import subprocess
import sys
import zipfile

BUILD = "/home/z/my-project/build"
DL = os.path.join(BUILD, "dl")
REPO = "/home/z/my-project/hermes-agent"
PAYLOAD = os.path.join(BUILD, "payload")

EXCLUDE_TOP = {".git", ".github", "tests", "apps", "contributors", "evals", "website", ".venv"}


def sh(cmd):
    print("+", cmd)
    subprocess.run(cmd, shell=True, check=True)


def main():
    if os.path.exists(PAYLOAD):
        shutil.rmtree(PAYLOAD)
    os.makedirs(PAYLOAD)

    # 1) runtime/python (embeddable)
    pydir = os.path.join(PAYLOAD, "runtime", "python")
    os.makedirs(pydir)
    with zipfile.ZipFile(os.path.join(DL, "python-embed.zip")) as z:
        z.extractall(pydir)
        names = z.namelist()
    has_sqlite = any("sqlite3.dll" in n for n in names)
    print("sqlite3.dll in embed zip:", has_sqlite)
    with open(os.path.join(pydir, "python314._pth"), "w", newline="\n") as f:
        f.write("python314.zip\n.\nLib\\site-packages\n..\\..\\app\nimport site\n")

    # 2) runtime/uv
    with zipfile.ZipFile(os.path.join(DL, "uv-win.zip")) as z:
        z.extractall(os.path.join(PAYLOAD, "runtime", "uv"))

    # 3) runtime/mingit
    with zipfile.ZipFile(os.path.join(DL, "mingit.zip")) as z:
        z.extractall(os.path.join(PAYLOAD, "runtime", "mingit"))

    # 4) tools
    tdir = os.path.join(PAYLOAD, "tools")
    os.makedirs(tdir)
    shutil.copy2(os.path.join(DL, "vc_redist.x64.exe"), os.path.join(tdir, "vc_redist.x64.exe"))

    # 5) wheels + bootstrap
    shutil.copytree(os.path.join(BUILD, "wheels"), os.path.join(PAYLOAD, "wheels"))
    bdir = os.path.join(PAYLOAD, "bootstrap")
    os.makedirs(bdir)
    shutil.copy2(os.path.join(DL, "get-pip.py"), os.path.join(bdir, "get-pip.py"))

    # 6) app source tree
    appdst = os.path.join(PAYLOAD, "app")
    os.makedirs(appdst, exist_ok=True)
    for item in os.listdir(REPO):
        if item in EXCLUDE_TOP:
            continue
        s = os.path.join(REPO, item)
        d = os.path.join(appdst, item)
        if os.path.isdir(s):
            shutil.copytree(s, d, ignore=shutil.ignore_patterns("*.pyc", "__pycache__", "*.egg-info"))
        else:
            shutil.copy2(s, d)

    # 7) launcher
    ldir = os.path.join(PAYLOAD, "launcher")
    os.makedirs(ldir)
    with open(os.path.join(ldir, "run_hermes.py"), "w", newline="\n") as f:
        f.write(RUN_HERMES)
    with open(os.path.join(ldir, "run_gateway.pyw"), "w", newline="\n") as f:
        f.write(RUN_GATEWAY)
    with open(os.path.join(ldir, "run_setup_lmcfg.py"), "w", newline="\n") as f:
        f.write(RUN_LMCFG)

    print("payload assembled:", PAYLOAD)


RUN_HERMES = '''import os, sys
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GIT = os.path.join(BASE, "runtime", "mingit", "cmd")
os.environ["PATH"] = GIT + os.pathsep + os.environ.get("PATH", "")
sys.path.insert(0, os.path.join(BASE, "app"))
from hermes_cli.main import main
sys.exit(main() or 0)
'''

RUN_GATEWAY = '''import os, sys
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GIT = os.path.join(BASE, "runtime", "mingit", "cmd")
os.environ["PATH"] = GIT + os.pathsep + os.environ.get("PATH", "")
sys.path.insert(0, os.path.join(BASE, "app"))
sys.argv = ["hermes", "gateway"]
from hermes_cli.main import main
main()
'''

RUN_LMCFG = '''# Create a default Hermes config for LM Studio (if user has none).
# No model name is hardcoded; the user picks any model loaded in LM Studio.
import os, sys, glob
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(BASE, "app"))
home = os.path.join(os.path.expanduser("~"), ".hermes")
os.makedirs(home, exist_ok=True)
cfg = os.path.join(home, "cli-config.yaml")
if os.path.exists(cfg):
    print("existing config kept:", cfg)
else:
    with open(cfg, "w", encoding="utf-8") as f:
        f.write("""# Default provider: LM Studio local server (OpenAI-compatible).
# Start LM Studio, load any model, enable the local server (default port 1234).
# Then run `hermes model` to pick the model you loaded.
provider: "lmstudio"
""")
    print("default LM Studio config written:", cfg)
'''

if __name__ == "__main__":
    main()
