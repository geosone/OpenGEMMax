/****************************************************************************
*   Copyright 1999, Caldera Thin Client Systems, Inc.                       *
*   This software is licensed under the GNU Public License.                 *
*   See LICENSE.TXT for further information.                                *
*                                                                           *
*   Historical Copyright                                                    *
*                                                                           *
*   Copyright (c) 1985,1991,1992 Digital Research Inc.			    *
*   All rights reserved.						    *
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
* $Header: m:/davinci/users//groups/panther/dsk/rcs/gembind.c 3.4 92/03/26 14:43:30 sbc Exp $
* $Log:	gembind.c $
 * Revision 3.4  92/03/26  14:43:30  sbc
 * WNODEs and PNODEs to far ptrs. Also merge in RSF's changes
 * 
 * Revision 3.5  92/03/20  20:18:16  Fontes
 * Do all bmp file processing in VM
 * 
 * Revision 3.4  92/03/20  15:48:51  Fontes
 * Merged from Susan, March 18
 * 
 * Revision 3.3  92/03/12  13:58:26  rsf
 * Merge in RSF's changes for icons on desktop and (LONG) => (TREE).
 * 
 * Revision 3.2  92/02/27  15:32:15  rsf
 * Communication and display of chosen background image
 * 
 * Revision 3.1  91/08/19  16:39:57  system
 * ViewMAX 2 sources
 * 
* Revision 3.5  91/08/15  17:27:28  fontes
* Additional fixes vis-a-vis mouse state
* 
* Revision 3.4  91/08/15  11:51:40  sbc
* change graf_mouse() to return the previous mouse state. Institute a
* new global, cur_mouse_state, that is set in graf_mouse(). Change
* form_alert() to turn the mouse on if it is off prior to displaying
* an alert.
* 
* Revision 3.3  91/06/06  14:55:11  whf
* folded appl_write() back in for use in fun_msg()
* 
* Revision 3.2  91/06/04  13:03:24  sbc
* misc housekeeping and other ravings...
* 
* Revision 3.1  91/05/16  14:42:45  fontes
* Separate branch for Beta bug fixes, separate from split-mode windows
* 
* Revision 2.1.1.4  91/04/25  13:53:42  whf
* Added xgrf_color() call
* 
* Revision 2.1.1.3  91/04/08  12:17:16  fontes
* Re-activate some routines needed by File Find.
* 
* Revision 2.1.1.2  91/03/25  15:47:48  anderson
* Converted to medium model, prototyped, and generally cleaned up.
* 
* Revision 2.1.1.2  91/03/25  14:19:34  anderson
* Converted to Medium model, prototyped, and generally cleaned up.
* 
Date	Who	SPR#	Comments
-------	-------	----	-----------------------------------------------------
910425	WHF		Added xgrf_color() call
910327	RSF		Re-instate form_button and form_keybd.
910325	RSF		Made objc_edit available.
910321	RSF		Change definition of global.
*****************************************************************************/

/****************************************************************************
* File:		gembind.c
*
* Description:	
*
* Build Info:	ndmake -f vm2.mak
*
* Overview:	
*  
*****************************************************************************/


#include "shell.h"

#define CTRL_CNT	3

MLOCAL BYTE		ctrl_cnts[] =
{
/* Application Manager		*/
	0, 1, 0, 			/* func 010		*/
	2, 1, 1, 			/* func 011		*/
	2, 1, 1, 			/* func 012		*/
	0, 1, 1, 			/* func 013		*/
	2, 1, 1, 			/* func 014		*/
	1, 1, 1, 			/* func 015		*/
	2, 1, 0, 			/* func 016		*/
	0, 0, 0, 			/* func 017		*/
	0, 0, 0, 			/* func 008		*/
	0, 1, 0, 			/* func 019		*/
/* Event Manager		*/
	0, 1, 0, 			/* func 020		*/
	3, 5, 0, 			/* func 021		*/
	5, 5, 0, 			/* func 022		*/
	0, 1, 1, 			/* func 023		*/
	2, 1, 0, 			/* func 024		*/
	16, 7, 1,	 		/* func 025		*/
	2, 1, 0, 			/* func 026		*/
	0, 0, 0, 			/* func 027		*/
	0, 0, 0, 			/* func 028		*/
	0, 0, 0, 			/* func 009		*/
/* Menu Manager			*/
	1, 1, 1, 			/* func 030		*/
	2, 1, 1, 			/* func 031		*/
	2, 1, 1, 			/* func 032		*/
	2, 1, 1, 			/* func 033		*/
	1, 1, 2, 			/* func 034		*/
	1, 1, 1, 			/* func 005		*/
	1, 1, 0, 			/* func 006		*/
	2, 1, 0, 			/* func 007		*/
	0, 0, 0, 			/* func 008		*/
	0, 0, 0, 			/* func 009		*/
/* Object Manager		*/
	2, 1, 1, 			/* func 040		*/
	1, 1, 1, 			/* func 041		*/
	6, 1, 1, 			/* func 042		*/
	4, 1, 1, 			/* func 043		*/
	1, 3, 1, 			/* func 044		*/
	2, 1, 1, 			/* func 045		*/
	4, 2, 1, 			/* func 046		*/
	8, 1, 1, 			/* func 047		*/
	0, 0, 0, 			/* func 048		*/
	0, 0, 0, 			/* func 049		*/
/* Form Manager			*/
	1, 1, 1, 			/* func 050		*/
	9, 1, 1, 			/* func 051		*/
	1, 1, 1, 			/* func 002		*/
	1, 1, 0, 			/* func 003		*/
	0, 5, 1, 			/* func 004		*/
	3, 3, 1, 			/* func 005		*/
	2, 2, 1, 			/* func 006		*/
	0, 0, 0, 			/* func 007		*/
	0, 0, 0, 			/* func 008		*/
	0, 0, 0, 			/* func 009		*/
/* Process Manager		*/
	2, 2, 2, 			/* func 060		*/
	3, 1, 2, 			/* func 061		*/
	1, 1, 0, 			/* func 062		*/
	1, 3, 0, 			/* func 063		*/
	0, 0, 1, 			/* func 064		*/
	0, 0, 0, 			/* func 065		*/
	1, 1, 0, 			/* func 066		*/
	1, 1, 0, 			/* func 067		*/
	0, 0, 0, 			/* func 008		*/
	0, 0, 0, 			/* func 009		*/
/* Graphics Manager	*/
	4, 3, 0, 			/* func 070		*/
	8, 3, 0, 			/* func 071		*/
	6, 1, 0, 			/* func 072		*/
	8, 1, 0, 			/* func 073		*/
	8, 1, 0, 			/* func 074		*/
	4, 1, 1, 			/* func 075		*/
	3, 1, 1, 			/* func 076		*/
	0, 5, 0, 			/* func 077		*/
	1, 1, 1, 			/* func 078		*/
	0, 5, 0, 			/* func 009		*/
/* Scrap Manager		*/
	0, 1, 1, 			/* func 080		*/
	0, 1, 1, 			/* func 081		*/
	0, 0, 0, 			/* func 082		*/
	0, 0, 0, 			/* func 083		*/
	0, 0, 0, 			/* func 084		*/
	0, 0, 0, 			/* func 005		*/
	0, 0, 0, 			/* func 006		*/
	0, 0, 0, 			/* func 007		*/
	0, 0, 0, 			/* func 008		*/
	0, 0, 0, 			/* func 009		*/
/* fseler Manager		*/
	0, 2, 2, 			/* func 090		*/
	0, 0, 0, 			/* func 091		*/
	0, 0, 0, 			/* func 092		*/
	0, 0, 0, 			/* func 003		*/
	0, 0, 0, 			/* func 004		*/
	0, 0, 0, 			/* func 005		*/
	0, 0, 0, 			/* func 006		*/
	0, 0, 0, 			/* func 007		*/
	0, 0, 0, 			/* func 008		*/
	0, 0, 0, 			/* func 009		*/
/* Window Manager		*/
	5, 1, 0, 			/* func 100		*/
	5, 1, 0, 			/* func 101		*/
	1, 1, 0, 			/* func 102		*/
	1, 1, 0, 			/* func 103		*/
	2, 5, 0, 			/* func 104		*/
	6, 1, 0, 			/* func 105		*/
	2, 1, 0, 			/* func 106		*/
	1, 1, 0, 			/* func 107		*/
	6, 5, 0, 			/* func 108		*/
	0, 0, 0, 			/* func 009		*/
/* Resource Manager		*/
	0, 1, 1, 			/* func 110		*/
	0, 1, 0, 			/* func 111		*/
	2, 1, 0, 			/* func 112		*/
	2, 1, 1, 			/* func 113		*/
	1, 1, 1, 			/* func 114		*/
	0, 0, 0, 			/* func 115		*/
	0, 0, 0, 			/* func 006		*/
	0, 0, 0, 			/* func 007		*/
	0, 0, 0, 			/* func 008		*/
	0, 0, 0, 			/* func 009		*/
/* Shell Manager		*/
	0, 1, 2, 			/* func 120		*/
	3, 1, 2, 			/* func 121		*/
	1, 1, 1, 			/* func 122		*/
	1, 1, 1, 			/* func 123		*/
	0, 1, 1, 			/* func 124		*/
	0, 1, 2, 			/* func 125		*/
	0, 1, 2, 			/* func 126		*/
	0, 1, 2, 			/* func 127		*/
	0, 0, 0, 			/* func 128		*/
	0, 0, 0, 			/* func 129		*/
/* eXtended GRAPhics Manager	*/
	0, 0, 0, 			/* func 130		*/
	0, 0, 0, 			/* func 131		*/
	5, 0, 0, 			/* func 132		*/
	1, 0, 1 			/* func 133		*/

};


typedef struct gemblkstr
{
	LONG		gb_pcontrol;
	LONG		gb_pglobal;
	LONG		gb_pintin;
	LONG		gb_pintout;
	LONG		gb_padrin;
	LONG		gb_padrout;		
} GEMBLK;

extern WORD		form_editObj;
extern WORD		form_editIdx;

MLOCAL GEMBLK		gb;
MLOCAL UWORD		control[C_SIZE];
GLOBAL GM_GLOB		global;
MLOCAL UWORD		int_in[I_SIZE];
MLOCAL UWORD		int_out[O_SIZE];
MLOCAL LONG		addr_in[AI_SIZE];
MLOCAL LONG		addr_out[AO_SIZE];

LONG   		ad_g;	/* (hca: not MLOCAL, passed to gem(), deskstar.a86) */

WORD		cur_mouse_state = M_ON ;	/* current mouse state	*/
						/* RSF: on by default	*/

/*
 *  Called:  wind_update() in gembind.c
 */     
MLOCAL	WORD
gem_if(opcode)
	WORD		opcode;
{
	WORD		i;
	BYTE		*pctrl;

	control[0] = opcode;

	pctrl = &ctrl_cnts[(opcode - 10) * 3];
	for(i=1; i<=CTRL_CNT; i++)
	  control[i] = *pctrl++;

	gem(ad_g);
	return((WORD) RET_CODE );
}


	WORD
appl_init()
{
	gb.gb_pcontrol = ADDR((BYTE *) &control[0]); 
	gb.gb_pglobal = ADDR((BYTE *) &global);
	gb.gb_pintin = ADDR((BYTE *) &int_in[0]);
	gb.gb_pintout = ADDR((BYTE *) &int_out[0]);
	gb.gb_padrin = ADDR((BYTE *) &addr_in[0]);
	gb.gb_padrout = ADDR((BYTE *) &addr_out[0]);

	ad_g = ADDR((BYTE *) &gb);
	gem_if(APPL_INIT);
	return((WORD) RET_CODE );
}


	WORD
appl_exit()
{
	gem_if(APPL_EXIT);
	return( TRUE );
}


	WORD			/* Application Manager		*/
appl_write(rwid, length, pbuff)
	WORD		rwid;
	WORD		length;
	LONG		pbuff;
{
	AP_RWID = rwid;
	AP_LENGTH = length;
	AP_PBUFF = pbuff;
	return( gem_if(APPL_WRITE) );
}


/* (hca: unused)
* MLOCAL	WORD
* appl_read(rwid, length, pbuff)
* 	WORD		rwid;
* 	WORD		length;
* 	LONG		pbuff;
* {
* 	AP_RWID = rwid;
* 	AP_LENGTH = length;
* 	AP_PBUFF = pbuff;
* 	return( gem_if(APPL_READ) );
* }
* 
* 
* MLOCAL	WORD
* appl_find(pname)
* 	LONG		pname;
* {
* 	AP_PNAME = pname;
* 	return( gem_if(APPL_FIND) );
* }
* 
* 
* MLOCAL	WORD
* appl_tplay(tbuffer, tlength, tscale)
* 	LONG		tbuffer;
* 	WORD		tlength;
* 	WORD		tscale;
* {
* 	AP_TBUFFER = tbuffer;
* 	AP_TLENGTH = tlength;
* 	AP_TSCALE = tscale;
* 	return( gem_if(APPL_TPLAY) );
* }
* 
* 
* 
* MLOCAL	WORD
* appl_trecord(tbuffer, tlength)
* 	LONG		tbuffer;
* 	WORD		tlength;
* {
* 	AP_TBUFFER = tbuffer;
* 	AP_TLENGTH = tlength;
* 	return( gem_if(APPL_TRECORD) );
* }
*/

	WORD
appl_bvset(bvdisk, bvhard)
	UWORD		bvdisk;
	UWORD		bvhard;
{
	AP_BVDISK = bvdisk;
	AP_BVHARD = bvhard;
	return( gem_if(APPL_BVSET) );
}

					/* Event Manager		*/
/* (hca: unused)
* MLOCAL	UWORD
* evnt_keybd()
* {
* 	return((UWORD) gem_if(EVNT_KEYBD) );
* }
*/

	WORD
evnt_button(clicks, mask, state, pmx, pmy, pmb, pks)
	WORD		clicks;
	UWORD		mask;
	UWORD		state;
	UWORD		*pmx, *pmy, *pmb, *pks;
{
	B_CLICKS = clicks;
	B_MASK = mask;
	B_STATE = state;
	gem_if(EVNT_BUTTON);
	*pmx = EV_MX;
	*pmy = EV_MY;
	*pmb = EV_MB;
	*pks = EV_KS;
	return((WORD) RET_CODE);
}

/* (hca: unused)
* MLOCAL	WORD
* evnt_mouse(flags, x, y, width, height, pmx, pmy, pmb, pks)
* 	WORD		flags, x, y, width, height;
* 	WORD		*pmx, *pmy, *pmb, *pks;
* {
* 	MO_FLAGS = flags;
* 	MO_X = x;
* 	MO_Y = y;
* 	MO_WIDTH = width;
* 	MO_HEIGHT = height;
* 	gem_if(EVNT_MOUSE);
* 	*pmx = EV_MX;
* 	*pmy = EV_MY;
* 	*pmb = EV_MB;
* 	*pks = EV_KS;
* 	return((WORD) RET_CODE);
* }
* 
* 
* MLOCAL	WORD
* evnt_mesag(pbuff)
* 	LONG		pbuff;
* {
* 	ME_PBUFF = pbuff;
* 	return( gem_if(EVNT_MESAG) );
* }
*/

	WORD
evnt_timer(locnt, hicnt)
	UWORD		locnt, hicnt;
{
	T_LOCOUNT = locnt;
	T_HICOUNT = hicnt;
	return( gem_if(EVNT_TIMER) );
}


	WORD
evnt_multi(flags, bclk, bmsk, bst, m1flags, m1x, m1y, m1w, m1h, 
		m2flags, m2x, m2y, m2w, m2h, mepbuff,
		tlc, thc, pmx, pmy, pmb, pks, pkr, pbr )
	UWORD		flags, bclk, bmsk, bst;
	UWORD		m1flags, m1x, m1y, m1w, m1h;
	UWORD		m2flags, m2x, m2y, m2w, m2h;
	LONG		mepbuff;
	UWORD		tlc, thc;
	UWORD		*pmx, *pmy, *pmb, *pks, *pkr, *pbr;
{
	MU_FLAGS = flags;

	MB_CLICKS = bclk;
	MB_MASK = bmsk;
	MB_STATE = bst;

	MMO1_FLAGS = m1flags;
	MMO1_X = m1x;
	MMO1_Y = m1y;
	MMO1_WIDTH = m1w;
	MMO1_HEIGHT = m1h;

	MMO2_FLAGS = m2flags;
	MMO2_X = m2x;
	MMO2_Y = m2y;
	MMO2_WIDTH = m2w;
	MMO2_HEIGHT = m2h;

	MME_PBUFF = mepbuff;

	MT_LOCOUNT = tlc;
	MT_HICOUNT = thc;

	gem_if(EVNT_MULTI);

	*pmx = EV_MX;
	*pmy = EV_MY;
	*pmb = EV_MB;
	*pks = EV_KS;
	*pkr = EV_KRET;
	*pbr = EV_BRET;
	return((WORD) RET_CODE );
}


	WORD
evnt_dclick(rate, setit)
	WORD		rate, setit;
{
	EV_DCRATE = rate;
	EV_DCSETIT = setit;
	return( gem_if(EVNT_DCLICK) );
}


					/* Menu Manager			*/
	WORD
menu_bar(tree, showit)
	TREE		tree;
	WORD		showit;
{
	MM_ITREE = (LONG)tree;
	SHOW_IT = showit;
	return( gem_if(MENU_BAR) );
}


/* (hca: unused)
* MLOCAL	WORD
* menu_activate()
* {
* 	return( gem_if(MENU_ACTIVATE) );
* }
*/

	WORD
menu_icheck(tree, itemnum, checkit)
	TREE		tree;
	WORD		itemnum, checkit;
{
	MM_ITREE = (LONG)tree;
	ITEM_NUM = itemnum;
	CHECK_IT = checkit;
	return( gem_if(MENU_ICHECK) );
}


	WORD
menu_ienable(tree, itemnum, enableit)
	TREE		tree;
	WORD		itemnum, enableit;
{
	MM_ITREE = (LONG)tree;
	ITEM_NUM = itemnum;
	ENABLE_IT = enableit;
	return( gem_if(MENU_IENABLE) );
}


	WORD
menu_tnormal(tree, titlenum, normalit)
	TREE		tree;
	WORD		titlenum, normalit;
{
	MM_ITREE = (LONG)tree;
	TITLE_NUM = titlenum;
	NORMAL_IT = normalit;
	return( gem_if( MENU_TNORMAL ) );
}


/* (hca: unused)
* MLOCAL	WORD
* menu_text(tree, inum, ptext)
* 	LONG		tree;
* 	WORD		inum;
* 	LONG		ptext;
* {
* 	MM_ITREE = tree;
* 	ITEM_NUM = inum;
* 	MM_PTEXT = ptext;
* 	return( gem_if( MENU_TEXT ) );
* }
* 
* MLOCAL	WORD
* menu_register(pid, pstr)
* 	WORD		pid;
* 	LONG		pstr;
* {
* 	MM_PID = pid;
* 	MM_PSTR = pstr;
* 	return( gem_if( MENU_REGISTER ) );
* }
* 
* 
* MLOCAL	WORD
* menu_unregister(mid)
* 	WORD		mid;
* {
* 	MM_MID = mid;
* 	return( gem_if( MENU_UNREGISTER ) );
* }
*/

	WORD
menu_click(click, setit)
	WORD	click, setit;
{
	MN_CLICK = click;
	MN_SETIT = setit;
	return( gem_if( MENU_CLICK ));
}

					/* Object Manager		*/
	WORD
objc_add(tree, parent, child)
	TREE		tree;
	WORD		parent, child;
{
	OB_TREE = (LONG)tree;
	OB_PARENT = parent;
	OB_CHILD = child;
	return( gem_if( OBJC_ADD ) );
}


/* (hca: unused)
* MLOCAL	WORD
* objc_delete(tree, delob)
* 	LONG		tree;
* 	WORD		delob;
* {
* 	OB_TREE = tree;
* 	OB_DELOB = delob;
* 	return( gem_if( OBJC_DELETE ) );
* }
*/

	WORD
objc_draw(tree, drawob, depth, xc, yc, wc, hc)
	TREE		tree;
	WORD		drawob, depth;
	WORD		xc, yc, wc, hc;
{
	OB_TREE = (LONG)tree;
	OB_DRAWOB = drawob;
	OB_DEPTH = depth;
	OB_XCLIP = xc;
	OB_YCLIP = yc;
	OB_WCLIP = wc;
	OB_HCLIP = hc;
	return( gem_if( OBJC_DRAW ) );
}


	WORD
objc_find(tree, startob, depth, mx, my)
	TREE		tree;
	WORD		startob, depth, mx, my;
{
	OB_TREE = (LONG)tree;
	OB_STARTOB = startob;
	OB_DEPTH = depth;
	OB_MX = mx;
	OB_MY = my;
	return( gem_if( OBJC_FIND ) );
}


	WORD
objc_order(tree, mov_obj, newpos)
	TREE		tree;
	WORD		mov_obj, newpos;
{
	OB_TREE = (LONG)tree;
	OB_OBJ = mov_obj;
	OB_NEWPOS = newpos;
	return( gem_if( OBJC_ORDER ) );
}


	WORD
objc_offset(tree, obj, poffx, poffy)
	TREE		tree;
	WORD		obj;
	WORD		*poffx, *poffy;
{
	OB_TREE = (LONG)tree;
	OB_OBJ = obj;
	gem_if(OBJC_OFFSET);
	*poffx = OB_XOFF;
	*poffy = OB_YOFF;
	return((WORD) RET_CODE );
}


	WORD
objc_edit(tree, obj, inchar, idx, kind)
 	TREE		tree;
 	WORD		obj;
 	WORD		inchar, *idx, kind;
{
 	OB_TREE = (LONG)tree;
 	OB_OBJ = obj;
 	OB_CHAR = inchar;
 	OB_IDX = *idx;
 	OB_KIND = kind;
 	gem_if( OBJC_EDIT );
 	*idx = OB_ODX;
 	return((WORD) RET_CODE );
}

	WORD
objc_change(tree, drawob, depth, xc, yc, wc, hc, newstate, redraw)
	TREE		tree;
	WORD		drawob, depth;
	WORD		xc, yc, wc, hc;
	WORD		newstate, redraw;
{
	OB_TREE = (LONG)tree;
	OB_DRAWOB = drawob;
	OB_DEPTH = depth;
	OB_XCLIP = xc;
	OB_YCLIP = yc;
	OB_WCLIP = wc;
	OB_HCLIP = hc;
	OB_NEWSTATE = newstate;
	OB_REDRAW = redraw;
	return( gem_if( OBJC_CHANGE ) );
}



					/* Form Manager			*/
	WORD
form_do(form, start)
	LONG		form;
	WORD		start;
{
	FM_FORM = form;
	FM_START = start;
	return( gem_if( FORM_DO ) );
}

/*----------------------------------------------------------------------*/
WORD form_dial( WORD dtype, WORD ix, WORD iy, WORD iw, WORD ih, 
			WORD x, WORD y, WORD w, WORD h)
{
	/* RSF: added in form_edit* for use by extended object routines */
	if( dtype == FMD_START )
	{
		form_editObj = 0;
		form_editIdx = -1;
	}

	FM_TYPE = dtype;
	FM_IX = ix;
	FM_IY = iy;
	FM_IW = iw;
	FM_IH = ih;
	FM_X = x;
	FM_Y = y;
	FM_W = w;
	FM_H = h;
	return( gem_if( FORM_DIAL ) );
} /* form_dial() */

/*----------------------------------------------------------------------*/
/* turn on the mouse if it's off.					*/
WORD form_alert( WORD defbut, LONG astring )
{
WORD	ret ;
WORD	prev_mouse = M_ON ;

    if ( cur_mouse_state == M_OFF )
	prev_mouse = graf_mouse( M_ON, 0L ) ;
    
    FM_DEFBUT = defbut;
    FM_ASTRING = astring;
    ret = gem_if( FORM_ALERT ) ;
    
    if ( prev_mouse == M_OFF )
	graf_mouse( M_OFF, 0L ) ;	
    
    return ret ;
    
} /* form_alert() */

	WORD
form_error(errnum)
	WORD		errnum;
{
	FM_ERRNUM = errnum;
	return( gem_if( FORM_ERROR ) );
}

	WORD
form_center(tree, pcx, pcy, pcw, pch)
	TREE		tree;
	WORD		*pcx, *pcy, *pcw, *pch;
{
	FM_FORM = (LONG)tree;
	gem_if(FORM_CENTER);
	*pcx = FM_XC;
	*pcy = FM_YC;
	*pcw = FM_WC;
	*pch = FM_HC;
	return((WORD) RET_CODE );
}


	WORD
form_keybd(form, obj, nxt_obj, thechar, pnxt_obj, pchar)
 	TREE		form;
 	WORD		obj;
 	WORD		nxt_obj;
 	WORD		thechar;
 	WORD		*pnxt_obj;
 	WORD		*pchar;
{
 	FM_FORM = (LONG)form;
 	FM_OBJ = obj;
 	FM_INXTOB = nxt_obj;
 	FM_ICHAR = thechar;
 	gem_if( FORM_KEYBD );
 	*pnxt_obj = FM_ONXTOB;
 	*pchar = FM_OCHAR;
 	return( RET_CODE );
}
 
 
	WORD
form_button(form, obj, clks, pnxt_obj)
 	TREE		form;
 	WORD		obj;
 	WORD		clks;
 	WORD		*pnxt_obj;
{
 	FM_FORM = (LONG)form;
 	FM_OBJ = obj;
 	FM_CLKS = clks;
 	gem_if( FORM_BUTTON );
 	*pnxt_obj = FM_ONXTOB;
 	return( RET_CODE );
}

/* 					/* Process Manager		*/
* MLOCAL	WORD
* proc_create(ibegaddr, isize, isswap, isgem, onum)
* 	LONG		ibegaddr, isize;
* 	WORD		isswap, isgem;
* 	WORD		*onum;
* {
* 	WORD	ret;
* 
* 	PR_IBEGADDR = ibegaddr;
* 	PR_ISIZE = isize;
* 	PR_ISSWAP = isswap;
* 	PR_ISGEM = isgem;
* 	ret = gem_if(PROC_CREATE);
* 	*onum = PR_ONUM;
* 	return(ret);
* }
* 
* MLOCAL	WORD
* proc_run(proc_num, isgraf, isover, pcmd, ptail)
* 	WORD		proc_num;
* 	WORD		isgraf, isover;
* 	LONG		pcmd, ptail;
* {
* 	PR_NUM = proc_num;
* 	PR_ISGRAF = isgraf;
* 	PR_ISOVER = isover;
* 	PR_PCMD = pcmd;
* 	PR_PTAIL = ptail;
* 	return( gem_if(PROC_RUN) );
* }
* 
* MLOCAL	WORD
* proc_delete(proc_num)
* 	WORD		proc_num;
* {
* 	PR_NUM = proc_num;
* 	return( gem_if(PROC_DELETE) );
* }
* 
* MLOCAL	WORD
* proc_info(num, oisswap, oisgem, obegaddr, ocsize, oendmem, ossize, ointtbl)
* 	WORD		num;
* 	WORD		*oisswap;
* 	WORD		*oisgem;
* 	LONG		*obegaddr;
* 	LONG		*ocsize;
* 	LONG		*oendmem;
* 	LONG		*ossize;
* 	LONG		*ointtbl;
* {
* 	WORD		ret;
* 
* 	PR_NUM = num;
* 	AOUT_LEN = 5;
* 	ret = gem_if(PROC_INFO);
* 	AOUT_LEN = 0;
* 	*oisswap = PR_OISSWAP;
* 	*oisgem = PR_OISGEM;
* 	*obegaddr = PR_OBEGADDR;
* 	*ocsize = PR_OCSIZE;
* 	*oendmem = PR_OENDMEM;
* 	*ossize = PR_OSSIZE;
* 	*ointtbl = PR_OITBL;
* 	return(ret);
* }
* 
* MLOCAL	LONG
* proc_malloc(csize, adrcsize)
* 	LONG		csize;
* 	LONG		*adrcsize;
* {
* 	PR_IASIZE = csize;
* 	AOUT_LEN = 2;
* 	gem_if(PROC_MALLOC);	
* 	*adrcsize = PR_OCSIZE;
* 	AOUT_LEN = 0;
* 	return(PR_OBEGADDR);
* }
* 
* MLOCAL	WORD
* proc_switch(pid)
* 	WORD		pid;
* {
* 	PR_NUM = pid;
* 	return(gem_if(PROC_SWITCH));
* }
* 
* 
* MLOCAL	WORD
* proc_shrink(pid)
* 	WORD		pid;
* {
* 	PR_NUM = pid;
* 	return(gem_if(PROC_SHRINK));
* }
*/
					/* Graphics Manager		*/
	WORD
graf_rubbox(xorigin, yorigin, wmin, hmin, pwend, phend)
	WORD		xorigin, yorigin;
	WORD		wmin, hmin;
	WORD		*pwend, *phend;
{
	GR_I1 = xorigin;
	GR_I2 = yorigin;
	GR_I3 = wmin;
	GR_I4 = hmin;
	gem_if( GRAF_RUBBOX );
	*pwend = GR_O1;
	*phend = GR_O2;
	return((WORD) RET_CODE );
}


/* (hca: unused)
* MLOCAL	WORD
* graf_dragbox(w, h, sx, sy, xc, yc, wc, hc, pdx, pdy)
* 	WORD		w, h;
* 	WORD		sx, sy;
* 	WORD		xc, yc, wc, hc;
* 	WORD		*pdx, *pdy;
* {
* 	GR_I1 = w;
* 	GR_I2 = h;
* 	GR_I3 = sx;
* 	GR_I4 = sy;
* 	GR_I5 = xc;
* 	GR_I6 = yc;
* 	GR_I7 = wc;
* 	GR_I8 = hc;
* 	gem_if( GRAF_DRAGBOX );
* 	*pdx = GR_O1;
* 	*pdy = GR_O2;
* 	return((WORD) RET_CODE );
* }
*/

	WORD
graf_mbox(w, h, srcx, srcy, dstx, dsty)
	WORD		w, h;
	WORD		srcx, srcy, dstx, dsty;
{
	GR_I1 = w;
	GR_I2 = h;
	GR_I3 = srcx;
	GR_I4 = srcy;
	GR_I5 = dstx;
	GR_I6 = dsty;
	return( gem_if( GRAF_MBOX ) );
}


/*	WORD
graf_growbox(orgx, orgy, orgw, orgh, x, y, w, h)
	WORD		orgx, orgy, orgw, orgh;
	WORD		x, y, w, h;
{
	GR_I1 = orgx;
	GR_I2 = orgy;
	GR_I3 = orgw;
	GR_I4 = orgh;
	GR_I5 = x;
	GR_I6 = y;
	GR_I7 = w;
	GR_I8 = h;
	return( gem_if( GRAF_GROWBOX ) );
}
*/

/*	WORD
graf_shrinkbox(orgx, orgy, orgw, orgh, x, y, w, h)
	WORD		orgx, orgy, orgw, orgh;
	WORD		x, y, w, h;
{
	GR_I1 = orgx;
	GR_I2 = orgy;
	GR_I3 = orgw;
	GR_I4 = orgh;
	GR_I5 = x;
	GR_I6 = y;
	GR_I7 = w;
	GR_I8 = h;
	return( gem_if( GRAF_SHRINKBOX ) );
}
*/

/* (hca: unused)
* MLOCAL	WORD
* graf_watchbox(tree, obj, instate, outstate)
* 	LONG		tree;
* 	WORD		obj;
* 	UWORD		instate, outstate;
* {
* 	GR_TREE = tree;
* 	GR_OBJ = obj;
* 	GR_INSTATE = instate;
* 	GR_OUTSTATE = outstate;
* 	return( gem_if( GRAF_WATCHBOX ) );
* }
*/

	WORD
graf_slidebox(tree, parent, obj, isvert)
	TREE		tree;
	WORD		parent;
	WORD		obj;
	WORD		isvert;
{
	GR_TREE = (LONG)tree;
	GR_PARENT = parent;
	GR_OBJ = obj;
	GR_ISVERT = isvert;
	return( gem_if( GRAF_SLIDEBOX ) );
}


	WORD
graf_handle(pwchar, phchar, pwbox, phbox)
	WORD		*pwchar, *phchar;
	WORD		*pwbox, *phbox;
{
	gem_if(GRAF_HANDLE);
	*pwchar = GR_WCHAR ;
	*phchar = GR_HCHAR;
	*pwbox = GR_WBOX;
	*phbox = GR_HBOX;
	return((WORD) RET_CODE);
}

/*----------------------------------------------------------------------*/
/* Returns previous mouse state. Sets cur_mouse_state.			*/
WORD graf_mouse( WORD m_number, LONG m_addr)
{
WORD	prev = cur_mouse_state ;

    if ( cur_mouse_state != m_number ) {
	
	GR_MNUMBER = m_number;
	GR_MADDR = m_addr;
	gem_if( GRAF_MOUSE ) ;
    }
    
    /* RSF: only keep track of ON/OFF, lest we go wildly astray due	*/
    /*		to changes between h-glass and arrow.			*/
    switch (m_number)
    {
    case M_ON:
    case M_OFF:
	    cur_mouse_state = m_number ;
	    break;
    }
    return prev ;
    
} /* graf_mouse() */


	void
graf_mkstate(pmx, pmy, pmstate, pkstate)
	WORD		*pmx, *pmy, *pmstate, *pkstate;
{
	gem_if( GRAF_MKSTATE );
	*pmx = GR_MX;
	*pmy = GR_MY;
	*pmstate = GR_MSTATE;
	*pkstate = GR_KSTATE;
}


					/* Scrap Manager		*/
/* (hca: unused)
* MLOCAL	WORD
* scrp_read(pscrap)
* 	LONG		pscrap;
* {
* 	SC_PATH = pscrap;
* 	return( gem_if( SCRP_READ ) );
* }
* 
* 
* MLOCAL	WORD
* scrp_write(pscrap)
* 	LONG		pscrap;
* {
* 	SC_PATH = pscrap;
* 	return( gem_if( SCRP_WRITE ) );
* }
* 
* 
* 					/* fseler Manager		*/
* MLOCAL	WORD
* fsel_input(pipath, pisel, pbutton)
* 	LONG		pipath, pisel;
* 	WORD		*pbutton;
* {
* 	FS_IPATH = pipath;
* 	FS_ISEL = pisel;
* 	gem_if( FSEL_INPUT );
* 	*pbutton = FS_BUTTON;
* 	return((WORD) RET_CODE );
* }
*/

					/* Window Manager		*/
	WORD
wind_create(kind, wx, wy, ww, wh)
	UWORD		kind;
	WORD		wx, wy, ww, wh;
{
	WM_KIND = kind;
	WM_WX = wx;
	WM_WY = wy;
	WM_WW = ww;
	WM_WH = wh;
	return( gem_if( WIND_CREATE ) );
}


	WORD
wind_open(handle, wx, wy, ww, wh)
	WORD		handle;
	WORD		wx, wy, ww, wh;
{
	WM_HANDLE = handle;
	WM_WX = wx;
	WM_WY = wy;
	WM_WW = ww;
	WM_WH = wh;
	return( gem_if( WIND_OPEN ) );
}


	WORD
wind_close(handle)
	WORD		handle;
{
	WM_HANDLE = handle;
	return( gem_if( WIND_CLOSE ) );
}


	WORD
wind_delete(handle)
	WORD		handle;
{
	WM_HANDLE = handle;
	return( gem_if( WIND_DELETE ) );
}


	WORD
wind_get(w_handle, w_field, pw1, pw2, pw3, pw4)
	WORD		w_handle;
	WORD		w_field;
	WORD		*pw1, *pw2, *pw3, *pw4;
{
	WM_HANDLE = w_handle;
	WM_WFIELD = w_field;
	gem_if( WIND_GET );
	*pw1 = WM_OX;
	*pw2 = WM_OY;
	*pw3 = WM_OW;
	*pw4 = WM_OH;
	return((WORD) RET_CODE );
}


	WORD
wind_set(w_handle, w_field, w2, w3, w4, w5)
	WORD		w_handle;	
	WORD		w_field;
	WORD		w2, w3, w4, w5;
{
	WM_HANDLE = w_handle;
	WM_WFIELD = w_field;
	WM_IX = w2;
	WM_IY = w3;
	WM_IW = w4;
	WM_IH = w5;
	return( gem_if( WIND_SET ) );
}


	WORD
wind_find(mx, my)
	WORD		mx, my;
{
	WM_MX = mx;
	WM_MY = my;
	return( gem_if( WIND_FIND ) );
}


	WORD
wind_update(beg_update)
	WORD		beg_update;
{
	WM_BEGUP = beg_update;
	return( gem_if( WIND_UPDATE ) );
}

	WORD
wind_calc(wctype, kind, x, y, w, h, px, py, pw, ph)
	WORD		wctype;
	UWORD		kind;
	WORD		x, y, w, h;
	WORD		*px, *py, *pw, *ph;
{
	WM_WCTYPE = wctype;
	WM_WCKIND = kind;
	WM_WCIX = x;
	WM_WCIY = y;
	WM_WCIW = w;
	WM_WCIH = h;
	gem_if( WIND_CALC );
	*px = WM_WCOX;
	*py = WM_WCOY;
	*pw = WM_WCOW;
	*ph = WM_WCOH;
	return((WORD) RET_CODE );
}

					/* Resource Manager		*/
	WORD
rsrc_load(rsname)
	LONG	rsname;
{
	RS_PFNAME = rsname;
	return( gem_if(RSRC_LOAD) );
}


/* (hca: unused)
* MLOCAL	WORD
* rsrc_free()
* {
* 	return( gem_if( RSRC_FREE ) );
* }
*/

	WORD
rsrc_gaddr(rstype, rsid, ptree)
	WORD		rstype;
	WORD		rsid;
	TREE *		ptree;
{
	RS_TYPE = rstype;
	RS_INDEX = rsid;
	gem_if(RSRC_GADDR);
	*ptree = (TREE)RS_OUTADDR;
	return((WORD) RET_CODE );
}


/* (hca: unused)
* MLOCAL	WORD
* rsrc_saddr(rstype, rsid, lngval)
* 	WORD		rstype;
* 	WORD		rsid;
* 	LONG		lngval;
* {
* 	RS_TYPE = rstype;
* 	RS_INDEX = rsid;
* 	RS_INADDR = lngval;
* 	return( gem_if(RSRC_SADDR) );
* }
* 
* 
* MLOCAL	WORD
* rsrc_obfix(tree, obj)
* 	LONG		tree;
* 	WORD		obj;
* {
* 	RS_TREE = tree;
* 	RS_OBJ = obj;
* 	return( gem_if(RSRC_OBFIX) );
* }
* 
* 
* 					/* Shell Manager		*/
* MLOCAL	WORD
* shel_read(pcmd, ptail)
* 	LONG		pcmd, ptail;
* {
* 	SH_PCMD = pcmd;
* 	SH_PTAIL = ptail;
* 	return( gem_if( SHEL_READ ) );
* }
*/

	WORD
shel_write(doex, isgr, iscr, pcmd, ptail)
	WORD		doex, isgr, iscr;
	LONG		pcmd, ptail;
{
	SH_DOEX = doex;
	SH_ISGR = isgr;
	SH_ISCR = iscr;
	SH_PCMD = pcmd;
	SH_PTAIL = ptail;
	return( gem_if( SHEL_WRITE ) );
}


/* (hca: unused)
* MLOCAL	WORD
* shel_get(pbuffer, len)
* 	LONG		pbuffer;
* 	WORD		len;
* {
* 	SH_PBUFFER = pbuffer;
* 	SH_LEN = len;
* 	return( gem_if( SHEL_GET ) );
* }
* 
* 
* MLOCAL	WORD
* shel_put(pdata, len)
* 	LONG		pdata;
* 	WORD		len;
* {
* 	SH_PDATA = pdata;
* 	SH_LEN = len;
* 	return( gem_if( SHEL_PUT ) );
* }
*/


	WORD
shel_find(ppath)
	LONG		ppath;
{
	SH_PATH = ppath;
	return( gem_if( SHEL_FIND ) );
}


	WORD
shel_envrn(ppath, psrch)
	LONG		ppath;
	LONG		psrch;
{
	SH_PATH = ppath;
	SH_SRCH = psrch;
	return( gem_if( SHEL_ENVRN ) );
}


/* (hca: unused)
* MLOCAL	WORD
* shel_rdef(lpcmd, lpdir)
* 	LONG		lpcmd;
* 	LONG		lpdir;
* {
* 	SH_LPCMD = lpcmd;
* 	SH_LPDIR = lpdir;
* 	return( gem_if( SHEL_RDEF ) );
* }
* 
* 
* MLOCAL	WORD
* shel_wdef(lpcmd, lpdir)
* 	LONG		lpcmd;
* 	LONG		lpdir;
* {
* 	SH_LPCMD = lpcmd;
* 	SH_LPDIR = lpdir;
* 	return( gem_if( SHEL_WDEF ) );
* }
*/

    WORD
devnt_multi( em )
    EVMULT  *em;			/* Event multistructure		    */
{
    MU_FLAGS = em->em_events;
    
    MB_CLICKS = em->em_bclk;
    MB_MASK = em->em_bmsk;
    MB_STATE = em->em_bst;
    
    MMO1_FLAGS = em->em_1inout;
    MMO1_X = em->em_1box.x;
    MMO1_Y = em->em_1box.y;
    MMO1_WIDTH = em->em_1box.w;
    MMO1_HEIGHT = em->em_1box.h;
    
    MMO2_FLAGS = em->em_2inout;
    MMO2_X = em->em_2box.x;
    MMO2_Y = em->em_2box.y;
    MMO2_WIDTH = em->em_2box.w;
    MMO2_HEIGHT = em->em_2box.h;
    
    MME_PBUFF = (LONG)((MSSG FAR *)(&em->em_msg));
    
    MT_LOCOUNT = LOWORD(em->em_time);
    MT_HICOUNT = HIWORD(em->em_time);
    
    gem_if(EVNT_MULTI);
    
    em->em_mstat.mst_x = EV_MX;
    em->em_mstat.mst_y = EV_MY;
    em->em_mstat.mst_b = EV_MB;
    em->em_mstat.mst_ks = EV_KS;
    em->em_key = EV_KRET;
    em->em_nclk = EV_BRET;
    return((WORD) RET_CODE );
}

	WORD
xgrf_color( WORD ccat, WORD fore, WORD back, WORD interior, WORD style )
{
	XGR_I1 = ccat;
	XGR_I2 = fore;
	XGR_I3 = back;
	XGR_I4 = interior;
	XGR_I5 = style;
	return( gem_if( XGRF_COLOR ) );
}

	WORD
xgrf_dtimage(FDB FAR *image_name)
{
	XGR_IMAGE = (LONG)image_name;
	return( gem_if( XGRF_DTIMAGE ) );
}

/*
 *	gembind.c
 */
