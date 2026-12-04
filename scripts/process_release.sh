#!/usr/bin/env bash
# يضغط ملفات إصدار (ayat / tafsir / hadith) إلى Opus 16 kbps ويستبدلها بملفات .ogg في نفس الإصدار.
# الاستخدام: process_release.sh <TAG>   (متغير GITHUB_REPOSITORY و GH_TOKEN مطلوبان)
set -euo pipefail

TAG="${1:?الاستخدام: process_release.sh TAG}"
REPO="${GITHUB_REPOSITORY:?}"
WORK="$(mktemp -d)"
RAW="$WORK/raw"
OUT="$WORK/out"
mkdir -p "$RAW" "$OUT"

echo "== تنزيل ملفات الإصدار $TAG"
gh release download "$TAG" --repo "$REPO" --dir "$RAW"

found=0
failed=0
converted=() # الملفات الأصلية التي نجح تحويلها (تُحذف بعد رفع المضغوط)

for f in "$RAW"/*; do
  [ -f "$f" ] || continue
  fname="$(basename "$f")"
  base="${fname%.*}"
  key="$(printf '%s' "$base" | tr '[:upper:]' '[:lower:]')"
  case "$key" in
    ayat | tafsir | hadith) ;;
    *)
      echo "::warning::تجاهل ملف غير معروف: $fname"
      continue
      ;;
  esac
  found=$((found + 1))

  size="$(stat -c%s "$f")"
  if [ "$size" -lt 20000 ]; then
    echo "::error::الملف $fname حجمه $size بايت فقط، غالبًا ليس ملف صوت حقيقي"
    failed=$((failed + 1))
    continue
  fi

  # ملف مضغوط مسبقًا (عند إعادة التشغيل): لا نعيد ضغطه حتى لا تنخفض جودته
  codec="$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=nw=1:nk=1 "$f" 2>/dev/null || true)"
  brate="$(ffprobe -v error -show_entries format=bit_rate -of default=nw=1:nk=1 "$f" 2>/dev/null || true)"
  if [ "$fname" = "$key.ogg" ] && [ "$codec" = "opus" ] && [ "${brate:-999999}" -le 24000 ] 2>/dev/null; then
    echo "تخطي $fname: مضغوط مسبقًا"
    continue
  fi

  if ffmpeg -nostdin -v error -y -i "$f" -vn -map_metadata -1 -ac 1 -ar 24000 \
    -c:a libopus -b:a 16k -vbr on -application voip -compression_level 10 "$OUT/$key.ogg"; then
    echo "تم: $fname ($size بايت) -> $key.ogg ($(stat -c%s "$OUT/$key.ogg") بايت)"
    if [ "$fname" != "$key.ogg" ]; then converted+=("$fname"); fi
  else
    echo "::error::فشل تحويل $fname (هل هو ملف صوت حقيقي؟)"
    rm -f "$OUT/$key.ogg"
    failed=$((failed + 1))
  fi
done

if [ "$found" -eq 0 ]; then
  echo "::error::لا يوجد في الإصدار $TAG أي ملف باسم ayat أو tafsir أو hadith"
  exit 1
fi

shopt -s nullglob
outs=("$OUT"/*.ogg)
# نرفع المضغوط أولًا ثم نحذف الأصلي، فلا توجد لحظة بلا ملفات
if [ "${#outs[@]}" -gt 0 ]; then
  gh release upload "$TAG" --repo "$REPO" --clobber "${outs[@]}"
fi
if [ "${#converted[@]}" -gt 0 ]; then
  for n in "${converted[@]}"; do
    gh release delete-asset "$TAG" "$n" --repo "$REPO" --yes || echo "::warning::تعذر حذف الأصلي $n"
  done
fi

if [ "$failed" -ne 0 ]; then
  echo "::error::فشل $failed ملف/ملفات. راجع الأخطاء أعلاه وأعد رفع الملف الصحيح ثم شغّل Compress audio يدويًا."
  exit 1
fi
echo "== اكتمل ضغط الإصدار $TAG"
