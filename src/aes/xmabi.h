/* xmabi.h  (force-included, wcc -fi=):  the calling convention of the Lattice C
   code GEM/XM was written for, so the A86/JWasm modules keep their layout:
   arguments on the stack, pushed right to left, caller removes them, names
   without a leading or trailing underscore, result in AX (DX:AX for a long;
   Lattice used AX:BX, the asm modules know), BP and DS preserved;  the asm
   modules (inside, rc_copy, ...) trash SI and DI, so wcc must not keep
   register variables in them across calls (modify list).
   Data names get a leading underscore from wcc (_rlr, _D, ...). */
#pragma aux default "*" parm caller [] value struct float struct routine [ax] modify [ax bx cx dx es si di]

/* Asm routines that take their own arguments off the stack (pop return
   address, pop arguments, push return address, ret): Lattice's caller
   restored SP from BP at the end of the function and did not mind.  For
   wcc the callee cleans, so the caller must not add to SP after the call. */
#define XM_CALLEE_CLEANS "*" parm routine [] value struct float struct routine [ax] modify [ax bx cx dx es si di]
#pragma aux setdsss XM_CALLEE_CLEANS
#pragma aux rc_copy XM_CALLEE_CLEANS
#pragma aux min XM_CALLEE_CLEANS
#pragma aux max XM_CALLEE_CLEANS
#pragma aux movs XM_CALLEE_CLEANS
#pragma aux bfill XM_CALLEE_CLEANS
