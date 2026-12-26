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
* $Header: m:/davinci/users//groups/panther/dsk/rcs/shell.h 4.4 92/02/19 16:05:40 sbc Exp $
* $Log:	shell.h $
 * Revision 4.4  92/02/19  16:05:40  sbc
 * remove NO_CLRICN_IMPL define
 * 
 * Revision 4.3  92/01/31  16:38:29  sbc
 * remove include for infodef.h
 * 
 * Revision 4.2  92/01/29  12:03:15  sbc
 * rename desktop.h to viewmax.h
 * 
 * Revision 4.1  92/01/06  13:13:17  anderson
 * Color icon work from Becky.
 * 
 * Revision 3.1  91/08/19  16:30:13  system
 * ViewMAX 2 sources
 * 
* Revision 3.4  91/06/11  10:30:44  sbc
* use conditional compiles for all code dealing with Help alerts
* or CUA-type radio buttons and check boxes.
* 
* Revision 3.3  91/06/05  12:58:05  sbc
* rename dos.h to deskdos.h to avoid conflict with turbo's dos.h
* 
* Revision 3.2  91/06/04  13:01:34  sbc
* misc housekeeping and other ravings...
* 
* Revision 3.1  91/05/16  14:47:42  fontes
* Separate branch for Beta bug fixes, separate from split-mode windows
* 
* Revision 2.1.1.2  91/03/25  14:41:29  anderson
* Converted to medium model, prototyped, and generally cleaned up.
* 
*****************************************************************************/

/****************************************************************************
* File:		shell.h
*
* Description:	
*
* Build Info:	ndmake -f vm2.mak
*
* Overview:	
*  
*****************************************************************************/

#include <ctype.h>
#include <stdlib.h>
#include <stdio.h>
#include <io.h>
#include <string.h>
#include "fruntime.h"

#include "portab.h"	/* Portability definitions	*/
#include "machine.h"	/* Compiler dependencies	*/
#include "gsxdefs.h"	/* GSX				*/
#include "obdefs.h"	/* Objects	*/
#include "viewmax.h"	/* RSC generated defines	*/
#if HELP_ALERTS
#include "viewhelp.h"	/* VIEWHELP.RSC defines		*/
#endif
#include "deskdos.h"	/* DOS error codes etc...	*/
#include "deskfpd.h"	/* File handling defines	*/
#include "deskwin.h"	/* Window handling		*/
#include "deskapp.h"	/* .APP specifics		*/
#include "gembind.h"	/* GEM bindings			*/
#include "deskbind.h"	/* Global data			*/
#include "proto.h"	/* Function prototypes		*/


/*
 *	EOF:	shell.h
 */
