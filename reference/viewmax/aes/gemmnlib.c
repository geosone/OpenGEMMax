/****************************************************************************
*   Copyright 1999, Caldera Thin Client Systems, Inc.                       *
*   This software is licensed under the GNU Public License                  *
*   For further information, please see LICENSE.TXT                         *
*                                                                           *
*   Historical Copyright                                                    *
*                                                                           *
*   Copyright (c) 1985, 1987, 1990, 1991, 1992  Digital Research Inc.	    *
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
* $Header: m:/davinci/users//groups/panther/aes/rcs/gemmnlib.c 4.4 92/03/26 14:48:13 sbc Exp $
* $Log:	gemmnlib.c $
 * Revision 4.4  92/03/26  14:48:13  sbc
 * Merge in RSF's changes
 * 
 * Revision 4.4  92/03/23  14:15:04  Fontes
 * Eliminate use of RTL toupper() function. Move define to viewapps.h
 * 
 * Revision 4.3  92/03/12  11:24:44  sbc
 * Merge in Keiko Hatamori's changes required for Double-Byte Character Support
 * 

*	911015 K.H	Add supporting double byte character set.	
*			(#if DBCS)					
*	911115 K.H	The system menu was fixed with a empty menu,	
*			when no accessory was existing.			
*	911126 K.H	Optimized for ViewMAX. (#if GEM)		

 * Revision 4.2  92/02/27  15:22:22  rsf
 * Conversion to medium model. Replace GEM.H with VIEWRUN.H
 * 
 * Revision 4.2  92/01/27  16:11:35  Fontes
 * LONG -> TREE for trees, plus some cleanup and commenting
 * 
 * Revision 4.1  92/01/03  13:17:00  Fontes
 * Susan's cleanup
 * 
 * Revision 4.0  91/09/05  11:41:05  system
 * Prototyping and cleanup plus fix to file selector
 * 
 *	Add keyboard navigation of menus	Jan/90		jfl
 *	Account for drop-shadows on menus	06/June/90	jfl
 *	910313 WHF	Converted to TurboC				
 *	910502 RSF	Clean up warnings				
****************************************************************************/

#include "portab.h"
#include "machine.h"
#include "struct.h"
#include "basepage.h"
#include "obdefs.h"
#include "gemlib.h"
#include "gemkeybd.h"
#include "viewapps.h"
#include "cproto.h"
#include "aproto.h"

EXTERN WORD	gl_width;
EXTERN WORD	gl_hbox;
EXTERN GRECT	gl_rzero;
EXTERN GRECT	gl_rmenu;

EXTERN WORD	gl_wchar;
EXTERN WORD	gl_hchar;

EXTERN WORD	appl_msg[];
EXTERN PD	*ctl_pd;
EXTERN MOBLK	gl_ctwait;

EXTERN WORD	button;
EXTERN WORD	gl_mnclick;

GLOBAL TREE	gl_mntree;
GLOBAL PD	*gl_mnppd;

GLOBAL LONG	desk_acc[NUM_DESKACC];
GLOBAL PD	*desk_ppd[NUM_DESKACC];
GLOBAL TREE	menu_tree[NUM_PDS];

#define	NUM_ALTS	('Z'-'A')+1

GLOBAL BYTE	menu_cuts[NUM_ALTS];
GLOBAL BYTE	menu_order[NUM_ALTS];

GLOBAL UWORD	short_keys[NUM_ALTS]={
		0x1E00,	/* ALT_A  */
		0x3000,	/* ALT_B  */
		0x2E00,	/* ALT_C  */
		0x2000,	/* ALT_D  */
		0x1200,	/* ALT_E  */
		0x2100,	/* ALT_F  */
		0x2200,	/* ALT_G  */
		0x2300,	/* ALT_H  */
		0x1700,	/* ALT_I  */
		0x2400,	/* ALT_J  */
		0x2500,	/* ALT_K  */
		0x2600,	/* ALT_L  */
		0x3200,	/* ALT_M  */
		0x3100,	/* ALT_N  */
		0x1800,	/* ALT_O  */
		0x1900,	/* ALT_P  */
		0x1000,	/* ALT_Q  */
		0x1300,	/* ALT_R  */
		0x1F00,	/* ALT_S  */
		0x1400,	/* ALT_T  */
		0x1600,	/* ALT_U  */
		0x2F00,	/* ALT_V  */
		0x1100,	/* ALT_W  */
		0x2D00,	/* ALT_X  */
		0x1500,	/* ALT_Y  */
		0x2C00	/* ALT_Z  */
};

GLOBAL BYTE	menu_name[17];

GLOBAL BYTE	*desk_str[NUM_DESKACC] = 
{
	"  0345678901234567890",
	"  1345678901234567890",
#if GEM	    
	"  2345678901234567890",
	"  3345678901234567890",
	"  4345678901234567890",
	"  5345678901234567890",
	"  6345678901234567890",
	"  7345678901234567890",
	"  8345678901234567890"
};
#else /* GEM */
	"  2345678901234567890",
};
#endif /* GEM */

GLOBAL WORD	gl_dacnt;
GLOBAL WORD	gl_dabox;
GLOBAL TREE	gl_datree;

GLOBAL OBJECT	M_DESK[3+NUM_DESKACC];

MLOCAL	WORD
menu_sub(TREE *ptree, WORD ititle)
{
	TREE		tree;
	WORD		imenu;
	WORD		i;

	tree = *ptree;
						/* correlate title #	*/
						/*   to menu subtree #	*/
	imenu = (tree+THEMENUS)->ob_head ;
	for (i=ititle-THEACTIVE; i>1; i--)
	  imenu = (tree+imenu)->ob_next ;
						/* special case desk acc*/
	if (imenu == gl_dabox)	
	{
	  *ptree = gl_datree;
	  imenu = 0;
	}

	return(imenu);
}



MLOCAL	VOID
menu_fixup( void )
{
	REG OBJECT	*pob;
	GRECT		t;
	WORD		i, cnt, st, desktitle, imenu, offw;
	GRECT		ta, dt, tmp;
	TREE		tree;

	if ( (tree = gl_mntree) == 0x0L )
	  return;

	w_nilit(3 + NUM_DESKACC, &M_DESK[0]);
						
	gl_dabox = (tree+THEMENUS)->ob_head ;
	gl_datree = (TREE)ADDR( pob = &M_DESK[ROOT] );
	desktitle = (tree+THEACTIVE)->ob_head ;
	ob_relxywh(tree, desktitle, &dt);
	ob_relxywh(tree, THEACTIVE, &ta);

	if (dt.g_x == 0x0)
	{
	  offw = dt.g_w;

	  dt.g_w = 9 * gl_wchar; 
	  dt.g_x = gl_width - dt.g_w - ta.g_x - ta.g_x;
	  ta.g_w = (dt.g_x - ta.g_x) + dt.g_w - 1;
	  ob_setxywh(tree, THEACTIVE, &ta);
	  ob_setxywh(tree, desktitle, &dt);
	  i = desktitle;
						
	  while ( (i = (tree+i)->ob_next ) > desktitle )
	  {
	    ob_relxywh(tree, i, &tmp);
	    tmp.g_x -= offw;
	    ob_setxywh(tree, i, &tmp);
	    imenu = menu_sub(&tree, i);
	    ob_relxywh(tree, imenu, &tmp);
	    tmp.g_x -= offw;
	    ob_setxywh(tree, imenu, &tmp);
	  }
	}
						/* fix up desk root	*/
	pob->ob_type = G_BOX;
	pob->ob_state = pob->ob_flags = SHADOWED;
	pob->ob_spec = 0x00FF1100L;
	ob_actxywh(tree, gl_dabox, (GRECT*)&pob->ob_x);
	pob->ob_x = gl_width - pob->ob_width - ta.g_x;

	cnt = (gl_dacnt) ? (2 + gl_dacnt) : 1;

						/* fix up links		*/
	pob->ob_head = 1;
	pob->ob_tail = cnt;
						/* build up desk items	*/
	ob_relxywh(tree, gl_dabox + 1, &t);
	for(i=1; i<=cnt; i++)
	{
	  pob = &M_DESK[i];
	  pob->ob_next = i+1;
	  pob->ob_type = G_STRING;
	  pob->ob_state = pob->ob_flags = 0x0;
	  if (i > 2)
	  {
	    st = i-3;
	    while( !desk_acc[st] )
	      st++;
	    pob->ob_spec = desk_acc[st];
	  }
	  else
	    pob->ob_spec = (tree+(gl_dabox+i))->ob_spec ;
	  memmove( (GRECT*)&pob->ob_x, &t, sizeof(GRECT) );
	  t.g_y += gl_hchar;
	}
						/* link back to root	*/
	pob->ob_next = 0;
						/* fix up size		*/
	M_DESK[ROOT].ob_height = t.g_y;
						/* fix up disabled line	*/
	M_DESK[2].ob_state = DISABLED;
}


	VOID	/* Find shortcuts for objects that are the parent's children */
menu_keys(tree,parent)
	REG TREE	tree;
	WORD		parent;
{
WORD		child, n;
BYTE FAR *	string_addr;
OBJECT far *	pChild ;

	for( n=0 ; n<NUM_ALTS ; n++ ){
	  menu_cuts[n]=FALSE;	/* Zero out previous menu */
	  menu_order[n]=FALSE;
	}
	child = (tree+parent)->ob_head; /* Start with 1st child */
	pChild = tree + child ;
	n=0;
	while( child && child!=parent ){ /* Go till we run out of siblings */
	  string_addr = (BYTE FAR *)(pChild->ob_spec); /* RSF typecast */
	  while( *string_addr /* look for eg _F for ALT-F etc...*/
	  	&& !( pChild->ob_state & DISABLED) ){ /* only if enabled */
#if DBCS
	    if (dbcs_lead(*string_addr) && *(string_addr+1))
		string_addr+=2;
	    else
#endif /* DBCS */
	    if( *string_addr=='_' ){
	      string_addr++;
	      if( (toupper(*string_addr))-'A' <= NUM_ALTS )
		menu_cuts[(toupper(*string_addr))-'A']=child;
	    }
	    else
	      string_addr++;
	  }
	  if( !( pChild->ob_state & DISABLED) )
	    menu_order[n++]=child;
	  child = pChild->ob_next ;
	  pChild = tree + child ;
	}
}


/*
*	Change a mouse-wait rectangle based on an object's size.
*/
MLOCAL	VOID
rect_change(TREE tree, MOBLK *prmob, WORD iob, WORD x)
{
	ob_actxywh(tree, iob, (GRECT*)&prmob->m_x);
	prmob->m_out = x;
}



/*
*	Routine to change the state of a particular object.  The
*	change in state will not occur if the object is disabled
*	and the chkdisabled parameter is set.  The object will
*	be drawn with its new state only if the dodraw parameter
*	is set.
*/

	UWORD
do_chg(tree, iitem, chgvalue, dochg, dodraw, chkdisabled)
	REG TREE	tree;			/* tree that holds item	*/
	WORD		iitem;			/* item to affect	*/
	REG UWORD	chgvalue;		/* bit value to change	*/
	WORD		dochg;			/* set or reset value	*/
	WORD		dodraw;			/* draw resulting change*/
	WORD		chkdisabled;		/* only if item enabled	*/
{
	REG UWORD	curr_state;

	curr_state = (tree+iitem)->ob_state ;
	if ( (chkdisabled) &&
	     (curr_state & DISABLED) 
	     || iitem==NIL )
	  return(FALSE);
	
	if ( dochg )
	  curr_state |= chgvalue;
	else
	  curr_state &= ~chgvalue;

	if (dodraw)
	  gsx_sclip(&gl_rzero);
	
	ob_change(tree, iitem, curr_state, dodraw);
	return(TRUE);
}


/*
*	Routine to set and reset values of certain items if they
*	are not the current item
*/
MLOCAL	WORD
menu_set(TREE tree, REG WORD last_item, WORD cur_item, WORD setit)
{
	if ( (last_item != NIL) &&
	     (last_item != cur_item) )
	{
	  return( do_chg( tree, last_item, SELECTED, setit, TRUE, TRUE) );
	}
	return(FALSE);
}

/*
*	Routine to save or restore the portion of the screen underneath
*	a menu tree.  This involves BLTing out and back
*	the data that was underneath the menu before it was pulled
*	down.
*/
MLOCAL	VOID
menu_sr(WORD saveit, REG TREE tree, WORD imenu)
{
	GRECT		t;
						/* do the blit to save	*/
						/*   or restore		*/
	gsx_sclip(&gl_rzero);	
	ob_actxywh(tree, imenu, &t);
	t.g_x -= MTH;
	t.g_w += 5*MTH;	/* Account for a drop shadow */
	t.g_h += 5*MTH;
	if (saveit)
	  bb_save(&t);
	else
	  bb_restore(&t);
}


/*
*	Routine to pull a menu down.  This involves saving the data
*	underneath the menu and drawing in the proper menu sub-tree.
*/
MLOCAL	WORD
menu_down(REG WORD ititle)
{
	TREE		tree;
	REG WORD	imenu;

	tree = gl_mntree;
	imenu = menu_sub(&tree, ititle);
					/* draw title selected	*/
	if ( do_chg(gl_mntree, ititle, SELECTED, TRUE, TRUE, TRUE) )
	{
						/* save area underneath	*/
						/*   the menu		*/
	  menu_sr(TRUE, tree, imenu);
						/* draw all items in menu */
	  ob_draw(tree, imenu, MAX_DEPTH);
	}
	return(imenu);
}


	WORD
find_shortcut( key )
	WORD key;
{
WORD n;

	n=toupper( (key & 0x00FF) );	/* 1st look for a non ALT key */
	if( n>='A' && n<='Z' ){
	  if( menu_cuts[n-'A'] )
	    return( menu_cuts[n-'A'] );	/* Return object index for shortcut */
	  else
	    return( NIL );
	}
	for( n=0 ; short_keys[n]!=key && n<NUM_ALTS+1 ; n++ );
	if( n==NUM_ALTS+1 ) return( NIL );	/* Not ALT_A to Z */
	if( menu_cuts[n] )
	  return( menu_cuts[n] );	/* Return object index for shortcut */
	return( NIL );
}


/* direction is TRUE for forward, FALSE for back */

MLOCAL	WORD
menu_item_find( WORD direction, WORD cur_item )
{
WORD n;
	if( cur_item==NIL || menu_order[0]==0 ){
	  if( menu_order[0]==0 )
	    return( NIL );	/* If no items at all return NIL */
	  else{
	    if( direction )
	      return( menu_order[0] ); /* If no current item return the 1st one */
	    else{
	      for( n=0 ; menu_order[n+1] ; n++ );
	      return( menu_order[n] );	/* Or the last */
	    }
	  }
	}
	       	
	for( n=0 ; n<NUM_ALTS && menu_order[n] && menu_order[n]!=cur_item ; n++ );
	if( direction ){
	  if( n==NUM_ALTS || menu_order[n+1]==0 ) 
	    return( menu_order[0] );
	  else
	    return( menu_order[n+1] );	/* Wrap at last item to 1st item */
	}
	else{
	  if( n==0 )	/* at 1st item wrap to last */
	    for( n=0 ; n<NUM_ALTS && menu_order[n] ; n++ );
	  if( n==NUM_ALTS ) n++;
	  return( menu_order[n-1] );
	}
}

	WORD
mn_do(ptitle, pitem, key)
	WORD		*ptitle, *pitem, key;
{
	REG TREE	tree;
	LONG		buparm;
	TREE		cur_tree;
	TREE		last_tree;
	WORD		mnu_flags, done;
	REG WORD	cur_menu, cur_item, last_item;
	WORD		cur_title, last_title;
	UWORD		ev_which = 0;	/* (RSF) Init var */
	MOBLK		p1mor, p2mor;
	WORD		menu_state, theval;
	WORD		rets[6];
MLOCAL	WORD	hi_title=NIL;	/* Remembers highlighted title */
MLOCAL	WORD	hi_item=NIL;	/* Remembers highlighted item */
							/* initially wait to	*/
						/*   go into the active	*/
						/*   part of the bar	*/
						/*   or the button state*/
						/*   to change		*/
						/*   or out of the bar	*/
						/*   when nothing is	*/
						/*   down		*/
	menu_state = INBAR;

	done = FALSE;
	buparm = 0x00010101L;
	cur_title = cur_menu = cur_item = NIL;
	cur_tree = tree = gl_mntree;
	
	while (!done)
	{
						/* assume menustate is	*/
						/*   the OUTTITLE case	*/
	  mnu_flags = MU_KEYBD | MU_BUTTON | MU_M1;
	  last_tree = tree;
	  last_item = cur_title;
	  theval = TRUE;
						/* switch on menu state	*/
	  switch (menu_state)
	  {
	    case INBAR:
	    case OUTTITLE:	/* We want events when a current title is */
	    	mnu_flags |= MU_M2;	/* moved out of as well as into */
		last_item = THEBAR;
		break;
	    case INBARECT:
		mnu_flags |= MU_M2;
		last_item = cur_menu;
		theval = FALSE;
		if (last_item == 0)
		  last_tree = gl_datree;
		break;
	    case OUTITEM:
		last_tree = cur_tree;
		last_item = cur_item;
		buparm = (button & 0x0001) ? 0x00010100L : 0x00010101L;
		break;
	  }
						/* set up rects. to	*/
						/*   wait for		*/
	  if (last_item == NIL)
	    last_item = THEBAR;

	  if (mnu_flags & MU_M2)
	  {
	    rect_change(last_tree, &p2mor, last_item, theval);
	    last_tree = tree;
	    last_item = THEACTIVE;
	    theval = FALSE;
	  }
	  if( !(ev_which & MU_KEYBD) )
	    rect_change(last_tree, &p1mor, last_item, theval);

	  rets[5] = 0;
	  if( key ){	/* If a keystroke was passed in then fake a */
	    ev_which = MU_KEYBD;	/* keyboard event	*/
	    rets[4]=key;
	    hi_title=NIL;
	    hi_item=NIL;
	    key=0;
	  }
	  else		/* Wait for something to happen */
	    ev_which = ev_multi(mnu_flags, &p1mor, &p2mor, 0x0L,
				buparm, 0x0L, (UWORD*)rets);

						/* if its a button and	*/
	 					/*   not in a title then*/
						/*   done else flip state*/
	  if ( ev_which & MU_BUTTON )
	  {
	    if ( (menu_state != OUTTITLE) &&
	           ((buparm & 0x00000001) || (gl_mnclick != 0)) )
	      done = TRUE;
	    else
	      buparm ^= 0x00000001;
	  }

	  if ( !done )
	  {
						/* save old values	*/
	    last_title = cur_title;
	    last_item = cur_item;
						/* see if over the bar	*/
	    if( (ev_which&MU_KEYBD) ){ /* If a keyboard event  */
	      if( menu_state==INBAR ){
	        menu_keys( gl_mntree, THEACTIVE ); /* Find shortcuts for titles */
		if( rets[4]==FUN_10 )	/* Desk menu? */
		    cur_title = menu_item_find( TRUE, NIL );
		else{				/* Was the key a shortcut? */
		  if( rets[4]==FUN_1 )	/* Last, (help) menu */
		    cur_title = menu_item_find( FALSE, NIL );
		  else
		    cur_title = find_shortcut( rets[4] ); 
	        }
		rets[5]=1; /* No equivalent to click-on-menu with keybd */
	      }/* menu_state==INBAR */		 
	      else goto get_item; /* Go drop a menu */
	    }
	    else	/* Is the mouse over a title? */
	      cur_title = ob_find( tree, THEACTIVE, 1, rets[0], rets[1] );

	    if( (cur_title != NIL) && (cur_title != THEACTIVE) )
	    {
	      menu_set(tree, hi_title, cur_title, FALSE);
	      hi_title=cur_title;
	      menu_set(tree, hi_title, FALSE, TRUE);
	      menu_state = OUTTITLE;
	      if ( ((gl_mnclick == 0) || (rets[5] == 1)) )
	        cur_item = NIL;
	      else
	        cur_title = last_title;
	    }
	    else
	    {
get_item:
	      cur_title = last_title;
	      					/* if menu never shown	*/
						/*  nothing selected.	*/
	      if (cur_menu == NIL)
	        cur_title = NIL;
						/* if nothing selected	*/
						/*  get out.		*/
	      if (cur_title == NIL)
	      {
		menu_state = INBAR;
		done = TRUE;
	      }
	      else
	      {
		if( ev_which & MU_KEYBD ){
		  menu_set(cur_tree, hi_item, FALSE, FALSE );
		  switch( rets[4] ){
		    case R_ARR:	/* Next menu? */
		      menu_keys( gl_mntree, THEACTIVE );
		      hi_title = cur_title = menu_item_find( TRUE, cur_title );
		      hi_item = cur_item = NIL;
		      break;
		    case L_ARR:   /* Previous menu? */
		      menu_keys( gl_mntree, THEACTIVE );
		      hi_title = cur_title = menu_item_find( FALSE, cur_title );
		      hi_item = cur_item = NIL;
		      break;
		    case U_ARR:
		      hi_item = cur_item = menu_item_find( FALSE, hi_item );
		      break;
		    case D_ARR:
		      hi_item = cur_item = menu_item_find( TRUE, hi_item );
		      break;
		    case ENTER:
		      cur_item = hi_item;
		      hi_item = NIL;
		      done=TRUE;
		      break;
		    default: /* Was the key a shortcut? */
		      hi_item = cur_item = find_shortcut( rets[4] ); 
		      if( cur_item == NIL )
		        menu_state = INBAR;
		      hi_item = NIL;
		      done=TRUE;
		      break;
		  }
		  menu_set(cur_tree, hi_item, FALSE, TRUE );
		}
		else{
		  cur_item = ob_find(cur_tree, cur_menu, 1, rets[0], rets[1]);
		  if( cur_item!=NIL ){
		    menu_set(cur_tree, hi_item, FALSE, FALSE );
		    hi_item=cur_item; /* Let mouse override a keyboard selection */
		  }
		}
		
		if (cur_item != NIL )
		  menu_state = OUTITEM;
		else
		{
		  if ( cur_title!=NIL && 
			  (tree+cur_title)->ob_state & DISABLED )
		  {
		    menu_state = INBAR;
		    cur_title = NIL;
		    done = TRUE;
		  }
		  else
	            menu_state = INBARECT;
		}
	      }
	    }
	   
						/* unhilite old item	*/
	    menu_set(cur_tree, last_item, cur_item, FALSE);
						/* unhilite old title &	*/
						/*   pull up old menu	*/
	    if ( menu_set(tree, last_title, cur_title, FALSE) ){
	      menu_set(cur_tree, hi_item, cur_item, FALSE);
	      menu_sr(FALSE, cur_tree, cur_menu);
	    }				/* hilite new title & 	*/
						/*   pull down new menu	*/
	    if ( !done && menu_set(tree, cur_title, last_title, TRUE) )
	    {
	      cur_menu = menu_down(cur_title);
						/* special case desk acc*/
	      cur_tree = (cur_menu == 0) ? gl_datree : gl_mntree;
	      menu_keys( cur_tree, cur_menu );
	      				/* Find shortcuts for menu */
	      hi_item = cur_item = menu_item_find( TRUE, NIL );
					/* set default selected item */
	    }
	    menu_set(cur_tree, cur_item, last_item, TRUE);
	    menu_set(cur_tree, hi_item, cur_item, TRUE );
	  }
	}
						/* decide what should	*/
						/*   be cleaned up and	*/
						/*   returned		*/
	if( hi_title!=NIL )
	  menu_set(tree, hi_title, FALSE, FALSE);

	done = FALSE;
	if ( cur_title != NIL )
	{
	  menu_sr(FALSE, cur_tree, cur_menu);
	  if ( (cur_item != NIL) 
	       && ( do_chg( cur_tree, cur_item, SELECTED, FALSE, FALSE, TRUE) ) )
	  {
						/* only return TRUE when*/
						/*   item is enabled and*/
						/*   is not NIL		*/
	     do_chg( cur_tree, hi_item, SELECTED, FALSE, FALSE, TRUE );
	     *ptitle = cur_title;
	     *pitem = cur_item;
	     done = TRUE;
	  }
	  else{
	    do_chg(cur_tree, hi_item, SELECTED, FALSE, FALSE, TRUE );
	    do_chg( tree, cur_title, SELECTED, FALSE, TRUE, TRUE);
	  }
	}
	hi_item = NIL;
	hi_title = NIL;
	return(done);
}

/*
*	Routine to display the menu bar.  Clipping is turned completely
*	off so that this operation will be as fast as possible.  The
*	global variable gl_mntree which is used in CTLMGR88.C is also
*	set or reset.
*/
	VOID
mn_bar(tree, showit, pid)
	REG TREE	tree;
	WORD		showit;
	WORD		pid;
{
	PD		*p;
	
	p = fpdnm(NULLPTR, pid);
	
	if ( showit )
	{
	  gl_mnppd = p;
	  menu_tree[pid] = gl_mntree = tree;
	  menu_fixup();
	  menu_keys( gl_mntree, THEACTIVE ); /* Find shortcuts for titles */
	  (tree+1)->ob_width = gl_width - (tree+1)->ob_x ;
	  ob_actxywh(gl_mntree, THEACTIVE, (GRECT*)&gl_ctwait.m_x);
	  gsx_sclip(&gl_rzero);
	  ob_draw(gl_mntree, THEBAR, MAX_DEPTH);
	  gsx_cline(0, gl_hbox - 1, gl_width - 1, gl_hbox - 1);
	}
	else
	{
	  menu_tree[pid] = gl_mntree = 0x0L;
	  memmove( (GRECT*)&gl_ctwait.m_x, &gl_rmenu, sizeof(GRECT) );
	}
						/* make ctlmgr fix up	*/
						/*   the size of rect 	*/
						/*   its waiting for	*/
						/*   by sending fake key*/
	post_keybd(ctl_pd->p_cda, 0x0000);
}

/*
*	Routine to tell all desk accessories that the currently running
*	application is about to terminate.
*/
	VOID
mn_clsda()
{
	REG WORD	i;

	for (i=0; i<NUM_DESKACC; i++)
	{
	  if (desk_ppd[i])
	    ap_sendmsg(appl_msg, AC_CLOSE, desk_ppd[i], i, 0, 0, 0, 0);
	}
}

/*
*	Routine to register a desk accessory item on the menu bar.
*	The return value is the object index of the menu item that
*	was added.
*/
	WORD
mn_register(pid, pstr)
	REG WORD	pid;
	REG LONG	pstr;
{
	WORD		openda;
	WORD		len;
	BYTE		*ptmp;
						/* add desk acc. if room*/
	if ( (pid >= 0) &&
	     (gl_dacnt < NUM_DESKACC) )
	{
	  gl_dacnt++;
	  openda = 0;
	  while( desk_acc[openda] )
	    openda++;
	  desk_ppd[openda] = rlr;
	  desk_acc[openda] = ADDR(desk_str[openda]);

	  len = fstrlen( (BYTE FAR *)pstr);
	  fstrcpy((BYTE FAR *)desk_acc[openda], (BYTE FAR *)pstr);
	  ptmp = desk_str[openda] + len + 1;
	  while( *ptmp == ' ' )
	  {
	    *ptmp = NULL;
	    ptmp--;
	  } 
	  strcat( desk_str[openda], " " );

	  menu_fixup();
	  return(openda);
	}
	else
	  return(-1);
}	


/*
*	Routine to unregister a desk accessory item on the menu bar.
*/
	VOID
mn_unregister(da_id)
	WORD		da_id;
{
	WORD i, j;

	for (i = da_id; i<gl_dacnt-1; i++)
	{ 
	  for (j=0; j<22; j++)
	    *(desk_str[i]+j) = *(desk_str[i+1]+j);
	  desk_ppd[i] = desk_ppd[i+1];
	}
	gl_dacnt--;
	desk_ppd[gl_dacnt] = (PD *)0x0;
	desk_acc[gl_dacnt] = 0x0L;
	menu_fixup();
}	

/* gemmnlib.c */
