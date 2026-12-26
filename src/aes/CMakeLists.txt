# AES (GEM.EXE).  Step 1:  the C modules that compile with Open Watcom
# unchanged; the others (see XM_AES_TODO) need small source changes, the
# A86 modules are ported to JWasm / C next.
file(GLOB AES_C RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS *.C)
set(XM_AES_TODO GEMDBG.C GEMDISP.C GEMDOS.C GEMGSXIF.C GEMINIT.C GEMINPUT.C
    GEMMNLIB.C GEMPRLIB.C GEMSHLIB.C GEMWMLIB.C)
set(AES_OK ${AES_C})
list(REMOVE_ITEM AES_OK ${XM_AES_TODO} FOO.C OPTIMIZE.C)

set(INCDIR ${CMAKE_CURRENT_BINARY_DIR}/inc)
add_custom_command(OUTPUT ${INCDIR}/.done
  COMMAND ${Python3_EXECUTABLE} ${CMAKE_SOURCE_DIR}/cmake/mkincdir.py ${INCDIR} ${CMAKE_CURRENT_SOURCE_DIR}
  COMMAND ${CMAKE_COMMAND} -E touch ${INCDIR}/.done
  COMMENT "lower-case header directory" VERBATIM)
add_custom_target(aes_inc DEPENDS ${INCDIR}/.done)

xm_c_objects(AES_OBJS "${INCDIR};${CMAKE_CURRENT_SOURCE_DIR}" ${AES_OK})
add_custom_target(aes_c ALL DEPENDS aes_inc ${AES_OBJS})
