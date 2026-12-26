/****************************************************************************
*   Copyright 1999, Caldera Thin Client Systems, Inc.                       *
*   This software is licensed under the GNU Public License.                 *
*   See LICENSE.TXT for further information.                                *
*                                                                           *
*   Historical Copyright                                                    *
*                                                                           *
*
*   Copyright (c) 1985,1991  Digital Research Inc.  All rights reserved.    *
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
* $Header: m:/davinci/users//groups/panther/dsk/rcs/deskrsrc.c 3.1 91/08/19 16:37:15 system Exp $
* $Log:	deskrsrc.c $
 * Revision 3.1  91/08/19  16:37:15  system
 * ViewMAX 2 sources
 * 
* Revision 3.2  91/06/04  13:07:53  sbc
* misc housekeeping and other ravings...
* 
* Revision 3.1  91/05/16  14:45:09  fontes
* Separate branch for Beta bug fixes, separate from split-mode windows
* 
* Revision 2.1.1.2  91/03/25  14:18:43  anderson
* Converted to Medium model, prototyped, and generally cleaned up.
* 
*****************************************************************************/

/****************************************************************************
* File:		deskrsrc.c
*
* Description:	
*
* Build Info:	ndmake -f vm2.mak
*
* Overview:	
*  
*****************************************************************************/


#include "shell.h"

#define R_STRING 5

GLOBAL	BYTE	gl_lngstr[256];


/****************************************************************
 *
 ****************************************************************/
BYTE *ini_str(WORD stnum)
{
char far *	pString ;

    rsrc_gaddr( R_STRING, stnum, (TREE *)&pString );
    fstrcpy( (char far *)gl_lngstr, pString );
    return( gl_lngstr );
}


/*
 *	deskrsrc.c
 */
