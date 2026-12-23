<div dir="rtl">

# بسته‌بندی ویندوز آفلاین — نسخهٔ Desktop GUI

این مخزن **Hermes Desktop (نسخهٔ گرافیکی)** رسمی Nous Research را به‌صورت نصاب آفلاین ویندوزی منتشر می‌کند.

## معماری نسخهٔ GUI (چگونه بدون اینترنت کار می‌کند)

Upstream برای ویندوز، واریانت **bundled** را تولید می‌کند: اپ Electron به‌همراه یک `agent-payload` (runtime پایتون + وابستگی‌ها + سورس hermes + Git) که کاملاً داخل نصاب جاسازی می‌شود و در اولین اجرا هیچ دانلودی انجام نمی‌دهد (`install-stamp.json` با `payload: "bundled"` — کد اپ روی نصب bundled، bootstrap آنلاین را صریحاً رد می‌کند).

1. **پوستهٔ GUI**: فایل‌های رسمی اپ دسکتاپ (`Hermes Agent.exe`، `app.asar`، renderer و ...) مستقیماً از artifact رسمی کانال stable v1.0.8 استخراج شده است (MSIX bundle NousResearch.HermesBundled). هیچ بازسازی یا تغییر در کد GUI انجام نشده است.
2. **payload آفلاین**: payload سنگین رسمی (~1.4GB با تمام extras و node/npm/pnpm) با نسخهٔ لِیْن هم‌قرارداد جایگزین شده است — دقیقاً با همان قرارداد `payload-backend.ts`:
   - `hermes-agent/` سورس v1.0.8 (همان فهرست حذف‌های `INERT_SNAPSHOT_DIRS` upstream)
   - `tools/python-3.14.11-offline-win32-x64/` — CPython 3.14.11 embeddable (مطابق `.python-version`)
   - `tools/git-2.56.1+1-win32-x64/` — MinGit قابل‌حمل (همان الگوی نام upstream برای resolve شدن توسط اپ)
   - `venv/Lib/site-packages/` — 87 wheel exact-pinned از `uv.lock` خود upstream برای win_amd64/cp314
   - `bin/hermes.exe` (+ hermes-agent.exe، hermes-acp.exe) — لانچرهای واقعی distlib که با **stub رسمی upstream** mint شده‌اند؛ shebang از مکانیزم `<launcher_dir>` استفاده می‌کند (مستقل از مسیر نصب) و wrapper رسمی upstream هم repo و site-packages را به sys.path اضافه می‌کند
   - `resources/install-stamp.json` — همان stamp رسمی، فقط مسیر storePython به layout ما اشاره می‌کند
3. **نصاب**: NSIS 3.13 با UI فارسی/انگلیسی، نصب per-user، شورتکات دسکتاپ/استارت‌منو، vc_redist بی‌صده و Uninstaller با گزینهٔ حفظ پیکربندی — بدون هیچ BAT/CMD/PowerShell.

## وضعیت

| مورد | وضعیت |
|---|---|
| پوستهٔ GUI رسمی v1.0.8 | استخراج از artifact رسمی |
| payload آفلاین هم‌قرارداد | ساخته و در نصاب جاسازی شد |
| نصاب `HermesAgent-Setup.exe` (GUI) | کامپایل شد (~294MB) |
| `HermesAgent-Offline-Full.zip` / `HermesAgent-Source.zip` | ساخته شد |
| تست روی ویندوز تمیز | untested — به VM ویندوز نیاز دارد (TEST-RESULTS.md) |

## محدودیت‌ها و تفاوت‌های شفاف نسبت به payload رسمی

- node/npm/pnpm و برخی ابزارهای builder از `tools/` حذف شده‌اند (بیشترِ حجم رسمی همین‌هاست). عملیات `hermes pm` که به آن‌ها تکیه دارد در این بسته آفلاین کار نمی‌کند؛ هستهٔ agent، gateway، GUI و LM Studio به آن‌ها نیاز ندارند.
- extrasهای سنگین upstream (در venv رسمی «all extras» sync شده) در این بسته فقط **core** هستند (همان که برای هر session لازم است) — سازگار با LM Studio و هر endpoint سازگار با OpenAI.
- حجم نصاب: 294MB در برابر 3.28GB باندل رسمی.

## تست‌ها

فهرست کامل و صادقانه در [TEST-RESULTS.md](TEST-RESULTS.md). هیچ نتیجهٔ ساختگی ثبت نمی‌شود؛ موارد انجام‌نشده `untested` هستند.

## مجوز

MIT — کد upstream متعلق به Nous Research است؛ این مخزن فقط بسته‌بندی آفلاین ویندوزی و مستندسازی است.
