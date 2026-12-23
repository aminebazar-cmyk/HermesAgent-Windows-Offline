<div dir="rtl">

# MODIFICATIONS — ثبت همهٔ تغییرات نسبت به upstream

مبنای مقایسه: تگ `v1.0.8` مخزن `NousResearch/hermes-agent` (کامیت `a6a705983d77be85fa50121eb5f7768f4f6c321d`).

قانون پروژه: هیچ تغییری در کد اجرایی upstream انجام نمی‌شود مگر برای سازگاری ویندوز/آفلاین، و هر تغییر اینجا ثبت می‌گردد.

## فایل‌های اضافه‌شده (بدون تغییر در کد upstream)

| فایل | دلیل |
|---|---|
| `README.md` (نسخهٔ فارسی ریشه) | مستندسازی فارسی پروژهٔ بسته‌بندی |
| `docs/UPSTREAM_README.md` | انتقال README رسمی upstream بدون هیچ تغییر متنی |
| `PROVENANCE.md` | شناسنامهٔ دقیق تگ/کامیت مرجع |
| `windows-packaging/**` | اسکریپت‌های ساخت، پروژهٔ نصاب NSIS، لانچرها، مستندات و گزارش تست |

## فایل‌های جابه‌جا شده

| از | به | تغییر محتوا |
|---|---|---|
| `README.md` | `docs/UPSTREAM_README.md` | هیچ (بایت‌به‌بایت همان فایل upstream) |

## تغییرات کد اجرایی upstream

**هیچ.** صفر تغییر در فایل‌های کد upstream تا این لحظه.

## اجزای بستهٔ نصاب که خارج از درخت سورس قرار می‌گیرند

این اجزا هنگام نصب کنار سورس قرار می‌گیرند ولی بخشی از کد upstream نیستند:

| جزء | نقش |
|---|---|
| `launcher/run_hermes.py` | اجرای TUI با پایتون باندل‌شده + تنظیم PATH برای Git قابل‌حمل |
| `launcher/run_gateway.pyw` | اجرای پس‌زمینهٔ gateway (بدون پنجرهٔ کنسول) |
| `launcher/run_setup_lmcfg.py` | ساخت پیکربندی پیش‌فرض LM Studio فقط اگر پیکربندی کاربر موجود نباشد (هیچ نام مدلی hard-code نمی‌شود) |
| `runtime/python/python314._pth` | تنظیم مسیر site-packages و درخت سورس برای پایتون embeddable |

## نتیجهٔ سازگاری LM Studio

Upstream به‌صورت بومی `provider: "lmstudio"` را پشتیبانی می‌کند (`hermes_cli/providers.py`؛ آدرس پیش‌فرض `http://127.0.0.1:1234/v1`). بنابراین نیازی به تغییر کد نبود؛ فقط پیکربندی پیش‌فرض + مستندات فارسی اضافه شد.

</div>

## نسخهٔ Desktop GUI (ویرایش دوم — 2026-12-24)

درخواست کاربر: نسخهٔ **GUI** نه TUI. پاسخ معماری:

1. پوستهٔ GUI از artifact رسمی upstream (MSIX bundle کانال stable v1.0.8) استخراج شد — بدون تغییر در کد GUI.
2. payload آفلاین رسمی (~1.4GB) با payload لِیْن هم‌قرارداد جایگزین شد؛ قرارداد از `apps/desktop/electron/payload-backend.ts` + `scripts/bundles/native.py` + `scripts/build/mint_launchers.py` upstream استخراج شد.
3. لانچرهای `bin/*.exe` با همان stub رسمی upstream (108032 بایت، simple_launcher patched) و shebang `<launcher_dir>` mint شدند — مستقل از مسیر نصب.
4. فایل‌های اضافه‌شده: `windows-packaging/installer/HermesAgent-Setup.nsi` (نسخهٔ GUI)، `windows-packaging/scripts/assemble_gui.py`، `windows-packaging/scripts/redownload.sh`، `windows-packaging/scripts/HERMES-README.txt`.
5. تغییر در کد اجرایی upstream: همچنان **صفر**.
