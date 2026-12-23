#!/usr/bin/env bash
# Re-download all Windows runtime components (idempotent).
set -e
mkdir -p /home/z/my-project/build/dl
cd /home/z/my-project/build/dl
[ -f python-embed.zip ]  || curl -sSL -o python-embed.zip  'https://www.python.org/ftp/python/3.14.11/python-3.14.11-embed-amd64.zip'
[ -f uv-win.zip ]        || curl -sSL -o uv-win.zip        'https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-pc-windows-msvc.zip'
[ -f vc_redist.x64.exe ] || curl -sSL -o vc_redist.x64.exe 'https://aka.ms/vs/17/release/vc_redist.x64.exe'
[ -f get-pip.py ]        || curl -sSL -o get-pip.py        'https://bootstrap.pypa.io/get-pip.py'
[ -f mingit.zip ]        || curl -sSL -o mingit.zip        'https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/MinGit-2.56.1.2-64-bit.zip'
for f in python-embed.zip uv-win.zip mingit.zip; do unzip -tqq "$f" >/dev/null && echo "$f OK"; done
file -b vc_redist.x64.exe
ls -la
