; Junior (not Junior-80) Boot/Monitor ROM
; This is the version for 5.25" Floppy

; ROM monitor cmds ('$' prompt)
;	T	test(?)
;		D	disk test?
;		R	RAM test?
;	L	boot (load)
;	^B	boot (load)
;
; boot tracks:
; trk 0 sec 1:	7F LLLL EEEE ZZZZ CCP...
;       sec 2: ...
	maclib	z80

cr	equ	13
lf	equ	10
ctlB	equ	2

PORT	equ	00h
SIO	equ	10h	; Z80-SIO/0
CTCX	equ	20h	; Z80-CTC (baud gen)
CTCY	equ	24h	; Z80-CTC (misc)
DMA	equ	30h	; I8257
FLP	equ	40h	; I8272
PIO	equ	50h	; Z80-PIO (KBD: A)
CRT	equ	60h	; I8275

sio$ad	equ	SIO+0
sio$bd	equ	SIO+1
sio$ac	equ	SIO+2
sio$bc	equ	SIO+3

ctcx$0	equ	CTCX+0	; TRG = 1.23MHz
ctcx$1	equ	CTCX+1	; TRG = ctcx$0
ctcx$2	equ	CTCX+2	; TRG = 1.23MHz
ctcx$3	equ	CTCX+3	; TRG = ctcx$2

ctcy$0	equ	CTCY+0	; TRG = 1.23MHz
ctcy$1	equ	CTCY+1	; TRG = ctcy$0
ctcy$2	equ	CTCY+2	; TRG = CRT intr
ctcy$3	equ	CTCY+3	; TRG = Floppy intr

pio$ad	equ	PIO+0
pio$bd	equ	PIO+1
pio$ac	equ	PIO+2
pio$bc	equ	PIO+3

dma0ad	equ	DMA+0	; two bytes
dma0tc	equ	DMA+1	; two bytes
dma1ad	equ	DMA+2	; two bytes (floppy)
dma1tc	equ	DMA+3	; two bytes (floppy)
dma2ad	equ	DMA+4	; two bytes (CRT?)
dma2tc	equ	DMA+5	; two bytes (CRT?)
dma3ad	equ	DMA+6	; two bytes (CRT reload?)
dma3tc	equ	DMA+7	; two bytes (CRT reload?)
dma$mo	equ	DMA+8	; write
dma$st	equ	DMA+8	; read

crt$prm	equ	CRT+0
crt$sts	equ	CRT+1	; read
crt$cmd	equ	CRT+1	; write

fpy$dat	equ	FLP+1
fpy$sts	equ	FLP+0	; read
fpy$cmd	equ	FLP+0	; write

scrlen	equ	24*80	; total size of video RAM

	org	0
L0000:	di			;; 0000: f3          .
	mvi	a,004h		;; 0001: 3e 04       >.
	out	PORT		;; 0003: d3 00       ..
	jmp	L0014		;; 0005: c3 14 00    ...

; CRT out entry point, C = char
conout:	push	psw		;; 0008: f5          .
	push	b		;; 0009: c5          .
	push	d		;; 000a: d5          .
	push	h		;; 000b: e5          .
	call	crtout		;; 000c: cd 6a 07    .j.
	pop	h		;; 000f: e1          .
	pop	d		;; 0010: d1          .
	pop	b		;; 0011: c1          .
	pop	psw		;; 0012: f1          .
	ret			;; 0013: c9          .

	; init CRT
L0014:	xra	a	; reset
	out	crt$cmd		;; 0015: d3 61       .a
	mvi	a,79	; normal, 80 char/row
	out	crt$prm		;; 0019: d3 60       .`
	mvi	a,0d7h	; 4 row/vrtc, 24 row/frame
	out	crt$prm		;; 001d: d3 60       .`
	mvi	a,0abh	; 11th ln und, 12 ln/row
	out	crt$prm		;; 0021: d3 60       .`
	mvi	a,4fh	; no-off, non-trans, blnk-rev, 32 H rtrc cnt
	out	crt$prm		;; 0025: d3 60       .`
	mvi	a,080h	; load cursor
	out	crt$cmd		;; 0029: d3 61       .a
	xra	a	; DMA off
	out	dma$mo		;; 002c: d3 38       .8
	out	crt$prm	; col 0
	mvi	a,24	; line 24
	out	crt$prm		;; 0032: d3 60       .`
	; init DMA
	lxi	h,screen	; (CRT?) buffer
	mov	a,l		;; 0037: 7d          }
	out	dma2ad		;; 0038: d3 34       .4
	mov	a,h		;; 003a: 7c          |
	out	dma2ad		;; 003b: d3 34       .4
	mov	a,l		;; 003d: 7d          }
	out	dma3ad		;; 003e: d3 36       .6
	mov	a,h		;; 0040: 7c          |
	out	dma3ad		;; 0041: d3 36       .6
	lxi	h,08000h+(scrlen-1)	; RD, 1920 bytes
	mov	a,l		;; 0046: 7d          }
	out	dma2tc		;; 0047: d3 35       .5
	mov	a,h		;; 0049: 7c          |
	out	dma2tc		;; 004a: d3 35       .5
	mov	a,l		;; 004c: 7d          }
	out	dma3tc		;; 004d: d3 37       .7
	mov	a,h		;; 004f: 7c          |
	out	dma3tc		;; 0050: d3 37       .7
	im2			;; 0052: ed 5e       .^
	mvi	a,high L07dc	;; 0054: 3e 07       >.
	stai			;; 0056: ed 47       .G

	; init PIO
	mvi	a,07fh	; input
	out	pio$ac		;; 005a: d3 52       .R
	mvi	a,low L07dc	; vector
	out	pio$ac		;; 005e: d3 52       .R
	mvi	a,083h	; EI, OR, active low
	out	pio$ac		;; 0062: d3 52       .R

	; init CTCY
	; ch 0 - sys CLK
	mvi	a,05dh	; counter, rising, TRG start, TC
	out	ctcy$0		;; 0066: d3 24       .$
	mvi	a,004h	; TC
	out	ctcy$0		;; 006a: d3 24       .$
	mvi	a,low L07f8	; vector
	out	ctcy$0		;; 006e: d3 24       .$
	; ch 3 - floppy interrupt
	mvi	a,0dfh	; EI, counter, rising, TRG start, TC, reset
	out	ctcy$3		;; 0072: d3 27       .'
	mvi	a,001h	; TC
	out	ctcy$3		;; 0076: d3 27       .'

	; test for RAM, minimum 16K
	lxi	h,03fffh	;; 0078: 21 ff 3f    ..?
L007b:	inx	h		;; 007b: 23          #
	mov	a,h		;; 007c: 7c          |
	ora	l		;; 007d: b5          .
	jz	L008f		;; 007e: ca 8f 00    ...
	mov	a,m		;; 0081: 7e          ~
	cma			;; 0082: 2f          /
	mov	m,a		;; 0083: 77          w
	mov	c,a		;; 0084: 4f          O
	mov	a,m		;; 0085: 7e          ~
	cmp	c		;; 0086: b9          .
	jnz	L015f		;; 0087: c2 5f 01    ._.
	cma			;; 008a: 2f          /
	mov	m,a		;; 008b: 77          w
	jmp	L007b		;; 008c: c3 7b 00    .{.

; full 64K present
; continue init...
L008f:	lxi	sp,L0000	;; 008f: 31 00 00    1..
	call	L0107		;; 0092: cd 07 01    ...
	call	fpyini		;; 0095: cd 02 07    ...
	call	L01a2		;; 0098: cd a2 01    ...
	ei			;; 009b: fb          .
	lxi	h,L013f		;; 009c: 21 3f 01    .?.
	mvi	a,6		;; 009f: 3e 06       >.
L00a1:	mov	e,m		;; 00a1: 5e          ^
	inx	h		;; 00a2: 23          #
	mov	d,m		;; 00a3: 56          V
	inx	h		;; 00a4: 23          #
	push	h		;; 00a5: e5          .
	call	L011d		;; 00a6: cd 1d 01    ...
	pop	h		;; 00a9: e1          .
	dcr	a		;; 00aa: 3d          =
	jnz	L00a1		;; 00ab: c2 a1 00    ...
	mvi	a,10		;; 00ae: 3e 0a       >.
L00b0:	mov	e,m		;; 00b0: 5e          ^
	inx	h		;; 00b1: 23          #
	mov	d,m		;; 00b2: 56          V
	inx	h		;; 00b3: 23          #
	push	h		;; 00b4: e5          .
	call	L0127		;; 00b5: cd 27 01    .'.
	pop	h		;; 00b8: e1          .
	dcr	a		;; 00b9: 3d          =
	jnz	L00b0		;; 00ba: c2 b0 00    ...
L00bd:	call	fpyrdy		;; 00bd: cd 16 07    ...
	jnz	boot		;; 00c0: c2 c5 02    ...
L00c3:	lda	Lffb1		;; 00c3: 3a b1 ff    :..
	ora	a		;; 00c6: b7          .
	jnz	L00bd		;; 00c7: c2 bd 00    ...
	lda	Lff9c		;; 00ca: 3a 9c ff    :..
	ora	a		;; 00cd: b7          .
	jz	L00c3		;; 00ce: ca c3 00    ...
	call	L0110		;; 00d1: cd 10 01    ...
	call	msgout		;; 00d4: cd e1 04    ...
	db	'jr.BOOT 2.61'
	mov	l,l		;; 00e3: 6d          m
	inr	h		;; 00e4: 24          $
	xra	a		;; 00e5: af          .
	sta	Lff9c		;; 00e6: 32 9c ff    2..
L00e9:	lxi	sp,L0000	;; 00e9: 31 00 00    1..
	call	crlf		;; 00ec: cd f4 04    ...
	mvi	c,'$'		;; 00ef: 0e 24       .$
	rst	1		;; 00f1: cf          .
	call	kbdin		;; 00f2: cd c4 01    ...
	cpi	'T'		;; 00f5: fe 54       .T
	jz	L01e4		;; 00f7: ca e4 01    ...
	cpi	ctlB		;; 00fa: fe 02       ..
	jz	boot		;; 00fc: ca c5 02    ...
L00ff:	cpi	'L'		;; 00ff: fe 4c       .L
	jz	boot		;; 0101: ca c5 02    ...
	jmp	L00e9		;; 0104: c3 e9 00    ...

L0107:	xra	a		;; 0107: af          .
	lxi	d,Lff9c		;; 0108: 11 9c ff    ...
	mvi	c,40		;; 010b: 0e 28       .(
	call	L079c	; zero 40 bytes
	; clear screen memory
L0110:	lxi	d,screen	;; 0110: 11 1c f6    ...
	mvi	b,24		;; 0113: 06 18       ..
L0115:	call	L0798	; fill line of blanks
	dcr	b		;; 0118: 05          .
	jnz	L0115		;; 0119: c2 15 01    ...
	ret			;; 011c: c9          .

L011d:	push	psw		;; 011d: f5          .
	mvi	a,01bh		;; 011e: 3e 1b       >.
	mvi	c,6		;; 0120: 0e 06       ..
	call	L079c		;; 0122: cd 9c 07    ...
	pop	psw		;; 0125: f1          .
	ret			;; 0126: c9          .

; fill first 2 chars of 4 lines with 1bh
L0127:	push	psw		;; 0127: f5          .
	xchg			;; 0128: eb          .
	mvi	c,4		;; 0129: 0e 04       ..
L012b:	mvi	b,2		;; 012b: 06 02       ..
L012d:	mvi	m,01bh		;; 012d: 36 1b       6.
	inx	h		;; 012f: 23          #
	dcr	b		;; 0130: 05          .
	jnz	L012d		;; 0131: c2 2d 01    .-.
	mvi	a,80-2		;; 0134: 3e 4e       >N
	call	addhla		;; 0136: cd b4 07    ...
	dcr	c		;; 0139: 0d          .
	jnz	L012b		;; 013a: c2 2b 01    .+.
	pop	psw		;; 013d: f1          .
	ret			;; 013e: c9          .

L013f:	dw	0fa84h	; fill 6 chars with 1bh
	dw	0f99eh	; fill 6 chars with 1bh
	dw	0f8b9h	; fill 6 chars with 1bh
	dw	0f8c9h	; fill 6 chars with 1bh
	dw	0f9b9h	; fill 6 chars with 1bh
	dw	0f8d4h	; fill 6 chars with 1bh
	;
L014b:	dw	0f8a9h	; fill first 2 chars of 4 lines with 1bh
	dw	0f8aeh
	dw	0f8b4h
	dw	0f8b9h
	dw	0f8bfh
	dw	0f8c4h
	dw	0f8c9h
	dw	0f8cfh
	dw	0f8d4h
	dw	0f999h

; less than 64K RAM...
; display error message/data, hang.
L015f:	mov	b,a		;; 015f: 47          G
	mov	a,h		;; 0160: 7c          |
	cpi	040h		;; 0161: fe 40       .@
	jz	L0188		;; 0163: ca 88 01    ...
	sphl			;; 0166: f9          .
	push	b		;; 0167: c5          .
	push	h		;; 0168: e5          .
	call	L0107		;; 0169: cd 07 01    ...
	call	L02a5		;; 016c: cd a5 02    ...
L016f:	call	L02b3		;; 016f: cd b3 02    ...
	pop	h		;; 0172: e1          .
	call	L01ab		;; 0173: cd ab 01    ...
	mvi	c,' '		;; 0176: 0e 20       . 
	rst	1		;; 0178: cf          .
	pop	b		;; 0179: c1          .
	mov	a,c		;; 017a: 79          y
	call	L01b0		;; 017b: cd b0 01    ...
	mvi	c,' '		;; 017e: 0e 20       . 
	rst	1		;; 0180: cf          .
	mov	a,b		;; 0181: 78          x
	call	L01b0		;; 0182: cd b0 01    ...
	call	L01a2		;; 0185: cd a2 01    ...
L0188:	call	L018e		;; 0188: cd 8e 01    ...
	jmp	L0188		;; 018b: c3 88 01    ...

L018e:	xra	a		;; 018e: af          .
	out	PORT		;; 018f: d3 00       ..
	call	L0198		;; 0191: cd 98 01    ...
	mvi	a,004h		;; 0194: 3e 04       >.
	out	PORT		;; 0196: d3 00       ..
L0198:	lxi	b,08000h	;; 0198: 01 00 80    ...
L019b:	dcx	b		;; 019b: 0b          .
	mov	a,b		;; 019c: 78          x
	ora	c		;; 019d: b1          .
	jnz	L019b		;; 019e: c2 9b 01    ...
	ret			;; 01a1: c9          .

L01a2:	mvi	a,0e6h	; auto ld, TC stop, ext wr, en2, en1
	out	dma$mo		;; 01a4: d3 38       .8
	mvi	a,026h	; start, 7/dma, 4/burst
	out	crt$cmd		;; 01a8: d3 61       .a
	ret			;; 01aa: c9          .

L01ab:	mov	a,h		;; 01ab: 7c          |
	call	L01b0		;; 01ac: cd b0 01    ...
	mov	a,l		;; 01af: 7d          }
L01b0:	push	psw		;; 01b0: f5          .
	rrc			;; 01b1: 0f          .
	rrc			;; 01b2: 0f          .
	rrc			;; 01b3: 0f          .
	rrc			;; 01b4: 0f          .
	call	L01b9		;; 01b5: cd b9 01    ...
	pop	psw		;; 01b8: f1          .
L01b9:	ani	00fh		;; 01b9: e6 0f       ..
	adi	090h		;; 01bb: c6 90       ..
	daa			;; 01bd: 27          '
	aci	040h		;; 01be: ce 40       .@
	daa			;; 01c0: 27          '
	mov	c,a		;; 01c1: 4f          O
	rst	1		;; 01c2: cf          .
	ret			;; 01c3: c9          .

; get char from keyboard, echo
kbdin:	lxi	h,Lff9c		;; 01c4: 21 9c ff    ...
L01c7:	mov	a,m		;; 01c7: 7e          ~
	ora	a		;; 01c8: b7          .
	jz	L01c7		;; 01c9: ca c7 01    ...
	mvi	m,000h		;; 01cc: 36 00       6.
	inx	h		;; 01ce: 23          #
	mov	a,m		;; 01cf: 7e          ~
	ani	07fh		;; 01d0: e6 7f       ..
	mov	c,a		;; 01d2: 4f          O
	rst	1		;; 01d3: cf          .
	mov	a,c		;; 01d4: 79          y
	ret			;; 01d5: c9          .

kbdint:	push	psw		;; 01d6: f5          .
	in	pio$ad		;; 01d7: db 50       .P
	push	h		;; 01d9: e5          .
	lxi	h,Lff9c		;; 01da: 21 9c ff    ...
	mvi	m,1		;; 01dd: 36 01       6.
	inx	h		;; 01df: 23          #
	mov	m,a		;; 01e0: 77          w
	jmp	L075d		;; 01e1: c3 5d 07    .].

L01e4:	call	kbdin		;; 01e4: cd c4 01    ...
	cpi	'D'		;; 01e7: fe 44       .D
	jz	L03af		;; 01e9: ca af 03    ...
	cpi	'R'		;; 01ec: fe 52       .R
	jnz	L00e9		;; 01ee: c2 e9 00    ...
L01f1:	call	msgout		;; 01f1: cd e1 04    ...
	db	'\Page:$'
	call	kbdin		;; 01fb: cd c4 01    ...
	cpi	'0'		;; 01fe: fe 30       .0
	jc	L01f1		;; 0200: da f1 01    ...
	cpi	'4'		;; 0203: fe 34       .4
	jnc	L01f1		;; 0205: d2 f1 01    ...
	ani	003h		;; 0208: e6 03       ..
	push	psw		;; 020a: f5          .
	call	L02a5		;; 020b: cd a5 02    ...
	pop	psw		;; 020e: f1          .
	ora	a		;; 020f: b7          .
	lxi	h,0		;; 0210: 21 00 00    ...
	lxi	d,03fffh	;; 0213: 11 ff 3f    ..?
	jz	L0235		;; 0216: ca 35 02    .5.
	cpi	001h		;; 0219: fe 01       ..
	lxi	h,04000h	;; 021b: 21 00 40    ..@
	lxi	d,07fffh	;; 021e: 11 ff 7f    ...
	jz	L0235		;; 0221: ca 35 02    .5.
	cpi	002h		;; 0224: fe 02       ..
	lxi	h,08000h	;; 0226: 21 00 80    ...
	lxi	d,0bfffh	;; 0229: 11 ff bf    ...
	jz	L0235		;; 022c: ca 35 02    .5.
	lxi	h,0c000h	;; 022f: 21 00 c0    ...
	lxi	d,screen-1	;; 0232: 11 1b f6    ...
L0235:	push	h		;; 0235: e5          .
	push	d		;; 0236: d5          .
	lxi	h,L0245		;; 0237: 21 45 02    .E.
	lxi	d,Lfd9c		;; 023a: 11 9c fd    ...
	lxi	b,Z0245		;; 023d: 01 56 01    .V.
	ldir			;; 0240: ed b0       ..
	jmp	Lfd9c		;; 0242: c3 9c fd    ...

X024e	equ	(L024e-L0245)+Lfd9c
X0250	equ	(L0250-L0245)+Lfd9c
X0264	equ	(L0264-L0245)+Lfd9c
X026f	equ	(L026f-L0245)+Lfd9c
X027f	equ	(L027f-L0245)+Lfd9c
X0288	equ	(L0288-L0245)+Lfd9c
X029b	equ	(L029b-L0245)+Lfd9c
X02bf	equ	(L02bf-L0245)+Lfd9c

; copied to Lfd9c
L0245:	pop	d		;; 0245: d1          .
	pop	h		;; 0246: e1          .
	push	h		;; 0247: e5          .
	push	d		;; 0248: d5          .
	di			;; 0249: f3          .
	mvi	a,005h		;; 024a: 3e 05       >.
	out	PORT		;; 024c: d3 00       ..
L024e:	mvi	c,000h		;; 024e: 0e 00       ..
L0250:	mov	m,c		;; 0250: 71          q
	mov	a,m		;; 0251: 7e          ~
	cmp	c		;; 0252: b9          .
	jnz	X029b		;; 0253: c2 f2 fd    ...
	dcr	c		;; 0256: 0d          .
	jnz	X0250		;; 0257: c2 a7 fd    ...
	call	X02bf		;; 025a: cd 16 fe    ...
	jnc	X024e		;; 025d: d2 a5 fd    ...
	pop	d		;; 0260: d1          .
	pop	h		;; 0261: e1          .
	push	h		;; 0262: e5          .
	push	d		;; 0263: d5          .
L0264:	mov	m,l		;; 0264: 75          u
	call	X02bf		;; 0265: cd 16 fe    ...
	jnc	X0264		;; 0268: d2 bb fd    ...
	pop	d		;; 026b: d1          .
	pop	h		;; 026c: e1          .
	push	h		;; 026d: e5          .
	push	d		;; 026e: d5          .
L026f:	mov	c,l		;; 026f: 4d          M
	mov	a,m		;; 0270: 7e          ~
	cmp	c		;; 0271: b9          .
	jnz	X029b		;; 0272: c2 f2 fd    ...
	call	X02bf		;; 0275: cd 16 fe    ...
	jnc	X026f		;; 0278: d2 c6 fd    ...
	pop	d		;; 027b: d1          .
	pop	h		;; 027c: e1          .
	push	h		;; 027d: e5          .
	push	d		;; 027e: d5          .
L027f:	mov	m,h		;; 027f: 74          t
	call	X02bf		;; 0280: cd 16 fe    ...
	jnc	X027f		;; 0283: d2 d6 fd    ...
	pop	d		;; 0286: d1          .
	pop	h		;; 0287: e1          .
L0288:	mov	c,h		;; 0288: 4c          L
	mov	a,m		;; 0289: 7e          ~
	cmp	c		;; 028a: b9          .
	jnz	X029b		;; 028b: c2 f2 fd    ...
	call	X02bf		;; 028e: cd 16 fe    ...
	jnc	X0288		;; 0291: d2 df fd    ...
	xra	a		;; 0294: af          .
	out	PORT		;; 0295: d3 00       ..
	ei			;; 0297: fb          .
	jmp	L039b		;; 0298: c3 9b 03    ...

L029b:	mov	b,a		;; 029b: 47          G
	xra	a		;; 029c: af          .
	out	PORT		;; 029d: d3 00       ..
	ei			;; 029f: fb          .
	push	b		;; 02a0: c5          .
	push	h		;; 02a1: e5          .
	jmp	L016f		;; 02a2: c3 6f 01    .o.

;Lfdf2	equ	($-L0245)+Lfd9c
L02a5:	call	msgout		;; 02a5: cd e1 04    ...
	db	' RAM test$'
	ret			;; 02b2: c9          .

L02b3:	call	msgout		;; 02b3: cd e1 04    ...
	db	' ERROR $'
	ret			;; 02be: c9          .

L02bf:	inx	h		;; 02bf: 23          #
	mov	a,e		;; 02c0: 7b          {
	sub	l		;; 02c1: 95          .
	mov	a,d		;; 02c2: 7a          z
	sbb	h		;; 02c3: 9c          .
	ret			;; 02c4: c9          .

boot:	lxi	h,0		;; 02c5: 21 00 00    ...
	shld	Lffa9		;; 02c8: 22 a9 ff    "..
	shld	Lffa0		;; 02cb: 22 a0 ff    "..
	mvi	a,001h		;; 02ce: 3e 01       >.
	sta	Lffa3		;; 02d0: 32 a3 ff    2..
	call	L0477		;; 02d3: cd 77 04    .w.
	jnz	L03a8		;; 02d6: c2 a8 03    ...
	lxi	h,7-1		;; 02d9: 21 06 00    ...
	shld	Lffb4		;; 02dc: 22 b4 ff    "..
	lxi	h,Lffb8		;; 02df: 21 b8 ff    ...
	shld	Lffb2		;; 02e2: 22 b2 ff    "..
	lda	Lffb7		;; 02e5: 3a b7 ff    :..
	ora	a		;; 02e8: b7          .
	mvi	a,006h	; READ (FM)
	jz	L02f0		;; 02eb: ca f0 02    ...
	mvi	a,046h	; READ MFM
L02f0:	sta	Lffa4+4		;; 02f0: 32 a8 ff    2..
	call	L056f		;; 02f3: cd 6f 05    .o.
	jnz	L03a8		;; 02f6: c2 a8 03    ...
	lhld	Lffb8+1		;; 02f9: 2a b9 ff    *..
	shld	Lffb2		;; 02fc: 22 b2 ff    "..
	lda	Lffb8		;; 02ff: 3a b8 ff    :..
	cpi	07fh		;; 0302: fe 7f       ..
	jnz	L0374		;; 0304: c2 74 03    .t.
	lda	Lffb7		;; 0307: 3a b7 ff    :..
	ora	a		;; 030a: b7          .
	mvi	c,006h		;; 030b: 0e 06       ..
	lxi	h,2047		;; 030d: 21 ff 07    ...
	jz	L031f		;; 0310: ca 1f 03    ...
	rar			;; 0313: 1f          .
	mvi	c,046h		;; 0314: 0e 46       .F
	lxi	h,4095		;; 0316: 21 ff 0f    ...
	jc	L031f		;; 0319: da 1f 03    ...
	lxi	h,4608-1		;; 031c: 21 ff 11    ...
L031f:	mov	a,c		;; 031f: 79          y
	sta	Lffa4+4		;; 0320: 32 a8 ff    2..
	shld	Lffb4		;; 0323: 22 b4 ff    "..
	mvi	a,040h	; stop
	out	crt$cmd		;; 0328: d3 61       .a
L032a:	call	L035a		;; 032a: cd 5a 03    .Z.
	jnc	L0337		;; 032d: d2 37 03    .7.
	lhld	Lffb8+5		;; 0330: 2a bd ff    *..
	dcx	h		;; 0333: 2b          +
	shld	Lffb4		;; 0334: 22 b4 ff    "..
L0337:	call	seek		;; 0337: cd dc 06    ...
	call	L056f		;; 033a: cd 6f 05    .o.
	jnz	L03a5		;; 033d: c2 a5 03    ...
	call	L035a		;; 0340: cd 5a 03    .Z.
	jc	L036c		;; 0343: da 6c 03    .l.
	jz	L036c		;; 0346: ca 6c 03    .l.
	shld	Lffb8+5		;; 0349: 22 bd ff    "..
	lhld	Lffb2		;; 034c: 2a b2 ff    *..
	dad	d		;; 034f: 19          .
	shld	Lffb2		;; 0350: 22 b2 ff    "..
	lxi	h,Lffa1		;; 0353: 21 a1 ff    ...
	inr	m		;; 0356: 34          4
	jmp	L032a		;; 0357: c3 2a 03    .*.

L035a:	lhld	Lffb4		;; 035a: 2a b4 ff    *..
	inx	h		;; 035d: 23          #
	xchg			;; 035e: eb          .
	lhld	Lffb8+5		;; 035f: 2a bd ff    *..
	mov	a,l		;; 0362: 7d          }
	sub	e		;; 0363: 93          .
	mov	l,a		;; 0364: 6f          o
	mov	a,h		;; 0365: 7c          |
	sbb	d		;; 0366: 9a          .
	mov	h,a		;; 0367: 67          g
	rnz			;; 0368: c0          .
	mov	a,l		;; 0369: 7d          }
	ora	a		;; 036a: b7          .
	ret			;; 036b: c9          .

; jump to OS... (entry adr in Lffb8+3)
L036c:	di			;; 036c: f3          .
	xra	a	; DMA off
	out	dma$mo		;; 036e: d3 38       .8
	lhld	Lffb8+3		;; 0370: 2a bb ff    *..
	pchl			;; 0373: e9          .

L0374:	call	msgout		;; 0374: cd e1 04    ...
	db	'\WRONG SYSTEM DISK,TRY ANOTHER ',21h,'$'
	jmp	L03a8		;; 0398: c3 a8 03    ...
Z0245	equ	$-L0245
; end of copied code

L039b:	call	msgout		;; 039b: cd e1 04    ...
	db	' ok$'
	jmp	L03a8		;; 03a2: c3 a8 03    ...

L03a5:	call	L01a2		;; 03a5: cd a2 01    ...
L03a8:	call	L018e		;; 03a8: cd 8e 01    ...
	ei			;; 03ab: fb          .
	jmp	L00e9		;; 03ac: c3 e9 00    ...

L03af:	call	msgout		;; 03af: cd e1 04    ...
	db	'\Drive:$'
	call	kbdin		;; 03ba: cd c4 01    ...
	cpi	'0'		;; 03bd: fe 30       .0
	jc	L03af		;; 03bf: da af 03    ...
	cpi	'4'		;; 03c2: fe 34       .4
	jnc	L03af		;; 03c4: d2 af 03    ...
	ani	003h		;; 03c7: e6 03       ..
	sta	Lffa0		;; 03c9: 32 a0 ff    2..
	xra	a		;; 03cc: af          .
	sta	Lffa1		;; 03cd: 32 a1 ff    2..
	sta	Lffa9		;; 03d0: 32 a9 ff    2..
	mvi	c,' '		;; 03d3: 0e 20       . 
	rst	1		;; 03d5: cf          .
	call	L0477		;; 03d6: cd 77 04    .w.
	jnz	L03a8		;; 03d9: c2 a8 03    ...
	lda	Lffb7		;; 03dc: 3a b7 ff    :..
	ora	a		;; 03df: b7          .
	jnz	L03fb		;; 03e0: c2 fb 03    ...
	lxi	h,127		;; 03e3: 21 7f 00    ...
	shld	Lffb4		;; 03e6: 22 b4 ff    "..
	mvi	a,006h		;; 03e9: 3e 06       >.
	sta	Lffa4+4		;; 03eb: 32 a8 ff    2..
	call	msgout		;; 03ee: cd e1 04    ...
	db	'Single$'
	jmp	L0417		;; 03f8: c3 17 04    ...

L03fb:	rar			;; 03fb: 1f          .
	lxi	h,255		;; 03fc: 21 ff 00    ...
	jc	L0405		;; 03ff: da 05 04    ...
	lxi	h,511		;; 0402: 21 ff 01    ...
L0405:	shld	Lffb4		;; 0405: 22 b4 ff    "..
	mvi	a,046h		;; 0408: 3e 46       >F
	sta	Lffa4+4		;; 040a: 32 a8 ff    2..
	call	msgout		;; 040d: cd e1 04    ...
	db	'Double$'
L0417:	call	msgout		;; 0417: cd e1 04    ...
	db	' density test$'
	lxi	h,Lfd9c		;; 0428: 21 9c fd    ...
	shld	Lffb2		;; 042b: 22 b2 ff    "..
L042e:	call	seek		;; 042e: cd dc 06    ...
	call	L0446		;; 0431: cd 46 04    .F.
	jnz	L03a8		;; 0434: c2 a8 03    ...
	lda	Lffa1		;; 0437: 3a a1 ff    :..
	cpi	022h		;; 043a: fe 22       ."
	jz	L039b		;; 043c: ca 9b 03    ...
	inr	a		;; 043f: 3c          <
	sta	Lffa1		;; 0440: 32 a1 ff    2..
	jmp	L042e		;; 0443: c3 2e 04    ...

L0446:	lxi	b,0		;; 0446: 01 00 00    ...
L0449:	push	b		;; 0449: c5          .
	lda	Lffb7		;; 044a: 3a b7 ff    :..
	lxi	h,L0524		;; 044d: 21 24 05    .$.
	cpi	002h		;; 0450: fe 02       ..
	jz	L0458		;; 0452: ca 58 04    .X.
	lxi	h,L050a		;; 0455: 21 0a 05    ...
L0458:	dad	b		;; 0458: 09          .
	mov	a,m		;; 0459: 7e          ~
	sta	Lffa3		;; 045a: 32 a3 ff    2..
	call	L056f		;; 045d: cd 6f 05    .o.
	pop	b		;; 0460: c1          .
	rnz			;; 0461: c0          .
	inr	c		;; 0462: 0c          .
	lda	Lffb7		;; 0463: 3a b7 ff    :..
	cpi	002h		;; 0466: fe 02       ..
	mov	a,c		;; 0468: 79          y
	jz	L0471		;; 0469: ca 71 04    .q.
	cpi	010h		;; 046c: fe 10       ..
	jmp	L0473		;; 046e: c3 73 04    .s.

L0471:	cpi	009h		;; 0471: fe 09       ..
L0473:	jc	L0449		;; 0473: da 49 04    .I.
	ret			;; 0476: c9          .

L0477:	call	fpyini		;; 0477: cd 02 07    ...
	call	bounce		;; 047a: cd c0 06    ...
	xra	a		;; 047d: af          .
	sta	Lffb7		;; 047e: 32 b7 ff    2..
	call	L04c1		;; 0481: cd c1 04    ...
	call	rdadr		;; 0484: cd e9 06    ...
	rz			;; 0487: c8          .
	mvi	a,001h		;; 0488: 3e 01       >.
	sta	Lffb7		;; 048a: 32 b7 ff    2..
	call	L04c1		;; 048d: cd c1 04    ...
	call	rdadr		;; 0490: cd e9 06    ...
	rz			;; 0493: c8          .
	mvi	a,002h		;; 0494: 3e 02       >.
	sta	Lffb7		;; 0496: 32 b7 ff    2..
	call	L04c1		;; 0499: cd c1 04    ...
	call	rdadr		;; 049c: cd e9 06    ...
	rz			;; 049f: c8          .
	call	msgout		;; 04a0: cd e1 04    ...
	db	'\CANNOT DETERMINE DENSITY$'
	xra	a		;; 04bd: af          .
	cma			;; 04be: 2f          /
	ora	a		;; 04bf: b7          .
	ret			;; 04c0: c9          .

L04c1:	lda	Lffb7		;; 04c1: 3a b7 ff    :..
	ora	a		;; 04c4: b7          .
	jz	L04d5		;; 04c5: ca d5 04    ...
	rar			;; 04c8: 1f          .
	lxi	h,L04fb		;; 04c9: 21 fb 04    ...
	jc	L04d8		;; 04cc: da d8 04    ...
	lxi	h,L0500		;; 04cf: 21 00 05    ...
	jmp	L04d8		;; 04d2: c3 d8 04    ...

L04d5:	lxi	h,L0505		;; 04d5: 21 05 05    ...
L04d8:	lxi	d,Lffa4		;; 04d8: 11 a4 ff    ...
	lxi	b,5		;; 04db: 01 05 00    ...
	ldir			;; 04de: ed b0       ..
	ret			;; 04e0: c9          .

msgout:	xthl			;; 04e1: e3          .
	mov	a,m		;; 04e2: 7e          ~
	inx	h		;; 04e3: 23          #
	cpi	'$'		;; 04e4: fe 24       .$
	xthl			;; 04e6: e3          .
	rz			;; 04e7: c8          .
	cpi	'\'	; code for CR-LF
	mov	c,a		;; 04ea: 4f          O
	cnz	conout		;; 04eb: c4 08 00    ...
	cz	crlf		;; 04ee: cc f4 04    ...
	jmp	msgout		;; 04f1: c3 e1 04    ...

crlf:	mvi	c,cr		;; 04f4: 0e 0d       ..
	rst	1		;; 04f6: cf          .
	mvi	c,lf		;; 04f7: 0e 0a       ..
	rst	1		;; 04f9: cf          .
	ret			;; 04fa: c9          .

L04fb:	db	1	; 256B/sec
	db	16	; EOT (SPT)
	db	14	; GPL
	db	255	; DTL (n/a)
	db	46h	; cmd: MFM, READ DATA

L0500:	db	2	; 512B/sec
	db	9	; EOT (SPT)
	db	14	; GPL
	db	255	; DTL (n/a)
	db	46h	; cmd: MFM, READ DATA

L0505:	db	0	; see DTL
	db	16	; EOT (SPT)
	db	7	; GPL
	db	128	; DTL - 128 bytes
	db	6	; cmd: READ DATA

; sectrn tables, only for testing
; skew table for 16 spt
L050a:	db	1,3,5,7,9,11,13,15,2,4,6,8,10,12,14,16
	; leave space for 26 spt (8")
	db	254,255,254,254,254,254,254,254,254,255
; skew table for 9 spt
L0524:	db	1,3,5,7,9,2,4,6,8
	;ds	7	; leave space for 16 spt (8")
	db	254,254,254,254,254,254,255

fpyot0:	push	psw		;; 0534: f5          .
L0535:	in	fpy$sts		;; 0535: db 40       .@
	ani	01fh	; FDC or any FDD busy
	jnz	L0535		;; 0539: c2 35 05    .5.
	pop	psw		;; 053c: f1          .
fpyout:	push	psw		;; 053d: f5          .
L053e:	in	fpy$sts		;; 053e: db 40       .@
	ral		; CY = RQM (req for master)
	jnc	L053e		;; 0541: d2 3e 05    .>.
	pop	psw		;; 0544: f1          .
	out	fpy$dat		;; 0545: d3 41       .A
	ret			;; 0547: c9          .

fpyin:	in	fpy$sts		;; 0548: db 40       .@
	ral		; CY = RQM (req for master)
	jnc	fpyin		;; 054b: d2 48 05    .H.
	in	fpy$dat		;; 054e: db 41       .A
	ret			;; 0550: c9          .

fdcmd:	di			;; 0551: f3          .
	mov	a,m		;; 0552: 7e          ~
	call	fpyot0		;; 0553: cd 34 05    .4.
L0556:	inx	h		;; 0556: 23          #
	mov	a,m		;; 0557: 7e          ~
	call	fpyout		;; 0558: cd 3d 05    .=.
	dcr	c		;; 055b: 0d          .
	jnz	L0556		;; 055c: c2 56 05    .V.
	ei			;; 055f: fb          .
	lxi	h,Lffa9		;; 0560: 21 a9 ff    ...
L0563:	mov	a,m		;; 0563: 7e          ~
	ora	a		;; 0564: b7          .
	jz	L0563		;; 0565: ca 63 05    .c.
	mvi	m,0		;; 0568: 36 00       6.
	inx	h		;; 056a: 23          #
	mov	a,m	; ST0
	ani	0c0h	; IC
	ret			;; 056e: c9          .

L056f:	lda	Lffa4+4	; READ command
	mov	h,a		;; 0572: 67          g
	mvi	l,040h	; DMA read cycle
	shld	Lff9e	; and Lff9f
	mvi	a,010h		;; 0578: 3e 10       >.
	sta	Lffb6		;; 057a: 32 b6 ff    2..
L057d:	lxi	h,Lff9e		;; 057d: 21 9e ff    ...
	mov	a,m		;; 0580: 7e          ~
	inx	h		;; 0581: 23          #
	push	h		;; 0582: e5          .
	push	psw		;; 0583: f5          .
	lhld	Lffb4		;; 0584: 2a b4 ff    *..
	mov	a,l		;; 0587: 7d          }
	out	dma1tc		;; 0588: d3 33       .3
	pop	psw	; DMA cycle
	ora	h		;; 058b: b4          .
	out	dma1tc		;; 058c: d3 33       .3
	lhld	Lffb2		;; 058e: 2a b2 ff    *..
	mov	a,l		;; 0591: 7d          }
	out	dma1ad		;; 0592: d3 32       .2
	mov	a,h		;; 0594: 7c          |
	out	dma1ad		;; 0595: d3 32       .2
	mvi	a,0e6h	; auto ld, TC stop, ext wr, EN2, EN1
	out	dma$mo		;; 0599: d3 38       .8
	pop	h		;; 059b: e1          .
	mvi	c,9-1		;; 059c: 0e 08       ..
	call	fdcmd		;; 059e: cd 51 05    .Q.
	rz		; normal term
	; retry...
	lxi	d,L057d		;; 05a2: 11 7d 05    .}.
	push	d		;; 05a5: d5          .
	mov	a,m	; density code?
	ani	018h		;; 05a7: e6 18       ..
	jnz	L06a6		;; 05a9: c2 a6 06    ...
	lda	Lffb6	; retry counter?
	dcr	a		;; 05af: 3d          =
	sta	Lffb6		;; 05b0: 32 b6 ff    2..
	rnz			;; 05b3: c0          .
	; declare fatal error
	pop	d		;; 05b4: d1          .
	call	L0110		;; 05b5: cd 10 01    ...
	lxi	h,Lffa9+2	; ST1, ...
	call	msgout		;; 05bb: cd e1 04    ...
	db	'\READ $'
	mov	a,m		;; 05c5: 7e          ~
	ani	080h		;; 05c6: e6 80       ..
	jz	L05db		;; 05c8: ca db 05    ...
	call	msgout		;; 05cb: cd e1 04    ...
	db	'end of track$'
L05db:	mov	a,m		;; 05db: 7e          ~
	ani	020h		;; 05dc: e6 20       . 
	jz	L0602		;; 05de: ca 02 06    ...
	inx	h		;; 05e1: 23          #
	mov	a,m		;; 05e2: 7e          ~
	dcx	h		;; 05e3: 2b          +
	ani	020h		;; 05e4: e6 20       . 
	jz	L05f8		;; 05e6: ca f8 05    ...
	call	msgout		;; 05e9: cd e1 04    ...
	db	'data CRC$'
	jmp	L0602		;; 05f5: c3 02 06    ...

L05f8:	call	msgout		;; 05f8: cd e1 04    ...
	db	'ID CRC$'
L0602:	mov	a,m		;; 0602: 7e          ~
	ani	004h		;; 0603: e6 04       ..
	jz	L061c		;; 0605: ca 1c 06    ...
	call	msgout		;; 0608: cd e1 04    ...
	db	'sector not found$'
L061c:	mov	a,m		;; 061c: 7e          ~
	ani	001h		;; 061d: e6 01       ..
	jz	L064b		;; 061f: ca 4b 06    .K.
	inx	h		;; 0622: 23          #
	mov	a,m		;; 0623: 7e          ~
	ani	001h		;; 0624: e6 01       ..
	jz	L0634		;; 0626: ca 34 06    .4.
	call	msgout		;; 0629: cd e1 04    ...
	db	'data$'
	jmp	L063a		;; 0631: c3 3a 06    .:.

L0634:	call	msgout		;; 0634: cd e1 04    ...
	db	'ID$'
L063a:	call	msgout		;; 063a: cd e1 04    ...
	db	' address mark$'
L064b:	call	L02b3		;; 064b: cd b3 02    ...
	call	msgout		;; 064e: cd e1 04    ...
	db	'- sector$'
	mvi	h,0		;; 065a: 26 00       &.
	lda	Lffa3		;; 065c: 3a a3 ff    :..
	mov	l,a		;; 065f: 6f          o
	call	decout		;; 0660: cd 77 06    .w.
	call	msgout		;; 0663: cd e1 04    ...
	db	',track$'
	lda	Lffa1		;; 066d: 3a a1 ff    :..
	mov	l,a		;; 0670: 6f          o
	call	decout		;; 0671: cd 77 06    .w.
	xra	a		;; 0674: af          .
	inr	a		;; 0675: 3c          <
	ret			;; 0676: c9          .

; print HL is decimal
decout:	push	b		;; 0677: c5          .
	push	d		;; 0678: d5          .
	push	h		;; 0679: e5          .
	lxi	b,-10		;; 067a: 01 f6 ff    ...
	lxi	d,-1		;; 067d: 11 ff ff    ...
L0680:	dad	b		;; 0680: 09          .
	inx	d		;; 0681: 13          .
	jc	L0680		;; 0682: da 80 06    ...
	lxi	b,10		;; 0685: 01 0a 00    ...
	dad	b		;; 0688: 09          .
	xchg			;; 0689: eb          .
	mov	a,h		;; 068a: 7c          |
	ora	l		;; 068b: b5          .
	cnz	decout		;; 068c: c4 77 06    .w.
	mov	a,e		;; 068f: 7b          {
	adi	'0'		;; 0690: c6 30       .0
	mov	c,a		;; 0692: 4f          O
	rst	1		;; 0693: cf          .
	pop	h		;; 0694: e1          .
	pop	d		;; 0695: d1          .
	pop	b		;; 0696: c1          .
	ret			;; 0697: c9          .

chkrdy:	call	fpyrdy		;; 0698: cd 16 07    ...
	rnz			;; 069b: c0          .
	call	L06a6		;; 069c: cd a6 06    ...
L069f:	call	fpyrdy		;; 069f: cd 16 07    ...
	rnz			;; 06a2: c0          .
	jmp	L069f		;; 06a3: c3 9f 06    ...

L06a6:	call	msgout		;; 06a6: cd e1 04    ...
	db	'not ready\$'
L06b4:	lda	Lff9c		;; 06b4: 3a 9c ff    :..
	ora	a		;; 06b7: b7          .
	jz	L06b4		;; 06b8: ca b4 06    ...
	xra	a		;; 06bb: af          .
	sta	Lff9c		;; 06bc: 32 9c ff    2..
	ret			;; 06bf: c9          .

bounce:	call	chkrdy		;; 06c0: cd 98 06    ...
	call	home		;; 06c3: cd ce 06    ...
	mvi	a,10		;; 06c6: 3e 0a       >.
	sta	Lffa1	; track
	call	seek		;; 06cb: cd dc 06    ...
home:	xra	a		;; 06ce: af          .
	sta	Lffa1		;; 06cf: 32 a1 ff    2..
	lxi	h,Lff9f		;; 06d2: 21 9f ff    ...
	mvi	m,007h	; recalibrate (home)
	mvi	c,2-1		;; 06d7: 0e 01       ..
	jmp	fdcmd		;; 06d9: c3 51 05    .Q.

seek:	call	chkrdy		;; 06dc: cd 98 06    ...
	lxi	h,Lff9f		;; 06df: 21 9f ff    ...
	mvi	m,00fh	; seek
	mvi	c,3-1		;; 06e4: 0e 02       ..
	jmp	fdcmd		;; 06e6: c3 51 05    .Q.

rdadr:	lda	Lffa4+4		;; 06e9: 3a a8 ff    :..
	ani	040h	; MFM
	ori	00ah	; READ ID
	lxi	h,Lff9f		;; 06f0: 21 9f ff    ...
	mov	m,a		;; 06f3: 77          w
	mvi	c,2-1		;; 06f4: 0e 01       ..
	call	fdcmd		;; 06f6: cd 51 05    .Q.
	rnz			;; 06f9: c0          .
	lda	Lffa9+7	; N - bytes/sector
	lxi	h,Lffb7		;; 06fd: 21 b7 ff    ...
	cmp	m		;; 0700: be          .
	ret			;; 0701: c9          .

fpyini:	di			;; 0702: f3          .
	mvi	a,003h	; SPECIFY
	call	fpyot0		;; 0705: cd 34 05    .4.
	mvi	a,00fh	; SRT=0, HUT=15 (step 16ms, unload after 240mS)
	call	fpyout		;; 070a: cd 3d 05    .=.
	mvi	a,026h	; HLT=19, ND=0 (load 76mS, use DMA)
	call	fpyout		;; 070f: cd 3d 05    .=.
	ei			;; 0712: fb          .
	ret			;; 0713: c9          .

	; space for ???
	db	254,250

fpyrdy:	di			;; 0716: f3          .
	mvi	a,004h	; sense drive status
	call	fpyot0		;; 0719: cd 34 05    .4.
	lda	Lffa0	; HDS, DS1, DS0
	call	fpyout		;; 071f: cd 3d 05    .=.
	call	fpyin		;; 0722: cd 48 05    .H.
	ei			;; 0725: fb          .
	ani	020h	; RDY
	ret			;; 0728: c9          .

; Floppy controller interrupt - cmd done
L0729:	push	psw		;; 0729: f5          .
	push	h		;; 072a: e5          .
	lxi	h,Lffa9		;; 072b: 21 a9 ff    ...
	in	fpy$sts		;; 072e: db 40       .@
L0730:	ani	010h	; FDC busy
	jnz	L074e		;; 0732: c2 4e 07    .N.
	mvi	a,008h	; sense intr status
	call	fpyout		;; 0737: cd 3d 05    .=.
	call	fpyin	; ST0
	inx	h		;; 073d: 23          #
	mov	m,a		;; 073e: 77          w
	call	fpyin	; PCN - ignored
	mov	a,m		;; 0742: 7e          ~
	ani	020h	; SE
	jz	L0762		;; 0745: ca 62 07    .b.
	dcx	h		;; 0748: 2b          +
	mvi	m,001h		;; 0749: 36 01       6.
	jmp	L075d	; return from fpy intr

L074e:	mvi	m,001h		;; 074e: 36 01       6.
	push	b		;; 0750: c5          .
	mvi	b,7	; ST0, ST1, ST2, C, H, R, N
L0753:	inx	h		;; 0753: 23          #
	call	fpyin		;; 0754: cd 48 05    .H.
	mov	m,a		;; 0757: 77          w
	dcr	b		;; 0758: 05          .
	jnz	L0753		;; 0759: c2 53 07    .S.
	pop	b		;; 075c: c1          .
L075d:	pop	h		;; 075d: e1          .
	pop	psw		;; 075e: f1          .
L075f:	ei			;; 075f: fb          .
	reti			;; 0760: ed 4d       .M

L0762:	mvi	a,1		;; 0762: 3e 01       >.
	sta	Lffb1		;; 0764: 32 b1 ff    2..
	jmp	L075d	; return from fpy intr

; CRT out - C = char
crtout:	mov	a,c		;; 076a: 79          y
	cpi	cr		;; 076b: fe 0d       ..
	jz	setcol0		;; 076d: ca a3 07    ...
	cpi	lf		;; 0770: fe 0a       ..
	jz	L078d		;; 0772: ca 8d 07    ...
	lxi	h,screen+23*80	;; 0775: 21 4c fd    .L.
	lda	Lffbf		;; 0778: 3a bf ff    :..
	mov	e,a		;; 077b: 5f          _
	call	addhla		;; 077c: cd b4 07    ...
	mov	m,c		;; 077f: 71          q
	mov	a,e		;; 0780: 7b          {
	inr	a		;; 0781: 3c          <
	sta	Lffbf		;; 0782: 32 bf ff    2..
	cpi	80		;; 0785: fe 50       .P
	jc	setcol		;; 0787: da a7 07    ...
	; wrap to new line.
	; scroll up
	call	setcol0
	; move 23 lines up one
L078d:	lxi	h,screen+80	;; 078d: 21 6c f6    .l.
	lxi	d,screen	;; 0790: 11 1c f6    ...
	lxi	b,scrlen-80	;; 0793: 01 30 07    .0.
	ldir			;; 0796: ed b0       ..
	; fill line with blanks (fallthrough: bottom line)
L0798:	mvi	c,80		;; 0798: 0e 50       .P
	mvi	a,' '		;; 079a: 3e 20       > 
L079c:	stax	d		;; 079c: 12          .
	inx	d		;; 079d: 13          .
	dcr	c		;; 079e: 0d          .
	jnz	L079c		;; 079f: c2 9c 07    ...
	ret			;; 07a2: c9          .

setcol0:
	xra	a		;; 07a3: af          .
	sta	Lffbf		;; 07a4: 32 bf ff    2..
setcol:	mov	e,a		;; 07a7: 5f          _
	mvi	a,080h	; load cursor
	out	crt$cmd		;; 07aa: d3 61       .a
	mov	a,e		;; 07ac: 7b          {
	out	crt$prm		;; 07ad: d3 60       .`
	mvi	a,23		;; 07af: 3e 17       >.
	out	crt$prm		;; 07b1: d3 60       .`
	ret			;; 07b3: c9          .

addhla:	add	l		;; 07b4: 85          .
	mov	l,a		;; 07b5: 6f          o
	mov	a,h		;; 07b6: 7c          |
	aci	0		;; 07b7: ce 00       ..
	mov	h,a		;; 07b9: 67          g
	ret			;; 07ba: c9          .

	db	0feh,0feh,0feh,0fah,0feh
	dw	4000h
	dw	4128h
	dw	4020h
	dw	4184h
	dw	4100h
	nop			;; 07ca: 00          .
	dw	1
	dw	4000h
	dw	1
	dw	1
	dw	4041h
	cnz	0100h		;; 07d5: c4 00 01    ...
	exaf			;; 07d8: 08          .
	nop			;; 07d9: 00          .
	exaf			;; 07da: 08          .
	db	1
; Z80 IM2 interrupt vector table...
L07dc:	dw	kbdint	; xxDC: Z80-PIO (keyboard)

	dw	L075f	; xxDE
	dw	L075f	; xxE0
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	dw	L075f
	; CTC-Y interrupts
L07f8:	dw	L075f	; xxF8
	dw	L075f	; xxFA
	dw	L075f	; xxFC
	dw	L0729	; xxFE - channel 3 - floppy intr
; 0800: end of ROM

; RAM usage
	org	0f61ch
screen:	ds	scrlen	; screen buffer

Lfd9c:	ds	512	; floppy buffer?
	;ds	Z0245	; also used for copied boot code

Lff9c:	ds	1	; flag for kbd char
	ds	1	; kbd char

Lff9e:	ds	1	; DMA cycle (read/write)
Lff9f:	ds	1	; fpy command
Lffa0:	ds	1	; HDS, DS1, DS0
Lffa1:	ds	1	; C (track)
Lffa2:	ds	1	; H (head)
Lffa3:	ds	1	; R (sector)
Lffa4:	ds	1	; N (bytes/sector, 0,1,2)
	ds	1	; EOT
	ds	1	; GPL
	ds	1	; DTL (if N=0)
	ds	1	; r/w cmd - not sent to FDC from here

; floppy result buffer
Lffa9:	ds	1	; floppy done flag (set by ISR)
	ds	1	; ST0
	ds	1	; ST1
	ds	1	; ST2
	ds	1	; C - cylinder (track)
	ds	1	; H - head
	ds	1	; R - record (sector)
	ds	1	; N - bytes in sector

Lffb1:	ds	1
Lffb2:	ds	2	; DMA buffer address
Lffb4:	ds	2	; DMA count (-1)
Lffb6:	ds	1
Lffb7:	ds	1	; format (N): 0,1,2

; boot buffer
Lffb8:	ds	1	; flag (must be 7fh)
	ds	2	; load addr
	ds	2	; boot entry
	ds	2	; load byte count

Lffbf:	ds	1	; screen column

	ds	64	; stack for L0000

	end
