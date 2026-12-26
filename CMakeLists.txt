cmake_minimum_required(VERSION 3.20)
project(OpenGEMMax NONE)
find_package(Python3 REQUIRED COMPONENTS Interpreter)

# Open GEM Max (from FreeGEM/XM) -- GEM with task switching, built with Open Watcom (16-bit DOS)
# and JWasm.  See README.md.
#
#   cmake -S . -B build -DCMAKE_TOOLCHAIN_FILE=cmake/watcom-dos.cmake
#   cmake --build build
#
# The sources are DOS files (CRLF, upper case names).  Headers are looked up
# in lower case too (include/ links made by cmake/mkincdir.py).

include(cmake/xm.cmake)
include(cmake/fpc-msdos.cmake)

add_subdirectory(src/aes)
add_subdirectory(src/sound)
