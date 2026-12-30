# GEMVDI.EXE = the ViewMAX GDOS (reference/viewmax/gdos, GPL) plus the XM channel layer of this directory.
# The build is done by tools/build-vmgdos.sh (JWasm, Open Watcom, wlink); this target runs it.
#
#   cmake --build build --target gdos_vm        -> build/src/gdos/vmgdos/vmgdos.exe  (copy it as GEMSYS/GEMVDI.EXE)
#   cmake --build build --target gdos_vm_debug  -> the same with XMDBG=1 (marks on the text screen, log at 9E00:0000)
#
# Not part of "all": it needs the ViewMAX GDOS source in reference/.
set(VMGDOS_SRC ${CMAKE_SOURCE_DIR}/reference/viewmax/gdos/SRC)
file(GLOB GDOS_XM_SRC CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/*.C ${CMAKE_CURRENT_SOURCE_DIR}/*.H
     ${CMAKE_CURRENT_SOURCE_DIR}/*.ASM)
file(GLOB VMGDOS_SRC_FILES CONFIGURE_DEPENDS ${VMGDOS_SRC}/*)
set(GDOS_BUILD_DEPS ${GDOS_XM_SRC} ${VMGDOS_SRC_FILES} ${CMAKE_SOURCE_DIR}/tools/build-vmgdos.sh
    ${CMAKE_SOURCE_DIR}/src/aes/LARGE.C ${CMAKE_SOURCE_DIR}/src/aes/CHASM.C ${CMAKE_SOURCE_DIR}/src/aes/xmabi.h)

foreach(variant "" _debug)
  set(out ${CMAKE_CURRENT_BINARY_DIR}/vmgdos${variant})
  if(variant STREQUAL "")
    set(dbg)
  else()
    set(dbg XMDBG=1)
  endif()
  add_custom_command(OUTPUT ${out}/vmgdos.exe
    COMMAND ${CMAKE_COMMAND} -E env WATCOM=${WATCOM} XM=1 ${dbg}
            ${CMAKE_SOURCE_DIR}/tools/build-vmgdos.sh ${out} TRUE
    DEPENDS ${GDOS_BUILD_DEPS}
    COMMENT "GDOS with the XM channel layer (vmgdos${variant}.exe)" VERBATIM)
  add_custom_target(gdos_vm${variant} DEPENDS ${out}/vmgdos.exe)
endforeach()
