;    File              : $Workfile: GDOSMSG.DAS$
;
;    Description       : GEM VDI language dependent items
;
;    Original Author   : 08/11/91 Keiko Hatamori
;
;    Last Edited By    : $Author: AWIGHTMA$
;
;-----------------------------------------------------------------------;
;       Copyright 1999, Caldera Thin Clients, Inc.                      ;
;       This software is licenced under the GNU Public License.         ;
;       Please see LICENSE.TXT for further information.                 ;
;                                                                       ;
;                  Historical Copyright                                 ;
;	Copyright (C) 1976-1992 Digital Research Inc. All rights	;
;	reserved. The Software Code contained in this listing is	;
;	proprietary to Digital Research Inc., Monterey,			;
;	California, and is covered by U.S. and other copyright		;
;	protection. Unauthorized copying, adaption, distribution,	;
;	use or display is prohibited and may be subject to civil	;
;	and criminal penalties. Disclosure to others is			;
;	prohibited. For the terms and conditions of software use,	;
;	refer to the appropriate Digital Research Licence		;
;	Agreement.							;
;-----------------------------------------------------------------------;
;
;    *** Current Edit History ***
;    *** End of Current Edit History ***
;
;    $Log: $
;    GDOSMSG.DAS 1.1 92/07/23 18:07:25 AWIGHTMA
;    ;	16/Jun/92	atw	Language dependent variable for chev support
;    
;
;    ENDLOG

SUPPRESS_EXTERNALS	equ	1
include	equates.inc		; contains equates, definitions and externals

; Public data.
		public	work_table_full
		public	resident_driver
		public	location_info
		public	bad_driver
		public	not_installed_msg
		public	aside_error
		public	aside_msg
		public	command_error
		public	any_key
		public	chev_support
		public	fatal_msg

		public	app_error
		public	invalid_addr
		public	no_drivers
		public	no_mem
		public	no_screen
		public	no_table
if CHGENV
		public	cntry_error
		public	error_message
endif

;************************************************************************
;	from DATA.ASM
;************************************************************************
chev_support		dw	FALSE	; set to TRUE in Japan only
					; enables the CHEV.EXE exec call.
work_table_full		db	'                         $'
					; 'Too many resident drivers$'
resident_driver		db	'                   '
					; 'Resident driver at '
location_info		db	4 dup (0)
			db	':0000',CR,LF,'$'
bad_driver		db	'Corrupted driver file                          $'
not_installed_msg	db	CR, LF
			db	'Execution terminated.                          '
			db	CR, LF, '$'
aside_error		db	CR, LF
aside_msg		db	'Unable to load ViewMAX                         $'
command_error		db	'Command line error                             $'
any_key			db	CR, LF
			db	'Press any key to continue                      $'


;************************************************************************
;	from INIFILE.ASM
;************************************************************************
fatal_msg	db	'Bad or missing VIEWMAX.INI file                 $'


;************************************************************************
;	from OVERLAY.ASM
;************************************************************************
app_error	db	'ViewMAX not found                              $'
invalid_addr	db	'Invalid memory block address                   $'
no_drivers	db	'No drivers found                               $'
no_mem		db	'Insufficient memory                            $'
no_screen	db	'No screen driver found                         $'
no_table	db	'Corrupted memory table                         $'

if CHGENV
;************************************************************************
;	from CHEV.ASM
;************************************************************************
cntry_error	db	'ViewMAX does not support current country mode  $'
error_message	db	'An error occurred executing CHEV.EXE           '
		db	CR, LF
		db	'Press any key to continue                      $'
endif

CODE	ends
		end
