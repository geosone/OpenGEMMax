/* XMTRACE.C  hex output for the progress markers (see XMTRACE.H):  only with -DTRACE=1 */
#ifdef TRACE
#include "portab.h"
extern VOID xmark2(BYTE c);
#pragma aux xmark2 = "out 0e9h,al" parm [al];

	VOID
xhex(v)
	WORD	v;
{
	WORD	i;

	for (i = 0; i < 4; i++)
	{
	  xmark2("0123456789abcdef"[(v >> 12) & 15]);
	  v <<= 4;
	}
	xmark2(' ');
}
#endif
