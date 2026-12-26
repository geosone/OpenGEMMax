; converted from GEMOBJOP.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	GEMOBJOP.A86		12/06/84-02/08/85 	Don Heiskell	*/
;/*
;*       Copyright 1999, Caldera Thin Clients, Inc.                      
;*       This software is licenced under the GNU Public License.         
;*       Please see LICENSE.TXT for further information.                 
;*                                                                       
;*                  Historical Copyright  
;*	-------------------------------------------------------------
;*	GEM Application Environment Services		  Version 3.0
;*	Serial No.  XXXX-0000-654321		  All Rights Reserved
;*	Copyright (C) 1986			Digital Research Inc.
;*	-------------------------------------------------------------
;*/
;
;

EXIT		equ	4
DEFAULT		equ	2
INDIRECT	equ	0100h
;
treeoff	equ	4
treeseg	equ	6
obj	equ	8
pspec	equ	10
pstate	equ	12
ptype	equ	14
pflags	equ	16
pt	equ	18
pth	equ	20	
;
ob_next		equ	0
ob_head		equ	2
ob_tail		equ	4
ob_type		equ	6
ob_flags	equ	8
ob_state	equ	10
ob_spec		equ	12
ob_x		equ	16
ob_y		equ	18
ob_width	equ	20
ob_height	equ	22
;
;
;
fld_off		equ	10
;
;
	.code
		public	obaddr
;
;	see GEMOBJOP.C
;
obaddr:
	push	bp
	mov	bp,sp
	push	es
	les	di,[bp+treeoff]	;load the offset and seg of tree
	mov	ax,[bp+obj]	;get the obj index
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * obj )
	mov	bx,[bp+fld_off]
	add	di,bx		; add in field offset
	mov	dx,es		; result DX:AX (seg:off) as wcc expects a long
	mov	ax,di
	pop	es
	pop	bp
	ret
;
;
;
		public	ob_sst
;
;	see GEMOBJOP.C
;
ob_sst:
	push	bp
	mov	bp,sp
	push	es
	les	di,[bp+treeoff]	;load the offset and seg of tree
	mov	ax,[bp+obj]	;get the obj index
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * obj )
;pt->g_w = tmp.obj_width
	mov	si,[bp+pt]	;get the pointer to pt[x,y,w,h]
	mov	ax,es:[di+ob_width]	;get the width
	mov[si+4], ax		;store the width off pt
;pt->g_h = tmp.obj_height
	mov	ax,es:[di+ob_height]	;get the height
	mov[si+6], ax		;store the height off pt
;*pflags = tmp.ob_flags
	mov	si,[bp+pflags]		;get the pfags pointer
	mov	ax,es:[di+ob_flags]	;get pflags data
	mov	[si],ax			;store the data
; if (*plags & INDIRECT )
;     *pspec = LLGET( tmp.ob_spec )
; else
;     *pspec = tmp.ob_spec		
	mov	si,[bp+pspec]		;get the pspec dest ptr
	and	ax, INDIRECT		
	mov	ax,es:ob_spec+[di+2]	; if not indirect then *pspec = ob_spec
	mov	bx,es:[di+ob_spec]
	jz	not_indirect
	push	es			; if indirect then *pspec=[ob_spec]
	mov	es,ax
	mov 	ax,es:[bx+2]
	mov	bx,es:[bx]
	pop	es
not_indirect:
	mov	[si], bx		; *pspec = offset of ob_spec
	mov[si+2], ax		; *pspec+2 = segment of ob_spec
	mov	dx, ax			; save segment of pspec
; *pstate = tmp.ob_state
	mov	si,[bp+pstate]		; get the ptstate pointer
	mov	ax, es:[di+ob_state]	; get the state data
	mov	[si], ax
; *ptype = tmp.ob_type & 0x00ff
	mov	si,[bp+ptype]		; get the ptype pointer
	mov	bx, es:[di+ob_type]
	and	bx, 00ffh
	mov	[si], bx
; th = 0
	xor	cx,cx			; cx = th = 0
; switch( *ptype )
	sub	bx,20			; make it 0 relative
	jc	ob_below_20
	cmp	bx, 12
	jg	ob_below_20 
	shl	bx,1
	call[bx+ob_case]
; if (th >128 )
;     th -= 256
ob_below_20:
	cmp	cx, 128
	jle	th_less_th_128
	sub	cx, 256
th_less_th_128:
; *pth = th
	mov	si,[bp+pth]
	mov	[si], cx
;return LBYTE3 ( pspec )
	xor	ax,ax
	mov	al,dh
	pop	es
	pop	bp
	ret	
; case G_TITLE
;	th = 1
;	break
G_TITLE:
	inc	cx		;make cx = 1
	ret
; case G_TEXT
;	th = LWGET( *pspec + 22 )
;	break
G_TEXT:
	mov	si,[bp+pspec]	; get pspec pointer
	push	es
	les	bx, [si]	; get the long pointer
	mov	cx, es:[bx+22]
	pop	es
	ret
; case G_BOX
;	th = LBYTE2(pspec)
;	break
G_BOX:
	mov	cl,dl
	ret
; case G_BUTTON
;	th--
;	if ( *pflags & EXIT )
;	    th--
;	if ( *pflags & DEFAULT )
;	    th--
;	break
G_BUTTON:
	dec	cx
	mov	si,[bp+pflags]
	mov	ax, [si]
	test	ax, EXIT
	jz	exit_not_set
	dec	cx
exit_not_set:
	test	ax, DEFAULT
	jz	default_not_set
	dec	cx
default_not_set:
	ret
; case G_USERDEF
;	break
;
G_USERDEF:
	ret

	.data
ob_case	dw	offset	G_BOX		;G_BOX OBJECT
	dw	offset	G_TEXT		;G_TEXT OBJECT
	dw	offset	G_TEXT		;G_BOX TEXT OBJECT
	dw	offset	G_USERDEF	;G_IMAGE OBJECT
	dw	offset	G_USERDEF	;G_USERDEF OBJECT
	dw	offset	G_BOX		;G_IBOX OBJECT
	dw	offset	G_BUTTON	;G_BUTTON OBJECT
	dw	offset	G_BOX		;G_BOXCHAR OBJECT
	dw	offset	G_USERDEF	;G_STRING OBJECT
	dw	offset	G_TEXT		;G_FTEXT OBJECT
	dw	offset	G_TEXT		;G_FBOXTEXT OBJECT
	dw	offset	G_USERDEF	;G_ICON OBJECT
	dw	offset	G_TITLE		;G_TITLE OBJECT
	dw	offset	G_USERDEF	;G_NO OBJECT
	dw	offset	G_USERDEF	;G_NO OBJECT
	dw	offset	G_USERDEF	;G_NO OBJECT
;
;
HIDETREE	equ	0080h
;
;
this_	equ	8
llast	equ	10
routine	equ	12
startx	equ	14
starty	equ	16
maxdep	equ	18
;
	.code
		public	everyobj
;
;
;
exit_everyobj:
	pop	es
	pop	bp
	ret
everyobj:
	push	bp
	mov	bp,sp
	push	es
;x[0] = startx
	mov	ax,[bp+startx]
	mov	x, ax
;y[0] = starty
	mov	ax,[bp+starty]
	mov	y, ax
;convert max depth to compare with depth, a word ptr
	mov	bx,[bp+maxdep]
	shl	bx,1
	mov[bp+maxdep], bx
;depth = 1
	mov	bx, 2		; bx = depth = 1
	mov	dx,[bp+this_]	; dx = this_
	les	si,[bp+treeoff]	;load the offset and seg of tree
	mov	di, si
	mov	ax, dx
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * this_ )
;child:
;if ( this_ == llast )
;    return
child:
	cmp	dx,[bp+llast]
	jz	exit_everyobj
;x[depth] = x[depth-1] + lwget( ob_x( this_ ) )
	mov	ax,es:[di+ob_x]
	add	ax, x[bx+-2]
	mov[bx+x], ax
;y[depth] = y[depth-1] + lwget( ob_y( this_ ))
	mov	ax,es:[di+ob_y]
	add	ax, y[bx+-2]
	mov[bx+y], ax
;(*routine) (tree, this_, x[depth], y[depth] )	
	push	di		; save current ob ptr
	push	bx		; save depth
	push	word ptr[bx+y]
	push	word ptr[bx+x]
	push	dx
	push	es
	push	si
	mov	bx,[bp+routine]
	call	bx
	pop	si
	pop	es
	pop	dx
	pop	ax
	pop	ax
	pop	bx
	pop	di
;tmp1 = lwget( ob_head( this_ ))
	mov	cx, es:[di+ob_head]
;if ( tmp1 != NIL )
	mov	ax, cx
	inc	ax
	jz	sibling
;if ( !(lwget ( ob_flags(this_)) & hidetree ) &&
;		( depth <= maxdep ) )
	mov	ax, es:[di+ob_flags]
	and	ax, HIDETREE
	jnz	sibling
	cmp	bx,[bp+maxdep]
	jg	sibling
; depth++
; this_ = tmp1;
; goto child
	inc	bx
	inc	bx
	mov 	dx, cx
	mov	di, si			;update di to eq tree offset
	mov	ax, dx
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * this_ )
	jmp short	child
;sibling:		
sibling:
;tmp1 = lwget( ob_next( this_ )
	mov	di, si			;update di to eq tree offset
	mov	ax, dx
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * this_ )
sibling_1:
	mov	cx, es:[di+ob_next]
;if ( (tmp1 == llast) || (this_ == ROOT ) )
;    return
	cmp	cx,[bp+llast]
	jz	everyobj_exit
	cmp	dx, 0
	jz	everyobj_exit
;if ( lwget( ob_tail( tmp1)) != this_ )
;    this_ = tmp1
;    goto child
	mov	di, si			;update di to eq tree offset
	mov	ax, cx
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * this_ )
	mov	ax, es:[di+ob_tail]
	cmp	ax, dx
	mov	dx, cx
	jz	sibling_loop
	jmp	child
;depth--
;this_ = tmp1
;goto sibling
sibling_loop:
	dec	bx
	dec	bx
	jmp short	sibling_1
everyobj_exit:
	pop	es
	pop	bp
	ret
	.data
x	dw 8 dup (?)
y	dw 8 dup (?)
;
;
;treeoff	equ	4
;treeseg	equ	6
;obj		equ	8
pnobj		equ	10
;
	.code
	public		get_par
;
;
;
get_par:
	push	bp
	mov	bp,sp
	push	es
	mov	dx,[bp+obj]		; dx = obj
	les	si,[bp+treeoff]		;load the offset and seg of tree
;
;pobj = obj;
;
	mov	bx, dx			; bx = pobj
;
;nobj = NIL;
;
	mov	cx, 0ffffh
;
;if (obj == ROOT)
;  pobj = NIL;
;
	cmp	dx, 0
	jnz	gp_do
	mov	bx, 0ffffh
	jmp	gp_done
;
;else
;  do
;  {
;    obj = pobj;
;
gp_do:
	  mov	dx, bx
;
;	  pobj = LWGET(OB_NEXT(obj));
;
	mov	di, si
	mov	ax, dx
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * this_ )
	mov	bx,es:[di+ob_next]	;bx = pobj
;
;	  if (nobj == NIL)
;	    nobj = pobj;
;
	cmp	cx, 0ffffh
	jne	gp_tailchk
	mov	cx, bx
;
; } while ( (LWGET(OB_TAIL(pobj)) != obj) );
;
gp_tailchk:
	mov	di, si
	mov	ax, bx
	shl	ax,1
	shl	ax,1
	shl	ax,1		;find obj * 8 * 3
	add	di,ax
	add	di,ax
	add	di,ax		;find tree offset + ( 24 * this_ )
	mov	ax,es:[di+ob_tail]	;ax = tmpobj
	cmp	ax, dx
	jz	gp_done
	jmp	gp_do
;
;
gp_done:
;
;return(pobj);
;
	mov	ax, bx
;
;*pnobj = nobj;
;
	mov	bx,[bp+pnobj]
	mov	[bx], cx
	pop	es
	pop	bp
	ret
;
;
;
	end
