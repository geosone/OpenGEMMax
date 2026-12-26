; converted from PROEND.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	PROEND.A86		4/18/84 - 4/18/84	Lee Lorenzen	*/
;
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
; PROGEND must lie above everything else of the data group (the start-up
; code shrinks the DOS block to DS + D + PROGEND), so it has a segment of
; its own that the linker puts last.
_ZEND	segment	word public 'ENDDATA'
	PUBLIC		_D, _PROGEND
_D		dw	0		; THEGLO follows, behind the image
_PROGEND	dw	0
_ZEND	ends
DGROUP	group	_ZEND
	end
