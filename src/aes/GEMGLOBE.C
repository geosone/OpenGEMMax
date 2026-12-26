/*	GEMGLOBE.C 	4/23/84 - 06/23/85	Lee Lorenzen		*/

/*
*       Copyright 1999, Caldera Thin Clients, Inc.                      
*       This software is licenced under the GNU Public License.         
*       Please see LICENSE.TXT for further information.                 
*                                                                       
*                  Historical Copyright  
*	-------------------------------------------------------------
*	GEM Application Environment Services		  Version 3.0
*	Serial No.  XXXX-0000-654321		  All Rights Reserved
*	Copyright (C) 1986			Digital Research Inc.
*	-------------------------------------------------------------
*/

#include <portab.h>
#include <machine.h>
#include <struct.h>
#include <obdefs.h>
#include <gemlib.h>

#if I8086
/* D, the global structure (THEGLO), lies above the end of the program image:
   it is defined in PROEND.ASM as the last data of the data group, the
   start-up code makes room for it behind the image. */
#endif

#if MC68K

GLOBAL THEGLO		D;


	VOID
far_call(fcode, fdata)
	WORD		(*fcode)();
	LONG		fdata;
{
	(*fcode)(fdata);
}
#endif

