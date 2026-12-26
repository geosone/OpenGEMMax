; converted from OPTIMOPT.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	OPTIMOPT.A86	3/20/85 - 06/10/85	Lee Jay Lorenzen	*/
;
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
	.code
;
;
	PUBLIC	r_get
	PUBLIC	r_set
	PUBLIC	rc_equal
	PUBLIC	rc_copy
	PUBLIC	inside
	PUBLIC	min
	PUBLIC	max
	PUBLIC	toupper
	PUBLIC	scasb_
	alias	<scasb> = <scasb_>
	PUBLIC	movs_
	alias	<movs> = <movs_>
	PUBLIC	bfill
	PUBLIC	strlen
	PUBLIC	strcmp
	PUBLIC	strchk
	PUBLIC	strcpy

;
;	VOID
;r_get(pxywh, px, py, pw, ph)
;	WORD		*pxywh;
;	WORD		*px, *py, *pw, *ph;
r_get:
	push	bp
	mov	bp,sp
	mov	dx,ds
	mov	es,dx
	mov	si,[bp+4]
	lodsw
	mov	di,[bp+6]
	stosw
	lodsw
	mov	di,[bp+8]
	stosw
	lodsw
	mov	di,[bp+10]
	stosw
	lodsw
	mov	di,[bp+12]
	stosw
	pop	bp
	ret
;
;
;	VOID
;r_set(pxywh, x, y, w, h)
;	WORD		*pxywh;
;	WORD		x, y, w, h;
;
r_set:
	push	bp
	mov	bp,sp
	mov	dx,ds
	mov	es,dx
	mov	di,[bp+4]
	mov	ax,[bp+6]
	stosw
	mov	ax,[bp+8]
	stosw
	mov	ax,[bp+10]
	stosw
	mov	ax,[bp+12]
	stosw
	pop	bp
	ret
;
;	WORD
;rc_equal(p1, p2)
;	WORD		*p1, *p2;
;
rc_equal:
	push	bp
	mov	bp,sp
	cld
	mov	cx,4			; count
	mov	si,[bp+4]		; src off
	mov	di,[bp+6]		; dest off
	mov	dx,ds
	mov	es,dx
rcloop:
	lodsw
	scasw
	jne	rcfalse
	loop	rcloop
	mov	ax,1
	pop	bp
	ret
rcfalse:
	mov	ax,0
	pop	bp
	ret

;
;
;	VOID
;rc_copy(psxywh, pdxywh)
;	WORD		*psxywh;
;	WORD		*pdxywh;
;
rc_copy:
	pop	dx			; pop return addr
	cld
	mov	cx,4			; count
	pop	si			; src off
	pop	di			; dest off
	push	dx			; push return addr
	mov	dx,ds			; src
	mov	es,dx			; dest
	rep	movsw
	ret
;
;
;
;	UWORD
;inside(x, y, pt)
;	WORD		x, y;
;	GRECT		*pt;
;
inside:
	push	bp
	mov	bp,sp
	mov	ax,[bp+4]		; ax = x
	mov	cx,[bp+6]		; cx = y
	mov	si,[bp+8]		; si = *pt
	cmp	ax,[si]
	jl	infalse
	cmp	cx,[si+2]
	jl	infalse
	mov	dx,[si+4]
	add	dx,[si]			; dx = x + w
	cmp	ax,dx
	jge	infalse
	mov	dx,[si+6]
	add	dx,[si+2]		; dx = y + h
	cmp	cx,dx
	jge	infalse
	mov	ax,1
	pop	bp
	ret
infalse:
	mov	ax,0
	pop	bp
	ret
;
;
;	WORD
;min(a, b)
;	WORD		a, b;
;
min:
 	pop	dx			; pop return addr
	pop	ax
	pop	bx
	cmp	ax,bx
	jle	minret
	mov	ax,bx
minret:
	push	dx			; push return addr
	ret
;
;
;	WORD
;max(a, b)
;	WORD		a, b;
;
max:
 	pop	dx			; pop return addr
	pop	ax
	pop	bx
	cmp	ax,bx
	jge	maxret
	mov	ax,bx
maxret:
	push	dx			; push return addr
	ret
;
;
;	BYTE
;toupper(ch)
;	BYTE		ch;
;
toupper:
	push	bp
	mov	bp,sp
	mov	ax,[bp+4]
	and	ax,00ffh
	cmp	al,'a'
	jl	toupret
	cmp	al,'z'
	jg	toupret
	sub	ax,32
toupret:
	pop	bp
	ret
;
;
;	BYTE
;*scasb(p, b)
;	BYTE		*p;
;	BYTE		b;
;
scasb_:
	push	bp
	mov	bp,sp
	cld
	mov	si,[bp+4]
	mov	bx,[bp+6]
	and	bx,00ffh
lpscas:
	lodsb
	cmp	al,bh
	jz	scasret
	cmp	al,bl
	jnz	lpscas
scasret:
	mov	ax,si
	dec	ax
	pop	bp
	ret
;
;
;	VOID
;movs(num, ps, pd)
;	WORD		num;
;	BYTE		*ps, *pd;
;
movs_:
	pop	dx			; pop return addr
	cld
	pop	cx			; count
	pop	si			; src off
	pop	di			; dest off
	push	dx			; push return addr
	mov	dx,ds			; src
	mov	es,dx			; dest
	rep	movsb
	ret
;
;
;	VOID
;bfill(num, bval, addr)
;	REG WORD	num;
;	BYTE		bval;
;	REG BYTE	*addr;
;
bfill:
	pop	dx			; pop return addr
	cld
	pop	cx			; count
	pop	ax			; byte value
	pop	di			; dest off
	push	dx			; push return addr
	mov	dx,ds
	mov	es,dx			; dest
	rep	stosb
	ret
;
;
;	WORD
;strlen(p1)
;	BYTE		*p1;
;
strlen:
	push	bp
	mov	bp,sp
	cld
	mov	bx,[bp+4]		; remember start of string
	mov	di,bx			; destination string offset
	mov	ax,ds
	mov	es,ax			; destination string segment
	xor	ax,ax			; look for a null
	mov	cx,7fffh
	repnz	scasb
	mov	ax,di
	sub	ax,bx
	dec	ax
	pop	bp
	ret
;
;
;	WORD
;strcmp(p1, p2)
;	BYTE		*p1, *p2;
;
strcmp:
	push	bp
	mov	bp,sp
	cld
	mov	si,[bp+4]
	mov	di,[bp+6]
	mov	dx,ds
	mov	es,dx
	xor	ax,ax			; clear ah,al
lpsc:
	lodsb				; pick up source
	scasb				; compare with destination
	jne	scfalse			; if not same then false
	cmp	al,ah			; if no more string
	jnz	lpsc			;   then exit true
sctrue:
	mov	ax,1
	pop	bp
	ret
scfalse:
	mov	ax,0
	pop	bp
	ret
;
;
;/*
;*	Return <0 if s<t, 0 if s==t, >0 if s>t
;*/
;
;	WORD
;strchk(s, t)
;	BYTE		s[], t[];
;
strchk:
	push	bp
	mov	bp,sp
	cld
	mov	si,[bp+4]
	mov	di,[bp+6]
	mov	dx,ds
	mov	es,dx
	xor	ax,ax			; clear ah,al
lpschk:
	lodsb				; pick up source
	scasb				; compare with destination
	jne	scplmn			; if not same then false
	cmp	al,ah			; if no more string
	jnz	lpschk			;   then exit true
scplmn:
	mov	bl,[di+-1]
	mov	bh,0
	sub	ax,bx
	pop	bp
	ret
;
;
;	BYTE
;*strcpy(ps, pd)
;	BYTE		*ps, *pd;
;
strcpy:
	push	bp
	mov	bp,sp
	cld
	mov	si,[bp+4]
	mov	di,[bp+6]
	mov	dx,ds
	mov	es,dx
	xor	ax,ax			; clear ah,al
lpcpy:
	lodsb				; pick up source
	stosb				; put in destination
	cmp	al,ah			; if no more string
	jnz	lpcpy			;   then copy done
cpydne:
	mov	ax,di
	pop	bp
	ret


	end
