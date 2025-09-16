# ملف README - بناء Berkeley DB 4.8.30.NC باستخدام MinGW/MSYS2

**Berkeley DB 4.8.30.NC Build Script for MinGW/MSYS2 environment**

هذا السكربت يُمكّنك من بناء وتثبيت **Berkeley DB (versão 4.8.30.NC)** باستخدام بيئة **MinGW-w64** عبر **MSYS2**، مع دعم الوضع المتوافق مع Windows، تعطيل الميزات غير المدعومة، وبناء مكتبات **C** و **C++** (`libdb_cxx`) بشكل ثابت.

---

## 🔧 المتطلبات الأساسية (Prerequisites)

قبل البدء، تأكد من أن نظام MSYS2 وMinGW-w64 مُنصّب ومحدّث، وقم بتنصيب الأدوات التالية حسب البيئة (UCRT64 أو MINGW64):

```bash
# من داخل جلسة MINGW64 أو UCRT64:
pacman -S --needed base-devel git wget curl tar gcc make mingw-w64-x86_64-toolchain
```

> ✅ تأكد من أن `wget` أو `curl` مُنصّب لاستخراج الأرشيف تلقائيًا (إن لم تكن موجودة، سيقوم السكربت بذلك).
> ✅ السكربت يُدخل داخل البيئات `MINGW64` أو `UCRT64` التي تحتوي على `mingw-w64-x86_64-gcc`.

---

## 📜 وصف السكربت

السكربت البرمجي (`build_berkeleydb.sh`) يقوم بأتمتة كافة خطوات بناء Berkeley DB 4.8.30.NC، ويوفّر:

- ✅ تحميل الأرشيف تلقائيًا إن لم يكن موجودًا (`db-4.8.30.NC.tar.gz`)
- ✅ حفظ نُسخ احتياطية لمجلدات السورس القديمة لتجنب التداخل
- ✅ تحويل `repmgr_posix.c` إلى `repmgr_win32.c` عمليًا بتعديل `Makefile`
- ✅ تعطيل الماكرو غير المناسب `#define socklen_t int` في `db_config.h`
- ✅ دعم بناء مكتبة `libdb_cxx` (C++)
- ✅ بناء ثابت **static libraries only** (مناسب للتضمين)
- ✅ تثبيت المكتبات والرؤوس في `/mingw64` (المسار الافتراضي لـ MSYS2)

---

## 🛠️ خطوات الاستخدام

### 1. جلب السكربت

```bash
git clone https://github.com/cybercliss-ai/berkeleydb-build-mingw.git
cd berkeleydb-build-mingw
```

أو انسخ السكربت إلى ملف `build.sh`:

```bash
nano build.sh
# لصق المحتوى
chmod +x build.sh
```

### 2. تشغيل السكربت

```bash
# استخدم وضع تشغيل جلسة MinGW-w64 (UCRT64 أو MINGW64)
./build.sh
```

> 🔁 إذا كنت تستخدم طرفية مختلفة، تأكد من فتح:
> - **MSYS2 MINGW64** أو **MSYS2 UCRT64** (وليس MSYS!)

### 3. انتظر اكتمال البناء

سيقوم السكربت تلقائيًا بـ:
- التحميل (أو تجاهل التحميل إذا كان الأرشيف جاهزًا)
- الاستخراج
- التهيئة (`configure`)
- بناء الكود
- تثبيت المكتبات في `/mingw64`

---

## 📍 مكان التثبيت (Installation Location)

بعد النجاح، ستُورَد الملفات في:

```
/mingw64/
├── bin/          : أدوات CLI (db_*, etc)
├── lib/          : المكتبات (libdb-4.8.a, libdb_cxx-4.8.a)
└── include/db.h  : الرؤوس
```

يمكنك استخدام هذه المكتبات في مشاريعك مع GCC وبناءات ثابتة:

```bash
gcc -O2 -I/mingw64/include -L/mingw64/lib -ldb -ldb_cxx main.cpp -o myapp
```

---

## ⚙️ الإعدادات المستخدمة في `configure`

| خيار | الوصف |
|------|-------|
| `--enable-mingw` | تفعيل وضع Windows (بدل POSIX) |
| `--disable-replication` | تعطيل ميزة التكرار (غير مدعومة بالكامل في MinGW) |
| `--disable-shared` | بناء فقط كمكتبات ثابتة |
| `--enable-static` | تمكين المكتبات الثابتة |
| `--enable-cxx` | بناء `libdb_cxx` (C++ bindings) |
| `--prefix=/mingw64` | مسار التثبيت |
| `CFLAGS`, `CXXFLAGS` | تحسين `-O2` + دعم أوضاع GNU (للتوافق مع بعض المزايا) |

---

## ⚠️ ملاحظات مهمة

- هذا الإصدار من Berkeley DB **قديم** (2010)، ولا يُنصح باستخدامه في أنظمة حساسة تتطلب أمانًا حديثًا.
- لا ندعم `replication` على Windows/MinGW لأنه يعتمد على `pthreads` والـ POSIX sockets غير المتوافقة بالكامل.
- تم حماية المتغير `socklen_t` من التبرير المباشر في الرأس بسبب مشكلات التكرار مع Winsock.
- إذا واجهت أخطاء مثل `POSIX_NAME too long` أو مشاكل في `fcntl()`، فإن هذا السكربت يعمل على علاجها عمليًا.

---

## 📥 (Optional) تغيير مكان التثبيت

إذا رغبت في تثبيت المكتبة في مسار مخصص (مثل `/c/db4830` أو `\\usr\\local`):

```bash
# عدّل السطر في السكربت:
PREFIX="/your/custom/prefix"
```

> ⚠️ لا تستخدم مسار مع مسافات (spaces) أو أحرف غير إنجليزية.

---

## 🧹 إزالة التثبيت (Uninstall)

الخطوات اليدوية (لا يتم تمكين أداة `build/uninstall` تلقائيًا):

```bash
rm -f /mingw64/lib/libdb-4.8.a /mingw64/lib/libdb_cxx-4.8.a
rm -f /mingw64/bin/db_*
rm -rf /mingw64/include/db.h /mingw64/include/db4.8/
```

---

## 📦 النتائج المتوقعة بعد البناء

- `libdb-4.8.a`        → مكتبة الوظائف الأساسية (C)
- `libdb_cxx-4.8.a`    → مكتبة الوظائف الأساسية (C++)
- أدوات CLI مثل: `db_dump`, `db_load`, `db_verify`, ... في `/mingw64/bin/`

---

## 📚 مراجع

- [Berkeley DB v4.8 Official Docs (Oracle)](https://docs.oracle.com/cd/E17277_02/html/)
- [MSYS2 Wiki](https://www.msys2.org/)
- [MinGW-w64 Project](https://www.mingw-w64.org/)

---

## 📄 الترخيص

Berkeley DB نسبة إلى **Oracle**، ويستخدم **GNU AGPL** للإصدارات الحديثة.  
**الإصدار 4.8.30.NC** هو من آخر النسخ التي فُتحت المصدر تحت **New Berkeley License** (أرشيفي)، ويمكن توزيعه.

> ⚠️ تأكد من التزامك بالترخيص عند توزيع المكتبات أو التطبيقات.

---

## 💬 المساهمة

إذا وجدت مشكلة أو طريقة لتحسين الحزمة:
- أبلغ عنها في قسم **Issues**.
- أو أرسل **Pull Request** مع التحسين (مثل دعم `CMake`، أو تعديلات نقدية على `Makefile`).

---

**تابع الموقع هنا:**  
🌐 [https://github.com/cybercliss-ai/berkeleydb-build-mingw](https://github.com/cybercliss-ai/berkeleydb-build-mingw)

**الإصدار الحالي:** `v1.0` (2025-09-15)

بِـ بِـ بِـ || تم بناء هذا السكربت بثقة على الكون وMSYS2 💪

--- 

> ✍️ **مُعدّ من قبل:** [اسمك أو اكتف بـ "المجتمع"]  
> 📅 **آخر تحديث:** 15 سبتمبر 2025 (PDT)



## ✨ المميزات

- **تحميل تلقائي**: يقوم بتحميل الأرشيف من Oracle إذا لم يكن موجوداً
- **نسخ احتياطي ذكي**: ينشئ نسخة احتياطية من مجلدات البناء السابقة تلقائياً
- **توافق Windows**: يستبدل ملفات POSIX بنظيراتها في Windows
- **حل مشاكل التوافق**: يعطل تعريف socklen_t المتعارض
- **دعم C++**: يبني مكتبة libdb_cxx بالإضافة للمكتبة الأساسية
- **بناء متوازي**: يستخدم كل معالجات النظام لتسريع البناء

## 🔧 المتطلبات

### متطلبات النظام
- **MSYS2** مع MinGW64 مثبت
- **أدوات البناء الأساسية**:
  ```bash
  pacman -S base-devel mingw-w64-x86_64-toolchain
  ```
- **أداة تحميل** (wget أو curl):
  ```bash
  pacman -S wget
  # أو
  pacman -S curl
  ```

### المساحة المطلوبة
- ~50 MB للأرشيف المضغوط
- ~200 MB لملفات السورس والبناء
- ~20 MB للمكتبات المثبتة

## 📦 الاستخدام

### الطريقة البسيطة
```bash
# جعل السكريبت قابل للتنفيذ
chmod +x build_berkeleydb.sh

# تشغيل السكريبت
./build_berkeleydb.sh
```

### الطريقة المباشرة
```bash
bash build_berkeleydb.sh
```

## 🔄 سير العمل

1. **التحقق والتحميل**: يتحقق من وجود الأرشيف، ويحمله إن لم يجده
2. **النسخ الاحتياطي**: ينقل أي مجلد بناء سابق مع طابع زمني
3. **الاستخراج**: يفك ضغط الأرشيف
4. **التكوين**: يشغل configure مع خيارات محسنة لـ MinGW
5. **التعديلات**:
   - استبدال `repmgr_posix.c` بـ `repmgr_win32.c`
   - تعطيل تعريف `socklen_t` المتعارض
6. **البناء**: بناء مكتبات C و C++
7. **التثبيت**: نسخ المكتبات والملفات المطلوبة إلى `/mingw64`

## ⚙️ خيارات التكوين

السكريبت يستخدم التكوين التالي:
- `--enable-mingw`: تفعيل دعم MinGW
- `--disable-re

