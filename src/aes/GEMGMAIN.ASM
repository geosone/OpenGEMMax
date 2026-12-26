; converted from GEMGMAIN.A86 by cmake/a86conv.py, then fixed by hand
	.8086
	.model	small
	option	casemap:none

;/*	GEMGMAIN.A86		4/18/84 - 06/07/85	Lee Lorenzen	*/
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
	.code
	PUBLIC		gomain
	PUBLIC		terminate
	extrn		main_:near
;
;
;	go to the application
;
gomain:
	call	main_
;
;	go back to dos
;
terminate:
	mov	ax,04c00h
	int	21h
;
	end
