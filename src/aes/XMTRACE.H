/* XMTRACE.H  progress markers for debugging:  with -DTRACE=1 MK('x') writes
   the letter to I/O port 0xE9 (QEMU:  -debugcon file:LOG), otherwise nothing. */
#ifdef TRACE
extern VOID xmark(BYTE c);
#pragma aux xmark = "out 0e9h,al" parm [al];
#define MK(c) xmark(c)
extern VOID xhex(WORD v);
#else
#define MK(c)
#define xhex(v)
#endif
