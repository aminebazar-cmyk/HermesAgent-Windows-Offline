<div dir="rtl">

# Hermes Agent — بستهٔ ویندوز آفلاین

نصاب گرافیکی آفلاین و بستهٔ کامل وابستگی‌ها برای اجرای [Hermes Agent](https://github.com/NousResearch/hermes-agent) رسمی Nous Research روی **Windows 10/11 (64-bit)** — همراه با مستندات کامل فارسی و پشتیبانی از **LM Studio** به‌عنوان موتور محلی هوش مصنوعی.

> خلاصهٔ انگلیسی: This repository packages the official [NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent) (MIT) into a fully offline graphical Windows installer. Upstream code is kept intact; provenance is recorded in [PROVENANCE.md](PROVENANCE.md).

## وضعیت پروژه (به‌روزرسانی: 2026-12-24)

| بخش | وضعیت |
|---|---|
| سورس رسمی upstream همگام با commit دقیق | منتشر شد (PROVENANCE.md) |
| مستندات فارسی (نصب، استفاده، عیب‌یابی، فنی) | در حال نوشتن |
| باندل آفلاین وابستگی‌ها (Python 3.14، wheels، UV، Git، VC++) | در حال ساخت |
| نصاب گرافیکی `HermesAgent-Setup.exe` | در حال ساخت |
| بستهٔ `HermesAgent-Offline-Full.zip` | در حال ساخت |
| `HermesAgent-Source.zip` + اسکریپت‌های ساخت | در حال ساخت |
| تست روی ویندوز تمیز (VM) | هنوز انجام نشده — نتیجهٔ واقعی پس از تست ثبت می‌شود |
| Release نهایی (سه فایل + SHA-256) | پس از تکمیل تست‌ها |

## اهداف کلیدی

1. **نصاب گرافیکی واقعی**: `HermesAgent-Setup.exe` با صفحات Next/Back/Install/Finish، انتخاب مسیر نصب، نوار پیشرفت و Uninstaller — بدون هیچ اسکریپت BAT/CMD/PowerShell به‌عنوان نصاب.
2. **نصب کاملاً آفلاین**: تمام runtime‌ها و وابستگی‌ها داخل بسته هستند؛ هنگام نصب هیچ دانلودی از pip/npm/GitHub انجام نمی‌شود. (اتصال اینترنتی فقط برای سرویس‌های هوش مصنوعی — همان‌طور که در طراحی upstream وجود دارد — یا LM Studio محلی.)
3. **اجرا بدون CMD**: شورتکات دسکتاپ و استارت‌منو؛ مدیریت پس‌زمینهٔ gateway بدون خط فرمان.
4. **LM Studio**: پیکربندی آدرس سرور محلی، انتخاب مدل‌های موجود روی سیستم، نمایش وضعیت اتصال و اتصال مجدد خودکار. هیچ نام مدلی hard-code نمی‌شود و وزن مدل‌ها باندل نمی‌شود.
5. **پایداری**: جلوگیری از اجرای دوبارهٔ هم‌زمان، خاموشی امن، پایداری پیکربندی، لاگ خطاها.
6. **شفافیت**: هر تغییر نسبت به upstream در `windows-packaging/MODIFICATIONS.md` ثبت می‌شود؛ تست‌های انجام‌نشده صریحاً untested علامت می‌خورند.

## ساختار مخزن

| مسیر | توضیح |
|---|---|
| `docs/UPSTREAM_README.md` | README رسمی upstream (بدون تغییر) |
| `PROVENANCE.md` | شناسنامهٔ دقیق منبع: commit مرجع، نسخه، مجوز، سیاست تغییرات |
| `windows-packaging/` | اسکریپت‌های ساخت، پروژهٔ نصاب، مستندات فارسی، گزارش تست |
| بقیهٔ درخت مخزن | سورس کامل و دست‌نخوردهٔ hermes-agent |

## مجوز

MIT — همان مجوز رسمی upstream (فایل `LICENSE` دست‌نخورده حفظ شده است). کد اصلی متعلق به Nous Research است؛ این مخزن فقط بسته‌بندی ویندوزی و مستندسازی است.

</div>
