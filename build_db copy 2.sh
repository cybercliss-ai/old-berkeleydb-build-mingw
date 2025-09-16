#!/usr/bin/env bash
# سكربت بناء Berkeley DB 4.8.30.NC باستخدام MinGW/MSYS2
# مع تعديل repmgr_posix.c -> repmgr_win32.c وتعطيل socklen_t + بناء libdb_cxx

set -e  # وقف التنفيذ عند أول خطأ

ARCHIVE="db-4.8.30.NC.tar.gz"
SRC_NAME="db-4.8.30.NC"
PREFIX="/mingw64"

if [[ ! -f "$ARCHIVE" ]]; then
    echo "[✗] لم يتم العثور على الأرشيف: $ARCHIVE"
    exit 1
fi

if [[ -d "$SRC_NAME" ]]; then
    BACKUP_NAME="${SRC_NAME}_backup_$(date +%Y%m%d_%H%M%S)"
    echo "[*] تم العثور على مجلد السورس القديم، نقوم بنقله إلى: $BACKUP_NAME"
    mv "$SRC_NAME" "$BACKUP_NAME"
fi

echo "[*] استخراج الأرشيف ..."
tar -xvzf "$ARCHIVE"

mkdir -p "$SRC_NAME/build_mingw"
cd "$SRC_NAME/build_mingw"

echo "[*] تشغيل configure..."
../dist/configure \
  --enable-mingw \
  --disable-replication \
  --disable-shared \
  --enable-static \
  --enable-cxx \
  --prefix="$PREFIX" \
  CFLAGS="-O2 -D_GNU_SOURCE" \
  CXXFLAGS="-O2 -D_GNU_SOURCE"

echo "[*] تعديل ملفات السورس لتلائم بيئة Windows..."

# استبدال POSIX -> Windows
echo "[*] تعديل Makefile لاستخدام repmgr_win32.c بدل repmgr_posix.c ..."
sed -i 's/repmgr_posix\.c/repmgr_win32.c/g' Makefile

# تعطيل socklen_t define
if [[ -f "db_config.h" ]]; then
    echo "[*] تعطيل #define socklen_t int في db_config.h ..."
    sed -i 's/^\([[:space:]]*\)#define socklen_t int/\/\/ \1#define socklen_t int/' db_config.h
else
    echo "[!] ملف db_config.h غير موجود بعد configure!"
fi

echo "[*] بدء بناء مكتبة C..."
mingw32-make -j$(nproc)

echo "[*] بناء مكتبة C++ libdb_cxx..."
mingw32-make -j$(nproc) libdb_cxx-4.8.a

echo "[*] تثبيت المكتبات إلى $PREFIX ..."
mingw32-make install

echo "[✓] تم بناء وتثبيت Berkeley DB + libdb_cxx بنجاح في: $PREFIX"
