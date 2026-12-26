; converted from GSX2.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	GSX2.A86	6/26/84 - 10/16/84	Don Heiskell	*/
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
;
;
GSXENTRY equ	0efh
;
public	gsx2
public	umul_div
public	mul_div
public	i_ptsin
public	i_intin
public	i_intout
public	i_ptsout
public	i_ptr
public	i_ptr2
public	i_lptr1
public	m_lptr2
	.code
gsx2:
	mov	cx,473h
	mov	dx,offset	pblock		;point at the parm block
	int	GSXENTRY
	ret

;
;***************************************************************************
;
; MUL_DIV (m1,m2,d1)
;
;	 ( ( ( m1 * 2 * m2 ) / d1 ) + 1 ) / 2	
;	m1 = signed 16 bit integer
;	m2 = unsigned 15 bit integer
;	d1 = signed 16 bit integer
;
;***************************************************************************
mul_div:
	push	bp		;save the callers bp
	mov	bp,sp
	mov	ax,[bp+06]
	shl	ax,1		; m2 * 2
	mov	bx,[bp+04]
	imul	bx		; m2 * 2 * m1
	mov	bx,[bp+08]
	idiv	bx		; m2 * 2 * m1 / d1
	and	ax,ax		; set flags
	js	mul_div_neg
	inc	ax
	shr	ax,1		; m2 * 2 * m1 / d1 +1 / 2
	pop	bp
	ret
mul_div_neg:
	add	ax,-1
	neg	ax
	shr	ax,1
	neg	ax		; m2 * 2 * m1 / d1 -1 / 2
	pop	bp
	ret
;
;***************************************************************************
;
; UMUL_DIV (m1,m2,d1)
;
;	 ( ( ( m1 * 2 * m2 ) / d1 ) + 1 ) / 2	
;	m1 = usigned 16 bit integer
;	m2 = unsigned 15 bit integer
;	d1 = usigned 16 bit integer
;
;***************************************************************************
umul_div:
	push	bp		;save the callers bp
	mov	bp,sp
	mov	ax,[bp+06]
	shl	ax,1		; m2 * 2
	mov	bx,[bp+04]
	mul	bx		; m2 * 2 * m1
	mov	bx,[bp+08]
	div	bx		; m2 * 2 * m1 / d1
	inc	ax
	shr	ax,1		; m2 * 2 * m1 / d1 +1 / 2
	pop	bp
	ret
i_ptsin:
	push	bp
	mov	bp,sp
	mov	ax,[bp+04]
	mov	ptsioff,ax
	pop	bp
	ret
i_intin:
	push	bp
	mov	bp,sp
	mov	ax,[bp+04]
	mov	intioff,ax
	pop	bp
	ret
i_ptsout:
	push	bp
	mov	bp,sp
	mov	ax,[bp+04]
	mov	ptsooff,ax
	pop	bp
	ret
i_intout:
	push	bp
	mov	bp,sp
	mov	ax,[bp+04]
	mov	intooff,ax
	pop	bp
	ret
i_ptr:
	push	bp
	mov	bp,sp
	mov	ax,[bp+04]
	mov	_contrl+14,ax
	mov	ax,ds
	mov	_contrl+16,ax
	pop	bp
	ret
i_ptr2:
	push	bp
	mov	bp,sp
	mov	ax,[bp+04]
	mov	_contrl+18,ax
	mov	ax,ds
	mov	_contrl+20,ax
	pop	bp
	ret
i_lptr1:
	push	bp
	mov	bp,sp
	mov	ax,[bp+04]
	mov	_contrl+14,ax
	mov	ax,[bp+06]
	and	ax,ax
	jnz	i_lptr11
	mov	ax,cs
i_lptr11:
	mov	_contrl+16,ax
	pop	bp
	ret
m_lptr2:
	push	bp
	mov	bp,sp
	mov	bx,[bp+04]
	mov	ax,_contrl+18
	mov	[bx],ax
	inc	bx
	inc	bx
	mov	ax,_contrl+20
	mov	[bx],ax
	pop	bp
	ret
	.data
	extrn _contrl:word
	extrn _ptsin:word
	extrn _intin:word
	extrn _intout:word
	extrn _ptsout:word

pblock	dw	offset	_contrl
	dw	seg	_contrl
intioff	dw	offset	_intin
	dw	seg	_contrl
ptsioff	dw	offset	_ptsin
	dw	seg	_contrl
intooff	dw	offset	_intout
	dw	seg	_contrl
ptsooff	dw	offset	_ptsout
	dw	seg	_contrl
	end
	
