; converted from GEMDOSIF.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	GEMDOSIF.A86	4/18/84 - 08/14/85	Lee Jay Lorenzen	*/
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
	.data
;
GEMENTRY equ	0efh
;
indos	db	0
achar	db	0
save_ss	dw	0
save_sp	dw	0
_CMP_TICK dw	0
ti_hicmp dw	0
_NUM_TICK dw	0
ti_hinum dw	0
;
;
	.code
	PUBLIC	cpmcod
;	PUBLIC	cpmexec
	PUBLIC	cxc33, cxm33, cxd33
	PUBLIC	__DOS, __EXEC
	PUBLIC	cli_, sti_
	alias	<cli> = <cli_>
	alias	<sti> = <sti_>
	PUBLIC	takeerr, giveerr
	PUBLIC	takecpm, givecpm
	PUBLIC	retake
	PUBLIC	setdsss
	PUBLIC	supret
	extrn	sizeuda:near
	PUBLIC	far_call
	PUBLIC	far_bcha
	PUBLIC	far_mcha
	PUBLIC	drawrat
	PUBLIC  justretf
	PUBLIC	idle
	EXTRN	dsptch:near
	EXTRN	forkq:near
	EXTRN	super:near
	EXTRN	nsuper:near
	EXTRN	tchange:near
	EXTRN	bchange:near
	EXTRN	mchange:near
	EXTRN	b_delay:near
	EXTRN	b_click:near
	EXTRN	eralert:near
;
;
	.data
	public eintstk
	PUBLIC	_CMP_TICK, _NUM_TICK
	PUBLIC	_drwaddr
	PUBLIC	_tikaddr
	PUBLIC	_tiksav
	extrn _xrat:word, _yrat:word
	extrn _rlr:word
	extrn _gl_bdely:word
	extrn _gl_play:word
	extrn _DOS_AX:word, _DOS_BX:WORD, _DOS_CX:WORD, _DOS_DX:WORD
	extrn _DOS_DS:word, _DOS_ES:WORD, _DOS_SI:WORD, _DOS_ERR:WORD
	extrn _DOS_DI:word
	extrn _gintstk:word
;
;
rparmblk	dw	0,0	; for load overlay function
rhdrbuf		db 20h dup (?)
;
;
	.code
;
;
inxif	db	0
blank	db	0
errsav	dw	0	; TRO 9/18/84  Add DOS error trapping
	dw 	0
cpmsav	dw	0	
	dw	0	
savax	dw	0
savds	dw	0
axtmp	dw	0
sstmp	dw	0
sptmp	dw	0
;
;
;
;
cxc33:
	push	bx
	push	dx
	cmp	ax,cx
	jnz	cxc1
	shr	bx,1
	shr	dx,1
	cmp	bx,dx
	jnz	cxc1
	pop	dx
	pop	bx
	cmp	bx,dx
	jmp short	cxc2
cxc1:
	pop	dx
	pop	bx
cxc2:
	ret
;
;
cxd33:
	xchg	ax,bx
	mov	cx,dx
	jcxz	div0
	cmp	cx,1
	jne	not_div1
	xchg	ax,bx
	xor	cx,cx
	mov	dx,cx
	ret
not_div1:
	xor	dx,dx
	xchg	ax,bx
	push	ax
	div	cx
	mov	di,ax
	mul	cx
	pop	dx
	sub	dx,ax
	mov	ax,bx
	div	cx
	sub	cx,cx
	mov	bx,ax
	mov	ax,di
	ret
div0:
	mov	ax,-1
	mov	bx,ax
	ret
;
;
cxm33:
	push	dx
	mul	dx
	pop	dx
	push	ax
	mov	ax,bx
	push	dx
	mul	cx
	mov	cx,ax
	mov	ax,bx
	pop	dx
	mul	dx
	add	dx,cx
	pop	cx
	add	dx,cx
	mov	bx,ax
	mov	ax,dx
	ret
;
;	cpmexec(pclbuf)
;		LONG		pclbuf; 	/* ptr to clbuf */
;
;	clbuf = 0, "sdir *.*", 0
;
;cpmexec:
;	push	bp
;	mov	bp,sp
;	mov	cx,145
;	mov	dx,192
;	int	224		; Set priority to better than TMP so we can
;				;attach to console after P_CLI
;pcli:
;	mov	cx,150		; Startup .CMD or RSP
;	mov	dx, 4[bp]	; offset clbuf
;	mov	ax, 6[bp]	; segment clbuf
;	push	ds
;	mov	ds, ax
;	int	224		; P_CLI
;	pop	ds
;	or	ax,ax		; Did we get a error?
;	jz	ok		; NO
;				; CX has error code
;	mov	DOS_ERR, 1
;	mov	ax, 08
;	mov	DOS_AX, ax
;ok:
;	mov	cx,146
;	int	224		; Attach to the console
;	mov	cx,145
;	mov	dx,200
;	int	224		; Restore to normal priority
;	mov	DOS_ERR, 0
;	pop	bp
;	ret
;
;
;	for all dos calls except exec
;
;
__DOS:
	push	bp
	mov	bp,sp
	push	es
	push	si
	push	di
	mov	ax,_DOS_DI
	mov	di,ax
	mov	ax,_DOS_SI
	mov	si,ax
	mov	ax,_DOS_ES
	mov	es,ax
	mov	ax,_DOS_AX
	mov	bx,_DOS_BX
	mov	cx,_DOS_CX
	mov	dx,_DOS_DX
	mov	savax,ax
	push	ds
	mov	ax,_DOS_DS
	mov	ds,ax
	mov	ax,savax
	int	21h
	mov	savax,ax
	mov	ax,ds
	mov	savds,ax
	pop	ds
	mov	ax,savax
	jc	d_error
	mov	_DOS_ERR,0
	jmp short	d_exit
d_error:
	mov	_DOS_ERR,1
d_exit:
	mov	_DOS_AX,ax
	mov	_DOS_BX,bx
	mov	_DOS_CX,cx
	mov	_DOS_DX,dx
	mov	ax,savds
	mov	_DOS_DS,ax
	mov	ax,es
	mov	_DOS_ES,ax
	mov	ax,si
	mov	_DOS_SI,ax
	mov	ax,di
	mov	_DOS_DI,ax
	pop	di
	pop	si
	pop	es
	pop	bp
	ret
;
;
;
__EXEC:
	push	bp
	mov	bp,sp
	push	es
	push	ds
					; update ss,sp in uda in case this
					;   is execing a crystal application
	mov	bx,_rlr			; bx = rlr
	mov	bx,[bx+4]		; bx = uda address
	mov	ax,sp
	mov[bx+2],ax		; new saved sp = sp
	mov	ax,ss
	mov[bx+4],ax		; new saved ss = ss
	mov	ax,[bx+28]		; save away ss, sp for restoring later
	inc	ax			; increment exec level
	mov[bx+28], ax		; store back next exec level
	dec	ax
	shl	ax, 1
	shl	ax, 1
	add	bx, ax			; index past other restoring ss,sp's
	mov	ax,sp
	mov[bx+30],ax		; restore sp = sp
	mov	ax,ss
	mov[bx+32],ax		; restore ss = ss
	mov	ax,_DOS_ES		; establish calling registers
	mov	es,ax
	mov	ax,_DOS_AX
	mov	bx,_DOS_BX
	mov	cx,_DOS_CX
	mov	dx,_DOS_DX
	mov	savax,ax
	mov	ax,_DOS_DS
	mov	ds,ax
	mov	ax,savax
	int	21h
	cli
	mov	savax,ax
	mov	ax, seg _rlr
	mov	ds, ax
	mov	bx,_rlr			; bx = rlr
	mov	bx,[bx+4]		; bx = uda address
	mov	ax,[bx+28]		; ax = exec level
	dec	ax			; decrement exec level
	mov[bx+28], ax		; save it back
	shl	ax, 1			; index to proper restore ss,sp
	shl	ax, 1			; index to proper restore ss,sp
	add	bx, ax
	mov	ax,[bx+30]		; sp = restore sp
	mov	sp, ax
	mov	ax,[bx+32]		; ss = restore ss
	mov	ss, ax
	mov	ax, savax
	sti
	pop	ds
	jc	de_error
	mov	_DOS_ERR,0
	jmp short	de_exit
de_error:
	mov	_DOS_ERR,1
de_exit:
	mov	_DOS_AX,ax
	pop	es
	pop	bp
	ret
;
;
cli_:
	cli
	ret
;
;
sti_:
	sti
	ret
;
; DOS error trapping code. TRO 9/18/84
;
takeerr:
	push	bp
	mov	al,024h
	mov	bp,offset errsav
	mov	dx,cs:offset err_trap
	call	inttake
	pop	bp
	ret

giveerr:
	push	bp
	mov	al,024h
	mov	bp,offset errsav
	call	intgive
	pop	bp
	ret

inttake:
	push	es
	mov	ah,035h		; set fn # (int# passed in al)
	int 	021h		; get current vector
	mov	word ptr cs:[bp+2],es	; saving current values
	mov	word ptr cs:[bp+0],bx
	pop	es
intset:
	push	ds
	mov	bx,cs		; new vector seg is current cseg
	mov	ds,bx	
	mov	ah,025h		; new vector offset already in dx
	int	021h
	pop	ds
	ret

intgive:
	push	ds
	mov	dx,word ptr cs:[bp+0]	; set up old offset
	mov	ds,word ptr cs:[bp+2]	; and segbase
	mov	ah,025h			; int # already in al
	int	021h
	pop	ds
	ret

; A DOS error will trap to here (err_trap) after takeerr is called.
; For a description of the register state, see PCDOS 2.1 Technical
; Ref. Manual, pp. 5-5 to 5-10

err_trap:
	push 	es	; save the DOS environment
	push	ds
	push	bp
	push	di
	push	si
	push	dx
	push	cx
	push	bx
	push	ax
	mov	bx,ss
	mov	eintss,bx
	mov	bx,sp
	mov	eintsp,bx
	mov	bx,seg eintstk
	mov	ss,bx
	mov	ds,bx
	mov	es,bx
	mov	sp,offset eintstk
	sti
	or	ah,ah		; device or disk?
	js	dev_trap	; trap device
	xor	ah,ah		; clear MSB
	push 	ax
	and	di,0FFH		; isolate err#
	mov	al,byte ptr[di+err_tbl] ; translate to alert #
	push	ax
	jmp	err_x

err_tbl:
	db	0,5,1,5,2,5,2,2,2,4,3,3,3 ; 13 entries

dev_trap:
	mov	ax,0FFFFH	; drive := -1 for device
	push	ax
	mov	ax,4
	push	ax

err_x:
	mov	bx,_rlr		; get the REAL Crystal 
	mov	bx,[bx+4]	; sp & ss out of the way
	mov	ax,[bx+2]
	mov	envsp,ax
	mov	ax,[bx+4]
	mov	envss,ax 
	call	eralert		; return Z (abort) or not-Z (retry)
	mov	bx,_rlr
	mov	bx,[bx+4]	; and remember, Lee, when this finally
	mov	cx,envsp	; blows up - I TOLD YOU SO!
	mov[bx+2],cx	; TRO - 9/24/84
	mov	cx,envss
	mov[bx+4],cx
	cli
	or	ax,ax		; make sure z flag is set up
	pop	ax		; get back err #
	mov	bx,eintss
	mov	ss,bx		; reload saved stack regs 
	mov	bx,eintsp
	mov	sp,bx
	jz	err_abort

err_retry:
	pop	ax		; restore DOS environment
	pop	bx
	pop	cx
	pop	dx
	pop	si
	pop	di
	pop	bp
	pop	ds
	pop	es
	mov	al,1		; set retry flag for DOS
	iret

err_abort:
	add	ax,64		; make into pseudo-DOS error #
	mov	cx,14
poploop:
	pop	bx		; toss 13: 12 DOSregs, 1 userreg (ax)
	loop	poploop		; keep #14 (bx)
	pop	cx
	pop	dx
	pop	si
	pop	di
	mov	bp,sp
	or	byte ptr ss:[bp+10],1	; set stacked carry flag
	pop	bp
	pop	ds
	pop	es
	stc			; set error flag
	iret			; return to caller

;
;	use DOS 2.0's tick
;
tikcod:
	push ds
	push ax
	push bx
 	push cx
	push dx
	mov ax, seg indos		; get this ds
	mov ds,ax
chk_time:	
	mov	ax,_CMP_TICK		; sub off 1 ticks worth
	mov	bx,ti_hicmp
	or 	ax,bx			; do we have time to tick off
	jz	tpollmb			; no time to do skip over
	mov	cx,_NUM_TICK		; add 1 to # of ticks we've waited
	mov	dx,ti_hinum
	add	cx,1			; add 1 tick to _NUM_TICK	
	adc	dx,0
	mov	_NUM_TICK,cx
	mov	ti_hinum,dx
	sub	ax,1			; sub off 1 ticks worth from _CMP_TICK
	sbb	bx,0
	mov	_CMP_TICK,ax
	mov	ti_hicmp,bx
	or	ax,bx
	jnz	tpollmb			; more to do so go on
updt_time:
	mov save_ss, ss
	mov save_sp, sp
	mov sp, offset _gintstk
	mov ax, ds
	mov ss, ax
push si
	push di
	push bp
	push es
	push	dx			; push high number of ticks
	push	cx			; push low number of ticks
	mov	ax,offset tchange	; push address of tchange
	push	ax
	call	forkq			; set up forkq
	add	sp,6
chk_delay:
	cmp	_gl_bdely, 0
	je	offstk
	jmp short	do_delay
tpollmb:
	cmp	_gl_bdely, 0
	je	all_done
	mov save_ss, ss
	mov save_sp, sp
	mov sp, offset _gintstk
	mov ax, ds
	mov ss, ax
push si
	push di
	push bp
	push es
do_delay:
	mov	ax,1
	push	ax
	call	b_delay			; decrement button delay time
	add	sp,2
offstk:					; get off our stack
 	pop es
pop bp
	pop di
	pop si
	mov sp, save_sp
	mov ss, save_ss
all_done:
	pop dx
	pop cx
	pop bx
	pop ax
nxt_int:				; chain to next interrupt
	pushf
	call	dword ptr _tiksav
	pop ds
	iret
;
;
;
;	interrupts should be off
;
takecpm:
	push	bp
	mov	al,GEMENTRY
	mov	bp,offset cpmsav
	mov	dx,cs:offset cpmcod
	call	inttake
	pop	bp
	ret
;
;
;
retake:
	push	bp
	mov	al,GEMENTRY
	mov	dx,cs:offset cpmcod
	call 	intset
	mov	al,024h
	mov	dx,cs:offset err_trap
	call 	intset
	pop	bp
	ret
;
;	interrupts should be off
;
givecpm:
	push	bp
	mov	al,GEMENTRY
	mov	bp,offset cpmsav
	call	intgive
	pop	bp
	ret
;
;
cpmcod:
	jmp short	gemchk
	db	'GEMAES20', 0			; id message
gemchk:
	cmp	cx,200
	jz	gemcod
	cmp	cx,201
	jz	gemcod
	jmp	dword ptr cpmsav		; let other guy do iret
;
; gem filter entry
; for external gem calls
;
gemcod:
	sti					; turn interrupts on
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
	push	es
	push	ds
	mov	di,ds
	mov	ax,seg _rlr
	mov	ds,ax
	mov	ax,bx			; save bx
	mov	bx,_rlr
	mov	bx,[bx+04h]		; uda address
	cli
	mov	word ptr [bx],1		; in super
	mov[bx+6],sp
	mov[bx+8],ss
	mov	sp,[bx+2]		; load super stack
	mov	ss,[bx+4]	
	sti
	mov	bx,ax			; restore bx
; whew !
	push	es			; user es
	push	bx			; user bx
	cmp	cx, 200
	jne	newsuper
	call	super			; super( es:bx)
newsuper:
	call	nsuper
;
; return from gementry by calling supret
;
; stack is:
;	temp space (word)
;	bp (word)
;	retadd to gementry (above)
;	es:bx parm (long)
; a6->  olda6		(super's link instruction)
;	super automatic
;	result (long) from function (to go in d0, axbx,esbx,or ax)
;	p->err (word) from function (to go to d1, cx)
; sp->	super retadd
;
supret:
;	the super stack top at gemcod entry is always the end of the process
;	UDA (uda + sizeuda()):  do not derive it from the C frame of super()
;	(Lattice: 10 bytes above bp;  wcc frames differ)
	mov	bx,_rlr
	mov	bx,[bx+04h]		; uda
	push	bx
	call	sizeuda
	pop	bx
	add	ax,bx			; top of the super stack
	cli
	mov	word ptr [bx],0		; not in super
	mov[bx+2],ax
	mov[bx+4],ss
	mov	sp,[bx+6]
	mov	ss,[bx+8]
	sti
	xor	ax,ax
	pop	ds
	pop	es
	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	iret
;
;
;
;
setdsss:
	pop	ax			; pop return address
	pop	bx			; bx = uda
	push	ax			; push return address
	mov	ax,ds
	mov[bx+10],ax
	mov[bx+4],ax
	mov	word ptr [bx],1		; insuper = true
	ret
;
;
;	routine to call far into a user supplied routine with
;	the parameters from an object.  The objects new state
;	should be returned for any remaining state changes that
;	need to occurr
;	
;	far_call(code, data)
;		LONG		code
;		LONG		data
;
;	data points at the following block:
;		PARMBLK
;		{
;			LONG	pb_tree;
;			WORD	pb_obj;
;			WORD	pb_prevstate;
;			WORD	pb_currstate;
;			WORD	pb_x, pb_y, pb_w, pb_h;
;			WORD	pb_xc, pb_yc, pb_wc, pb_hc;
;			LONG	pb_parm;
;		}
;
;
far_call:
	push	bp
	mov	bp,sp
	mov	ax,[bp+4]
	mov	calloff,ax
	mov	ax,[bp+6]
	mov	callseg,ax
	mov	bx,[bp+8]
	mov	ax,[bp+10]
	call	dword ptr calloff
	pop	bp
	ret
;
;	called far with ax = button state
;	interrups should be off
;
far_bcha:
	push	bp
	pushf
	cli
	push	ds
	push	es
	push	ax
	mov	bx,ax
	mov	ax,ss
	mov	gintss,ax
	mov	ax,sp
	mov	gintsp,ax
	mov	ax,seg _gintstk
	mov	ss,ax
	mov	ds,ax
	mov	es,ax
	mov	sp,offset _gintstk
	cmp	_gl_play, 0
	jne	nobchg
	push	bx
	call	b_click			; call the button click code
	add	sp,2
nobchg:
	mov	ax,gintss
	mov	ss,ax
	mov	ax,gintsp
	mov	sp,ax
	pop	ax
	pop	es
	pop	ds
	popf
	pop	bp
	retf
;
;	bx = xrat, cx = yrat
;	interrupts should be off
far_mcha:
	push	bp
	pushf
	cli
	push	ds
	push	es
	push	bx
	push	cx
	mov	ax,ss
	mov	gintss,ax
	mov	ax,sp
	mov	gintsp,ax
	mov	ax,seg _gintstk
	mov	ss,ax
	mov	ds,ax
	mov	es,ax
	mov	sp,offset _gintstk
	cmp	_gl_play, 0
	jne	nomchg
	push	cx
	push	bx
	mov	ax,offset mchange
	push	ax
	call	forkq
	add	sp,6
nomchg:
	mov	ax,gintss
	mov	ss,ax
	mov	ax,gintsp
	mov	sp,ax
	pop	cx
	pop	bx
	pop	es
	pop	ds
	popf
	pop	bp
	retf
;
;	drawrat(newx, newy)
;
drawrat:
	push	bp
	mov	bp,sp
	mov	bx,[bp+4]
	mov	cx,[bp+6]
	call	dword ptr _drwaddr
	pop	bp
	ret
;
;
justretf:
	retf
;
;	VOID idle(VOID):  tell the host (DESQview, Windows, DOSBox, QEMU ...) that
;	the AES has nothing to run, so that it does not burn the CPU in the
;	dispatcher loop.  INT 2Fh AX=1680h;  without a handler this is a no-op.
;	(idea from John Elliott's OpenGEM AES)
idle:
	mov	ax,1680h
	int	2Fh
	ret
;
;
	.data
calloff	dw	offset justretf
callseg	dw	seg justretf
_drwaddr	dw	offset justretf
drwseg	dw	seg justretf
_tikaddr	dw	offset tikcod
tikseg	dw	seg tikcod
_tiksav	dw	0
	dw	0
	dw 256 dup (?)
eintstk	dw	0
;
;
	.code
gintsp	dw	0
gintss	dw	0
eintsp	dw	0
eintss	dw	0
envsp	dw	0
envss	dw	0
;
;
	end
