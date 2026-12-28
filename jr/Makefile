# Junior (not Junior-80) system

all:

%.cim: %.asm
	zmac --dri -i -8 -c -s -n --od . --oo cim,lst $<

check: junior5.cim jrbios8.cim
	sum junior5.rom junior5.cim
	sum jrbios8.bin jrbios8.cim

# Create a 5" 9x512 DD SS ST blank image:
#    dd if=/dev/zero bs=512 count=360 | tr '\000' '\345' >blank5.raw
#
# Extract boot tracks from sample (8") image:
#    dd if=d72_1.raw bs=512 count=18 of=boot8.trk
#
# Apply BIOS image to a boot tracks image:
#    dd if=jrbios5.cim bs=1 of=boot5.trk conv=notrunc seek=5639 count=3577
#
# Apply boot tracks to disk image (a la SYSGEN):
#    dd if=boot5.trk of=boot5.raw bs=512 conv=notrunc
# (pre: cp blank5.raw boot5.raw)
#
# Copy CP/M 2.2 distro to image:
#    cpmcp -f jr5fm2 boot5.raw ./cpm22dist/* 0:
#
# Convert raw to IMD (5" DD SS ST, zero-based secs):
#    raw2imd -c 40 -h 1 -s 9 -l 512 -m -o 0 -T "Jr CP/M 2.2" boot5.raw boot5.imd
