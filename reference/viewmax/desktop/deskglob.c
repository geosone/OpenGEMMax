/****************************************************************************
*   Copyright 1999, Caldera Thin Client Systems, Inc.                       *
*   This software is licensed under the GNU Public License.                 *
*   See LICENSE.TXT for further information.                                *
*                                                                           *
*   Historical Copyright                                                    *
*                                                                           *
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
* $Header: g:/groups/panther/dsk/rcs/deskglob.c 4.2 92/04/10 13:40:22 sbc Exp $
* $Log:	deskglob.c $
 * Revision 4.2  92/04/10  13:40:22  sbc
 * Rm redundant preferences vars. Create new struct PREFS
 * 
 * Revision 4.1  91/11/07  15:51:42  anderson
 * Removed some unused global variables.
 * 
 * Revision 3.1  91/08/19  16:40:19  system
 * ViewMAX 2 sources
 * 
* Revision 3.2  91/06/04  13:02:37  sbc
* misc housekeeping and other ravings...
* 
* Revision 3.1  91/05/16  14:45:22  fontes
* Separate branch for Beta bug fixes, separate from split-mode windows
* 
* Revision 2.1.1.4  91/04/17  12:02:13  anderson
* Changed definition of gl_icons in oder to make it FAR data.
* 
* Revision 2.1.1.3  91/04/08  12:11:05  fontes
* Add some globals.
* 
* Revision 2.1.1.2  91/03/25  14:19:54  anderson
* Converted to Medium model, prototyped, and generally cleaned up.
* 
*****************************************************************************
Date	Who	SPR#	Comments
-------	-------	----	-------------------------------------------------------
910327	RSF		Add in edit_formIdx and edit_formObj
******************************************************************************/

/****************************************************************************
* File:		deskglob.c
*
* Description:	
*
* Build Info:	ndmake -f vm2.mak
*
* Overview:	
*  
*****************************************************************************/


#include "shell.h"


GLOBAL ICONBLK FAR	*gl_icons;

GLOBAL	GLOBES	G;

GLOBAL WORD	form_editObj;
GLOBAL WORD	form_editIdx;

GLOBAL PREFS	prefs ;				/* preferences	*/

/*
 *	deskglob.c
 */
