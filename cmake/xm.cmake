file(GLOB XM_HEADERS ${CMAKE_SOURCE_DIR}/src/aes/*.H ${CMAKE_SOURCE_DIR}/src/aes/*.h)
# Helpers for the 16-bit DOS build (wcc, wasm/jwasm, wlink).
set(XM_CFLAGS -bt=dos -ms -zq -s -os -j -fpc -D__GEMXM__ -DMULTIAPP=1 -fi=${CMAKE_SOURCE_DIR}/src/aes/xmabi.h CACHE STRING "wcc flags")

# xm_c_objects(<var> <incdirs-list> <src>...) : one wcc command per source,
# the object names go to <var>
function(xm_c_objects var incdirs)
  set(objs)
  set(inc)
  foreach(d ${incdirs})
    list(APPEND inc -i=${d})
  endforeach()
  foreach(src ${ARGN})
    get_filename_component(n ${src} NAME_WE)
    string(TOLOWER ${n} ln)
    set(o ${CMAKE_CURRENT_BINARY_DIR}/${ln}.obj)
    add_custom_command(OUTPUT ${o}
      COMMAND ${CMAKE_COMMAND} -E env WATCOM=${WATCOM} ${XM_WCC} ${XM_CFLAGS} ${inc}
              -fo=${o} ${CMAKE_CURRENT_SOURCE_DIR}/${src}
      DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/${src} ${CMAKE_SOURCE_DIR}/src/aes/xmabi.h ${XM_HEADERS}
      COMMENT "wcc ${src}" VERBATIM)
    list(APPEND objs ${o})
  endforeach()
  set(${var} ${objs} PARENT_SCOPE)
endfunction()

# xm_asm_objects(<var> <src>...) : JWasm (OMF, small model) for the .ASM modules
function(xm_asm_objects var)
  set(objs)
  foreach(src ${ARGN})
    get_filename_component(n ${src} NAME_WE)
    string(TOLOWER ${n} ln)
    set(o ${CMAKE_CURRENT_BINARY_DIR}/${ln}.obj)
    add_custom_command(OUTPUT ${o}
      COMMAND ${XM_JWASM} -q -Zm -Fo${o} ${CMAKE_CURRENT_SOURCE_DIR}/${src}
      DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/${src}
      COMMENT "jwasm ${src}" VERBATIM)
    list(APPEND objs ${o})
  endforeach()
  set(${var} ${objs} PARENT_SCOPE)
endfunction()
