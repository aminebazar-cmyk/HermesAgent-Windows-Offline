# هرمس ایجنت — بسته ویندوز آفلاین (نسخه GUI/webapp)

این مخزن، بسته‌بندی رسمی و **بدون تغییر در کد** از [NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent) **v1.0.8** (commit `a6a705983d77be85fa50121eb5f7768f4f6c321d`، پروانه MIT) برای ویندوز است — با **رابط گرافیکی مرورگری (webapp)** به‌عنوان محیط اصلی، به‌همراه یک **حذف‌کننده «پاکسازی کامل» تهاجمی**.

## فایل‌های انتشار (Release v1.0.8-win.2)

| فایل | توضیح |
| --- | --- |
| `HermesAgent-Setup.exe` | نصاب گرافیکی NSIS (فارسی/English): انتخاب مسیر، شورتکات‌ها، Uninstaller کامل، صفر دانلود |
| `HermesAgent-Offline-Full.zip` | همان محتوا بدون نصاب — قابل اجرا از هر پوشه |
| `HermesAgent-Source.zip` | سورس کامل بالادست v1.0.8 + این پوشه windows-packaging |
| `SHA256SUMS.txt` | چک‌سام همه فایل‌ها |

## معماری محیط گرافیکی (چرا بدون Node.js؟)

رابط گرافیکی هرمس همان «Hermes Desktop مرورگری» رسمی بالادست است: سرور gateway پایتونی، رندرکننده React/Vite. طبق مکانیزم رسمی بالادست (`HERMES_WEBAPP_DIST` — همان مسیری که بسته Nix بالادست استفاده می‌کند)، رندرکننده **در زمان ساخت، با اسکریپت رسمی خود بالادست** (`apps/desktop/scripts/build-webapp.mjs`، Node 26.15.1 و pnpm 12.15.0 پین‌شده در `pm/lock.json`) ساخته می‌شود و به‌صورت آماده توزیع می‌گردد. بنابراین کاربر نهایی **به Node.js، pnpm یا هیچ build-time دیگری نیاز ندارد** و در زمان اجرا هیچ build یا دانلودی رخ نمی‌دهد.

## حذف‌کننده پاکسازی کامل

حذف‌کننده به‌صورت پیش‌فرض همه موارد شناسایی‌شده را — بدون هیچ استثنایی برای وابستگی‌های مشترک — حذف می‌کند: پایتون سراسری، Node.js/npm، pnpm/uv، گیت، VC++ Redistributables، کش‌ها، رجیستری/متغیرها، سرویس‌ها/وظایف، LM Studio + وزن مدل‌ها و سایر ابزارهای AI شناسایی‌شده. جریان: اسکن → فهرست کامل با نشان ⚠ → بازبینی کاربر → تأیید صریح با تایپ `REMOVE` → حذف → **اسکن دوم** → گزارش حذف‌شده/باقی‌مانده. نسخه پشتیبان فقط با انتخاب صریح کاربر. جزئیات کامل در [UNINSTALL.md](payload-docs/UNINSTALL.md) (همان سندی که داخل بسته هم هست).

## پوشه‌ها

- `windows-packaging/installer/` — اسکریپت NSIS (نسخه Unicode، MUI2، فارسی + English)
- `windows-packaging/scripts/` — اسکریپت‌های ساخت (assemble/filter/launchers)
- `payload-docs/` — مستندات فارسی داخل بسته (README، INSTALL، LM-STUDIO، UNINSTALL)
- [PROVENANCE.md](windows-packaging/PROVENANCE.md) — منشا دقیق همه اجزا + چک‌سام
- [MODIFICATIONS.md](windows-packaging/MODIFICATIONS.md) — فهرست کامل افزودنی‌های بسته‌بندی (هیچ تغییری در کد بالادست)
- [TEST-RESULTS.md](windows-packaging/TEST-RESULTS.md) — نتایج صادقانه تست‌ها
- [BUILD.md](windows-packaging/BUILD.md) — بازسازی کامل از صفر

## پروانه

کد بالادست هرمس: MIT (Nous Research). اسکریپت‌ها و اسکریپت‌های NSIS این بسته‌بندی: MIT.
