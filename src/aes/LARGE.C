/*	LARGE.C		C version of LARGE.A86 (Open GEM Max)

	The long-pointer helpers of the AES.  A LONG holds a far pointer as
	segment (high word) and offset (low word), the layout of an Open
	Watcom far pointer, so a LONG converts to a far pointer by a cast.
	LARGE.A86 (Lee Jay Lorenzen, Lattice C) was the original.

	This software is licenced under the GNU Public License.
	Historical copyright: Digital Research Inc. 1985-1986,
	Caldera Thin Clients, Inc. 1999.
*/

#include <portab.h>
#include <machine.h>

#define FPB(l)	((BYTE  __far *)(l))
#define FPW(l)	((WORD  __far *)(l))
#define FPL(l)	((LONG  __far *)(l))

extern UWORD get_ds(void);
#pragma aux get_ds = "mov ax,ds" value [ax];
extern UWORD get_cs(void);
#pragma aux get_cs = "mov ax,cs" value [ax];
extern UWORD get_ss(void);
#pragma aux get_ss = "mov ax,ss" value [ax];

					/* coerce a word to the high word of a long	*/
LONG HW(x)
	WORD		x;
{
	return ((LONG)((UWORD)x)) << 16;
}

					/* the high word of a long (its segment)	*/
WORD LHIWD(x)
	LONG		x;
{
	return (WORD)((ULONG)x >> 16);
}

					/* length of the string a long pointer points at	*/
WORD LSTRLEN(p)
	LONG		p;
{
	BYTE __far *s = FPB(p);
	WORD n = 0;

	while (*s++)
	  n++;
	return n;
}

					/* a near pointer as a long pointer into DS	*/
#ifdef __COMPACT__
					/* the GDOS is built in the compact model:  the argument is
					   already a far pointer (a near ADDR() would use the DS of
					   the caller, which is not always the data segment) */
LONG ADDR(p)
	BYTE __far	*p;
{
	return (LONG)p;
}
#else
LONG ADDR(p)
	WORD		p;
{
	return (((LONG)get_ds()) << 16) | (UWORD)p;
}
#endif

LONG LLDS()
{
	return ((LONG)get_ds()) << 16;
}

LONG LLCS()
{
	return ((LONG)get_cs()) << 16;
}

LONG LLSS()
{
	return ((LONG)get_ss()) << 16;
}

					/* LWCOPY(dlp, slp, n) copy n words	*/
WORD LWCOPY(d, s, n)
	LONG		d, s;
	WORD		n;
{
	WORD __far *dp = FPW(d);
	WORD __far *sp = FPW(s);

	while (n-- > 0)
	  *dp++ = *sp++;
	return 0;
}

					/* LBCOPY(dlp, slp, n) copy n bytes	*/
BYTE LBCOPY(d, s, n)
	LONG		d, s;
	WORD		n;
{
	BYTE __far *dp = FPB(d);
	BYTE __far *sp = FPB(s);

	while (n-- > 0)
	  *dp++ = *sp++;
	return 0;
}

					/* LBWMOV(dwlp, sblp) bytes to words up to a	*/
					/*   null, returns the number moved		*/
WORD LBWMOV(d, s)
	LONG		d, s;
{
	WORD __far *dp = FPW(d);
	BYTE __far *sp = FPB(s);
	WORD n = 0;

	while (*sp)
	{
	  *dp++ = (UBYTE)*sp++;
	  n++;
	}
	return n;
}

					/* LSTCPY(dlp, slp) copy a string with its	*/
					/*   null, returns the length without it	*/
WORD LSTCPY(d, s)
	LONG		d, s;
{
	BYTE __far *dp = FPB(d);
	BYTE __far *sp = FPB(s);
	WORD n = 0;

	while (*sp)
	{
	  *dp++ = *sp++;
	  n++;
	}
	*dp = 0;
	return n;
}

BYTE LBGET(p)
	LONG		p;
{
	return *FPB(p);
}

BYTE LBSET(p, v)
	LONG		p;
	WORD		v;
{
	return *FPB(p) = (BYTE)v;
}

WORD LWGET(p)
	LONG		p;
{
	return *FPW(p);
}

WORD LWSET(p, v)
	LONG		p;
	WORD		v;
{
	return *FPW(p) = v;
}

LONG LLGET(p)
	LONG		p;
{
	return *FPL(p);
}

LONG LLSET(p, v)
	LONG		p;
	LONG		v;
{
	return *FPL(p) = v;
}
