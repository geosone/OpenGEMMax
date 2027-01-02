;	XMCORE.ASM	Open GEM Max	the FreeGEM/XM channel layer's assembler glue,
;			ported from RASM-86 (INTS.A86, STEALKBD.A86, CUTASM.A86,
;			DOSASM.A86, and the GDOS.OBJ/LOAD.OBJ interface listed in
;			reference/xm-3.0beta4/gdos-objects-without-source/GDOSLOAD.EXP)
;			to JWasm.  Assembled into the CODE segment of the ViewMAX
;			GDOS (tools/build-xmgdos.sh); the C part (CH.C, SW.C, ...)
;			is Open Watcom compact model in _TEXT (near calls, arguments
;			on the stack, names without underscore, see src/aes/xmabi.h).
;
;	Historical copyright: Digital Research Inc. 1985-1986, Caldera Thin
;	Clients, Inc. 1999, Ben A L Jemmett 2000 (the INT 16h fix).
;	This software is licenced under the GNU Public License.

include	equates.inc

RETURN_KEY	equ	1c0dh
ESCAPE_KEY	equ	4eh
GEM_INT		equ	0efh

; ---- C part (near, in _TEXT, DS = DGROUP while it runs)
		extrn	ch_entry:near
		extrn	ch_start:near
		extrn	ch_end:near
		extrn	dp_kbint:near

; ---- seen by the C part
		public	gd_cli, gd_exec, gdos_ds
		public	take_kbd, rest_kbd, setpchar, setescky
		public	ros_scur, ros_gcur, ros_revvid, ros_gchar, ros_gmod, ros_smod
		public	__DOS
		public	chg_ints, rest_ints, set_hooks
		public	_ad_contr, _ad_intin, _ad_intout
; ---- seen by the GDOS core (ENTRY.ASM / LOADER.ASM patches)
		public	xm_hook, xm_start, xm_end, kbescflg, in_gdos, esckey, pastechar

CODE		ends
_DATA		segment
; ---- C data (declared in _DATA so that the frame is DGROUP)
		extrn	_gl_curss:word
		extrn	_gl_cursp:word
		extrn	_ad_scrn:dword
		extrn	_DOS_AX:word, _DOS_BX:word, _DOS_CX:word, _DOS_DX:word
		extrn	_DOS_DS:word, _DOS_ES:word, _DOS_SI:word, _DOS_DI:word
		extrn	_DOS_ERR:word
_ad_contr	dd	0		; the caller's contrl/intin/intout arrays,
_ad_intin	dd	0		; copied by xm_hook from the parameter block
_ad_intout	dd	0
		dw	128 dup (0)
kbstack_top	dw	0
		dw	1024 dup(0)	; stack of the C code (2 KB, measured 274 bytes max)
						;  (SS = DGROUP, the pointers
gstack_end	dw	0		; of the XM sources are DS relative)
gtop		dw	offset DGROUP:gstack_end
_DATA		ends

CODE		segment
		assume	cs:CODE, ds:nothing, es:nothing

gdos_ds		dw	0		; DGROUP segment (set by xm_start)
ad_int16	dd	0		; original int 16h
ad_int21	dd	0		; original int 21h
esckey		db	ESCAPE_KEY
pastechar	dw	0
funcnum		dw	-1
cpos_0ah	dw	0
one		dw	1
kbescflg	dw	0		; 0 no event, 1 ESC key in int 16h, 2 in int 21h
in_gdos		dw	0		; inside the GDOS: do not trace int 21h
dseg_c		dw	0		; DGROUP, for the hook

;*****************************************************************
; gd_cli:  disable interrupts (called before the interrupt table is copied)
gd_cli:
		cli
		ret

;*****************************************************************
; gd_exec(cmd: LONG, parmblock: near ptr into DGROUP) -> 0 or DOS error
;	runs a DOS program (the first load of a DOS application channel)
sav_ss		dw	0
sav_sp		dw	0
sav_ds		dw	0
gd_exec:
		push	bp
		mov	bp, sp
		push	es
		push	ds
		push	si
		push	di
		mov	ax, ds:gtop		; a nested channel call uses the stack below
		push	ax
		mov	ds:gtop, sp
		mov	cs:sav_ds, ds
		mov	cs:sav_ss, ss
		mov	cs:sav_sp, sp
		mov	ax, ds
		mov	es, ax
		mov	bx, [bp+8]		; es:bx -> exec parameter block
		lds	dx, [bp+4]		; ds:dx -> command
		mov	cs:in_gdos, 0		; let the DOS application be traced
		mov	ax, 4b00h
		int	21h
		cli
		mov	ss, cs:sav_ss
		mov	sp, cs:sav_sp
		sti
		mov	ds, cs:sav_ds
		mov	cs:in_gdos, 1
		pop	ax
		mov	ds:gtop, ax
		jc	ge_err
		xor	ax, ax
ge_err:
		pop	di
		pop	si
		pop	ds
		pop	es
		pop	bp
		ret

;*****************************************************************
; __DOS:  INT 21h with the registers in DOS_AX ... DOS_ERR (GEMDOS.C)
savax		dw	0
savds		dw	0
__DOS:
		push	bp
		mov	bp, sp
		push	es
		push	si
		push	di
		mov	di, ds:_DOS_DI
		mov	si, ds:_DOS_SI
		mov	ax, ds:_DOS_ES
		mov	es, ax
		mov	ax, ds:_DOS_AX
		mov	bx, ds:_DOS_BX
		mov	cx, ds:_DOS_CX
		mov	dx, ds:_DOS_DX
		mov	cs:savax, ax
		push	ds
		mov	ax, ds:_DOS_DS
		mov	ds, ax
		mov	ax, cs:savax
		int	21h
		mov	cs:savax, ax
		mov	ax, ds
		mov	cs:savds, ax
		pop	ds
		mov	ax, cs:savax
		jc	d_error
		mov	ds:_DOS_ERR, 0
		jmp short d_exit
d_error:
		mov	ds:_DOS_ERR, 1
d_exit:
		mov	ds:_DOS_AX, ax
		mov	ds:_DOS_BX, bx
		mov	ds:_DOS_CX, cx
		mov	ds:_DOS_DX, dx
		mov	ax, cs:savds
		mov	ds:_DOS_DS, ax
		mov	ax, es
		mov	ds:_DOS_ES, ax
		mov	ds:_DOS_SI, si
		mov	ds:_DOS_DI, di
		pop	di
		pop	si
		pop	es
		pop	bp
		ret

;*****************************************************************
; CUTASM:  character screen access for cut and paste
ros_scur:
		push	bp
		mov	bp, sp
		mov	dx, 4[bp]		; cursor x
		mov	ax, 6[bp]		; cursor y
		mov	ah, al
		xor	al, al
		or	dx, ax
		xor	bx, bx			; page 0
		xor	ax, ax
		mov	ah, 2			; set cursor position
		int	10h
		pop	bp
		ret

ros_revvid:
		push	bp
		mov	bp, sp
		push	ds
		mov	di, 4[bp]		; offset
		mov	cx, 6[bp]		; width
		mov	ax, word ptr ds:_ad_scrn+2	; segment of the screen
		mov	ds, ax
		mov	ax, 7700h
xorloop:
		xor	ds:[di], ax
		inc	di
		inc	di
		loop	xorloop
		pop	ds
		pop	bp
		ret

ros_gchar:
		push	bp
		mov	bp, sp
		push	ds
		mov	di, 4[bp]
		mov	ax, word ptr ds:_ad_scrn+2
		mov	ds, ax
		mov	ax, ds:[di]
		and	ax, 007Fh
		pop	ds
		pop	bp
		ret

ros_gcur:
		mov	ah, 3
		mov	bh, 0
		int	10h
		mov	ax, dx
		ret

ros_gmod:
		mov	ah, 3
		mov	bh, 0
		int	10h
		mov	ax, cx
		ret

ros_smod:
		pop	ax
		pop	cx
		push	cx
		push	ax
		mov	ah, 1
		int	10h
		ret

;*****************************************************************
; STEALKBD:  paste characters through int 16h while a DOS program waits
it16_of		dw	0
it16_sg		dw	0

take_kbd:
		push	bp
		mov	bp, sp
		push	es
		push	ds
		mov	al, 16h
		mov	ah, 35h
		int	21h			; es:bx = int 16h
		mov	cs:it16_sg, es
		mov	cs:it16_of, bx
		mov	ah, 25h
		mov	dx, cs
		mov	ds, dx
		mov	dx, offset handl_kbd
		int	21h
		pop	ds
		pop	es
		pop	bp
		ret

rest_kbd:
		mov	bx, es
		xor	ax, ax
		mov	es, ax
		mov	ax, cs:it16_of
		mov	es:[58h], ax
		mov	ax, cs:it16_sg
		mov	es:[5ah], ax
		mov	es, bx
		ret

kb_ss		dw	0
kb_sp		dw	0
ax_save		dw	0
cx_save		dw	0
dx_save		dw	0
kb_rent		dw	0

handl_kbd:
		cmp	cs:kb_rent, 0
		je	h1
		mov	ax, 1
		dec	ax
		retf	2
h1:		sti
		mov	cs:kb_ss, ss		; use the local stack
		mov	cs:kb_sp, sp
		mov	cs:ax_save, ax
		mov	cs:cx_save, cx
		mov	cs:dx_save, dx
		mov	ax, cs:gdos_ds
		mov	ss, ax
		mov	sp, offset DGROUP:kbstack_top
		push	bp
		push	es
		push	ds
		push	bx
		push	si
		push	di
		inc	cs:kb_rent
		mov	ds, ax
		mov	ax, cs:ax_save
		mov	al, ah
		xor	ah, ah
		and	al, 0fh			; 10h/11h/12h (enhanced) act like 00h/01h/02h
		mov	bp, sp
		push	ax
		call	dp_kbint
		mov	sp, bp
		mov	cs:ax_save, ax
		dec	cs:kb_rent
		mov	ax, 2			; clear ZF for the status call
		dec	ax
		pop	di
		pop	si
		pop	bx
		pop	ds
		pop	es
		pop	bp
		mov	ax, cs:kb_ss
		mov	ss, ax
		mov	sp, cs:kb_sp
		mov	cx, cs:cx_save
		mov	dx, cs:dx_save
		mov	ax, cs:ax_save
		retf	2

;*****************************************************************
; CHASM:  BIOS video and DOS helpers of the channel layer (RASM-86 externals were
; truncated to 6 characters:  dos_pars is dos_parsefilename here)
		public	cnt_blks, vd_gmode, vd_scpos, vd_gcpos, dos_parsefilename, callfar

; WORD cnt_blks(addr: LONG, len: WORD):  blanks in a character screen buffer
cnt_blks:
		push	bp
		mov	bp, sp
		push	es
		mov	di, 4[bp]
		mov	es, 6[bp]
		mov	cx, 8[bp]
		shr	cx, 1
		mov	ax, 0
cb_loop:
		cmp	byte ptr es:[di], 20h
		jne	cb_skip
		inc	ax
cb_skip:
		inc	di
		inc	di
		loop	cb_loop
		pop	es
		pop	bp
		ret

vd_gmode:
		mov	ah, 0fh
		int	10h
		ret

vd_scpos:
		push	bp
		mov	bp, sp
		mov	ah, 2
		mov	bh, 4[bp]
		mov	dx, 6[bp]
		int	10h
		pop	bp
		ret

vd_gcpos:
		push	bp
		mov	bp, sp
		mov	ah, 3
		mov	bh, 4[bp]
		int	10h
		mov	ax, dx
		pop	bp
		ret

; BYTE dos_parsefilename(string: LONG, fcb: LONG, mode: BYTE)
dos_parsefilename:
		push	bp
		mov	bp, sp
		push	ds
		push	es
		mov	ah, 29h
		mov	si, 4[bp]
		mov	ds, 6[bp]
		mov	di, 8[bp]
		mov	es, 10[bp]
		mov	al, 12[bp]
		int	21h
		mov	ah, 0
		pop	es
		pop	ds
		pop	bp
		ret

; callfar(addr: LONG, pid: WORD):  far call with the pid in AX
callfar:
		push	bp
		mov	bp, sp
		mov	ax, 8[bp]
		call	dword ptr 4[bp]
		pop	bp
		ret

;*****************************************************************
; INTS:  int 16h (paste character, ESC key) and int 21h (trace) hooks
chg_ints:
	ifdef XMNOHOOK
		ret
	endif
		xor	ax, ax
		mov	es, ax
		mov	ax, es:[58h]		; int 16h
		mov	word ptr cs:ad_int16, ax
		mov	word ptr es:[58h], offset gd_int16
		mov	ax, es:[5ah]
		mov	word ptr cs:ad_int16+2, ax
		mov	word ptr es:[5ah], cs
		mov	ax, es:[84h]		; int 21h
		mov	word ptr cs:ad_int21, ax
		mov	word ptr es:[84h], offset gd_int21
		mov	ax, es:[86h]
		mov	word ptr cs:ad_int21+2, ax
		mov	word ptr es:[86h], cs
		ret

; set_hooks:  put our int 16h/21h vectors back into the IVT (without saving
; the originals again).  Used after the IVT was loaded from a snapshot that
; was taken before chg_ints.
set_hooks:
	ifdef XMNOHOOK
		ret
	endif
		xor	ax, ax
		mov	es, ax
		cli
		mov	word ptr es:[58h], offset gd_int16
		mov	word ptr es:[5ah], cs
		mov	word ptr es:[84h], offset gd_int21
		mov	word ptr es:[86h], cs
		sti
		ret

rest_ints:
		mov	ax, 0			; mov, not xor: keep CF
		mov	es, ax
		mov	ax, word ptr cs:ad_int16
		mov	es:[58h], ax
		mov	ax, word ptr cs:ad_int16+2
		mov	es:[5ah], ax
		mov	ax, word ptr cs:ad_int21
		mov	es:[84h], ax
		mov	ax, word ptr cs:ad_int21+2
		mov	es:[86h], ax
		ret

gd_int16:
	ifdef XMDBG
		call	xm_dbg16
	endif
		cmp	cs:in_gdos, 0		; reentrancy
		je	check_function
		jmp	dword ptr cs:ad_int16
check_function:
		cmp	ah, 2
		jb	chk_for_char_avail
		cmp	ah, 10h			; enhanced keyboard read (DOS 6.x)
		je	chk_for_char_avail
		cmp	ah, 11h			; enhanced keyboard poll
		je	chk_for_char_avail
		jmp	dword ptr cs:ad_int16	; not ours:  on to the BIOS
chk_for_char_avail:
		push	bp			; restore the entry flags
		mov	bp, sp
		push	ax
		mov	ax, 6[bp]
		push	ax
		popf
		pop	ax
		pop	bp
		cmp	ah, 1
		je	is_poll
		cmp	ah, 11h
		jne	chk_paste		; func 0 or 10h
is_poll:
		cmp	cs:pastechar, 0		; func 1, poll
		je	chk_bios
		mov	ax, cs:pastechar
		cmp	cs:one, 0		; ZF = 0
		retf	2
chk_bios:
		pushf
		call	dword ptr cs:ad_int16
		jnz	chk_char
		retf	2			; ZF = 1
chk_char:
		cmp	ah, cs:esckey
		je	clear_char
		cmp	cs:one, 0
		retf	2
clear_char:
		mov	ah, 0
		pushf
		call	dword ptr cs:ad_int16
		mov	cs:kbescflg, 1
		cmp	cs:funcnum, -1
		jne	skip_gdos_int
		int	GEM_INT
		jmp short no_code_ret
skip_gdos_int:
		mov	ax, cs:funcnum
		cmp	ah, 0ah
		je	send_cr
		cmp	ah, 07h
		je	send_cr
		cmp	ah, 0ch
		jne	no_code_ret
		cmp	al, 0ah
		je	send_cr
		cmp	al, 07h
		je	send_cr
no_code_ret:
		xor	ax, ax			; ZF = 1
		retf	2
send_cr:
		mov	ax, RETURN_KEY
		mov	cs:pastechar, RETURN_KEY
		cmp	cs:one, 0
		retf	2
chk_paste:
		cmp	cs:pastechar, 0
		je	get_bios_char
		mov	ax, cs:pastechar
		mov	cs:pastechar, 0
		iret
get_bios_char:
		pushf
		call	dword ptr cs:ad_int16
		cmp	ah, cs:esckey
		je	plus_key_hit
		iret
plus_key_hit:
		mov	cs:kbescflg, 1
		cmp	cs:funcnum, -1
		jne	skip_gdos
		int	GEM_INT
		mov	ax, cs:pastechar
		cmp	ax, 0
		je	get_bios_char
		mov	cs:pastechar, 0
		iret
skip_gdos:
		mov	ax, 1c0dh
		iret

setpchar:
		push	bp
		mov	bp, sp
		mov	ax, 4[bp]
		mov	cs:pastechar, ax
		pop	bp
		ret

setescky:
		push	bp
		mov	bp, sp
		mov	al, 4[bp]
		mov	cs:esckey, al
		pop	bp
		ret

gd_int21:
	ifdef XMDBG
		call	xm_dbg21
	endif
		cmp	cs:in_gdos, 1
		je	jmp_to_int_21
		cmp	ah, 0
		je	jmp_to_int_21
		cmp	ah, 4ah
		jbe	chk_0ah
jmp_to_int_21:
		jmp	dword ptr cs:ad_int21
chk_0ah:
		cmp	ah, 0ah
		jne	prepare_to_call_int21
		push	ax
		push	bx
		push	cx
		push	dx
		mov	ah, 3
		mov	bh, 0
		int	10h
		mov	cs:cpos_0ah, dx
		pop	dx
		pop	cx
		pop	bx
		pop	ax
prepare_to_call_int21:
		mov	cs:funcnum, ax
		push	bp			; restore the entry flags
		mov	bp, sp
		push	ax
		mov	ax, 6[bp]
		push	ax
		popf
		pop	ax
		pop	bp
		pushf
		call	dword ptr cs:ad_int21	; DOS
		pushf
		cmp	cs:kbescflg, 0
		je	int21ret
		push	ax
		mov	ax, cs:funcnum
		push	ax
		cmp	ah, 0ah
		jne	call_gdos
		call	fix_prompt
call_gdos:
		mov	cs:funcnum, -1
		mov	cs:kbescflg, 2
		int	GEM_INT
		pop	cs:funcnum
		mov	ax, cs:funcnum
		cmp	ah, 06h
		je	pop_and_return
		cmp	ax, 0c06h
		je	pop_and_return
		pop	ax
		mov	ax, cs:funcnum
		popf
		jmp	chk_0ah			; execute the DOS function again
pop_and_return:
		pop	ax
int21ret:
		mov	cs:funcnum, -1
		popf
		retf	2

fix_prompt:
		push	ax
		push	bx
		push	cx
		push	dx
		mov	ah, 2
		mov	dx, cs:cpos_0ah
		mov	bh, 0
		int	10h
		mov	ah, 9
		mov	bh, 0
		mov	cx, 80
		mov	al, 20h
		mov	bl, 07h
		int	10h
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

;*****************************************************************
; Hooks for the ViewMAX GDOS core (patched into ENTRY.ASM and LOADER.ASM)

; xm_start:  before the loader execs the shell:  set up the channel layer

; debug markers (XMDBG=1): characters in row 20 of the text screen
mark		macro	c, n
	ifdef XMDBG
		push	es
		push	ax
		mov	ax, 0b800h
		mov	es, ax
		mov	word ptr es:[3200+n*2], 0f00h+c
		pop	ax
		pop	es
	endif
		endm

		public	dbgmark
dbgmark:
		push	bp
		mov	bp, sp
		push	es
		push	bx
		mov	ax, 0b800h
		mov	es, ax
		mov	bx, 6[bp]
		shl	bx, 1
		mov	ax, 4[bp]
		mov	ah, 0fh
		mov	es:[bx+3200], ax
		pop	bx
		pop	es
		mov	ax, 4[bp]
		mov	ah, 0a0h
		call	xm_log
		pop	bp
		ret

; xm_dbgax:  (debug) AX and flags as hex on screen row 21, everything preserved
		public	xm_dbgax
xm_dbgax:
		pushf
		push	ax
		push	bx
		push	cx
		push	es
		mov	bx, 0b800h
		mov	es, bx
		mov	bx, 3360		; row 21
		mov	cx, 4
xd_l:
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		push	ax
		and	al, 0fh
		add	al, '0'
		cmp	al, '9'
		jbe	xd_d
		add	al, 7
xd_d:
		mov	ah, 0fh
		mov	es:[bx], ax
		add	bx, 2
		pop	ax
		loop	xd_l
		pop	es
		pop	cx
		pop	bx
		pop	ax
		popf
		ret

; xm_dbg21:  (debug) AX and flags as hex on screen row 22, everything preserved
		public	xm_dbg21
xm_dbg21:
		pushf
		push	ax
		push	bx
		push	cx
		push	es
		mov	bx, 9f30h		; ring of the INT 21h AX values at 9F300h
		mov	es, bx
		mov	bx, es:[1feh]
		and	bx, 0feh
		mov	es:[bx], ax
		add	bx, 2
		mov	es:[1feh], bx
		cmp	ah, 4bh		; copy the file name of an EXEC to 9F500h
		jne	x21_no4b
		push	si
		push	di
		mov	si, dx
		mov	bx, 9f50h
		mov	es, bx
		xor	di, di
		mov	cx, 40
		cld
x21_cp:		lodsb
		stosb
		loop	x21_cp
		mov	bx, sp		; caller cs:ip of the EXEC to 9F540h
		mov	ax, ss:[bx+16]
		mov	es:[40h], ax
		mov	ax, ss:[bx+18]
		mov	es:[42h], ax
		pop	di
		pop	si
x21_no4b:
		mov	bx, 0b800h
		mov	es, bx
		mov	bx, 3520		; row 22
		mov	cx, 4
x2_l:
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		push	ax
		and	al, 0fh
		add	al, '0'
		cmp	al, '9'
		jbe	x2_d
		add	al, 7
x2_d:
		mov	ah, 0fh
		mov	es:[bx], ax
		add	bx, 2
		pop	ax
		loop	x2_l
		pop	es
		pop	cx
		pop	bx
		pop	ax
		popf
		ret

; xm_dbg16:  (debug) AX and flags as hex on screen row 23, everything preserved
		public	xm_dbg16
xm_dbg16:
		pushf
		push	ax
		push	bx
		push	cx
		push	es
		mov	bx, 0b800h
		mov	es, bx
		mov	bx, 3680		; row 23
		mov	cx, 4
x3_l:
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		push	ax
		and	al, 0fh
		add	al, '0'
		cmp	al, '9'
		jbe	x3_d
		add	al, 7
x3_d:
		mov	ah, 0fh
		mov	es:[bx], ax
		add	bx, 2
		pop	ax
		loop	x3_l
		pop	es
		pop	cx
		pop	bx
		pop	ax
		popf
		ret

; dbgw(value, cell):  (debug, C) 4 hex digits at text cell 'cell' of row 20
		public	dbgw
dbgw:
		push	bp
		mov	bp, sp
		push	ax
		mov	ax, 0d0d0h
		call	xm_log
		mov	ax, 4[bp]
		call	xm_log
		pop	ax
		push	es
		push	bx
		push	cx
		mov	bx, 0b800h
		mov	es, bx
		mov	bx, 6[bp]
		shl	bx, 1
		add	bx, 3200
		mov	ax, 4[bp]
		mov	cx, 4
dw_l:
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		rol	ax, 1
		push	ax
		and	al, 0fh
		add	al, '0'
		cmp	al, '9'
		jbe	dw_d
		add	al, 7
dw_d:
		mov	ah, 0fh
		mov	es:[bx], ax
		add	bx, 2
		pop	ax
		loop	dw_l
		pop	cx
		pop	bx
		pop	es
		pop	bp
		ret

; xm_log:  (debug) append AX to a log at 9E00:0000
xm_log:
		push	es
		push	bx
		mov	bx, 9e00h
		mov	es, bx
		mov	bx, cs:logp
		mov	es:[bx], ax
		add	bx, 2
		cmp	bx, 1000h
		jb	xl_ok
		sub	bx, 2		; full:  keep the first 2048 words
xl_ok:
		mov	cs:logp, bx
		pop	bx
		pop	es
		ret
logp		dw	0

xm_start:
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es
		mov	ax, seg _gl_curss	; DGROUP
		mov	cs:gdos_ds, ax
		mov	cs:dseg_c, ax
		mov	ds, ax
		mark	'1', 0
		mov	bx, sp
		mov	dx, ss
		cli
		mov	ss, ax
		mov	sp, ds:gtop
		sti
		push	dx
		push	bx
	ifndef XMNOSTART
		call	ch_start
	endif
		mark	'2', 1
		call	chg_ints
		pop	bx
		pop	dx
		cli
		mov	ss, dx
		mov	sp, bx
		sti
		mark	'3', 2
		pop	es
		pop	ds
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

; xm_end:  after the shell has terminated (the flags of the exec are kept)
xm_end:
		pushf
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es
		mov	ax, cs:dseg_c
		mov	ds, ax
		mov	bx, sp
		mov	dx, ss
		cli
		mov	ss, ax
		mov	sp, ds:gtop
		sti
		push	dx
		push	bx
		call	rest_ints
		call	ch_end
		pop	bx
		pop	dx
		cli
		mov	ss, dx
		mov	sp, bx
		sti
		pop	es
		pop	ds
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		popf
		ret

; xm_hook:  called by gdos_entry right after it saved the registers.
;	ds:dx = the caller's parameter block.  Returns CF = 1 when the call was
;	an XM channel call (escape 10..18, 30 or the ESC key) and is done:
;	gdos_entry then leaves through its normal exit with the (possibly
;	switched) stack.  CF = 0:  an ordinary VDI call.
xm_hook:
		mark	'H', 3
		cmp	cs:kbescflg, 0
		jne	xh_do			; keyboard escape:  no parameter block
		push	ds
		push	es
		push	bx
		push	si
		mov	si, dx
		les	bx, ds:[si]		; contrl
	ifdef XMDBG
		push	ax
		mov	ax, es:[bx]
		call	xm_log
		mov	ax, es:10[bx]
		call	xm_log
		mov	ax, ss
		call	xm_log
		pop	ax
	endif
		cmp	word ptr es:[bx], -1	; escape?
		jne	xh_no
		mov	ax, es:10[bx]		; escape function number
		cmp	ax, 30
		je	xh_yes
		cmp	ax, 10
		jb	xh_no
		cmp	ax, 18
		ja	xh_no
xh_yes:
		mov	ax, seg _ad_contr	; DGROUP
		mov	es, ax
		mov	ax, ds:[si+0]		; contrl
		mov	word ptr es:_ad_contr, ax
		mov	ax, ds:[si+2]
		mov	word ptr es:_ad_contr+2, ax
		mov	ax, ds:[si+4]		; intin
		mov	word ptr es:_ad_intin, ax
		mov	ax, ds:[si+6]
		mov	word ptr es:_ad_intin+2, ax
		mov	ax, ds:[si+12]		; intout
		mov	word ptr es:_ad_intout, ax
		mov	ax, ds:[si+14]
		mov	word ptr es:_ad_intout+2, ax
		pop	si
		pop	bx
		pop	es
		pop	ds
		jmp short xh_do
xh_no:
		pop	si
		pop	bx
		pop	es
		pop	ds
		clc
		ret
xh_do:
		mov	cs:in_gdos, 1
		mov	ax, seg _gl_curss
		mov	ds, ax
		mov	ds:_gl_curss, ss	; the switcher saves/loads these
		mov	ds:_gl_cursp, sp
		cli
		mov	ss, ax
		mov	sp, ds:gtop
		sti
		mark	'E', 4
	ifdef XMDBG
		mov	ax, 0eeeeh
		call	xm_log
		mov	ax, ss
		call	xm_log
		mov	ax, sp
		call	xm_log
	endif
		push	cs:kbescflg
		call	ch_entry
		mark	'e', 5
	ifdef XMDBG
		mov	ax, 0e0e0h
		call	xm_log
	endif
		add	sp, 2
		mov	ax, seg _gl_curss
		mov	ds, ax
		cli
		mov	ss, ds:_gl_curss	; possibly another channel's stack
		mov	sp, ds:_gl_cursp
		sti
	ifdef XMDBG
		mov	ax, ss
		call	xm_log
		mov	ax, sp
		call	xm_log
		mov	ax, 0f1f1h
		call	xm_log
		pushf
		pop	ax
		call	xm_log
	endif
		mov	cs:kbescflg, 0
		mov	cs:in_gdos, 0
		stc
		ret

		public	xm_end_seg
xm_end_seg	dw	seg xm_end_marker
		public	xm_end_off
xm_end_off	dw	offset xm_end_marker
CODE		ends
; The GDOS loader keeps only the image up to its overlay point resident and loads the
; drivers behind it.  xm_end_seg tells it (overlay.asm, patched by build-vmgdos.sh) that the
; image, with the C code and DGROUP, extends up to the segment of xm_end_marker.
ZZEND		segment	para public 'ZZEND'
xm_end_marker	db	16 dup (0)
ZZEND		ends

		end
