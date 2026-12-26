# Language packs: lang/<code>/{GEM,DESKTOP}.txt  ->  build/lang/<code>/{GEMBOOT/GEM.R<CODE>,GEMDESK/DESKTOP.R<CODE>}
# (GEM.RDE for German;  SET GEMLANG=DE makes the AES and the Desktop load them)
file(GLOB LANG_DIRS RELATIVE ${CMAKE_SOURCE_DIR}/lang ${CMAKE_SOURCE_DIR}/lang/*)
set(XM_BIN ${CMAKE_SOURCE_DIR}/reference/xm-3.0beta4/binaries)
set(LANG_OUT "")
foreach(l ${LANG_DIRS})
  if(IS_DIRECTORY ${CMAKE_SOURCE_DIR}/lang/${l})
    foreach(spec "GEM|GEMBOOT|GEM" "DESKTOP|GEMDESK|DESKTOP" "OUTPUT|GEMSYS|OUTPUT")
      string(REPLACE "|" ";" p "${spec}")
      list(GET p 0 name)
      list(GET p 1 dir)
      list(GET p 2 res)
      string(TOUPPER ${l} L)
      set(out ${CMAKE_BINARY_DIR}/lang/${l}/${dir}/${name}.R${L})
      add_custom_command(OUTPUT ${out}
        COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_BINARY_DIR}/lang/${l}/${dir}
        COMMAND ${Python3_EXECUTABLE} ${CMAKE_SOURCE_DIR}/tools/rsctool.py apply
                ${XM_BIN}/${dir}/${res}.RSC ${CMAKE_SOURCE_DIR}/lang/${l}/${name}.txt ${out}
        DEPENDS ${CMAKE_SOURCE_DIR}/lang/${l}/${name}.txt ${CMAKE_SOURCE_DIR}/tools/rsctool.py
        COMMENT "language ${l}: ${name}.R${L}" VERBATIM)
      list(APPEND LANG_OUT ${out})
    endforeach()
  endif()
endforeach()
add_custom_target(lang DEPENDS ${LANG_OUT})
