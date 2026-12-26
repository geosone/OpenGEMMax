/* xmabi.h  (force-included, wcc -fi=):  the calling convention of the Lattice C
   code GEM/XM was written for, so the A86/JWasm modules keep their layout:
   arguments on the stack, pushed right to left, caller removes them, names
   without a leading or trailing underscore, result in AX (DX:AX for a long;
   Lattice used AX:BX, the asm modules know), SI, DI, BP and DS preserved.
   Data names get a leading underscore from wcc (_rlr, _D, ...). */
#pragma aux default "*" parm caller [] value struct float struct routine [ax] modify [ax bx cx dx es]
