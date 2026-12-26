# The OpenGEM sound drivers (Turbo/Borland Pascal sources, built with Free Pascal for
# 16-bit DOS).  They are being ported (inline machine code -> asm blocks, pointer
# types), so the target `sound` is not part of the default build yet.
foreach(d BDSB BDSBPRO BDSB16 BDCS4235)
  string(TOLOWER ${d} l)
  fpc_dos_program(snd_${l} ${d}.PAS)
  list(APPEND SND_TARGETS snd_${l})
endforeach()
add_custom_target(sound DEPENDS ${SND_TARGETS})
