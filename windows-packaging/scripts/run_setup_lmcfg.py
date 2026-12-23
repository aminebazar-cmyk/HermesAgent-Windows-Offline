# Create a default Hermes config for LM Studio (if user has none).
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
