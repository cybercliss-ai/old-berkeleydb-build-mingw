#!/usr/bin/env bash
# سكربت بناء Berkeley DB 4.8.30.NC باستخدام MinGW/MSYS2

set -e  # إيقاف التنفيذ إذا حدث أي خطأ

# مسار السورس
SRC_DIR="$HOME/db-4.8.30.NC"

# مسار التثبيت النهائي (يمكن تغييره حسب رغبتك)
PREFIX="/mingw64"

# 1️⃣ تنظيف البناء السابق
echo "[*] تنظيف البناء السابق..."
rm -rf "$SRC_DIR/build_mingw"
mkdir -p "$SRC_DIR/build_mingw"
cd "$SRC_DIR/build_mingw"

# 2️⃣ تشغيل configure مع الإعدادات التي اعتمدناها
echo "[*] تشغيل configure..."
../dist/configure \
  --enable-mingw \
  --disable-replication \
  --disable-shared \
  --enable-static \
  --prefix="$PREFIX" \
  CFLAGS="-O2 -D_GNU_SOURCE"

# 3️⃣ بناء المكتبة
echo "[*] بدء عملية البناء..."
mingw32-make -j$(nproc)

# 4️⃣ تثبيت المكتبة والملفات المرافقة
echo "[*] تثبيت المكتبة إلى $PREFIX ..."
mingw32-make install

echo "[✓] تم بناء وتثبيت Berkeley DB بنجاح في: $PREFIX"
echo "[✓] ملفات الهيدر في: $PREFIX/include"
echo "[✓] المكتبة في: $PREFIX/lib/libdb-4.8.a"
