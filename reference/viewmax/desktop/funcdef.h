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
* $Header: m:/davinci/users//groups/panther/dsk/rcs/funcdef.h 3.1 91/08/19 16:33:48 system Exp $
* $Log:	funcdef.h $
 * Revision 3.1  91/08/19  16:33:48  system
 * ViewMAX 2 sources
 * 
* Revision 3.3  91/06/04  13:36:09  sbc
* misc ravings: housekeeping.
* 
* 
* Revision 3.2  91/05/20  17:05:59  fontes
* C-E trees: tag management completed
* 
* Revision 3.1  91/05/16  14:47:35  fontes
* Separate branch for Beta bug fixes, separate from split-mode windows
* 
* Revision 2.1.1.2  91/03/25  14:41:04  anderson
* Converted to medium model, prototyped, and generally cleaned up.
* 
*****************************************************************************/

/****************************************************************************
* File:		funcdef.h
*
* Description:	
*
* Build Info:	ndmake -f vm2.mak
*
* Overview:	
*  
*****************************************************************************/


#define	OPEN_WORKSTATION	1
#define	CLOSE_WORKSTATION	2
#define	CLEAR_WORKSTATION	3
#define	UPDATE_WORKSTATION	4

#define	ESCAPE			5


#define	POLYLINE		6
#define	POLYMARKER		7
#define	TEXT			8
#define	FILLED_AREA		9
#define	CELL_ARRAY		10

#define	GDP			11

#define	CHAR_HEIGHT		12
#define	CHAR_UP_VECT		13
#define	SET_COLOR_REP		14
#define	S_LINE_TYPE		15
#define	S_LINE_WIDTH		16
#define	S_LINE_COLOR		17
#define	S_MARK_TYPE		18
#define	S_MARK_SCALE		19
#define	S_MARK_COLOR		20
#define	SET_FONT		21
#define	S_TEXT_COLOR		22
#define	S_FILL_STYLE		23
#define	S_FILL_INDEX		24
#define	S_FILL_COLOR		25
#define	INQUIRE_COLOR_REP	26
#define	INQ_CELL_ARRAY		27

#define	LOCATOR_INPUT		28
#define	VALUATOR_INPUT		29
#define	CHOICE_INPUT		30	
#define	STRING_INPUT		31
#define	SET_WRITING_MODE	32

#define	SET_INPUT_MODE		33

#define GET_GTEXT_ATTRS		38
#define	ST_TEXT_ALIGNMENT	39

#define	OPEN_VWORKSTATION	100
#define	CLOSE_VWORKSTATION	101
#define	EXTENDED_INQUIRE	102
#define	CONTOUR_FILL		103

#define	ST_FILLPERIMETER	104
#define	ST_TXT_DISPLAY_MODE	105
#define	ST_TXT_STYLE		106
#define	ST_CH_HEIGHT		107
#define	RET_PIXEL_VALUE		108

#define	COPY_RASTER_FORM	109
#define	TRANSFORM_FORM		110
#define	ST_CUR_FORM		111
#define	ST_UD_FILL_PATTERN	112
#define ST_UD_LINE_STYLE	113
#define	FILL_RECTANGLE		114

#define	LOC_MULTIWAIT		115
#define	I_TEXT_EXTENT		116
#define	I_TEXT_WIDTH		117
#define	TIM_VECX		118

#define	COPY_ALPHA_TEXT		119
#define	ALTER_ALPHA_TEXT	120
#define	TRAN_RASTER_FORM	121

#define	SHOW_CUR		122
#define	HIDE_CUR		123
#define	MOUSE_ST		124
#define	BUT_VECX		125
#define	MOT_VECX		126
#define	CUR_VECX		127
#define KEY_SHST		128
#define	TEXT_CLIP		129


/*
 *	EOF:	funcdef.h
 */
