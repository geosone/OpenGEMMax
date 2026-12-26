# DESKTOP.APP (the GEM Desktop).  Built like the AES:  wcc with the Lattice-style calling
# convention of src/aes/xmabi.h, JWasm for the start-up and DOS interface modules.
# The long-pointer helpers (LARGE.C) and the VDI helper GSX2.ASM are the AES's (same code).
file(GLOB DESK_C RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS *.C)
# debug variants / copies that are not part of DESKTOP.APP (desktop.inp of the original build)
list(REMOVE_ITEM DESK_C DESKDBG.C GEMDBG.C)
file(GLOB DESK_H CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/*.H)
set(DINC ${CMAKE_CURRENT_BINARY_DIR}/inc)
add_custom_command(OUTPUT ${DINC}/.done
  COMMAND ${Python3_EXECUTABLE} ${CMAKE_SOURCE_DIR}/cmake/mkincdir.py ${DINC} ${CMAKE_CURRENT_SOURCE_DIR}
  COMMAND ${CMAKE_COMMAND} -E touch ${DINC}/.done
  DEPENDS ${DESK_H}
  COMMENT "lower-case header directory (desktop)" VERBATIM)
add_custom_target(desktop_inc DEPENDS ${DINC}/.done)

xm_c_objects(DESK_OBJS "${DINC};${CMAKE_CURRENT_SOURCE_DIR}" ${DESK_C})
xm_c_objects(DESK_LARGE "${DINC};${CMAKE_CURRENT_SOURCE_DIR}" ../aes/LARGE.C ../aes/CHASM.C)
xm_asm_objects(DESK_ASM DESKSTAR.ASM DESKOS30.ASM PROEND.ASM)
xm_asm_objects(DESK_GSX2 ../aes/GSX2.ASM)
add_custom_target(desktop_c DEPENDS desktop_inc ${DESK_OBJS} ${DESK_LARGE} ${DESK_ASM} ${DESK_GSX2})

set(DESK_LINK ${CMAKE_CURRENT_BINARY_DIR}/deskstar.obj)
foreach(o ${DESK_OBJS} ${DESK_LARGE} ${DESK_GSX2} ${CMAKE_CURRENT_BINARY_DIR}/deskos30.obj)
  list(APPEND DESK_LINK ${o})
endforeach()
list(APPEND DESK_LINK ${CMAKE_CURRENT_BINARY_DIR}/proend.obj)
set(DLNK ${CMAKE_CURRENT_BINARY_DIR}/desktop.lnk)
file(WRITE ${DLNK} "format dos\nname desktop.app\noption map=desktop.map, quiet, start=start, nodefaultlibs, stack=256\norder clname CODE clname FAR_DATA clname CONST clname DATA clname BSS clname STACK clname ENDDATA\n")
foreach(o ${DESK_LINK})
  file(APPEND ${DLNK} "file ${o}\n")
endforeach()
file(APPEND ${DLNK} "library ${WATCOM}/lib286/dos/clibs.lib\n")
add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/desktop.app
  COMMAND ${CMAKE_COMMAND} -E env WATCOM=${WATCOM} ${XM_WLINK} @${DLNK}
  DEPENDS ${DESK_LINK} ${DLNK}
  WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
  COMMENT "wlink DESKTOP.APP" VERBATIM)
add_custom_target(desktop ALL DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/desktop.app)
add_dependencies(desktop desktop_inc)
