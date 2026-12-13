# گزارش پیاده‌سازی `getppid` در H4X

## هدف

در این پروژه یک system call جدید به نام `getppid` به H4X اضافه شد. این فراخوانی
شناسه فرایند والدِ فرایند جاری را از کرنل دریافت می‌کند. یک wrapper در فضای کاربر
و یک دستور هم‌نام در shell نیز اضافه شده است.

## فایل‌های تغییرکرده

| فایل | دلیل تغییر |
|---|---|
| `kernel/syscall.h` | تخصیص شماره `24` به `SYS_getppid` و افزایش `NSYSCALL` به `25` |
| `kernel/syscall.c` | معرفی handler و ثبت آن در جدول dispatch فراخوانی‌های سیستمی |
| `kernel/sysproc.c` | پیاده‌سازی `sys_getppid` با خواندن `parent_pid` از `myproc()` و برگرداندن `-1` در نبود فرایند جاری |
| `user/user.h` | اعلام تابع `getppid()` برای برنامه‌های فضای کاربر |
| `user/ulib.c` | پیاده‌سازی wrapper که شماره syscall را در `a7` می‌گذارد و `ecall` اجرا می‌کند |
| `user/sh.c` | افزودن دستور `getppid` و نمایش خطا یا PID والد |
| `scripts/check-assignments.sh` | بررسی اتصال همه بخش‌های syscall در کد منبع |
| `scripts/smoke-qemu.sh` | اجرای خودکار `getppid` در shell اصلی و shell تو‌در‌تو و کنترل خروجی‌های `1` و `2` |
| `README.md` | مستندسازی دستور جدید و لینک به این گزارش |

## مسیر کامل درخواست

1. کاربر دستور `getppid` را در shell وارد می‌کند.
2. `user/sh.c` تابع فضای کاربر `getppid()` را صدا می‌زند.
3. wrapper در `user/ulib.c` مقدار `SYS_getppid` را در رجیستر `a7` قرار می‌دهد و
   دستور RISC-V `ecall` را اجرا می‌کند.
4. trap وارد کرنل می‌شود و dispatcher در `kernel/syscall.c` شماره syscall را از
   `a7` خوانده و `sys_getppid` را انتخاب می‌کند.
5. handler در `kernel/sysproc.c` با `myproc()` فرایند جاری را می‌گیرد و
   `parent_pid` آن را برمی‌گرداند. اگر فرایند جاری وجود نداشته باشد، `-1`
   برگردانده می‌شود.
6. نتیجه از رجیستر `a0` به wrapper و سپس به shell برمی‌گردد و چاپ می‌شود.

## محیط و مراحل آزمون

آزمون‌ها در Ubuntu داخل UTM با ابزارهای زیر انجام شدند:

- `gcc-riscv64-unknown-elf`
- `binutils-riscv64-unknown-elf`
- `qemu-system-riscv64`
- GNU Make و Python 3

دستورهای آزمون:

```sh
make test
make qemu-smoke
```

`make test` ساخت kernel و بررسی اتصال اجزای assignment را انجام داد. نتیجه:

```text
[H4X] build smoke test passed
[H4X] assignment hooks present
```

`make qemu-smoke` H4X را در QEMU اجرا کرد، ابتدا در shell اصلی `ps` و `getppid`
را اجرا کرد، سپس یک shell تو‌در‌تو ساخت و همان دو دستور را دوباره اجرا کرد.

### shell اصلی

shell اصلی PID برابر `2` و PPID برابر `1` دارد. خروجی syscall:

```text
getppid: parent pid = 1
```

### shell تو‌در‌تو

shell تو‌در‌تو PID برابر `3` و PPID برابر `2` دارد. خروجی syscall:

```text
getppid: parent pid = 2
```

نتیجه نهایی تست QEMU:

```text
[H4X] QEMU smoke test passed
```

اسکریپت smoke علاوه بر دو خروجی بالا، فرمان‌های قبلی shell مانند `help`، `ls`،
`mkdir`، `cd`، `pwd`، `echo`، `uptime`، `sleep`، `ps`، `history` و shellهای
تو‌در‌تو را نیز اجرا می‌کند؛ بنابراین سازگاری قابلیت جدید با رفتار قبلی shell
نیز بررسی شده است.
