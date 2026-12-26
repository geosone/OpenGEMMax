/*
*	Stub for the debug output routines of GEMDBG.C.  The real ones are
*	only linked with -DXM_AES_DEBUG=ON (cmake):  without it GEM.EXE would
*	exceed the 64K code segment of the small model.
*/
void dbg()
{
}
