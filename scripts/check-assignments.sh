#!/usr/bin/env sh

set -eu
grep -q "void scheduler" kernel/proc.c
grep -q "sys_ps" kernel/sysproc.c
grep -q "acquire" kernel/spinlock.c
grep -q "sleep_ticks" kernel/timer.c
grep -q "#define SYS_getppid" kernel/syscall.h
grep -q "SYS_getppid.*sys_getppid" kernel/syscall.c
grep -q "int sys_getppid" kernel/sysproc.c
grep -q "int getppid(void)" user/user.h
grep -q "usyscall(SYS_getppid" user/ulib.c
grep -q 'ustrcmp(argv\[0\], "getppid")' user/sh.c
echo "[H4X] assignment hooks present"
