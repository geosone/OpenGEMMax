; converted from DESKSTAR.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	DESKSTAR.A86	05/03/84 - 06/09/85	Lee Lorenzen		*/
;	for 3.0		4/10/86			MDF
;
;
;/*
;*       Copyright 1999, Caldera Thin Clients, Inc.                      
;*       This software is licenced under the GNU Public License.         
;*       Please see LICENSE.TXT for further information.                 
;*              Historical Copyright                             
;*	-------------------------------------------------------------
;*	GEM Desktop					  Version 2.0
;*	Serial No.  XXXX-0000-654321		  All Rights Reserved
;*	Copyright (C) 1985			Digital Research Inc.
;*	-------------------------------------------------------------
;*/
;
; size of the global structure G:  sizeglo() in DESKGLOB.C (was the constant 7978h)
;
	.data
	extrn	_G:byte
	extrn _PROGEND:word		;/* link proend.obj last	*/
;
;
	.code
;
GEMENTRY 	equ	0efh
;
	PUBLIC	start
	PUBLIC	gem
	extrn	sizeglo:near
	PUBLIC	debug_run
	extrn	gemain:near
					;/*   this allows us to free	*/
					;/*   memory so the memory alloc*/
					;/*   in RSLIB.C will work	*/
;
start:
	cli
	mov	ax,seg stk
	mov	ds,ax
	mov	ss,ax
	mov	sp,offset stk
;
; zero out static uninitialized data
;
	mov	bx,es
	mov	es,ax
	mov	di,offset _G
	call	sizeglo			; ax = sizeof G
	mov	dx,ax			; keep it
	mov	cx,ax
	xor	ax,ax
	cld
	rep	stosb
	mov	es,bx
	sti
;
;	free up any memory we're not using
;		es points at our psp
;
	mov	bx,0			;get our psp address
	mov	ax,es			;es has our psp
	mov	PARABEG,ax
	mov	ax,offset _PROGEND
	add	ax,dx			; plus the size of G
	add	ax,15
	mov	cl,4
	shr	ax,cl
	mov	cx,ax			; cx = our data size in paragraphs
	mov	bx,ds
	add	bx,cx
	mov	PARAEND,bx
;
;
free_ex:
	mov	ax,PARABEG
	mov	es,ax
	mov	bx,PARAEND
	sub	bx,ax
	mov	ah,4ah
	int	21h
	mov	dx,offset memerrmsg
	jc	errormsg
;
;
;
; check for presence of GEMVDI before calling the application
;
	push	es
	xor	ax,ax
	mov	es,ax
	mov	bx,es:[3bch]
	mov	ax,es:[3beh]
	mov	es,ax
	mov	di,2
	add	di,bx
	mov	si,offset gemaesmsg
	mov	cx,6
	rep	cmpsb
	pop	es
	jz	runapplication
	mov	dx,offset gemaesmsg
errormsg:
	mov	ah,9
	int	21h
	mov	dx,offset terminmsg
	mov	ah,9
	int	21h
	jmp	terminate
runapplication:
;
;       These next eight lines will change the window title under Win9x to
;       'MS-DOS Prompt - FreeGEM/XM'.  Comment 'em out if you don't
;       want this to happen, but I like it :) -- BALJ, 19990831
        push    es
        mov     di,offset wtitle
        mov     ax,seg wtitle
        mov     es,ax
        xor     dx,dx
        mov     ax,168Eh
        int     2Fh
        pop     es
;       Win9x stuff ends here

	mov	ax,ds
;
;
	mov	es,ax
	call	gemain
;
;
terminate:
	mov	ax,04c00h
	int	21h
;
;
gem:
	push	bp
	mov	bp,sp
	mov	cx,200
	mov	dx,0
	mov	bx,[bp+4]
	mov	ax,[bp+6]
	mov	es,ax
	int	GEMENTRY
	pop	bp
	ret
;
;
debug_run:
	push	bp
	mov	bp,sp
	int	3
	nop
	pop	bp
	ret
;
;
	.data
PARABEG	dw	0
PARAEND	dw	0
;
;
wtitle  db      'FreeGEM/XM',0

copyrt  db 0dh,0ah
        db      '-------------------------------------------------', 0dh, 0ah
        db      'FreeGEM/XM                       Release 3.0beta4', 0dh, 0ah
        db      'Desktop Version 3.0beta4/3.0B3     Build 20000406', 0dh, 0ah
        db      '-------------------------------------------------', 0dh, 0ah
        db      'Copyright (C) Digital Research, Inc. 1985 - 1986.', 0dh, 0ah
        db      '          (C) Caldera Thin Clients, Inc. 1999.   ', 0dh, 0ah
        db      '          (C) FreeGEM Programmers, 2000.         ', 0dh, 0ah
        db      '          Please see LICENSE.TXT for details     ', 0dh, 0ah
        db      '-------------------------------------------------', 0dh, 0ah
        db      'Historical copyright:',0dh,0ah
        db      'GEM Desktop                              Version 2.0'
	db	'Serial No.  XXXX-0000-654321     All Rights Reserved'
	db	'Copyright (C) 1985             Digital Research Inc.'
	db	'10/30/85'
;
gemaesmsg db	'GEMAES not present in memory.'
	db	'$'
;
memerrmsg db	'Unable to free memory.'
	db	'$'
;
terminmsg db	0dh,0ah
	db	'Execution terminated.'
	db	'$'
;
	db 512 dup (?)
;	rb	1024
stk	dw	0
;
;
	end start
