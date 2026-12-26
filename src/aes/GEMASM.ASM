; GEMASM.ASM  -- JWasm version of GEMASM.A86 (Open GEM Max)
;
; Dispatcher and context switch of the AES (Lee Jay Lorenzen, 1984-1985,
; for Lattice C).  The Lattice calling convention is kept (xmabi.h):
; arguments on the stack, names without underscore, C data with a leading
; underscore (rlr is _rlr here).
;
; This software is licenced under the GNU Public License.
; Historical copyright: Digital Research Inc. 1985-1986,
; Caldera Thin Clients, Inc. 1999.

	.8086
	.model	small
	option	casemap:none

	public	savestat, switchto, gotopgm, dsptch, usergo, psetup
	public	dspstk, disp
	extrn	disp2:near
	extrn	_rlr:word, _indisp:byte

	.code
;
;	Push flags and code pointer onto a processes stack in preparation
;	for an IRET that will start this process executing
;
;		VOID
;	psetup(p, codevalue)
;		PD		*p;
;		CODE		*codevalue;
;
psetup:
	push	bp
	mov	bp,sp
	mov	bx,[bp+4]		; bx = *pd
	mov	bx,[bx+04h]		; ds:bx = pd->uda
	mov	bx,[bx+2]		; ds:bx = uda->SUPSTK
	sub	bx,2			; predecrement
	pushf				; use current flags
	pop	ax			; push flags first
	mov	[bx],ax			; store word on stack
	sub	bx,2			; predecrement
	mov	ax,cs			; push code segment next
	mov	[bx],ax			; store hi-word on stack
	sub	bx,2			; predecrecment
	mov	ax,[bp+6]		; push code offset last
	mov	[bx],ax			; store lo-word on stack
	mov	ax,bx
	mov	bx,[bp+4]
	mov	bx,[bx+04h]
	mov	[bx+2],ax 		; restore stack pointer
	pop	bp
	ret
;
;
;
dsptch:
	test	byte ptr _indisp,0ffh
	jz	dsp1
	ret
dsp1:	sub	sp,4		; leave 1 extra word
	push	bp
	pushf
	mov	bp,sp
	push	ax
	mov	ax,[bp+8]
	mov	[bp+4],ax
	mov	ax,cs
	mov	[bp+6],ax
	mov	ax,[bp]
	mov	[bp+8],ax		; flags
	pop	ax
	popf
	pop	bp
	push	ds
	push	es
	push	bx		; dispatch code will crunch these regs
	push	si
	jmp	disp
;
;
;
; disp() -- the dispatcher entry, jumped to from dsptch.  It has the frame
; of Lattice'"'"'s prolog (push bp / sub sp,4 / mov bp,sp) that savestat relies
; on;  after savestat the rest runs in disp2() (GEMDISP.C) on the dispatcher
; stack and ends in switchto, so it does not return.
;
disp:
	push	bp
	sub	sp,4
	mov	bp,sp
	mov	si,_rlr
	push	word ptr [si+4]		; rlr->p_uda
	call	savestat
	mov	sp,bp
	call	disp2
	jmp	short $			; not reached
;
; usergo(addr) -- execute in user mode
;
usergo:
	mov	bp,sp
	lds	di,dword ptr [bp+2]
	mov	bx,seg _rlr
	mov	es,bx
	mov	bx,es:_rlr
	les	bx,dword ptr es:[bx+04h]
	cli
	mov	word ptr es:[bx],1
	mov	es:[bx+2],sp
	mov	es:[bx+4],ss
	mov	sp,es:[bx+6]
	mov	ss,es:[bx+8]
	sti
	jmp	dword ptr [di]
;
;
;
;
gotopgm:
	mov	bp,sp
	mov	bx,seg _rlr
	mov	es,bx
	mov	bx,es:_rlr
	mov	bx,es:[bx+04h]		; uda
	cli
	mov	word ptr es:[bx],0	; resume user stack
	mov	es:[bx+2],sp
	mov	es:[bx+4],ss
	sti
	mov	bx,es:_rlr
	push	word ptr es:[bx+18]	; p_ldaddr segment
	push	word ptr es:[bx+16]	; p_ldaddr offset
	retf
;
;
; this routine is entered by a call from dsptch,
;       which is entered from an interrupt
; 	handler whose regs have all been restored after processing.
;
; therefore, the stack has the following items (after the link instruction):
;
;			+18	flags of interrupted code (short)
;	saved sp->	+14	return address of interrupted code (long)
;			+12     ds of interrupted code
;			+8	es:bx of interrupted code
;			+6	si
; 	 		+4	bp of interrupted code (push bp/sub sp,4)
;			+2	/* dispatcher local storage */
;	dbp->		+0	/* dispatcher local storage */
;
;			+4	uda address to store regs
;			+2	return address in dispatcher
; 	bp->		+0	dispatcher bp (dbp)
;
; the dispatcher will run on the current super stack,
; 	at context switch, it will call switchto which will end with an rte
;
savestat:
	cli				; disable ints (blech)
	test	byte ptr _indisp,0ffh	; no TAS anymore
	jz	okgo			; no one's inside, go for it
	mov	sp,bp
	pop	bp
	iret
;
;
okgo:
	inc	byte ptr _indisp	; TAS (sortof)
	sti
	push	bp
	mov	bp,sp
	push	ds
	mov	bx,[bp+4]		; uda address
	mov	[bx+4],ss
	mov	[bx+24],di
	mov	[bx+14],ax
	mov	[bx+18],cx
	mov	[bx+20],dx
	mov	si,[bp]
	mov	di,ss
	mov	es,di			; es:si now dispatcher area
	lea	di,[si+14]
	mov	[bx+2],di		; saved sp
	mov	ax,es:[si+12]
	mov	[bx+10],ax		; ds
	mov	ax,es:[si+10]
	mov	[bx+12],ax		; es
	mov	ax,es:[si+4]
	mov	[bx+26],ax		; bp
	mov	ax,es:[si+8]
	mov	[bx+16],ax		; bx
	mov	ax,es:[si+6]
	mov	[bx+22],ax		; si
;
	lea	si,[bp]
; load a big dispatcher stack (for forks, etc.)
	cli
	mov	ax,seg dspstk
	mov	ss,ax
	mov	sp,offset dspstk - 4
	mov	bp,offset dspstk - 4
	sti
	push	word ptr es:[si+2]
	ret
;
;
switchto:
	add	sp,2		; trash the ret. add
	cli
	dec	byte ptr _indisp
	pop	si
	mov	ax,[si+14]
	mov	cx,[si+18]
	mov	dx,[si+20]
	mov	bx,[si+16]
	mov	bp,[si+26]
	mov	di,[si+24]
	mov	es,[si+12]
	mov	sp,[si+2]
	mov	ss,[si+4]
	sti
	push	word ptr [si+10]	; ds
	mov	si,[si+22]
	pop	ds
	iret				; no, really ???
;
	.data
dspstk_base	dw	512 dup (?)
dspstk	dw	0
;
	end
