# Junior (not Junior-80) system

all:

%.cim: %.asm
	zmac --dri -i -8 -c -s -n --od . --oo cim,lst $<

check: junior5.cim jrbios8.cim
	sum junior5.rom junior5.cim
	sum jrbios8.bin jrbios8.cim
