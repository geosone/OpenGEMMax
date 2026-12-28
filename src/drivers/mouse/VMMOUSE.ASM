; VMMOUSE.COM - INT 33h mouse driver for the VMware/QEMU "vmmouse" absolute pointer
;
; A tiny TSR for testing GEM in QEMU (and VMware):  the pointer can then be set
; to absolute positions with the QEMU monitor (mouse_move) or follows the host
; pointer.  QEMU needs the default "vmport" (-machine pc) and a PS/2 mouse.
; Polls the backdoor from the timer tick (INT 08h, 18 Hz).
;
; INT 33h functions:  0 reset, 1/2 show/hide (no-op), 3 position+buttons, 4 set
; position, 7/8 range, 0Bh motion (zero), 0Ch user event handler.
;
; Open GEM Max, GPL-2.0-or-later.   Build:  jwasm -q -bin -Fo VMMOUSE.COM VMMOUSE.ASM
		.model	tiny
		.386
		.code
		org	100h
start:		jmp	init

BDMAGIC		equ	564D5868h
BDPORT		equ	5658h

old08		dd	0
old15		dd	0
usrmask		dw	0
usroff		dw	0
usrseg		dw	0
minx		dw	0
maxx		dw	639
miny		dw	0
maxy		dw	479
curx		dw	320
cury		dw	240
btns		dw	0
newx		dw	0
newy		dw	0
inpoll		db	0

; ---------------------------------------------------------------- INT 08h
int08		proc	far
		pushf
		call	dword ptr cs:[old08]
		cmp	byte ptr cs:inpoll, 0
		jne	i8out
		mov	byte ptr cs:inpoll, 1
		pushad
		push	ds
		push	es
		push	cs
		pop	ds
		mov	bp, 8			; at most 8 packets per tick
i8loop:		call	poll
		jc	i8done
		dec	bp
		jnz	i8loop
i8done:		pop	es
		pop	ds
		popad
		mov	byte ptr cs:inpoll, 0
i8out:		iret
int08		endp

; poll:  one packet from the backdoor.  CF = 1 when the queue is empty
poll		proc	near
		mov	eax, BDMAGIC
		xor	ebx, ebx
		mov	ecx, 40			; ABSPOINTER_STATUS
		mov	dx, BDPORT
		in	eax, dx
	ifdef	VMDEBUG
		push	es
		push	9F00h
		pop	es
		mov	dword ptr es:[0], eax
		test	eax, eax
		jz	dbgz
		mov	dword ptr es:[8], eax
dbgz:
		inc	word ptr es:[4]
		pop	es
	endif
		mov	ecx, eax
		and	ecx, 0FFFF0000h
		cmp	ecx, 0FFFF0000h
		je	pempty
		cmp	ax, 4
		jb	pempty
		mov	eax, BDMAGIC
		mov	ebx, 4
		mov	ecx, 39			; ABSPOINTER_DATA
		mov	dx, BDPORT
		in	eax, dx
		push	eax			; status/buttons
		movzx	eax, maxx
		movzx	edx, minx
		sub	eax, edx
		mul	ebx
		mov	esi, 65535
		xor	edx, edx
		div	esi
		movzx	edx, minx
		add	eax, edx
		mov	newx, ax
		movzx	eax, maxy
		movzx	edx, miny
		sub	eax, edx
		mul	ecx
		xor	edx, edx
		div	esi
		movzx	edx, miny
		add	eax, edx
		mov	newy, ax
		pop	eax
		xor	bx, bx			; new buttons
		test	al, 20h
		jz	pb1
		or	bl, 1
pb1:		test	al, 10h
		jz	pb2
		or	bl, 2
pb2:		test	al, 08h
		jz	pb3
		or	bl, 4
pb3:		xor	di, di			; event mask
		mov	ax, newx
		cmp	ax, curx
		jne	pmove
		mov	ax, newy
		cmp	ax, cury
		je	pnomv
pmove:		or	di, 1
pnomv:		mov	ax, bx
		xor	ax, btns		; changed buttons
		test	al, 1
		jz	pr1
		or	di, 2			; left press
		test	bl, 1
		jnz	pr1
		xor	di, 6			; left release instead
pr1:		test	al, 2
		jz	pm1
		or	di, 8
		test	bl, 2
		jnz	pm1
		xor	di, 18h
pm1:		test	al, 4
		jz	pdone
		or	di, 20h
		test	bl, 4
		jnz	pdone
		xor	di, 60h
pdone:		mov	btns, bx
		mov	ax, newx
		mov	si, ax
		sub	si, curx
		mov	curx, ax
		mov	ax, newy
		mov	cx, ax
		sub	cx, cury
		mov	cury, ax
	ifdef	VMDEBUG
		push	es
		push	9F00h
		pop	es
		mov	ax, curx
		mov	es:[0Ch], ax
		mov	ax, cury
		mov	es:[0Eh], ax
		mov	es:[10h], di
		mov	ax, usrmask
		mov	es:[12h], ax
		mov	ax, usrseg
		mov	es:[14h], ax
		inc	word ptr es:[16h]
		pop	es
	endif
		mov	ax, di
		test	ax, usrmask
		jz	pok
		cmp	usrseg, 0
		je	pok
		push	bp			; loop counter
		mov	di, cx
		mov	bx, btns
		mov	cx, curx
		mov	dx, cury
		call	dword ptr usroff
		pop	bp
pok:		clc
		ret
pempty:		stc
		ret
poll		endp

; ---------------------------------------------------------------- INT 33h
int33		proc	far
	ifdef	VMDEBUG
		push	es
		push	9F00h
		pop	es
		mov	es:[1Ah], ax
		inc	word ptr es:[18h]
		pop	es
	endif
		cmp	ax, 0
		je	f0
		cmp	ax, 3
		je	f3
		cmp	ax, 4
		je	f4
		cmp	ax, 7
		je	f7
		cmp	ax, 8
		je	f8
		cmp	ax, 0Bh
		je	fb
		cmp	ax, 0Ch
		je	fc
		iret
f0:		mov	ax, 0FFFFh
		mov	bx, 3
		iret
f3:		mov	bx, cs:btns
		mov	cx, cs:curx
		mov	dx, cs:cury
		iret
f4:		mov	cs:curx, cx
		mov	cs:cury, dx
		iret
f7:		mov	cs:minx, cx
		mov	cs:maxx, dx
		iret
f8:		mov	cs:miny, cx
		mov	cs:maxy, dx
		iret
fb:		xor	cx, cx
		xor	dx, dx
		iret
fc:		mov	cs:usrmask, cx
		mov	cs:usroff, dx
		mov	cs:usrseg, es
		iret
int33		endp

	ifdef	VMDEBUG
int15		proc	far
		push	ds
		push	bx
		push	9F00h
		pop	ds
		mov	bx, ds:[30h]
		cmp	bx, 40
		jae	i15x
		shl	bx, 1
		mov	ds:[40h+bx], ax
		inc	word ptr ds:[30h]
i15x:		pop	bx
		pop	ds
		jmp	dword ptr cs:[old15]
int15		endp
	endif

resend		label	byte

; ---------------------------------------------------------------- install
init:		mov	eax, BDMAGIC
		xor	ebx, ebx
		mov	ecx, 10			; GETVERSION
		mov	dx, BDPORT
		in	eax, dx
		cmp	ebx, BDMAGIC
		jne	nobd
		mov	eax, BDMAGIC		; enable the absolute pointer
		mov	ebx, 45414552h
		mov	ecx, 41
		mov	dx, BDPORT
		in	eax, dx
		mov	eax, BDMAGIC
		xor	ebx, ebx
		mov	ecx, 40
		mov	dx, BDPORT
		in	eax, dx
		mov	eax, BDMAGIC		; read the version id
		mov	ebx, 1
		mov	ecx, 39
		mov	dx, BDPORT
		in	eax, dx
		cmp	eax, 3442554Ah
		jne	nobd
		mov	eax, BDMAGIC		; request absolute packets
		mov	ebx, 53424152h
		mov	ecx, 41
		mov	dx, BDPORT
		in	eax, dx
		mov	ax, 3508h
		int	21h
		mov	word ptr old08, bx
		mov	word ptr old08+2, es
		mov	ax, 2508h
		mov	dx, offset int08
		int	21h
		mov	ax, 2533h
		mov	dx, offset int33
		int	21h
	ifdef	VMDEBUG
		mov	ax, 3515h
		int	21h
		mov	word ptr old15, bx
		mov	word ptr old15+2, es
		mov	ax, 2515h
		mov	dx, offset int15
		int	21h
	endif
		mov	dx, offset msgok
		mov	ah, 9
		int	21h
		mov	dx, offset resend
		add	dx, 15
		mov	cl, 4
		shr	dx, cl
		mov	ax, 3100h
		int	21h
nobd:		mov	dx, offset msgno
		mov	ah, 9
		int	21h
		mov	ax, 4C01h
		int	21h

msgok		db	'VMMOUSE: vmmouse absolute pointer, INT 33h installed.', 13, 10, '$'
msgno		db	'VMMOUSE: no VMware/QEMU vmmouse found.', 13, 10, '$'
		end	start
