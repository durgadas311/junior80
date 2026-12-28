# Junior (not Junior-80) system

all:

%.cim: %.asm
	zmac -I .. --dri -i -8 -c -s -n --od . --oo cim,lst $<

check: jsysgen.cim
	sum jsysgen.com jsysgen.cim
