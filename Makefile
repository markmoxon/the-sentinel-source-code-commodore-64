BEEBASM?=beebasm
PYTHON?=python
C1541?=c1541

# A make command with no arguments will build the GMA86 variant with
# crc32 verification of the game binaries
#
# Optional arguments for the make command are:
#
#   variant=<release>   Build the specified variant:
#
#                         gma86 (default)
#
#   encrypt=no          Disable encryption routines
#
#   verify=no           Disable crc32 verification of the game binaries
#
# So, for example:
#
#   make variant=gma86 encrypt=no verify=no
#
# will build an unencrypted GMA86 variant with no crc32 verification
#
# The following variables are written into the-sentinel-build-options.asm
# depending on the above arguments, so they can be passed to BeebAsm:
#
# _VERSION
#   2 = Commodore 64
#
# _VARIANT
#   1 = GMA86 (default)
#
# The encrypt and verify arguments are passed to the-sentinel-checksum.py and
# crc32.py scripts, rather than BeebAsm

ifeq ($(encrypt), no)
  unencrypt=-u
  remove-checksums=TRUE
else
  unencrypt=
  remove-checksums=FALSE
endif

variant-number=1
folder=gma86
suffix=-gma86

.PHONY:all
all: c64-build c64-disk

c64-build:
	echo _VERSION=2 > 1-source-files/main-sources/the-sentinel-build-options.asm
	echo _VARIANT=$(variant-number) >> 1-source-files/main-sources/the-sentinel-build-options.asm
	echo _REMOVE_CHECKSUMS=$(remove-checksums) >> 1-source-files/main-sources/the-sentinel-build-options.asm
	$(BEEBASM) -i 1-source-files/main-sources/the-sentinel-firebird.asm -v > 3-assembled-output/compile.txt
	$(BEEBASM) -i 1-source-files/main-sources/the-sentinel-gma1.asm -v >> 3-assembled-output/compile.txt
	$(BEEBASM) -i 1-source-files/main-sources/the-sentinel-gma2.asm -v >> 3-assembled-output/compile.txt
	$(BEEBASM) -i 1-source-files/main-sources/the-sentinel-source.asm -v >> 3-assembled-output/compile.txt
	$(PYTHON) 2-build-files/the-sentinel-checksum.py $(unencrypt)
ifneq ($(verify), no)
	@$(PYTHON) 2-build-files/crc32.py 4-reference-binaries/$(folder) 3-assembled-output
endif

c64-disk:
	@$(C1541) \
    -format "gma090387,1" \
            d64 \
            5-compiled-game-disks/the-sentinel$(suffix).d64 \
    -attach 5-compiled-game-disks/the-sentinel$(suffix).d64 \
    -write 3-assembled-output/firebird.bin b \
    -write 3-assembled-output/gma2.bin gma2 \
    -write 3-assembled-output/gma3.bin gma3 \
    -write 3-assembled-output/gma4.bin gma4 \
    -write 3-assembled-output/gma1.bin gm1
