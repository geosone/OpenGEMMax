# AES (GEM.EXE).  Step 1:  the C modules (FOO.C and OPTIMIZE.C are a test and
# an optimiser stub, not part of GEM.EXE); the A86 modules are ported to
# JWasm / C next.
file(GLOB AES_C RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS *.C)
set(XM_AES_TODO)
set(AES_OK ${AES_C})
list(REMOVE_ITEM AES_OK ${XM_AES_TODO} FOO.C OPTIMIZE.C)

set(INCDIR ${CMAKE_CURRENT_BINARY_DIR}/inc)
add_custom_command(OUTPUT ${INCDIR}/.done
  COMMAND ${Python3_EXECUTABLE} ${CMAKE_SOURCE_DIR}/cmake/mkincdir.py ${INCDIR} ${CMAKE_CURRENT_SOURCE_DIR}
  COMMAND ${CMAKE_COMMAND} -E touch ${INCDIR}/.done
  COMMENT "lower-case header directory" VERBATIM)
add_custom_target(aes_inc DEPENDS ${INCDIR}/.done)

xm_c_objects(AES_OBJS "${INCDIR};${CMAKE_CURRENT_SOURCE_DIR}" ${AES_OK})
file(GLOB AES_ASM RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS *.ASM)
xm_asm_objects(AES_ASM_OBJS ${AES_ASM})
add_custom_target(aes_c ALL DEPENDS aes_inc ${AES_OBJS} ${AES_ASM_OBJS})
