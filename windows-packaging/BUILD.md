<div dir="rtl">

# BUILD — بازتولیدپذیری ساخت

## نسخه‌های ثابت‌شدهٔ اجزا

| جزء | نسخه | منبع |
|---|---|---|
| hermes-agent | تگ `v1.0.8` = کامیت `a6a705983d77be85fa50121eb5f7768f4f6c321d` | NousResearch/hermes-agent |
| Python runtime | CPython `3.14.11` embeddable amd64 | python.org/ftp/python/3.14.11/python-3.14.11-embed-amd64.zip |
| uv | `uv-x86_64-pc-windows-msvc.zip` (آخرین release پایدار در تاریخ build) | astral-sh/uv releases |
| Git | `MinGit-2.56.1.2-64-bit.zip` | git-for-windows/git releases (تگ v2.56.1.windows.2) |
| VC++ Redist | `vc_redist.x64.exe` (کانال VS 17) | aka.ms/vs/17/release/vc_redist.x64.exe |
| وابستگی‌های Python | exact-pinned از `uv.lock` upstream (86 پکیج + pip) | export از uv.lock خود upstream |
| NSIS | `3.13` (Debian package) | deb.debian.org |

## دستور ساخت (گام‌به‌گام)

```bash
# 1) کلون مخزن و خروجی requirements از uv.lock (بدون dev، بدون پروژهٔ اصلی)
uv export --frozen --no-dev --no-hashes --no-emit-project -o req-core.txt

# 2) فیلتر مارکرها برای محیط هدف (win32 / CPython 3.14)
python3 scripts/filter_reqs.py req-core.txt req-win.txt

# 3) دانلود wheels ویندوزی (win_amd64 / cp314) + pip
python3 -m pip download -r req-win.txt --platform win_amd64 --python-version 3.14 \
  --implementation cp --abi cp314 --only-binary=:all: -d wheels/
python3 -m pip download pip --platform win_amd64 --python-version 3.14 \
  --implementation cp --abi cp314 --only-binary=:all: -d wheels/

# 4) مونتاژ payload (python embeddable + uv + MinGit + wheels + سورس app + لانچرها)
python3 scripts/assemble_payload.py

# 5) کامپایل نصاب گرافیکی با NSIS
makensis -INPUTCHARSET UTF8 HermesAgent-Setup.nsi   # -> HermesAgent-Setup.exe

# 6) بستهٔ آفلاین و سورس
zip -r HermesAgent-Offline-Full.zip payload/
git archive --format=zip -o HermesAgent-Source.zip HEAD

# 7) checksums
sha256sum HermesAgent-Setup.exe HermesAgent-Offline-Full.zip HermesAgent-Source.zip > SHA256SUMS.txt
```

## خروجی‌های واقعی این build (2026-12-24)

| فایل | حجم |
|---|---|
| `HermesAgent-Setup.exe` | ~172 MB |
| `HermesAgent-Offline-Full.zip` | در حال ساخت |
| `HermesAgent-Source.zip` | در حال ساخت |

مقادیر دقیق و SHA-256 در `SHA256SUMS.txt` داخل Release ثبت می‌شود.

## نکتهٔ معماری

`setup.py` upstream عمداً اجازهٔ build شدن wheel برای hermes-agent را نمی‌دهد؛ upstream خودِ پروژه را از درخت سورس اجرا می‌کند. بنابراین نصاب نیز سورس را در `app/` قرار می‌دهد و لانچر با پایتون باندل‌شده و `sys.path` آن را اجرا می‌کند — یعنی دقیقاً همان مدل اجرایی upstream، فقط بدون نیاز به uv-sync آنلاین.

</div>
