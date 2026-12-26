

/************************************************************************/
/*                                                                      */
/*                   ****   ****  *   *   ***  *   *                    */
/*                   *   *  *     **  *  *     *   *                    */
/*                   ****   ***   * * *  *     *****                    */
/*                   *   *  *     *  **  *     *   *                    */
/*                   ****   ****  *   *   ***  *   *                    */
/*                                                                      */
/*                    The GEM Programmer's Workbench                    */
/*             Workbench include files and global variables             */
/*                                                                      */
/*                     +--------------------------+			*/
/*		       |       Dylan Harris       |			*/
/*		       | Cyberspace Services Ltd. |			*/
/*		       |                          |			*/
/*		       |   www.cyberspace.co.uk   |			*/
/*		       |  dylan@cyberspace.co.uk  |			*/
/*		       |                          |			*/
/*		       |      070 50 164 263      |			*/
/*		       |    0870 052 4051 (Fax)   |			*/
/*		       |                          |			*/
/*		       |   Originally written by  |			*/
/*		       |     Dylan Harris for     |			*/
/*		       |   Software Experts Ltd.  |			*/
/*		       +--------------------------+			*/
/************************************************************************/

#define READ_ERROR 1
#include "btype.h"       /* GEM and workbench bindings */

LONG dos_alloc ();       /* ommitted from dosbind.h */

/* workbench globals */

extern window_struct __window [QUANTITY_WINDOWS]; /* window details        */

extern GRECT __drag_start,        /* start of drag area    */
             __drag_finish;       /* finish of drag area   */
extern WORD  __curwin,            /* current window        */
             __wb_flags,          /* er, only one flag at the moment: */
                                  /*                                  */
                                  /*  WB_SUPRESS_REDRAW  Ignore next  */
                                  /*                     redraw mesag */
                                  /*                                  */
             __vdi_handle,        /* AES's VDI handler     */
             __event,             /* events which occured  */
             __cellw, __cellh,    /* character cell w & h  */
             __mousex, __mousey;  /* mouse position        */
extern LONG  __menuaddr;          /* menu address          */


