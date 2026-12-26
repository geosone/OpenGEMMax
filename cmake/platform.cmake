# Platform selection.  The GEM sources are shared ("#if I8086 / #if MC68K" as in the
# original DRI code);  what differs per computer is the toolchain, the machine
# dependent modules (assembler, BIOS/DOS glue, drivers) and the compile flags.
#
#   -DGEM_PLATFORM=dos       16-bit DOS (Open Watcom + JWasm)   [default]
#   -DGEM_PLATFORM=atari-st  Atari ST/TT/Falcon, 68k, GEMDOS/TOS  (not built yet)
#
# Every platform file  cmake/platform/<name>.cmake  sets
#   GEM_PLATFORM_DEFS   compile definitions for that machine
#   GEM_PLATFORM_DIR    machine dependent sources (src/platform/<name>)
# and adds the build targets it can build.  A new computer = one new file there
# plus a directory under src/platform/.
set(GEM_PLATFORM dos CACHE STRING "target computer: dos | atari-st")
set_property(CACHE GEM_PLATFORM PROPERTY STRINGS dos atari-st)
if(NOT EXISTS ${CMAKE_SOURCE_DIR}/cmake/platform/${GEM_PLATFORM}.cmake)
  message(FATAL_ERROR "unknown GEM_PLATFORM '${GEM_PLATFORM}' (see cmake/platform/)")
endif()
include(${CMAKE_SOURCE_DIR}/cmake/platform/${GEM_PLATFORM}.cmake)
