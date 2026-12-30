# 16-bit DOS:  Open Watcom (toolchain file cmake/watcom-dos.cmake) + JWasm.
set(GEM_PLATFORM_DEFS I8086=1 GEM_DOS=1 MULTIAPP=1)
set(GEM_PLATFORM_DIR ${CMAKE_SOURCE_DIR}/src/platform/dos)
include(${CMAKE_SOURCE_DIR}/cmake/xm.cmake)
include(${CMAKE_SOURCE_DIR}/cmake/fpc-msdos.cmake)
add_subdirectory(${CMAKE_SOURCE_DIR}/src/aes)
add_subdirectory(${CMAKE_SOURCE_DIR}/src/desktop)
add_subdirectory(${CMAKE_SOURCE_DIR}/src/drivers/sound)
add_subdirectory(${CMAKE_SOURCE_DIR}/src/gdos)
