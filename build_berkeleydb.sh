#!/usr/bin/env bash
# سكربت بناء Berkeley DB 4.8.30.NC باستخدام MinGW/MSYS2
# مع:
# ✅ تحميل الأرشيف تلقائياً إذا لم يكن موجود
# ✅ استبدال POSIX بـ Windows
# ✅ تعطيل socklen_t define
# ✅ بناء libdb_cxx

set -e  # وقف التنفيذ عند أول خطأ

ARCHIVE="db-4.8.30.NC.tar.gz"
SRC_NAME="db-4.8.30.NC"
PREFIX="/mingw64"
DB_URL="https://download.oracle.com/berkeley-db/db-4.8.30.NC.tar.gz"

# تحميل الملف إذا لم يكن موجود
if [[ ! -f "$ARCHIVE" ]]; then
    echo "[*] لم يتم العثور على $ARCHIVE. نقوم بتحميله من $DB_URL ..."
    if command -v wget >/dev/null 2>&1; then
        wget -O "$ARCHIVE" "$DB_URL"
    elif command -v curl >/dev/null 2>&1; then
        curl -L "$DB_URL" -o "$ARCHIVE"
    else
        echo "[✗] لا يوجد wget أو curl لتحميل الأرشيف! قم بتنصيبهما أولاً."
        exit 1
    fi
else
    echo "[*] تم العثور على الأرشيف محلياً."
fi

# نسخ احتياطي للمجلد القديم
if [[ -d "$SRC_NAME" ]]; then
    BACKUP_NAME="${SRC_NAME}_backup_$(date +%Y%m%d_%H%M%S)"
    echo "[*] تم العثور على مجلد السورس القديم، نقوم بنقله إلى: $BACKUP_NAME"
    if mv "$SRC_NAME" "$BACKUP_NAME"; then
        echo "[*] تم النسخ الاحتياطي بنجاح."
    else
        echo "[!] تعذر نقل المجلد. نحاول حذفه..."
        rm -rf "$SRC_NAME"
    fi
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
fi

echo "[*] بناء مكتبة C..."
mingw32-make -j$(nproc)

echo "[*] بناء مكتبة C++ libdb_cxx..."
mingw32-make -j$(nproc) libdb_cxx-4.8.a

echo "[*] تثبيت المكتبات إلى $PREFIX ..."
mingw32-make install

echo "[✓] تم بناء وتثبيت Berkeley DB + libdb_cxx بنجاح في: $PREFIX"
