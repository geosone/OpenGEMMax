; PROEND.ASM  -- JWasm version of PROEND.A86 (Open GEM Max).  Linked last:  _PROGEND marks
; the end of the data (DESKSTAR.ASM resizes the DOS memory block up to it) and G, the global
; structure of the Desktop (GLOBES, sizeglo() bytes), starts right here, behind the image.
; Copyright 1999, Caldera Thin Clients, Inc.  GNU Public License.
	.8086
	.model	small
	option	casemap:none
_ZEND	segment	word public 'ENDDATA'
	PUBLIC		_G, _PROGEND
_G		dw	0		; the rest of G follows, behind the image
_PROGEND	dw	0
_ZEND	ends
DGROUP	group	_ZEND
	end
