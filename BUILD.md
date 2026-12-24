# BUILD.md — rebuild everything from scratch

All steps run on a Linux x86-64 build host with network access. The end product requires
no network. Toolchain: git, Python 3.12+ (build host), Node 26.15.1 (linux-x64), pnpm 12.15.0,
NSIS 3.11+ (Debian packages `nsis` + `nsis-common`).

```bash
# 0. workspace
mkdir -p work build scripts && cd work

# 1. upstream source (official tag archive)
wget https://codeload.github.com/NousResearch/hermes-agent/tar.gz/refs/tags/v1.0.8 -O hermes-agent-1.0.8.tar.gz
sha256sum hermes-agent-1.0.8.tar.gz | tee SHA256SUMS-source.txt
tar xzf hermes-agent-1.0.8.tar.gz && mv hermes-agent-1.0.8 hermes-agent

# 2. pinned build toolchain (versions read from upstream pm/lock.json)
wget https://nodejs.org/dist/v26.15.1/node-v26.15.1-linux-x64.tar.xz && tar xf node-v26.15.1-linux-x64.tar.xz
export PATH="$PWD/node-v26.15.1-linux-x64/bin:$PATH"
npm install -g pnpm@12.15.0

# 3. build the GUI renderer with upstream's own script (outputs apps/desktop/dist-webapp)
cd hermes-agent && node apps/desktop/scripts/build-webapp.mjs && cd ..

# 4. python embeddable + wheels
wget https://www.python.org/ftp/python/3.14.11/python-3.14.11-embed-amd64.zip -O py314-embed.zip
uv export --frozen --no-dev --no-hashes --no-emit-project \
          --project hermes-agent --format requirements-txt -o reqs-all.txt
python3 ../scripts/filter_reqs.py reqs-all.txt reqs-win.txt      # strips markers for win32/CP314
pip download -r reqs-win.txt --platform win_amd64 --python-version 3.14 \
             --abi cp314 --only-binary=:all: -d wheels-win
pip download pip --no-deps --only-binary=:all: -d wheels-win
pip install --dry-run --no-index --find-links wheels-win -r reqs-win.txt   # validate offline

# 5. git / uv / vc_redist
wget https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.1/MinGit-2.56.1-64-bit.zip -O mingingt.zip
wget https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-pc-windows-msvc.zip -O uv-win.zip
wget https://aka.ms/vs/17/release/vc_redist.x64.exe -O vc_redist.x64.exe

# 6. assemble payload (copies repo minus dev dirs, renderer, runtime, launchers, docs)
python3 ../scripts/assemble_payload.py

# 7. NSIS installer (Farsi+English; aggressive Complete-Cleanup uninstaller)
cd ../windows-packaging/installer
makensis -NOCD HermesAgent-Setup.nsi            # → ../../build/HermesAgent-Setup.exe

# 8. archives + checksums
cd ../.. && zip -r build/HermesAgent-Offline-Full.zip payload \
  -x "payload/repo/.git/*" && zip -r build/HermesAgent-Source.zip hermes-agent windows-packaging \
  -x "hermes-agent/.build/*" "hermes-agent/node_modules/*"
cd build && sha256sum HermesAgent-Setup.exe HermesAgent-Offline-Full.zip \
  HermesAgent-Source.zip > SHA256SUMS.txt
```

Notes:

- `filter_reqs.py` evaluates every requirement's environment markers against
  win32/CPython3.14/AMD64 and rewrites them without markers, so `pip download` on Linux
  accepts them.
- The NSIS compile needs env vars pointing at the extracted Debian NSIS tree when not
  installed system-wide: `NSISDIR`, `NSISCONFDIR`, `APPDIR`.
- The uninstaller include files (`uninstall.nsh`, `uninstall-pages.nsh`,
  `uninstall-strings.nsh`) must sit next to `HermesAgent-Setup.nsi`.
