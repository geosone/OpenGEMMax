# Free Pascal for 16-bit DOS (i8086-msdos) is a build dependency (the Pascal
# parts of the system:  the sound drivers).  FPC itself ships no 16-bit DOS
# compiler, so it is built once from the installed FPC sources into the build tree
# (cmake/build-fpc-i8086.sh) unless -DFPC8086=/path/to/ppc8086 is given.
find_program(HOST_FPC fpc)
if(NOT HOST_FPC AND NOT FPC8086)
  message(FATAL_ERROR "Free Pascal (fpc) is required:  install it (the Pascal parts of Open GEM Max need it)")
endif()
if(NOT FPC8086)
  set(FPC8086_DIR ${CMAKE_BINARY_DIR}/fpc8086)
  if(NOT EXISTS ${FPC8086_DIR}/bin/ppc8086)
    message(STATUS "building the Free Pascal i8086-msdos cross compiler (once, a few minutes)")
    execute_process(COMMAND sh ${CMAKE_SOURCE_DIR}/cmake/build-fpc-i8086.sh ${FPC8086_DIR} ${WATCOM}/binl64
                    RESULT_VARIABLE r)
    if(NOT r EQUAL 0)
      message(FATAL_ERROR "could not build the FPC i8086-msdos cross compiler, see ${FPC8086_DIR}/*.log")
    endif()
  endif()
  set(FPC8086 ${FPC8086_DIR}/bin/ppc8086)
  set(FPC8086_UNITS ${FPC8086_DIR}/units)
  set(FPC8086_PATH ${FPC8086_DIR}/tools:${WATCOM}/binl64)
endif()

# fpc_dos_program(name source.pas)  ->  target name -> name.exe
function(fpc_dos_program name src)
  set(out ${CMAKE_CURRENT_BINARY_DIR}/${name}.exe)
  add_custom_command(OUTPUT ${out}
    COMMAND ${CMAKE_COMMAND} -E env PATH=${FPC8086_PATH}:$ENV{PATH}
            ${FPC8086} -Tmsdos -Mtp -Fu${FPC8086_UNITS} -FE${CMAKE_CURRENT_BINARY_DIR}
            -o${out} ${CMAKE_CURRENT_SOURCE_DIR}/${src}
    DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/${src}
    COMMENT "fpc (i8086-msdos) ${src}" VERBATIM)
  add_custom_target(${name} DEPENDS ${out})
endfunction()
