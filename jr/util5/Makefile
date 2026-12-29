# Junior (not Junior-80) system

all: jsysgen.cim

%.cim: %.asm
	zmac -I .. --dri -i -8 -c -s -n --od . --oo cim,lst $<
