import os, sys
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GIT = os.path.join(BASE, "runtime", "mingit", "cmd")
os.environ["PATH"] = GIT + os.pathsep + os.environ.get("PATH", "")
sys.path.insert(0, os.path.join(BASE, "app"))
sys.argv = ["hermes", "gateway"]
from hermes_cli.main import main
main()
