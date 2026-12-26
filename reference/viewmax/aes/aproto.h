/****************************************************************************
*   Copyright 1999, Caldera Thin Client Systems, Inc.                       *
*   This software is licensed under the GNU Public License.                 *
*   For further information, see LICENSE.TXT                                *
*                                                                           *
*   Historical Copyright:                                                   *
*                                                                           *
*   Copyright (c) 1992  Digital Research Inc.  All rights reserved.	    *
*   The Software Code contained in this listing is proprietary to Digital   *
*   Research Inc., Monterey, California, and is covered by U.S. and other   *
*   copyright protection.  Unauthorized copying, adaption, distribution,    *
*   use or display is prohibited and may be subject to civil and criminal   *
*   penalties.  Disclosure to others is prohibited.  For the terms and      *
*   conditions of software code use, refer to the appropriate Digital       *
*   Research License Agreement.						    *
*****************************************************************************
*		      U.S. GOVERNMENT RESTRICTED RIGHTS			    *
*                    ---------------------------------                      *
*  This software product is provided with RESTRICTED RIGHTS.  Use, 	    *
*  duplication or disclosure by the Government is subject to restrictions   *
*  as set forth in FAR 52.227-19 (c) (2) (June, 1987) when applicable or    *
*  the applicable provisions of the DOD FAR supplement 252.227-7013 	    *
*  subdivision (b)(3)(ii) (May 1981) or subdivision (c)(1)(ii) (May 1987).  *
*  Contractor/manufacturer is Digital Research Inc. / 70 Garden Court /     *
*  BOX DRI / Monterey, CA 93940.					    *
*****************************************************************************
* $Header: m:/davinci/users//groups/panther/aes/rcs/aproto.h 4.3 92/03/26 14:48:39 sbc Exp $
* $Log:	aproto.h $
 * Revision 4.3  92/03/26  14:48:39  sbc
 * Merge in RSF's changes
 * 
 * Revision 4.3  92/03/23  14:15:15  Fontes
 * Eliminate use of RTL toupper() function. Move define to viewapps.h
 * 
 * Revision 4.2  92/02/27  15:21:34  rsf
 * Conversion to medium model. Replace GEM.H with VIEWRUN.H
 * 
 * Revision 4.1  92/01/03  13:19:41  Fontes
 * Susan's cleanup
 * 
 * Revision 4.0  91/09/05  11:57:47  system
 * Prototyping and cleanup plus fix to file selector code
 * 
*/

/****************************************************************************
* File:		aproto.h
*
* Description:	Function prototypes for assembly routines in ViewMAX III AES.
*
* Build Info:	ndmake -f aes.mak
*
*****************************************************************************/

#include <stdlib.h>		/* for min(), max(), abs() etc	*/
#include <mem.h> 		/* for memcpy(), memset(), etc	*/
#include <string.h>		/* for strcpy(), strlen(), etc	*/

#include "fruntime.h"

/* gemdosif.a86 */

extern	VOID  __DOS( void );
extern	VOID  __EXEC( void );
extern	VOID  cli( void );
extern	VOID  sti( void );
extern	VOID  takeerr( void );
extern	VOID  giveerr( void );
extern  VOID  takecpm( void );
extern	VOID  givecpm( void );
extern	VOID  retake( void );
extern	VOID  setdsss( UDA* );
extern	VOID  supret( WORD );
extern	WORD  far_call(LONG, LONG);
extern	WORD  drawrat( WORD, WORD );
extern	WORD  far_bcha();
extern	WORD  far_mcha();
extern	WORD  justretf();

/* gemstart.a86 */

extern	WORD  pgmld(WORD, BYTE*, LONG*, UWORD*);
extern	VOID  start( void );

/* longasm.a86  */

extern	LONG  LLCS( void );

/* gemasm.a86   */

extern	VOID  savestat( UDA * );
extern	VOID  switchto( UDA * );
extern	VOID  dsptch( void );
extern	VOID  psetup( PD *p, VOID(*proc)() );
extern	VOID  gotopgm( void );

/* gsx2.a86     */

extern	VOID  gsx2( void );
extern	LONG  mul_div( WORD, UWORD, WORD );
extern	VOID  i_lptr1( LONG );
extern	VOID  m_lptr2( VOID* );


/* end of aproto.h */

