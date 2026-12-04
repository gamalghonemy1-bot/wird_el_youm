# wird-audio — مستودع الصوت اليومي

مستودع **عام** (Public) يحمل الصوت اليومي في Releases، ويضغطه تلقائيًا إلى Opus 16 kbps.

## الإعداد (مرة واحدة)
1. أنشئ مستودعًا عامًا باسم `wird-audio` (مع ملف README ابتدائي ليوجد الفرع main).
2. ارفع إليه هذه الملفات بنفس مساراتها:
   - `.github/workflows/compress.yml`
   - `scripts/process_release.sh`
   - `config.json`  ← افتحه وغيّر `YOUR-USER` إلى اسم حسابك على GitHub.
3. إن ظهر خطأ «Resource not accessible by integration» لاحقًا: Settings ← Actions ← General ← Workflow permissions ← **Read and write permissions**.

## الرفع اليومي
1. Releases ← **Draft a new release**.
2. في Tag اكتب التاريخ `2026-11-28` (سنة-شهر-يوم، أرقام إنجليزية) ثم **Create new tag on publish**.
3. أرفق ثلاثة ملفات صوتية بأسماء `ayat` و `tafsir` و `hadith` (أي امتداد: m4a / mp3 / wav ...).
4. **Publish release**.
5. خلال دقيقة أو اثنتين يعمل Actions ← Compress audio (علامة ✅)، فتتحول الملفات تلقائيًا إلى `ayat.ogg` و `tafsir.ogg` و `hadith.ogg` وتُحذف الأصلية.
6. تأكد بفتح: `https://github.com/YOUR-USER/wird-audio/releases/download/2026-11-28/ayat.ogg`

قبل انتهاء الضغط لا يظهر ورد اليوم في التطبيق (لأنه يبحث عن ملفات `.ogg` فقط).

## إن ظهرت علامة ❌ في Actions
افتح التشغيل واقرأ الرسالة. أشهر الأسباب: ملف ليس صوتًا حقيقيًا (حجمه صغير جدًا أو صفحة ويب محفوظة باسم صوت)، أو اسم لا يطابق ayat/tafsir/hadith. صحّح الملف في الإصدار (Edit ← احذف الخاطئ وأرفق الصحيح) ثم شغّل **Actions ← Compress audio ← Run workflow** واكتب الوسم.

## تغيير الاستضافة لاحقًا (دون تحديث التطبيق)
التطبيق يقرأ العنوان الأساسي من `config.json`. لنقل الصوت إلى استضافة أخرى بنفس ترتيب المسارات
`<العنوان>/<التاريخ>/ayat.ogg` غيّر `audio_base_url` في هذا الملف فقط.
