; converted from GEMSTART.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	GEMSTART.A86		4/18/84 - 06/07/85	Lee Lorenzen	*/
;/*	GEM30			12/17/85		Lowell Webster	*/
;
;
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
	.data
	PUBLIC	_gintstk
	PUBLIC	pgmld
	extrn _PROGEND:word
	extrn _PARABEG:word
	extrn _ad_s1fcb:word			; actually longs
	extrn _ad_s2fcb:word			; actually longs
	extrn _ad_stail:word			; actually longs
	extrn _ad_envrn:word			; actually longs
	extrn _ad_psp:word			; actually longs
	extrn _D:word				; static data, gl_uda 1st
;
;
parmblk	dw	0,0	; for load overlay function
hdrbuf	db 20h dup (?)
;
MEMAMT	equ	5000h	; number of paragraphs above aes needed for 3.0
			; MEMAMT + # paras avail should be > 512K.
;

MARK	macro	c
	ifdef	TRACE
	push	ax
	mov	al,c
	out	0e9h,al
	pop	ax
	endif
	endm
	.code
	PUBLIC	start, ssave_area
;
; the first 2048 bytes of the code segment are not code:  the AES uses them as
; its save area (DESKTOP.INF is read here, the new environment is built here;
; GEMINIT.C ad_ssave).  The original reused its start-up code for that, which
; only works with the original link order.  Must be paragraph aligned.
ssave_area:
	db	2048 dup (0)
;
	extrn	gomain:near
	extrn	terminate:near
	extrn	sizeglo:near
	extrn	sizeuda:near
;
;	get a stack to use
;
start:
	cli
	mov	bx,es			; save psp
	mov	ax,seg _D
	mov	ds,ax
	mov	ss,ax
	mov	es,ax
	mov	sp, offset stk		; temp stack
;
	call	sizeuda			; get sizeof uda - 2
	add	ax, offset _D		; add to beginning of global array
	mov	sp, ax			; real stack
	MARK	'a'
;
; zero out static uninitialized data
;
	call    sizeglo			; get size of structure
	mov	dx, ax			; save it 
	inc	ax
	shr	ax, 1			; make number of words
	mov     cx, ax
	xor	ax,ax
	mov	di,offset _D		; es:di points to beg of D
	cld
	rep	stosw			; clear D out
	MARK	'b'
	mov	es,bx			; get psp back
	sti
;
;	free up any memory we're not using
;		when we start es has our psp segment
;
	mov	ax, es			;with no prefix our PSP is es
	mov	_PARABEG,ax
	mov	bx,0			;get our psp address
	mov	_ad_psp+2, ax
	mov	_ad_psp, 0000
	MOV	AX, word ptr ES:[bx+2Ch]
	mov	_ad_envrn+2, ax
	mov	_ad_envrn, 0000
					; get command tail from psp
	mov	ax,es
	mov	_ad_s1fcb,5ch
	mov	_ad_s1fcb+2,ax
	mov	_ad_s2fcb,6ch
	mov	_ad_s2fcb+2,ax
	mov	_ad_stail,80h
	mov	_ad_stail+2,ax
;
;	shrink down freeing extra load memory
;
memshrnk:
	MARK	'c'
	mov	ax, dx			; get size of D
	add	ax,offset _PROGEND	; add in end of program
	add	ax,15
	mov	cl,4
	shr	ax,cl
	mov	cx,ax			; cx = our data size in paragraphs
	mov	bx,ds
	add	bx,cx			; bx = last used paragraph in image
	mov	ax,_PARABEG
	mov	es,ax
	sub	bx,ax			; bx = # of paras to shrink to 
	mov	ah,4ah
	int	21h
	mov	dx,offset memerrmsg
	jc	errormsg		; error
;
; check for enough memory to run
;
enufmem:
	MARK	'd'
	mov	ah, 48h			; memory allocate
	mov	bx, 0ffffh		; force a fail
	int	21h
	mov	ax, MEMAMT
	mov	dx, offset m2errmsg
	cmp	ax, bx			; do we have enough?
	jg	errormsg		; no
	
;
;	set up uda
;
setuda:	
	MARK	'e'
	mov	bx,offset _D
	mov	ax,ss
	mov[bx+04],ax
	mov	ax,sp
	mov[bx+02],ax
;
; check for presence of GEMVDI before calling the application
;
	push	es
	xor	ax,ax
	mov	es,ax
	mov	bx,es:[03bch]
	mov	ax,es:[03beh]
	mov	es,ax
	mov	di,2
	add	di,bx
	mov	si,offset gemvdimsg
	mov	cx,6
	rep	cmpsb
	pop	es
	jz	runapplication
	mov	dx,offset gemvdimsg
errormsg:
	mov	ah,9
	int	21h
	mov	dx,offset terminmsg
	mov	ah,9
	int	21h
	jmp	terminate
;
;
;
runapplication:
	MARK	'f'
	mov	ax,ds
	jmp	gomain
;
;
;
;
;		WORD
;	pgmld(handle, ploadname, pldaddr, paccroom)
;		WORD		handle;
;		BYTE		*ploadname;
;		LONG		*pldaddr;
;		WORD		*paccroom;
;
pgmld:
	push	bp
	mov	bp,sp
	push	ds
	push	es
	mov	ax,ds
	mov	es,ax
	mov	bx,[bp+4]		; file handle
	mov	cx,1ch			; file header size
	mov	dx,offset hdrbuf	; buffer for header
	mov	ah,3fh			; read file
	int	21h
	cmp	ax,1ch			; get 'em all ?
	jz	norderr
rderr:
					; read error so error out
	pop	es
	pop	ds
	pop	bp
	mov	ax,-1
	ret
norderr:
					; calculate size of desk acc.
	mov	ax,word ptr hdrbuf+2
	add	ax,15
	mov	cl,4
	shr	ax,cl
	mov	bx,ax			; bx = paras in (image mod 512)
	mov	ax,word ptr hdrbuf+4
	mov	cl,5
	shl	ax,cl			; ax = paras in (image div 512)
	add	ax,bx			; ax = paras in image
					; check accessory room here
	mov	bx,[bp+10]
	mov	cx, word ptr [bx]	; cx = accessory room left (paras)
	sub	cx, ax
	jb	lderr			; check fit
	mov	word ptr [bx], cx	; cx = store back acc room

					; allocate memory here
	mov	bx,ax
	mov	ax,04800h
	int	21h
	jc	lderr
					; return load address
	mov	bx,[bp+8]
	mov	word ptr [bx], 0	; offset of load
	mov	word ptr[bx+2], ax	; segment of load
					; set up parm block
	mov	bx,offset parmblk
	mov	word ptr [bx],ax
	mov	word ptr[bx+2],ax
					; do the load overlay
	mov	dx,[bp+6]		; ds:dx has load name
	mov	bx,offset parmblk	; es:bx has parm block
	mov	ax,4b03h
	push	ds
	int	21h
	pop	ds
	jc	lderr
	xor	ax,ax
	pop	es
	pop	ds
	pop	bp
	ret
lderr:
	mov	ax,-1
	pop	es
	pop	ds
	pop	bp
	ret
;
;
;
	.data
	dw 16 dup (?)
stk	dw	0
;
;
	.data
copyrt	db	'GEM Application Environment Services     Version 3.0'
	db	'Serial No.  XXXX-0000-654321     All Rights Reserved'
	db	'Copyright (C) 1986             Digital Research Inc.'
	db	'12/17/85'
;
gemvdimsg db	'GEMVDI not present in memory.'
	db	'$'
;
memerrmsg db	'Unable to free memory.'
	db	'$'
;
m2errmsg db	'GEM 3.0 needs 512K or more of memory.'
	db	'$'
;
terminmsg db	0dh,0ah
	db	'Execution terminated.'
	db	'$'
;
;
gintstk_base dw	256 dup (?)	; interrupt stack (grows down from _gintstk)
_gintstk dw	0
;
;
	end
