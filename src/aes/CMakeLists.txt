# AES (GEM.EXE).
# an optimiser stub, not part of GEM.EXE); the A86 modules are ported to
# JWasm / C next.
file(GLOB AES_C RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS *.C)
set(XM_AES_TODO)
set(AES_OK ${AES_C})
option(XM_AES_DEBUG "link the AES debug output (GEMDBG.C); GEM.EXE then no longer fits 64K code" OFF)
if(XM_AES_DEBUG)
  list(REMOVE_ITEM AES_OK GEMDBGS.C)
else()
  list(REMOVE_ITEM AES_OK GEMDBG.C)
endif()
list(REMOVE_ITEM AES_OK ${XM_AES_TODO} FOO.C)

set(INCDIR ${CMAKE_CURRENT_BINARY_DIR}/inc)
file(GLOB AES_H CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/*.H ${CMAKE_CURRENT_SOURCE_DIR}/*.h)
add_custom_command(OUTPUT ${INCDIR}/.done
  COMMAND ${Python3_EXECUTABLE} ${CMAKE_SOURCE_DIR}/cmake/mkincdir.py ${INCDIR} ${CMAKE_CURRENT_SOURCE_DIR}
  COMMAND ${CMAKE_COMMAND} -E touch ${INCDIR}/.done
  DEPENDS ${AES_H}
  COMMENT "lower-case header directory" VERBATIM)
add_custom_target(aes_inc DEPENDS ${INCDIR}/.done)

xm_c_objects(AES_OBJS "${INCDIR};${CMAKE_CURRENT_SOURCE_DIR}" ${AES_OK})
file(GLOB AES_ASM RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS *.ASM)
xm_asm_objects(AES_ASM_OBJS ${AES_ASM})
add_custom_target(aes_c ALL DEPENDS aes_inc ${AES_OBJS} ${AES_ASM_OBJS})

# GEM.EXE:  start-up code first, the end marker (PROGEND) last
set(AES_LINK_OBJS ${CMAKE_CURRENT_BINARY_DIR}/gemstart.obj)
foreach(o ${AES_OBJS} ${AES_ASM_OBJS})
  get_filename_component(n ${o} NAME)
  if(NOT n STREQUAL gemstart.obj AND NOT n STREQUAL proend.obj)
    list(APPEND AES_LINK_OBJS ${o})
  endif()
endforeach()
list(APPEND AES_LINK_OBJS ${CMAKE_CURRENT_BINARY_DIR}/proend.obj)
set(LNK ${CMAKE_CURRENT_BINARY_DIR}/gem.lnk)
file(WRITE ${LNK} "format dos\nname gem.exe\noption map=gem.map, quiet, start=start, nodefaultlibs, stack=256\norder clname CODE clname FAR_DATA clname CONST clname DATA clname BSS clname STACK clname ENDDATA\n")
foreach(o ${AES_LINK_OBJS})
  file(APPEND ${LNK} "file ${o}\n")
endforeach()
file(APPEND ${LNK} "library ${WATCOM}/lib286/dos/clibs.lib\n")
add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/gem.exe
  COMMAND ${CMAKE_COMMAND} -E env WATCOM=${WATCOM} ${XM_WLINK} @${LNK}
  DEPENDS ${AES_LINK_OBJS} ${LNK}
  WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
  COMMENT "wlink GEM.EXE" VERBATIM)
add_custom_target(aes ALL DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/gem.exe)
