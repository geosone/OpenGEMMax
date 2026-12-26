/*	CHASM.C		C version of CHASM.A86 (Open GEM Max)

	BIOS keyboard (INT 16h) and serial (INT 14h) calls of the debug code.
	This software is licenced under the GNU Public License.
	Historical copyright: Digital Research Inc. 1985-1986,
	Caldera Thin Clients, Inc. 1999.
*/

#include <portab.h>
#include <machine.h>

extern UWORD kb_int(UWORD ax);
#pragma aux kb_int = "int 16h" parm [ax] value [ax];

extern UWORD com_int(UWORD ax, UWORD dx);
#pragma aux com_int = "int 14h" parm [ax] [dx] value [ax];

					/* WORD bio_kb(ax):  keyboard interrupt	*/
WORD bio_kb(ax)
	WORD		ax;
{
	return kb_int(ax);
}

					/* WORD bio_com(dx, ax):  com port interrupt	*/
WORD bio_com(dx, ax)
	WORD		dx, ax;
{
	return com_int(ax, dx);
}
