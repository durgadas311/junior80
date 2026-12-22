; Junior (not -80) BIOS
; This is the version for 8" Floppies
	maclib	z80

ctlC	equ	3
ctlV	equ	22
cr	equ	13
lf	equ	10
bel	equ	7

PORT	equ	00h
SIO	equ	10h	; Z80-SIO/0
CTCX	equ	20h	; Z80-CTC (baud gen)
CTCY	equ	24h	; Z80-CTC (misc)
DMA	equ	30h	; I8257
FLP	equ	40h	; I8272
PIO	equ	50h	; Z80-PIO (KBD: A)
CRT	equ	60h	; I8275

sio$ad	equ	SIO+0	; 10h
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

pio$ad	equ	PIO+0	; 50h
pio$bd	equ	PIO+1
pio$ac	equ	PIO+2
pio$bc	equ	PIO+3

dma0ad	equ	DMA+0	; two bytes	; 30h
dma0tc	equ	DMA+1	; two bytes
dma1ad	equ	DMA+2	; two bytes (floppy)
dma1tc	equ	DMA+3	; two bytes (floppy)
dma2ad	equ	DMA+4	; two bytes (CRT?)
dma2tc	equ	DMA+5	; two bytes (CRT?)
dma3ad	equ	DMA+6	; two bytes (CRT reload?)
dma3tc	equ	DMA+7	; two bytes (CRT reload?)
dma$mo	equ	DMA+8	; write
dma$st	equ	DMA+8	; read

crt$prm	equ	CRT+0	; 60h
crt$sts	equ	CRT+1	; read
crt$cmd	equ	CRT+1	; write

fpy$dat	equ	FLP+1	; 40h
fpy$sts	equ	FLP+0	; read
fpy$cmd	equ	FLP+0	; write

scrlen	equ	24*80	; total size of video RAM

	org	0e600h
bdospg	equ	$-0e00h
ccppg	equ	$-0e00h-0800h

	jmp	cboot		;; e600: c3 a4 e6    ...
Le603:	jmp	wboot		;; e603: c3 aa e6    ...
	jmp	const		;; e606: c3 94 ed    ...
	jmp	conin		;; e609: c3 79 ed    .y.
	jmp	conout		;; e60c: c3 8e ed    ...
	jmp	lstout		;; e60f: c3 ce ed    ...
	jmp	punout		;; e612: c3 c2 ed    ...
	jmp	rdrin		;; e615: c3 b3 ed    ...
	jmp	home		;; e618: c3 43 e8    .C.
	jmp	seldsk		;; e61b: c3 3c e7    .<.
	jmp	settrk		;; e61e: c3 46 e8    .F.
	jmp	setsec		;; e621: c3 4c e8    .L.
	jmp	setdma		;; e624: c3 96 e8    ...
	jmp	read		;; e627: c3 a1 e8    ...
	jmp	write		;; e62a: c3 9c e8    ...
	jmp	lstst		;; e62d: c3 6e eb    .n.
	jmp	sectrn		;; e630: c3 51 e8    .Q.

	dw	Le684

	db	'jr. 2.6/2  ',0,0

	jmp	Lebb2		;; e642: c3 b2 eb    ...
	jmp	Le73b		;; e645: c3 3b e7    .;.
	jmp	Ledbc		;; e648: c3 bc ed    ...
	jmp	Le73b		;; e64b: c3 3b e7    .;.
	jmp	Le73b		;; e64e: c3 3b e7    .;.
	jmp	Le73b		;; e651: c3 3b e7    .;.
	jmp	Lf065		;; e654: c3 65 f0    .e.
	jmp	Lf02f		;; e657: c3 2f f0    ./.
	jmp	Le73b		;; e65a: c3 3b e7    .;.
	jmp	Le73b		;; e65d: c3 3b e7    .;.

Le660:	dw	nulint	; SIO interrupts
	dw	Lf01a
	dw	Lef99
	dw	Lf008
	dw	nulint
	dw	Lef36
	dw	Leeb1
	dw	Lef24

Le670:	dw	nulint	; Le670 - CTCX?
	dw	nulint
	dw	nulint
	dw	nulint

	dw	nulint
	dw	nulint
	dw	nulint

Le67e:	dw	Led09	; Le67e - CTCY?
	dw	Lede3
	dw	nulint
Le684:	dw	Led41

	dw	Led49	; Le686
	dw	Led69
	dw	Led51
	dw	Led59
	dw	Led61
	db	0ffh,0ffh,73h,0f7h
Le694:	db	6,0cfh
	dw	Le660
	dw	Le73b
	dw	Led71
	dw	Lf77d
	dw	Lf794
	db	0,0,0,0

cboot:	lxi	h,000bdh	;; e6a4: 21 bd 00    ...
	shld	00003h		;; e6a7: 22 03 00    "..
wboot:	lxi	sp,00100h	;; e6aa: 31 00 01    1..
	lxi	h,Lec6e+16	;; e6ad: 21 7e ec    .~.
	lxi	d,00011h	;; e6b0: 11 11 00    ...
	mvi	a,004h		;; e6b3: 3e 04       >.
Le6b5:	mvi	m,0ffh		;; e6b5: 36 ff       6.
	dad	d		;; e6b7: 19          .
	dcr	a		;; e6b8: 3d          =
	jnz	Le6b5		;; e6b9: c2 b5 e6    ...
	lxi	d,0d007h	;; e6bc: 11 07 d0    ...
	mvi	c,081h		;; e6bf: 0e 81       ..
	call	Lf2b0		;; e6c1: cd b0 f2    ...
	lxi	h,0d382h	;; e6c4: 21 82 d3    ...
	shld	0d799h		;; e6c7: 22 99 d7    "..
	lxi	d,0d7b8h	;; e6ca: 11 b8 d7    ...
	mvi	c,048h		;; e6cd: 0e 48       .H
	call	Lf2b0		;; e6cf: cd b0 f2    ...
	lxi	d,0db0ah	;; e6d2: 11 0a db    ...
	mvi	c,03dh		;; e6d5: 0e 3d       .=
	call	Lf2b0		;; e6d7: cd b0 f2    ...
	cma			;; e6da: 2f          /
	sta	Lf742		;; e6db: 32 42 f7    2B.
	di			;; e6de: f3          .
	mvi	a,0c3h		;; e6df: 3e c3       >.
	sta	00000h		;; e6e1: 32 00 00    2..
	lxi	h,Le603		;; e6e4: 21 03 e6    ...
	shld	00001h		;; e6e7: 22 01 00    "..
	sta	00005h		;; e6ea: 32 05 00    2..
	lhld	Le694		;; e6ed: 2a 94 e6    *..
	shld	00006h		;; e6f0: 22 06 00    "..
	mvi	m,0c3h		;; e6f3: 36 c3       6.
	inx	h		;; e6f5: 23          #
	mvi	m,006h		;; e6f6: 36 06       6.
	inx	h		;; e6f8: 23          #
	mvi	m,0d8h		;; e6f9: 36 d8       6.
	lxi	h,Lff14		;; e6fb: 21 14 ff    ...
	shld	Lf76b		;; e6fe: 22 6b f7    "k.
	shld	Lf769		;; e701: 22 69 f7    "i.
	lxi	h,Lff54		;; e704: 21 54 ff    .T.
	shld	Lf770		;; e707: 22 70 f7    "p.
	shld	Lf76e		;; e70a: 22 6e f7    "n.
	xra	a		;; e70d: af          .
	sta	Lf76d		;; e70e: 32 6d f7    2m.
	sta	Lf772		;; e711: 32 72 f7    2r.
	sta	Lf768		;; e714: 32 68 f7    2h.
	sta	Lf739		;; e717: 32 39 f7    29.
	lxi	h,Lf77d		;; e71a: 21 7d f7    .}.
	mov	a,m		;; e71d: 7e          ~
	inx	h		;; e71e: 23          #
Le71f:	stc			;; e71f: 37          7
	cmc			;; e720: 3f          ?
	rar			;; e721: 1f          .
	push	psw		;; e722: f5          .
	push	h		;; e723: e5          .
	cc	Le737		;; e724: dc 37 e7    .7.
	pop	h		;; e727: e1          .
	pop	psw		;; e728: f1          .
	inx	h		;; e729: 23          #
	inx	h		;; e72a: 23          #
	ora	a		;; e72b: b7          .
	jnz	Le71f		;; e72c: c2 1f e7    ...
	lda	00004h		;; e72f: 3a 04 00    :..
	mov	c,a		;; e732: 4f          O
	ei			;; e733: fb          .
	jmp	ccppg		;; e734: c3 00 d0    ...

Le737:	mov	e,m		;; e737: 5e          ^
	inx	h		;; e738: 23          #
	mov	d,m		;; e739: 56          V
	push	d		;; e73a: d5          .
Le73b:	ret			;; e73b: c9          .

seldsk:	mov	a,c		;; e73c: 79          y
	cpi	004h		;; e73d: fe 04       ..
	lxi	h,0		;; e73f: 21 00 00    ...
	jc	Le74a		;; e742: da 4a e7    .J.
	xra	a		;; e745: af          .
	sta	00004h		;; e746: 32 04 00    2..
	ret			;; e749: c9          .

Le74a:	mov	b,e		;; e74a: 43          C
	sta	Lf73a		;; e74b: 32 3a f7    2:.
	lxi	d,Lec6e		;; e74e: 11 6e ec    .n.
	add	a		;; e751: 87          .
	add	a		;; e752: 87          .
	add	a		;; e753: 87          .
	add	a		;; e754: 87          .
	add	c		;; e755: 81          .
	mov	l,a		;; e756: 6f          o
	dad	d		;; e757: 19          .
	shld	Lf73b		;; e758: 22 3b f7    ";.
	mov	a,b		;; e75b: 78          x
	rrc			;; e75c: 0f          .
	jnc	Le776		;; e75d: d2 76 e7    .v.
	push	h		;; e760: e5          .
	lxi	d,00010h	;; e761: 11 10 00    ...
	dad	d		;; e764: 19          .
	mov	a,m		;; e765: 7e          ~
	sta	Lf73d		;; e766: 32 3d f7    2=.
	inr	a		;; e769: 3c          <
	pop	h		;; e76a: e1          .
	rnz			;; e76b: c0          .
Le76c:	call	Lea05		;; e76c: cd 05 ea    ...
	call	Le77e		;; e76f: cd 7e e7    .~.
	lhld	Lf73b		;; e772: 2a 3b f7    *;.
	ret			;; e775: c9          .

Le776:	mvi	a,0ffh		;; e776: 3e ff       >.
	sta	Lf73d		;; e778: 32 3d f7    2=.
	jmp	Le76c		;; e77b: c3 6c e7    .l.

Le77e:	lda	Lf73a		;; e77e: 3a 3a f7    ::.
	mov	e,a		;; e781: 5f          _
	mvi	d,000h		;; e782: 16 00       ..
	lda	Lf75e		;; e784: 3a 5e f7    :^.
	cmp	e		;; e787: bb          .
	jz	Le7a2		;; e788: ca a2 e7    ...
	push	d		;; e78b: d5          .
	lxi	h,Lf75a		;; e78c: 21 5a f7    .Z.
	mov	e,a		;; e78f: 5f          _
	dad	d		;; e790: 19          .
	lda	Lf75f		;; e791: 3a 5f f7    :_.
	mov	m,a		;; e794: 77          w
	lxi	h,Lf75a		;; e795: 21 5a f7    .Z.
	pop	d		;; e798: d1          .
	dad	d		;; e799: 19          .
	mov	a,m		;; e79a: 7e          ~
	sta	Lf75f		;; e79b: 32 5f f7    2_.
	mov	a,e		;; e79e: 7b          {
	sta	Lf75e		;; e79f: 32 5e f7    2^.
Le7a2:	lda	Lf73d		;; e7a2: 3a 3d f7    :=.
	cpi	0ffh		;; e7a5: fe ff       ..
	jz	Le7d2		;; e7a7: ca d2 e7    ...
Le7aa:	lxi	h,Lf742		;; e7aa: 21 42 f7    .B.
	cmp	m		;; e7ad: be          .
	rz			;; e7ae: c8          .
	mov	m,a		;; e7af: 77          w
	lxi	d,Lf762		;; e7b0: 11 62 f7    .b.
	lxi	h,fdp8sd		;; e7b3: 21 66 ec    .f.
	mvi	b,6		;; e7b6: 06 06       ..
	ora	a		;; e7b8: b7          .
	jz	Le7c6		;; e7b9: ca c6 e7    ...
	lxi	h,fdp8dd		;; e7bc: 21 56 ec    .V.
	rar			;; e7bf: 1f          .
	jc	Le7c6		;; e7c0: da c6 e7    ...
	lxi	h,fdp8xd		;; e7c3: 21 5e ec    .^.
Le7c6:	mov	a,m		;; e7c6: 7e          ~
	stax	d		;; e7c7: 12          .
	inx	h		;; e7c8: 23          #
	inx	d		;; e7c9: 13          .
	dcr	b		;; e7ca: 05          .
	jnz	Le7c6		;; e7cb: c2 c6 e7    ...
	shld	Lf73e		;; e7ce: 22 3e f7    ">.
	ret			;; e7d1: c9          .

Le7d2:	xra	a		;; e7d2: af          .
	sta	Lf740		;; e7d3: 32 40 f7    2@.
	call	Lec01		;; e7d6: cd 01 ec    ...
	lxi	b,00002h	;; e7d9: 01 02 00    ...
	call	settrk		;; e7dc: cd 46 e8    .F.
	call	Lec0f		;; e7df: cd 0f ec    ...
	xra	a		;; e7e2: af          .
	call	Le7aa		;; e7e3: cd aa e7    ...
	call	Le82d		;; e7e6: cd 2d e8    .-.
	jz	Le809		;; e7e9: ca 09 e8    ...
	mvi	a,002h		;; e7ec: 3e 02       >.
	call	Le7aa		;; e7ee: cd aa e7    ...
	call	Le82d		;; e7f1: cd 2d e8    .-.
	jz	Le809		;; e7f4: ca 09 e8    ...
	mvi	a,001h		;; e7f7: 3e 01       >.
	call	Le7aa		;; e7f9: cd aa e7    ...
	call	Le82d		;; e7fc: cd 2d e8    .-.
	jz	Le809		;; e7ff: ca 09 e8    ...
	lxi	h,00000h	;; e802: 21 00 00    ...
	shld	Lf73b		;; e805: 22 3b f7    ";.
	ret			;; e808: c9          .

Le809:	xra	a		;; e809: af          .
	sta	Lf740		;; e80a: 32 40 f7    2@.
	call	Lec01		;; e80d: cd 01 ec    ...
	lhld	Lf73b		;; e810: 2a 3b f7    *;.
	lxi	d,0000ah	;; e813: 11 0a 00    ...
	dad	d		;; e816: 19          .
	xchg			;; e817: eb          .
	lhld	Lf73e		;; e818: 2a 3e f7    *>.
	mov	a,m		;; e81b: 7e          ~
	stax	d		;; e81c: 12          .
	inx	h		;; e81d: 23          #
	inx	d		;; e81e: 13          .
	mov	a,m		;; e81f: 7e          ~
	stax	d		;; e820: 12          .
	lxi	h,00005h	;; e821: 21 05 00    ...
	dad	d		;; e824: 19          .
	lda	Lf742		;; e825: 3a 42 f7    :B.
	mov	m,a		;; e828: 77          w
	sta	Lf73d		;; e829: 32 3d f7    2=.
	ret			;; e82c: c9          .

Le82d:	lda	Lf767		;; e82d: 3a 67 f7    :g.
	ani	040h		;; e830: e6 40       .@
	ori	00ah		;; e832: f6 0a       ..
	mov	b,a		;; e834: 47          G
	mvi	c,001h		;; e835: 0e 01       ..
	call	Lec1c		;; e837: cd 1c ec    ...
	rnz			;; e83a: c0          .
	lxi	h,Lf759		;; e83b: 21 59 f7    .Y.
	lda	Lf742		;; e83e: 3a 42 f7    :B.
	cmp	m		;; e841: be          .
	ret			;; e842: c9          .

home:	lxi	b,0		;; e843: 01 00 00    ...
settrk:	mov	h,b		;; e846: 60          `
	mov	l,c		;; e847: 69          i
	shld	Lf740		;; e848: 22 40 f7    "@.
	ret			;; e84b: c9          .

setsec:	mov	a,c		;; e84c: 79          y
	sta	Lf743		;; e84d: 32 43 f7    2C.
	ret			;; e850: c9          .

sectrn:	mov	a,c		;; e851: 79          y
	sta	Lf744		;; e852: 32 44 f7    2D.
	lda	Lf73d		;; e855: 3a 3d f7    :=.
	ora	a		;; e858: b7          .
	jnz	Le860		;; e859: c2 60 e8    .`.
	xchg			;; e85c: eb          .
	dad	b		;; e85d: 09          .
	mov	l,m		;; e85e: 6e          n
	ret			;; e85f: c9          .

Le860:	rar			;; e860: 1f          .
	jc	Le879		;; e861: da 79 e8    .y.
	lxi	h,Lecf9		;; e864: 21 f9 ec    ...
	mov	a,c		;; e867: 79          y
	ora	a		;; e868: b7          .
	push	psw		;; e869: f5          .
	rar			;; e86a: 1f          .
	ora	a		;; e86b: b7          .
	rar			;; e86c: 1f          .
	mov	c,a		;; e86d: 4f          O
	dad	b		;; e86e: 09          .
	mov	a,m		;; e86f: 7e          ~
	rlc			;; e870: 07          .
	rlc			;; e871: 07          .
	mov	c,a		;; e872: 4f          O
	pop	psw		;; e873: f1          .
	ani	003h		;; e874: e6 03       ..
	ora	c		;; e876: b1          .
	mov	l,a		;; e877: 6f          o
	ret			;; e878: c9          .

Le879:	mvi	e,01ah		;; e879: 1e 1a       ..
	mov	a,c		;; e87b: 79          y
	ora	a		;; e87c: b7          .
	rar			;; e87d: 1f          .
	push	psw		;; e87e: f5          .
	mov	c,a		;; e87f: 4f          O
	xra	a		;; e880: af          .
Le881:	dcr	c		;; e881: 0d          .
	jm	Le890		;; e882: fa 90 e8    ...
	adi	009h		;; e885: c6 09       ..
	cmp	e		;; e887: bb          .
	jc	Le881		;; e888: da 81 e8    ...
	sub	e		;; e88b: 93          .
	jmp	Le881		;; e88c: c3 81 e8    ...

	nop			;; e88f: 00          .
Le890:	mov	c,a		;; e890: 4f          O
	pop	psw		;; e891: f1          .
	mov	a,c		;; e892: 79          y
	ral			;; e893: 17          .
	mov	l,a		;; e894: 6f          o
	ret			;; e895: c9          .

setdma:	mov	h,b		;; e896: 60          `
	mov	l,c		;; e897: 69          i
	shld	Lf745		;; e898: 22 45 f7    "E.
	ret			;; e89b: c9          .

write:	mvi	a,001h		;; e89c: 3e 01       >.
	jmp	Le8a4		;; e89e: c3 a4 e8    ...

read:	xra	a		;; e8a1: af          .
	mvi	c,000h		;; e8a2: 0e 00       ..
Le8a4:	sta	Lf747		;; e8a4: 32 47 f7    2G.
	mov	a,c		;; e8a7: 79          y
	sta	Lf748		;; e8a8: 32 48 f7    2H.
	lda	Lf73d		;; e8ab: 3a 3d f7    :=.
	ora	a		;; e8ae: b7          .
	jnz	Le8d1		;; e8af: c2 d1 e8    ...
	call	Lea05		;; e8b2: cd 05 ea    ...
	call	Le77e		;; e8b5: cd 7e e7    .~.
	call	Lec0f		;; e8b8: cd 0f ec    ...
	lxi	h,0007fh	;; e8bb: 21 7f 00    ...
	shld	Lf749		;; e8be: 22 49 f7    "I.
	lda	Lf743		;; e8c1: 3a 43 f7    :C.
	sta	Lf761		;; e8c4: 32 61 f7    2a.
	lda	Lf747		;; e8c7: 3a 47 f7    :G.
	ora	a		;; e8ca: b7          .
	jz	Lea36		;; e8cb: ca 36 ea    .6.
	jmp	Lea2b		;; e8ce: c3 2b ea    .+.

Le8d1:	lxi	h,000ffh	;; e8d1: 21 ff 00    ...
	rar			;; e8d4: 1f          .
	jc	Le8db		;; e8d5: da db e8    ...
	lxi	h,001ffh	;; e8d8: 21 ff 01    ...
Le8db:	shld	Lf749		;; e8db: 22 49 f7    "I.
	lda	Lf747		;; e8de: 3a 47 f7    :G.
	ora	a		;; e8e1: b7          .
	jz	Le961		;; e8e2: ca 61 e9    .a.
	lda	Lf748		;; e8e5: 3a 48 f7    :H.
	cpi	002h		;; e8e8: fe 02       ..
	jnz	Le90a		;; e8ea: c2 0a e9    ...
	call	Le955		;; e8ed: cd 55 e9    .U.
	inx	h		;; e8f0: 23          #
	inx	h		;; e8f1: 23          #
	inx	h		;; e8f2: 23          #
	mov	a,m		;; e8f3: 7e          ~
	inr	a		;; e8f4: 3c          <
	sta	Lf74b		;; e8f5: 32 4b f7    2K.
	lda	Lf73a		;; e8f8: 3a 3a f7    ::.
	sta	Lf74c		;; e8fb: 32 4c f7    2L.
	lhld	Lf740		;; e8fe: 2a 40 f7    *@.
	shld	Lf74d		;; e901: 22 4d f7    "M.
	lda	Lf744		;; e904: 3a 44 f7    :D.
	sta	Lf74f		;; e907: 32 4f f7    2O.
Le90a:	lda	Lf74b		;; e90a: 3a 4b f7    :K.
	ora	a		;; e90d: b7          .
	jz	Le961		;; e90e: ca 61 e9    .a.
	dcr	a		;; e911: 3d          =
	sta	Lf74b		;; e912: 32 4b f7    2K.
	lda	Lf73a		;; e915: 3a 3a f7    ::.
	lxi	h,Lf74c		;; e918: 21 4c f7    .L.
	cmp	m		;; e91b: be          .
	jnz	Le961		;; e91c: c2 61 e9    .a.
	lhld	Lf740		;; e91f: 2a 40 f7    *@.
	xchg			;; e922: eb          .
	lhld	Lf74d		;; e923: 2a 4d f7    *M.
	mov	a,d		;; e926: 7a          z
	cmp	h		;; e927: bc          .
	jnz	Le961		;; e928: c2 61 e9    .a.
	mov	a,e		;; e92b: 7b          {
	cmp	l		;; e92c: bd          .
	jnz	Le961		;; e92d: c2 61 e9    .a.
	lda	Lf744		;; e930: 3a 44 f7    :D.
	lxi	h,Lf74f		;; e933: 21 4f f7    .O.
	cmp	m		;; e936: be          .
	jnz	Le961		;; e937: c2 61 e9    .a.
	inr	m		;; e93a: 34          4
	mov	a,m		;; e93b: 7e          ~
	call	Le955		;; e93c: cd 55 e9    .U.
	cmp	m		;; e93f: be          .
	jc	Le94e		;; e940: da 4e e9    .N.
	xra	a		;; e943: af          .
	sta	Lf74f		;; e944: 32 4f f7    2O.
	lhld	Lf74d		;; e947: 2a 4d f7    *M.
	inx	h		;; e94a: 23          #
	shld	Lf74d		;; e94b: 22 4d f7    "M.
Le94e:	xra	a		;; e94e: af          .
	sta	Lf750		;; e94f: 32 50 f7    2P.
	jmp	Le969		;; e952: c3 69 e9    .i.

Le955:	lhld	Lf73b		;; e955: 2a 3b f7    *;.
	lxi	d,0000ah	;; e958: 11 0a 00    ...
	dad	d		;; e95b: 19          .
	mov	e,m		;; e95c: 5e          ^
	inx	h		;; e95d: 23          #
	mov	d,m		;; e95e: 56          V
	xchg			;; e95f: eb          .
	ret			;; e960: c9          .

Le961:	xra	a		;; e961: af          .
	sta	Lf74b		;; e962: 32 4b f7    2K.
	inr	a		;; e965: 3c          <
	sta	Lf750		;; e966: 32 50 f7    2P.
Le969:	lda	Lf73d		;; e969: 3a 3d f7    :=.
	rar			;; e96c: 1f          .
	lda	Lf743		;; e96d: 3a 43 f7    :C.
	jc	Le975		;; e970: da 75 e9    .u.
	ora	a		;; e973: b7          .
	rar			;; e974: 1f          .
Le975:	ora	a		;; e975: b7          .
	rar			;; e976: 1f          .
	mvi	b,000h		;; e977: 06 00       ..
	inr	a		;; e979: 3c          <
	mov	c,a		;; e97a: 4f          O
	lda	Lf73a		;; e97b: 3a 3a f7    ::.
	mov	l,a		;; e97e: 6f          o
	lda	Lf75e		;; e97f: 3a 5e f7    :^.
	cmp	l		;; e982: bd          .
	jnz	Le997		;; e983: c2 97 e9    ...
	lxi	h,Lf740		;; e986: 21 40 f7    .@.
	lda	Lf75f		;; e989: 3a 5f f7    :_.
	cmp	m		;; e98c: be          .
	jnz	Le997		;; e98d: c2 97 e9    ...
	lda	Lf761		;; e990: 3a 61 f7    :a.
	cmp	c		;; e993: b9          .
	jz	Le9cc		;; e994: ca cc e9    ...
Le997:	push	b		;; e997: c5          .
	call	Lea05		;; e998: cd 05 ea    ...
	call	Le77e		;; e99b: cd 7e e7    .~.
	call	Lec0f		;; e99e: cd 0f ec    ...
	pop	b		;; e9a1: c1          .
	lxi	h,Lf761		;; e9a2: 21 61 f7    .a.
	mov	m,c		;; e9a5: 71          q
	dcx	h		;; e9a6: 2b          +
	mov	m,b		;; e9a7: 70          p
	dcx	h		;; e9a8: 2b          +
	dcx	h		;; e9a9: 2b          +
	mov	a,b		;; e9aa: 78          x
	rlc			;; e9ab: 07          .
	rlc			;; e9ac: 07          .
	mov	b,a		;; e9ad: 47          G
	mvi	a,003h		;; e9ae: 3e 03       >.
	ana	m		;; e9b0: a6          .
	ora	b		;; e9b1: b0          .
	mov	m,a		;; e9b2: 77          w
	lda	Lf750		;; e9b3: 3a 50 f7    :P.
	ora	a		;; e9b6: b7          .
	jz	Le9cc		;; e9b7: ca cc e9    ...
	lhld	Lf745		;; e9ba: 2a 45 f7    *E.
	push	h		;; e9bd: e5          .
	lxi	h,Lf2b7		;; e9be: 21 b7 f2    ...
	shld	Lf745		;; e9c1: 22 45 f7    "E.
	call	Lea36		;; e9c4: cd 36 ea    .6.
	pop	h		;; e9c7: e1          .
	shld	Lf745		;; e9c8: 22 45 f7    "E.
	rnz			;; e9cb: c0          .
Le9cc:	lda	Lf73d		;; e9cc: 3a 3d f7    :=.
	rar			;; e9cf: 1f          .
	lda	Lf743		;; e9d0: 3a 43 f7    :C.
	jc	Lea1f		;; e9d3: da 1f ea    ...
	ani	003h		;; e9d6: e6 03       ..
	rrc			;; e9d8: 0f          .
	rrc			;; e9d9: 0f          .
	mov	l,a		;; e9da: 6f          o
	mvi	h,000h		;; e9db: 26 00       &.
	dad	h		;; e9dd: 29          )
	lxi	d,Lf2b7		;; e9de: 11 b7 f2    ...
Le9e1:	dad	d		;; e9e1: 19          .
	xchg			;; e9e2: eb          .
	lhld	Lf745		;; e9e3: 2a 45 f7    *E.
	mvi	c,080h		;; e9e6: 0e 80       ..
	lda	Lf747		;; e9e8: 3a 47 f7    :G.
	ora	a		;; e9eb: b7          .
	jz	Le9f5		;; e9ec: ca f5 e9    ...
	mvi	a,001h		;; e9ef: 3e 01       >.
	sta	Lf739		;; e9f1: 32 39 f7    29.
	xchg			;; e9f4: eb          .
Le9f5:	ldax	d		;; e9f5: 1a          .
	mov	m,a		;; e9f6: 77          w
	inx	h		;; e9f7: 23          #
	inx	d		;; e9f8: 13          .
	dcr	c		;; e9f9: 0d          .
	jnz	Le9f5		;; e9fa: c2 f5 e9    ...
	lda	Lf748		;; e9fd: 3a 48 f7    :H.
	cpi	001h		;; ea00: fe 01       ..
	mvi	a,000h		;; ea02: 3e 00       >.
	rnz			;; ea04: c0          .
Lea05:	lxi	h,Lf739		;; ea05: 21 39 f7    .9.
	mov	a,m		;; ea08: 7e          ~
	mvi	m,000h		;; ea09: 36 00       6.
	ora	a		;; ea0b: b7          .
	rz			;; ea0c: c8          .
	lhld	Lf745		;; ea0d: 2a 45 f7    *E.
	push	h		;; ea10: e5          .
	lxi	h,Lf2b7		;; ea11: 21 b7 f2    ...
	shld	Lf745		;; ea14: 22 45 f7    "E.
	call	Lea2b		;; ea17: cd 2b ea    .+.
	pop	h		;; ea1a: e1          .
	shld	Lf745		;; ea1b: 22 45 f7    "E.
	ret			;; ea1e: c9          .

Lea1f:	ani	001h		;; ea1f: e6 01       ..
	rrc			;; ea21: 0f          .
	mov	e,a		;; ea22: 5f          _
	mvi	d,000h		;; ea23: 16 00       ..
	lxi	h,Lf2b7		;; ea25: 21 b7 f2    ...
	jmp	Le9e1		;; ea28: c3 e1 e9    ...

Lea2b:	lda	Lf766		;; ea2b: 3a 66 f7    :f.
	mov	b,a		;; ea2e: 47          G
	mvi	c,080h		;; ea2f: 0e 80       ..
	mvi	a,001h		;; ea31: 3e 01       >.
	jmp	Lea3d		;; ea33: c3 3d ea    .=.

Lea36:	lda	Lf767		;; ea36: 3a 67 f7    :g.
	mov	b,a		;; ea39: 47          G
	mvi	c,040h		;; ea3a: 0e 40       .@
	xra	a		;; ea3c: af          .
Lea3d:	sta	Lf738		;; ea3d: 32 38 f7    28.
Lea40:	xra	a		;; ea40: af          .
	sta	Lf751		;; ea41: 32 51 f7    2Q.
	mvi	a,010h		;; ea44: 3e 10       >.
Lea46:	sta	Lf737		;; ea46: 32 37 f7    27.
Lea49:	di			;; ea49: f3          .
	lhld	Lf749		;; ea4a: 2a 49 f7    *I.
	mov	a,l		;; ea4d: 7d          }
	out	dma1tc		;; ea4e: d3 33       .3
	mov	a,c		;; ea50: 79          y
	ora	h		;; ea51: b4          .
	out	dma1tc		;; ea52: d3 33       .3
	lhld	Lf745		;; ea54: 2a 45 f7    *E.
	mov	a,l		;; ea57: 7d          }
	out	dma1ad		;; ea58: d3 32       .2
	mov	a,h		;; ea5a: 7c          |
	out	dma1ad		;; ea5b: d3 32       .2
	mvi	a,0e6h		;; ea5d: 3e e6       >.
	out	dma$mo		;; ea5f: d3 38       .8
	ei			;; ea61: fb          .
	push	b		;; ea62: c5          .
	mvi	c,008h		;; ea63: 0e 08       ..
	call	Lec1c		;; ea65: cd 1c ec    ...
	pop	b		;; ea68: c1          .
	rz			;; ea69: c8          .
	push	b		;; ea6a: c5          .
	lda	Lf753		;; ea6b: 3a 53 f7    :S.
	ani	018h		;; ea6e: e6 18       ..
	jz	Lea7a		;; ea70: ca 7a ea    .z.
	call	Leb73		;; ea73: cd 73 eb    .s.
	pop	b		;; ea76: c1          .
	jmp	Lea49		;; ea77: c3 49 ea    .I.

Lea7a:	lda	Lf755		;; ea7a: 3a 55 f7    :U.
	ani	010h		;; ea7d: e6 10       ..
	jz	Lea93		;; ea7f: ca 93 ea    ...
	lda	Lf751		;; ea82: 3a 51 f7    :Q.
	ora	a		;; ea85: b7          .
	jnz	Lea93		;; ea86: c2 93 ea    ...
	cma			;; ea89: 2f          /
	sta	Lf751		;; ea8a: 32 51 f7    2Q.
	call	Lec01		;; ea8d: cd 01 ec    ...
	call	Lec0f		;; ea90: cd 0f ec    ...
Lea93:	pop	b		;; ea93: c1          .
	lda	Lf737		;; ea94: 3a 37 f7    :7.
	dcr	a		;; ea97: 3d          =
	jp	Lea46		;; ea98: f2 46 ea    .F.
	call	Lebd5		;; ea9b: cd d5 eb    ...
	lxi	h,Lf754		;; ea9e: 21 54 f7    .T.
	mov	a,m		;; eaa1: 7e          ~
	ani	080h		;; eaa2: e6 80       ..
	jz	Leab7		;; eaa4: ca b7 ea    ...
	call	Lebc1		;; eaa7: cd c1 eb    ...
	db	'end of track$'
Leab7:	mov	a,m		;; eab7: 7e          ~
	ani	020h		;; eab8: e6 20       . 
	jz	Leade		;; eaba: ca de ea    ...
	inx	h		;; eabd: 23          #
	mov	a,m		;; eabe: 7e          ~
	dcx	h		;; eabf: 2b          +
	ani	020h		;; eac0: e6 20       . 
	jz	Lead4		;; eac2: ca d4 ea    ...
	call	Lebc1		;; eac5: cd c1 eb    ...
	db	'data CRC$'
	jmp	Leade		;; ead1: c3 de ea    ...

Lead4:	call	Lebc1		;; ead4: cd c1 eb    ...
	db	'ID CRC$'
Leade:	mov	a,m		;; eade: 7e          ~
	ani	004h		;; eadf: e6 04       ..
	jz	Leaf8		;; eae1: ca f8 ea    ...
	call	Lebc1		;; eae4: cd c1 eb    ...
	db	'sector not found$'
Leaf8:	mov	a,m		;; eaf8: 7e          ~
	ani	002h		;; eaf9: e6 02       ..
	cnz	Lebf5		;; eafb: c4 f5 eb    ...
	mov	a,m		;; eafe: 7e          ~
	ani	001h		;; eaff: e6 01       ..
	jz	Leb2d		;; eb01: ca 2d eb    .-.
	inx	h		;; eb04: 23          #
	mov	a,m		;; eb05: 7e          ~
	ani	001h		;; eb06: e6 01       ..
	jz	Leb16		;; eb08: ca 16 eb    ...
	call	Lebc1		;; eb0b: cd c1 eb    ...
	db	'data$'
	jmp	Leb1c		;; eb13: c3 1c eb    ...

Leb16:	call	Lebc1		;; eb16: cd c1 eb    ...
	db	'ID$'
Leb1c:	call	Lebc1		;; eb1c: cd c1 eb    ...
	db	' address mark$'
Leb2d:	call	Lebc1		;; eb2d: cd c1 eb    ...
	db	' ERROR',0dh,0ah,'Continue,Ignore,Retry ? $'
	push	b		;; eb51: c5          .
	call	conin		;; eb52: cd 79 ed    .y.
	push	psw		;; eb55: f5          .
	mov	c,a		;; eb56: 4f          O
	call	conout		;; eb57: cd 8e ed    ...
	call	Lebc1		;; eb5a: cd c1 eb    ...
	db	0dh,0ah,'$'
	pop	psw		;; eb60: f1          .
	pop	b		;; eb61: c1          .
	ani	0dfh		;; eb62: e6 df       ..
	cpi	049h		;; eb64: fe 49       .I
	jz	Leb71		;; eb66: ca 71 eb    .q.
	cpi	052h		;; eb69: fe 52       .R
	jz	Lea40		;; eb6b: ca 40 ea    .@.
lstst:	xra	a		;; eb6e: af          .
	dcr	a		;; eb6f: 3d          =
	ret			;; eb70: c9          .

Leb71:	xra	a		;; eb71: af          .
	ret			;; eb72: c9          .

Leb73:	lda	Lf75e		;; eb73: 3a 5e f7    :^.
	push	b		;; eb76: c5          .
	mov	c,a		;; eb77: 4f          O
	call	Lebb2		;; eb78: cd b2 eb    ...
	ani	020h		;; eb7b: e6 20       . 
	pop	b		;; eb7d: c1          .
	rnz			;; eb7e: c0          .
	lda	Lf75e		;; eb7f: 3a 5e f7    :^.
	adi	041h		;; eb82: c6 41       .A
	sta	Leb8c		;; eb84: 32 8c eb    2..
	call	Lebc1		;; eb87: cd c1 eb    ...
	db	0dh,0ah
Leb8c:	db	'A$'
	call	Leb9b		;; eb8e: cd 9b eb    ...
	jnz	Leb73		;; eb91: c2 73 eb    .s.
	xra	a		;; eb94: af          .
	sta	00004h		;; eb95: 32 04 00    2..
	jmp	00000h		;; eb98: c3 00 00    ...

Leb9b:	call	Lebc1		;; eb9b: cd c1 eb    ...
	db	': not ready',16h,0dh,'$'
	call	conin		;; ebac: cd 79 ed    .y.
	cpi	003h		;; ebaf: fe 03       ..
	ret			;; ebb1: c9          .

Lebb2:	di			;; ebb2: f3          .
	mvi	b,004h		;; ebb3: 06 04       ..
	call	Lec3c		;; ebb5: cd 3c ec    .<.
	mov	b,c		;; ebb8: 41          A
	call	Lec43		;; ebb9: cd 43 ec    .C.
	call	Lec4d		;; ebbc: cd 4d ec    .M.
	ei			;; ebbf: fb          .
	ret			;; ebc0: c9          .

Lebc1:	xthl			;; ebc1: e3          .
	mov	a,m		;; ebc2: 7e          ~
	inx	h		;; ebc3: 23          #
	cpi	024h		;; ebc4: fe 24       .$
	xthl			;; ebc6: e3          .
	rz			;; ebc7: c8          .
	push	h		;; ebc8: e5          .
	push	d		;; ebc9: d5          .
	push	b		;; ebca: c5          .
	mov	c,a		;; ebcb: 4f          O
	call	conout		;; ebcc: cd 8e ed    ...
	pop	b		;; ebcf: c1          .
	pop	d		;; ebd0: d1          .
	pop	h		;; ebd1: e1          .
	jmp	Lebc1		;; ebd2: c3 c1 eb    ...

Lebd5:	lda	Lf738		;; ebd5: 3a 38 f7    :8.
	ora	a		;; ebd8: b7          .
	jz	Lebe9		;; ebd9: ca e9 eb    ...
	call	Lebc1		;; ebdc: cd c1 eb    ...
	db	0dh,0ah,'WRITE $'
	ret			;; ebe8: c9          .

Lebe9:	call	Lebc1		;; ebe9: cd c1 eb    ...
	db	0dh,0ah,'READ $'
	ret			;; ebf4: c9          .

Lebf5:	call	Lebc1		;; ebf5: cd c1 eb    ...
	db	'protect$'
	ret			;; ec00: c9          .

Lec01:	xra	a		;; ec01: af          .
	sta	Lf75f		;; ec02: 32 5f f7    2_.
	call	Leb73		;; ec05: cd 73 eb    .s.
	mvi	b,007h		;; ec08: 06 07       ..
	mvi	c,001h		;; ec0a: 0e 01       ..
	jmp	Lec1c		;; ec0c: c3 1c ec    ...

Lec0f:	lda	Lf740		;; ec0f: 3a 40 f7    :@.
	lxi	h,Lf75f		;; ec12: 21 5f f7    ._.
	cmp	m		;; ec15: be          .
	rz			;; ec16: c8          .
	mov	m,a		;; ec17: 77          w
	mvi	b,00fh		;; ec18: 06 0f       ..
	mvi	c,002h		;; ec1a: 0e 02       ..
Lec1c:	lxi	h,Lf75e		;; ec1c: 21 5e f7    .^.
	di			;; ec1f: f3          .
	call	Lec3c		;; ec20: cd 3c ec    .<.
Lec23:	mov	b,m		;; ec23: 46          F
	call	Lec43		;; ec24: cd 43 ec    .C.
	inx	h		;; ec27: 23          #
	dcr	c		;; ec28: 0d          .
	jnz	Lec23		;; ec29: c2 23 ec    .#.
	ei			;; ec2c: fb          .
	lxi	h,Lf752		;; ec2d: 21 52 f7    .R.
Lec30:	mov	a,m		;; ec30: 7e          ~
	ora	a		;; ec31: b7          .
	jz	Lec30		;; ec32: ca 30 ec    .0.
	mvi	m,000h		;; ec35: 36 00       6.
	inx	h		;; ec37: 23          #
	mov	a,m		;; ec38: 7e          ~
	ani	0c0h		;; ec39: e6 c0       ..
	ret			;; ec3b: c9          .

Lec3c:	in	fpy$sts		;; ec3c: db 40       .@
	ani	01fh		;; ec3e: e6 1f       ..
	jnz	Lec3c		;; ec40: c2 3c ec    .<.
Lec43:	in	fpy$sts		;; ec43: db 40       .@
	ral			;; ec45: 17          .
	jnc	Lec43		;; ec46: d2 43 ec    .C.
	mov	a,b		;; ec49: 78          x
	out	fpy$dat		;; ec4a: d3 41       .A
	ret			;; ec4c: c9          .

Lec4d:	in	fpy$sts		;; ec4d: db 40       .@
	ral			;; ec4f: 17          .
	jnc	Lec4d		;; ec50: d2 4d ec    .M.
	in	fpy$dat		;; ec53: db 41       .A
	ret			;; ec55: c9          .

fdp8dd:	db	1	; 256B/sec
	db	26	; EOT (SPT)
	db	14	; GPL
	db	0ffh	; DTL ignored
	db	45h	; MFM, WRITE
	db	46h	; MFM, READ
	dw	dpb8dd

fdp8xd:	db	2	; 512B/sec
	db	16	; EOT (SPT)
	db	14	; GPL
	db	0ffh	; DTL ignored
	db	45h	; MFM, WRITE
	db	46h	; MFM, READ
	dw	dpb8xd

fdp8sd:	db	0	; see DTL
	db	26	; EOT (SPT)
	db	7	; GPL
	db	128	; DTL
	db	5	; (FM) WRITE
	db	6	; (FM) READ
	dw	dpb8sd

; DPHs for 4 drives
Lec6e:	dw	Lecdf,00000h,00000h,00000h,Lf4b7,00000h,Lf577,Lf537
	db	0ffh
	dw	Lecdf,00000h,00000h,00000h,Lf4b7,00000h,Lf5f7,Lf5b7
	db	0ffh
	dw	Lecdf,00000h,00000h,00000h,Lf4b7,00000h,Lf677,Lf637
	db	0ffh
	dw	Lecdf,00000h,00000h,00000h,Lf4b7,00000h,Lf6f7,Lf6b7
	db	0ffh

; 8" 26x256B sectors
dpb8dd:	dw	52
	db	4,0fh,1
	dw	242,127
	db	0c0h,0
	dw	32,2

; 8" 16x512B sectors
dpb8xd:	dw	64
	db	4,0fh,0
	dw	299,127
	db	0c0h,0
	dw	64,2

; standard 8" SD SS
dpb8sd:	dw	26
	db	3,07h,0
	dw	242,63
	db	0c0h,0
	dw	16,2

	; 26 spt, numbered 1-26
Lecdf:	db	1,7,13,19,25,5,11,17,23,3,9,15,21,2,8,14,20,26,6
	db	12,18,24,4,10,16,22

	; 16 spt, numbered 0-15
Lecf9:	db	0,7,14,5,12,3,10,1,8,15,6,13,4,11,2,9

Led09:	push	psw		;; ed09: f5          .
	push	h		;; ed0a: e5          .
	push	b		;; ed0b: c5          .
	lxi	h,Lf752		;; ed0c: 21 52 f7    .R.
	in	fpy$sts		;; ed0f: db 40       .@
	ani	010h		;; ed11: e6 10       ..
	jnz	Led30		;; ed13: c2 30 ed    .0.
	mvi	b,008h		;; ed16: 06 08       ..
	call	Lec43		;; ed18: cd 43 ec    .C.
	pop	b		;; ed1b: c1          .
	call	Lec4d		;; ed1c: cd 4d ec    .M.
	inx	h		;; ed1f: 23          #
	mov	m,a		;; ed20: 77          w
	call	Lec4d		;; ed21: cd 4d ec    .M.
	mov	a,m		;; ed24: 7e          ~
	ani	020h		;; ed25: e6 20       . 
	jz	Ledf0		;; ed27: ca f0 ed    ...
	dcx	h		;; ed2a: 2b          +
	mvi	m,001h		;; ed2b: 36 01       6.
	jmp	Ledf0		;; ed2d: c3 f0 ed    ...

Led30:	mvi	m,001h		;; ed30: 36 01       6.
	mvi	b,007h		;; ed32: 06 07       ..
Led34:	inx	h		;; ed34: 23          #
	call	Lec4d		;; ed35: cd 4d ec    .M.
	mov	m,a		;; ed38: 77          w
	dcr	b		;; ed39: 05          .
	jnz	Led34		;; ed3a: c2 34 ed    .4.
	pop	b		;; ed3d: c1          .
	jmp	Ledf0		;; ed3e: c3 f0 ed    ...

Led41:	dw	Lef4b
	dw	Ledd9
	dw	rdrin
	dw	Lf02f
Led49:	dw	Lef81
	dw	Lf07d
	dw	lstout
	dw	Lf065
Led51:	dw	Lef4b
	dw	Ledd9
	dw	Lef4b
	dw	Lf02f
Led59:	dw	Lef81
	dw	Lf07d
	dw	Lef81
	dw	Lf065
Led61:	dw	Lef81
	dw	Lf07d
	dw	Ledfe
	dw	Lf065
Led69:	dw	Lee57
	dw	Ledf5
Led6d:	dw	Lee57
	dw	Lee51
Led71:	dw	Lee57
	dw	Ledf5
	dw	Lee57
	dw	Lee51

conin:	lxi	h,Led41		;; ed79: 21 41 ed    .A.
Led7c:	lda	00003h		;; ed7c: 3a 03 00    :..
Led7f:	rlc			;; ed7f: 07          .
Led80:	ani	006h		;; ed80: e6 06       ..
	call	Led87		;; ed82: cd 87 ed    ...
	push	d		;; ed85: d5          .
	ret			;; ed86: c9          .

Led87:	call	Lf0ff		;; ed87: cd ff f0    ...
	mov	e,m		;; ed8a: 5e          ^
	inx	h		;; ed8b: 23          #
	mov	d,m		;; ed8c: 56          V
	ret			;; ed8d: c9          .

conout:	lxi	h,Led49		;; ed8e: 21 49 ed    .I.
	jmp	Led7c		;; ed91: c3 7c ed    .|.

const:	lda	00003h		;; ed94: 3a 03 00    :..
	mov	c,a		;; ed97: 4f          O
	ani	003h		;; ed98: e6 03       ..
	cpi	002h		;; ed9a: fe 02       ..
	jnz	Ledad		;; ed9c: c2 ad ed    ...
	mov	a,c		;; ed9f: 79          y
	rrc			;; eda0: 0f          .
	ani	006h		;; eda1: e6 06       ..
	lxi	h,Led71		;; eda3: 21 71 ed    .q.
	call	Led87		;; eda6: cd 87 ed    ...
	xchg			;; eda9: eb          .
	shld	Led6d		;; edaa: 22 6d ed    "m.
Ledad:	lxi	h,Led69		;; edad: 21 69 ed    .i.
	jmp	Led7c		;; edb0: c3 7c ed    .|.

rdrin:	lxi	h,Led51		;; edb3: 21 51 ed    .Q.
Ledb6:	lda	00003h		;; edb6: 3a 03 00    :..
	jmp	Ledca		;; edb9: c3 ca ed    ...

Ledbc:	lxi	h,Led71		;; edbc: 21 71 ed    .q.
	jmp	Ledb6		;; edbf: c3 b6 ed    ...

punout:	lxi	h,Led59		;; edc2: 21 59 ed    .Y.
	lda	00003h		;; edc5: 3a 03 00    :..
	rrc			;; edc8: 0f          .
	rrc			;; edc9: 0f          .
Ledca:	rrc			;; edca: 0f          .
	jmp	Led80		;; edcb: c3 80 ed    ...

lstout:	lxi	h,Led61		;; edce: 21 61 ed    .a.
	lda	00003h		;; edd1: 3a 03 00    :..
	rlc			;; edd4: 07          .
	rlc			;; edd5: 07          .
	jmp	Led7f		;; edd6: c3 7f ed    ...

Ledd9:	call	Ledf5		;; edd9: cd f5 ed    ...
	jz	Ledd9		;; eddc: ca d9 ed    ...
	dcr	m		;; eddf: 35          5
	inx	h		;; ede0: 23          #
	mov	a,m		;; ede1: 7e          ~
	ret			;; ede2: c9          .

Lede3:	push	psw		;; ede3: f5          .
	push	h		;; ede4: e5          .
	in	pio$ad		;; ede5: db 50       .P
	ani	07fh		;; ede7: e6 7f       ..
	lxi	h,Lf77b		;; ede9: 21 7b f7    .{.
	mvi	m,001h		;; edec: 36 01       6.
	inx	h		;; edee: 23          #
	mov	m,a		;; edef: 77          w
Ledf0:	pop	h		;; edf0: e1          .
Ledf1:	pop	psw		;; edf1: f1          .
nulint:	ei			;; edf2: fb          .
	reti			;; edf3: ed 4d       .M

Ledf5:	lxi	h,Lf77b		;; edf5: 21 7b f7    .{.
Ledf8:	mov	a,m		;; edf8: 7e          ~
	ora	a		;; edf9: b7          .
	rz			;; edfa: c8          .
	mvi	a,0ffh		;; edfb: 3e ff       >.
	ret			;; edfd: c9          .

Ledfe:	mov	a,c		;; edfe: 79          y
	ral			;; edff: 17          .
	jnc	Lee05		;; ee00: d2 05 ee    ...
	mvi	c,020h		;; ee03: 0e 20       . 
Lee05:	mvi	b,00ah		;; ee05: 06 0a       ..
Lee07:	lxi	d,65535		;; ee07: 11 ff ff    ...
Lee0a:	in	pio$bd		;; ee0a: db 51       .Q
	ani	080h		;; ee0c: e6 80       ..
	jz	Lee2d		;; ee0e: ca 2d ee    .-.
	dcx	d		;; ee11: 1b          .
	mov	a,d		;; ee12: 7a          z
	ora	e		;; ee13: b3          .
	jnz	Lee0a		;; ee14: c2 0a ee    ...
	dcr	b		;; ee17: 05          .
	jnz	Lee07		;; ee18: c2 07 ee    ...
	call	Lebc1		;; ee1b: cd c1 eb    ...
	db	cr,lf,'LPT$'
	call	Leb9b		;; ee24: cd 9b eb    ...
	jnz	Lee05		;; ee27: c2 05 ee    ...
	jmp	00000h		;; ee2a: c3 00 00    ...

Lee2d:	in	PORT		;; ee2d: db 00       ..
	ani	004h		;; ee2f: e6 04       ..
	mov	a,c		;; ee31: 79          y
	jz	Lee36		;; ee32: ca 36 ee    .6.
	cma			;; ee35: 2f          /
Lee36:	ani	07fh		;; ee36: e6 7f       ..
	out	pio$bd		;; ee38: d3 51       .Q
	mvi	a,1101b		;; ee3a: 3e 0d       >.
	out	PORT		;; ee3c: d3 00       ..
	in	PORT		;; ee3e: db 00       ..
	ani	008h		;; ee40: e6 08       ..
	jz	Lee4c		;; ee42: ca 4c ee    .L.
Lee45:	in	pio$bd		;; ee45: db 51       .Q
	ani	080h		;; ee47: e6 80       ..
	jz	Lee45		;; ee49: ca 45 ee    .E.
Lee4c:	mvi	a,0101b		;; ee4c: 3e 05       >.
	out	PORT		;; ee4e: d3 00       ..
	ret			;; ee50: c9          .

Lee51:	lxi	h,Lf772		;; ee51: 21 72 f7    .r.
	jmp	Ledf8		;; ee54: c3 f8 ed    ...

Lee57:	lxi	h,Lf76d		;; ee57: 21 6d f7    .m.
	jmp	Ledf8		;; ee5a: c3 f8 ed    ...

Lee5d:	mov	a,c		;; ee5d: 79          y
	out	sio$ad		;; ee5e: d3 10       ..
Lee60:	mvi	a,001h		;; ee60: 3e 01       >.
	out	sio$ac		;; ee62: d3 12       ..
	in	sio$ac		;; ee64: db 12       ..
	ani	001h		;; ee66: e6 01       ..
	jz	Lee60		;; ee68: ca 60 ee    .`.
	ret			;; ee6b: c9          .

Lee6c:	mov	a,c		;; ee6c: 79          y
	out	sio$bd		;; ee6d: d3 11       ..
Lee6f:	mvi	a,001h		;; ee6f: 3e 01       >.
	out	sio$bc		;; ee71: d3 13       ..
	in	sio$bc		;; ee73: db 13       ..
	ani	001h		;; ee75: e6 01       ..
	jz	Lee6f		;; ee77: ca 6f ee    .o.
	ret			;; ee7a: c9          .

Lee7b:	sta	Lee81+6		;; ee7b: 32 87 ee    2..
	call	Lebc1		;; ee7e: cd c1 eb    ...
Lee81:	db	cr,lf,'SIO/? ERROR',ctlV,'$'
	call	conin		;; ee90: cd 79 ed    .y.
	cpi	ctlC		;; ee93: fe 03       ..
	rnz			;; ee95: c0          .
	jmp	00000h		;; ee96: c3 00 00    ...

Lee99:	mov	a,h		;; ee99: 7c          |
	cpi	0ffh		;; ee9a: fe ff       ..
	rnz			;; ee9c: c0          .
	mov	a,l		;; ee9d: 7d          }
	cpi	053h		;; ee9e: fe 53       .S
	rnz			;; eea0: c0          .
	lxi	h,Lff13		;; eea1: 21 13 ff    ...
	ret			;; eea4: c9          .

Leea5:	mov	a,h		;; eea5: 7c          |
	cpi	0ffh		;; eea6: fe ff       ..
	rnz			;; eea8: c0          .
	mov	a,l		;; eea9: 7d          }
	cpi	0fdh		;; eeaa: fe fd       ..
	rnz			;; eeac: c0          .
	lxi	h,Lff53		;; eead: 21 53 ff    .S.
	ret			;; eeb0: c9          .

Leeb1:	push	psw		;; eeb1: f5          .
	push	h		;; eeb2: e5          .
	push	b		;; eeb3: c5          .
	in	sio$ad		;; eeb4: db 10       ..
	lxi	h,Lf776		;; eeb6: 21 76 f7    .v.
	ana	m		;; eeb9: a6          .
	mov	b,a		;; eeba: 47          G
	lda	Lf775		;; eebb: 3a 75 f7    :u.
	ora	a		;; eebe: b7          .
	mov	a,b		;; eebf: 78          x
	jnz	Leed2		;; eec0: c2 d2 ee    ...
	cpi	011h		;; eec3: fe 11       ..
	jz	Lef10		;; eec5: ca 10 ef    ...
	cpi	013h		;; eec8: fe 13       ..
	jz	Lef08		;; eeca: ca 08 ef    ...
	cpi	000h		;; eecd: fe 00       ..
	jz	Leef9		;; eecf: ca f9 ee    ...
Leed2:	lxi	h,Lf76d		;; eed2: 21 6d f7    .m.
	mov	a,m		;; eed5: 7e          ~
	cpi	02fh		;; eed6: fe 2f       ./
	jc	Leeed		;; eed8: da ed ee    ...
	lxi	h,Lf768		;; eedb: 21 68 f7    .h.
	mov	a,m		;; eede: 7e          ~
	ani	002h		;; eedf: e6 02       ..
	jz	Lef18		;; eee1: ca 18 ef    ...
Leee4:	lxi	h,Lf76d		;; eee4: 21 6d f7    .m.
	mov	a,m		;; eee7: 7e          ~
	cpi	03fh		;; eee8: fe 3f       .?
	jnc	Leefd		;; eeea: d2 fd ee    ...
Leeed:	inr	m		;; eeed: 34          4
	lhld	Lf769		;; eeee: 2a 69 f7    *i.
	mov	m,b		;; eef1: 70          p
	call	Lee99		;; eef2: cd 99 ee    ...
	inx	h		;; eef5: 23          #
	shld	Lf769		;; eef6: 22 69 f7    "i.
Leef9:	pop	b		;; eef9: c1          .
	jmp	Ledf0		;; eefa: c3 f0 ed    ...

Leefd:	lda	Lf768		;; eefd: 3a 68 f7    :h.
	ori	004h		;; ef00: f6 04       ..
Lef02:	sta	Lf768		;; ef02: 32 68 f7    2h.
	jmp	Leef9		;; ef05: c3 f9 ee    ...

Lef08:	lda	Lf768		;; ef08: 3a 68 f7    :h.
	ori	001h		;; ef0b: f6 01       ..
	jmp	Lef02		;; ef0d: c3 02 ef    ...

Lef10:	lda	Lf768		;; ef10: 3a 68 f7    :h.
	ani	0feh		;; ef13: e6 fe       ..
	jmp	Lef02		;; ef15: c3 02 ef    ...

Lef18:	mov	a,m		;; ef18: 7e          ~
	ori	002h		;; ef19: f6 02       ..
	mov	m,a		;; ef1b: 77          w
	mvi	c,013h		;; ef1c: 0e 13       ..
	call	Lee5d		;; ef1e: cd 5d ee    .].
	jmp	Leee4		;; ef21: c3 e4 ee    ...

Lef24:	push	psw		;; ef24: f5          .
	lda	Lf768		;; ef25: 3a 68 f7    :h.
	ori	004h		;; ef28: f6 04       ..
	sta	Lf768		;; ef2a: 32 68 f7    2h.
	mvi	a,030h		;; ef2d: 3e 30       >0
	out	sio$ac		;; ef2f: d3 12       ..
	in	sio$ad		;; ef31: db 10       ..
	jmp	Ledf1		;; ef33: c3 f1 ed    ...

Lef36:	push	psw		;; ef36: f5          .
	mvi	a,010h		;; ef37: 3e 10       >.
	out	sio$ac		;; ef39: d3 12       ..
	jmp	Ledf1		;; ef3b: c3 f1 ed    ...

Lef3e:	mov	a,m		;; ef3e: 7e          ~
	ani	0fbh		;; ef3f: e6 fb       ..
	mov	m,a		;; ef41: 77          w
	mvi	a,041h		;; ef42: 3e 41       >A
	call	Lee7b		;; ef44: cd 7b ee    .{.
Lef47:	ei			;; ef47: fb          .
	call	Lef71		;; ef48: cd 71 ef    .q.
Lef4b:	lxi	h,Lf768		;; ef4b: 21 68 f7    .h.
	mov	a,m		;; ef4e: 7e          ~
	ani	004h		;; ef4f: e6 04       ..
	jnz	Lef3e		;; ef51: c2 3e ef    .>.
	di			;; ef54: f3          .
	lxi	h,Lf76d		;; ef55: 21 6d f7    .m.
	mov	a,m		;; ef58: 7e          ~
	ora	a		;; ef59: b7          .
	jz	Lef47		;; ef5a: ca 47 ef    .G.
	dcr	m		;; ef5d: 35          5
	mov	a,m		;; ef5e: 7e          ~
	ora	a		;; ef5f: b7          .
	cz	Lef71		;; ef60: cc 71 ef    .q.
	ei			;; ef63: fb          .
	lhld	Lf76b		;; ef64: 2a 6b f7    *k.
	mov	c,m		;; ef67: 4e          N
	call	Lee99		;; ef68: cd 99 ee    ...
	inx	h		;; ef6b: 23          #
	shld	Lf76b		;; ef6c: 22 6b f7    "k.
	mov	a,c		;; ef6f: 79          y
	ret			;; ef70: c9          .

Lef71:	lxi	h,Lf768		;; ef71: 21 68 f7    .h.
	mov	a,m		;; ef74: 7e          ~
	ani	002h		;; ef75: e6 02       ..
	rz			;; ef77: c8          .
	mov	a,m		;; ef78: 7e          ~
	ani	0fdh		;; ef79: e6 fd       ..
	mov	m,a		;; ef7b: 77          w
	mvi	c,011h		;; ef7c: 0e 11       ..
	jmp	Lee5d		;; ef7e: c3 5d ee    .].

Lef81:	lxi	h,Lf768		;; ef81: 21 68 f7    .h.
Lef84:	mov	a,m		;; ef84: 7e          ~
	ani	001h		;; ef85: e6 01       ..
	jnz	Lef84		;; ef87: c2 84 ef    ...
	in	sio$ac		;; ef8a: db 12       ..
	ani	020h		;; ef8c: e6 20       . 
	jnz	Lee5d		;; ef8e: c2 5d ee    .].
	mvi	a,041h		;; ef91: 3e 41       >A
	call	Lee7b		;; ef93: cd 7b ee    .{.
	jmp	Lef81		;; ef96: c3 81 ef    ...

Lef99:	push	psw		;; ef99: f5          .
	push	h		;; ef9a: e5          .
	push	b		;; ef9b: c5          .
	in	sio$bd		;; ef9c: db 11       ..
	lxi	h,Lf77a		;; ef9e: 21 7a f7    .z.
	ana	m		;; efa1: a6          .
	mov	b,a		;; efa2: 47          G
	lda	Lf779		;; efa3: 3a 79 f7    :y.
	ora	a		;; efa6: b7          .
	mov	a,b		;; efa7: 78          x
	jnz	Lefba		;; efa8: c2 ba ef    ...
	cpi	011h		;; efab: fe 11       ..
	jz	Leff4		;; efad: ca f4 ef    ...
	cpi	013h		;; efb0: fe 13       ..
	jz	Lefec		;; efb2: ca ec ef    ...
	cpi	000h		;; efb5: fe 00       ..
	jz	Leef9		;; efb7: ca f9 ee    ...
Lefba:	lxi	h,Lf772		;; efba: 21 72 f7    .r.
	mov	a,m		;; efbd: 7e          ~
	cpi	069h		;; efbe: fe 69       .i
	jc	Lefd5		;; efc0: da d5 ef    ...
	lxi	h,Lf768		;; efc3: 21 68 f7    .h.
	mov	a,m		;; efc6: 7e          ~
	ani	020h		;; efc7: e6 20       . 
	jz	Leffc		;; efc9: ca fc ef    ...
Lefcc:	lxi	h,Lf772		;; efcc: 21 72 f7    .r.
	mov	a,m		;; efcf: 7e          ~
	cpi	0a9h		;; efd0: fe a9       ..
	jnc	Lefe4		;; efd2: d2 e4 ef    ...
Lefd5:	inr	m		;; efd5: 34          4
	lhld	Lf76e		;; efd6: 2a 6e f7    *n.
	mov	m,b		;; efd9: 70          p
	call	Leea5		;; efda: cd a5 ee    ...
	inx	h		;; efdd: 23          #
	shld	Lf76e		;; efde: 22 6e f7    "n.
	jmp	Leef9		;; efe1: c3 f9 ee    ...

Lefe4:	lda	Lf768		;; efe4: 3a 68 f7    :h.
	ori	040h		;; efe7: f6 40       .@
	jmp	Lef02		;; efe9: c3 02 ef    ...

Lefec:	lda	Lf768		;; efec: 3a 68 f7    :h.
	ori	010h		;; efef: f6 10       ..
	jmp	Lef02		;; eff1: c3 02 ef    ...

Leff4:	lda	Lf768		;; eff4: 3a 68 f7    :h.
	ani	0efh		;; eff7: e6 ef       ..
	jmp	Lef02		;; eff9: c3 02 ef    ...

Leffc:	mov	a,m		;; effc: 7e          ~
	ori	020h		;; effd: f6 20       . 
	mov	m,a		;; efff: 77          w
	mvi	c,013h		;; f000: 0e 13       ..
	call	Lee6c		;; f002: cd 6c ee    .l.
	jmp	Lefcc		;; f005: c3 cc ef    ...

Lf008:	push	psw		;; f008: f5          .
	lda	Lf768		;; f009: 3a 68 f7    :h.
	ori	040h		;; f00c: f6 40       .@
	sta	Lf768		;; f00e: 32 68 f7    2h.
	mvi	a,030h		;; f011: 3e 30       >0
	out	sio$bc		;; f013: d3 13       ..
	in	sio$bd		;; f015: db 11       ..
	jmp	Ledf1		;; f017: c3 f1 ed    ...

Lf01a:	push	psw		;; f01a: f5          .
	mvi	a,010h		;; f01b: 3e 10       >.
	out	sio$bc		;; f01d: d3 13       ..
	jmp	Ledf1		;; f01f: c3 f1 ed    ...

Lf022:	mov	a,m		;; f022: 7e          ~
	ani	0bfh		;; f023: e6 bf       ..
	mov	m,a		;; f025: 77          w
	mvi	a,042h		;; f026: 3e 42       >B
	call	Lee7b		;; f028: cd 7b ee    .{.
Lf02b:	ei			;; f02b: fb          .
	call	Lf055		;; f02c: cd 55 f0    .U.
Lf02f:	lxi	h,Lf768		;; f02f: 21 68 f7    .h.
	mov	a,m		;; f032: 7e          ~
	ani	040h		;; f033: e6 40       .@
	jnz	Lf022		;; f035: c2 22 f0    .".
	di			;; f038: f3          .
	lxi	h,Lf772		;; f039: 21 72 f7    .r.
	mov	a,m		;; f03c: 7e          ~
	ora	a		;; f03d: b7          .
	jz	Lf02b		;; f03e: ca 2b f0    .+.
	dcr	m		;; f041: 35          5
	mov	a,m		;; f042: 7e          ~
	ora	a		;; f043: b7          .
	cz	Lf055		;; f044: cc 55 f0    .U.
	ei			;; f047: fb          .
	lhld	Lf770		;; f048: 2a 70 f7    *p.
	mov	c,m		;; f04b: 4e          N
	call	Leea5		;; f04c: cd a5 ee    ...
	inx	h		;; f04f: 23          #
	shld	Lf770		;; f050: 22 70 f7    "p.
	mov	a,c		;; f053: 79          y
	ret			;; f054: c9          .

Lf055:	lxi	h,Lf768		;; f055: 21 68 f7    .h.
	mov	a,m		;; f058: 7e          ~
	ani	020h		;; f059: e6 20       . 
	rz			;; f05b: c8          .
	mov	a,m		;; f05c: 7e          ~
	ani	0dfh		;; f05d: e6 df       ..
	mov	m,a		;; f05f: 77          w
	mvi	c,011h		;; f060: 0e 11       ..
	jmp	Lee6c		;; f062: c3 6c ee    .l.

Lf065:	lxi	h,Lf768		;; f065: 21 68 f7    .h.
Lf068:	mov	a,m		;; f068: 7e          ~
	ani	010h		;; f069: e6 10       ..
	jnz	Lf068		;; f06b: c2 68 f0    .h.
	in	sio$bc		;; f06e: db 13       ..
	ani	020h		;; f070: e6 20       . 
	jnz	Lee6c		;; f072: c2 6c ee    .l.
	mvi	a,042h		;; f075: 3e 42       >B
	call	Lee7b		;; f077: cd 7b ee    .{.
	jmp	Lf065		;; f07a: c3 65 f0    .e.

Lf07d:	lxi	h,Lf790		;; f07d: 21 90 f7    ...
	mov	a,m		;; f080: 7e          ~
	ora	a		;; f081: b7          .
	jnz	Lf22e		;; f082: c2 2e f2    ...
	mov	a,c		;; f085: 79          y
	ani	07fh		;; f086: e6 7f       ..
	mov	c,a		;; f088: 4f          O
	cpi	01fh		;; f089: fe 1f       ..
	jnc	Lf0c6		;; f08b: d2 c6 f0    ...
	cpi	007h		;; f08e: fe 07       ..
	jz	Lf20b		;; f090: ca 0b f2    ...
	cpi	008h		;; f093: fe 08       ..
	jz	Lf187		;; f095: ca 87 f1    ...
	cpi	00dh		;; f098: fe 0d       ..
	jz	Lf1a5		;; f09a: ca a5 f1    ...
	cpi	00ah		;; f09d: fe 0a       ..
	jz	Lf0d6		;; f09f: ca d6 f0    ...
	cpi	015h		;; f0a2: fe 15       ..
	jz	Lf0ca		;; f0a4: ca ca f0    ...
	cpi	016h		;; f0a7: fe 16       ..
	jz	Lf1d6		;; f0a9: ca d6 f1    ...
	cpi	017h		;; f0ac: fe 17       ..
	jz	Lf1e7		;; f0ae: ca e7 f1    ...
	cpi	018h		;; f0b1: fe 18       ..
	jz	Lf1ba		;; f0b3: ca ba f1    ...
	cpi	019h		;; f0b6: fe 19       ..
	jz	Lf1bd		;; f0b8: ca bd f1    ...
	cpi	01ah		;; f0bb: fe 1a       ..
	jz	Lf1ac		;; f0bd: ca ac f1    ...
	cpi	01bh		;; f0c0: fe 1b       ..
	rnz			;; f0c2: c0          .
	mvi	m,001h		;; f0c3: 36 01       6.
	ret			;; f0c5: c9          .

Lf0c6:	call	Lf0f9		;; f0c6: cd f9 f0    ...
	mov	m,c		;; f0c9: 71          q
Lf0ca:	lxi	h,Lf78e		;; f0ca: 21 8e f7    ...
	inr	m		;; f0cd: 34          4
	mov	a,m		;; f0ce: 7e          ~
	cpi	050h		;; f0cf: fe 50       .P
	jc	Lf0eb		;; f0d1: da eb f0    ...
	mvi	m,000h		;; f0d4: 36 00       6.
Lf0d6:	lxi	h,Lf78f		;; f0d6: 21 8f f7    ...
	mov	a,m		;; f0d9: 7e          ~
	cpi	017h		;; f0da: fe 17       ..
	jz	Lf132		;; f0dc: ca 32 f1    .2.
	inr	m		;; f0df: 34          4
	call	Lf106		;; f0e0: cd 06 f1    ...
	lda	Lf78f		;; f0e3: 3a 8f f7    :..
	cpi	00ch		;; f0e6: fe 0c       ..
	cz	Lf11c		;; f0e8: cc 1c f1    ...
Lf0eb:	mvi	a,080h		;; f0eb: 3e 80       >.
	out	crt$cmd		;; f0ed: d3 61       .a
	lhld	Lf78e		;; f0ef: 2a 8e f7    *..
	mov	a,l		;; f0f2: 7d          }
	out	crt$prm		;; f0f3: d3 60       .`
	mov	a,h		;; f0f5: 7c          |
	out	crt$prm		;; f0f6: d3 60       .`
	ret			;; f0f8: c9          .

Lf0f9:	lhld	Lf792		;; f0f9: 2a 92 f7    *..
	lda	Lf78e		;; f0fc: 3a 8e f7    :..
Lf0ff:	add	l		;; f0ff: 85          .
	mov	l,a		;; f100: 6f          o
	mov	a,h		;; f101: 7c          |
	aci	000h		;; f102: ce 00       ..
	mov	h,a		;; f104: 67          g
	ret			;; f105: c9          .

Lf106:	lda	Lf78f		;; f106: 3a 8f f7    :..
	lxi	h,Lf794		;; f109: 21 94 f7    ...
	lxi	d,80		;; f10c: 11 50 00    .P.
Lf10f:	ora	a		;; f10f: b7          .
	jz	Lf118		;; f110: ca 18 f1    ...
	dcr	a		;; f113: 3d          =
	dad	d		;; f114: 19          .
	jmp	Lf10f		;; f115: c3 0f f1    ...

Lf118:	shld	Lf792		;; f118: 22 92 f7    "..
	ret			;; f11b: c9          .

Lf11c:	lda	Lf791		;; f11c: 3a 91 f7    :..
	rlc			;; f11f: 07          .
	rnc			;; f120: d0          .
	rlc			;; f121: 07          .
	rlc			;; f122: 07          .
	rnc			;; f123: d0          .
	lxi	h,Lf794		;; f124: 21 94 f7    ...
	lxi	d,003c0h	;; f127: 11 c0 03    ...
	dad	d		;; f12a: 19          .
	xchg			;; f12b: eb          .
Lf12c:	lxi	b,003c0h	;; f12c: 01 c0 03    ...
	jmp	Lf223		;; f12f: c3 23 f2    .#.

Lf132:	lda	Lf791		;; f132: 3a 91 f7    :..
	rlc			;; f135: 07          .
	jc	Lf172		;; f136: da 72 f1    .r.
	rlc			;; f139: 07          .
	cc	Lf151		;; f13a: dc 51 f1    .Q.
	lxi	d,Lf794		;; f13d: 11 94 f7    ...
	lxi	h,Lf7e4		;; f140: 21 e4 f7    ...
	lxi	b,00730h	;; f143: 01 30 07    .0.
	ldir			;; f146: ed b0       ..
	lxi	b,00050h	;; f148: 01 50 00    .P.
	call	Lf223		;; f14b: cd 23 f2    .#.
	jmp	Lf1d0		;; f14e: c3 d0 f1    ...

Lf151:	lxi	h,Lf791		;; f151: 21 91 f7    ...
	inr	m		;; f154: 34          4
	mov	a,m		;; f155: 7e          ~
	ani	01fh		;; f156: e6 1f       ..
	cpi	018h		;; f158: fe 18       ..
	rc			;; f15a: d8          .
	mov	a,m		;; f15b: 7e          ~
	ani	0e0h		;; f15c: e6 e0       ..
	mov	m,a		;; f15e: 77          w
Lf15f:	push	psw		;; f15f: f5          .
Lf160:	call	conin		;; f160: cd 79 ed    .y.
	cpi	020h		;; f163: fe 20       . 
	jz	Lf170		;; f165: ca 70 f1    .p.
	cpi	018h		;; f168: fe 18       ..
	jnz	Lf160		;; f16a: c2 60 f1    .`.
	call	Lf21d		;; f16d: cd 1d f2    ...
Lf170:	pop	psw		;; f170: f1          .
	ret			;; f171: c9          .

Lf172:	rlc			;; f172: 07          .
	cc	Lf15f		;; f173: dc 5f f1    ._.
	rlc			;; f176: 07          .
	jnc	Lf180		;; f177: d2 80 f1    ...
	lxi	d,Lf794		;; f17a: 11 94 f7    ...
	call	Lf12c		;; f17d: cd 2c f1    .,.
Lf180:	xra	a		;; f180: af          .
	sta	Lf78f		;; f181: 32 8f f7    2..
	jmp	Lf1d0		;; f184: c3 d0 f1    ...

Lf187:	lxi	h,Lf78e		;; f187: 21 8e f7    ...
	mov	a,m		;; f18a: 7e          ~
	ora	a		;; f18b: b7          .
	jz	Lf193		;; f18c: ca 93 f1    ...
	dcr	m		;; f18f: 35          5
	jmp	Lf0eb		;; f190: c3 eb f0    ...

Lf193:	inx	h		;; f193: 23          #
	mov	a,m		;; f194: 7e          ~
	ora	a		;; f195: b7          .
	jnz	Lf19e		;; f196: c2 9e f1    ...
	mvi	m,017h		;; f199: 36 17       6.
	jmp	Lf19f		;; f19b: c3 9f f1    ...

Lf19e:	dcr	m		;; f19e: 35          5
Lf19f:	dcx	h		;; f19f: 2b          +
	mvi	m,04fh		;; f1a0: 36 4f       6O
	jmp	Lf1d0		;; f1a2: c3 d0 f1    ...

Lf1a5:	xra	a		;; f1a5: af          .
	sta	Lf78e		;; f1a6: 32 8e f7    2..
	jmp	Lf0eb		;; f1a9: c3 eb f0    ...

Lf1ac:	lxi	h,Lf78f		;; f1ac: 21 8f f7    ...
	mov	a,m		;; f1af: 7e          ~
	ora	a		;; f1b0: b7          .
	jnz	Lf1b6		;; f1b1: c2 b6 f1    ...
	mvi	m,018h		;; f1b4: 36 18       6.
Lf1b6:	dcr	m		;; f1b6: 35          5
	jmp	Lf1d0		;; f1b7: c3 d0 f1    ...

Lf1ba:	call	Lf21d		;; f1ba: cd 1d f2    ...
Lf1bd:	lxi	h,Lf791		;; f1bd: 21 91 f7    ...
	mov	a,m		;; f1c0: 7e          ~
	ani	0e0h		;; f1c1: e6 e0       ..
	mov	m,a		;; f1c3: 77          w
	rlc			;; f1c4: 07          .
	lxi	h,00000h	;; f1c5: 21 00 00    ...
	jc	Lf1cd		;; f1c8: da cd f1    ...
	mvi	h,017h		;; f1cb: 26 17       &.
Lf1cd:	shld	Lf78e		;; f1cd: 22 8e f7    "..
Lf1d0:	call	Lf106		;; f1d0: cd 06 f1    ...
	jmp	Lf0eb		;; f1d3: c3 eb f0    ...

Lf1d6:	lda	Lf78e		;; f1d6: 3a 8e f7    :..
	mov	c,a		;; f1d9: 4f          O
	mvi	a,050h		;; f1da: 3e 50       >P
	sub	c		;; f1dc: 91          .
	mov	c,a		;; f1dd: 4f          O
	call	Lf0f9		;; f1de: cd f9 f0    ...
	xchg			;; f1e1: eb          .
	mvi	b,000h		;; f1e2: 06 00       ..
	jmp	Lf223		;; f1e4: c3 23 f2    .#.

Lf1e7:	call	Lf1d6		;; f1e7: cd d6 f1    ...
	lda	Lf78f		;; f1ea: 3a 8f f7    :..
	mov	c,a		;; f1ed: 4f          O
	mvi	a,017h		;; f1ee: 3e 17       >.
	sub	c		;; f1f0: 91          .
	ora	a		;; f1f1: b7          .
	rz			;; f1f2: c8          .
	lxi	h,00000h	;; f1f3: 21 00 00    ...
	lxi	b,00050h	;; f1f6: 01 50 00    .P.
Lf1f9:	dad	b		;; f1f9: 09          .
	dcr	a		;; f1fa: 3d          =
	jnz	Lf1f9		;; f1fb: c2 f9 f1    ...
	mov	c,l		;; f1fe: 4d          M
	mov	b,h		;; f1ff: 44          D
	lhld	Lf792		;; f200: 2a 92 f7    *..
	lxi	d,00050h	;; f203: 11 50 00    .P.
	dad	d		;; f206: 19          .
	xchg			;; f207: eb          .
	jmp	Lf223		;; f208: c3 23 f2    .#.

Lf20b:	mvi	a,0001b		;; f20b: 3e 01       >.
	out	PORT		;; f20d: d3 00       ..
	lxi	b,08000h	;; f20f: 01 00 80    ...
Lf212:	dcx	b		;; f212: 0b          .
	mov	a,b		;; f213: 78          x
	ora	c		;; f214: b1          .
	jnz	Lf212		;; f215: c2 12 f2    ...
	mvi	a,0101b		;; f218: 3e 05       >.
	out	PORT		;; f21a: d3 00       ..
	ret			;; f21c: c9          .

Lf21d:	lxi	d,Lf794		;; f21d: 11 94 f7    ...
	lxi	b,00780h	;; f220: 01 80 07    ...
Lf223:	mvi	a,020h		;; f223: 3e 20       > 
	stax	d		;; f225: 12          .
	inx	d		;; f226: 13          .
	dcx	b		;; f227: 0b          .
	mov	a,b		;; f228: 78          x
	ora	c		;; f229: b1          .
	jnz	Lf223		;; f22a: c2 23 f2    .#.
	ret			;; f22d: c9          .

Lf22e:	cpi	001h		;; f22e: fe 01       ..
	jz	Lf245		;; f230: ca 45 f2    .E.
	cpi	002h		;; f233: fe 02       ..
	jz	Lf290		;; f235: ca 90 f2    ...
	cpi	003h		;; f238: fe 03       ..
	jz	Lf29c		;; f23a: ca 9c f2    ...
	cpi	004h		;; f23d: fe 04       ..
	jz	Lf2ab		;; f23f: ca ab f2    ...
	mvi	m,000h		;; f242: 36 00       6.
	ret			;; f244: c9          .

Lf245:	mov	a,c		;; f245: 79          y
	cpi	031h		;; f246: fe 31       .1
	jz	Lf272		;; f248: ca 72 f2    .r.
	cpi	032h		;; f24b: fe 32       .2
	jz	Lf274		;; f24d: ca 74 f2    .t.
	cpi	038h		;; f250: fe 38       .8
	jz	Lf27d		;; f252: ca 7d f2    .}.
	cpi	039h		;; f255: fe 39       .9
	jz	Lf283		;; f257: ca 83 f2    ...
	cpi	049h		;; f25a: fe 49       .I
	jz	Lf267		;; f25c: ca 67 f2    .g.
	cpi	056h		;; f25f: fe 56       .V
	jz	Lf26f		;; f261: ca 6f f2    .o.
	mvi	m,000h		;; f264: 36 00       6.
	ret			;; f266: c9          .

Lf267:	xra	a		;; f267: af          .
	mov	m,a		;; f268: 77          w
	sta	Lf791		;; f269: 32 91 f7    2..
	jmp	Lf1ba		;; f26c: c3 ba f1    ...

Lf26f:	mvi	m,004h		;; f26f: 36 04       6.
	ret			;; f271: c9          .

Lf272:	inr	m		;; f272: 34          4
	ret			;; f273: c9          .

Lf274:	lxi	b,Lff80		;; f274: 01 80 ff    ...
	call	Lf286		;; f277: cd 86 f2    ...
	jmp	Lf1bd		;; f27a: c3 bd f1    ...

Lf27d:	lxi	b,Lff20		;; f27d: 01 20 ff    . .
	jmp	Lf286		;; f280: c3 86 f2    ...

Lf283:	lxi	b,0e040h	;; f283: 01 40 e0    .@.
Lf286:	mvi	m,000h		;; f286: 36 00       6.
	lxi	h,Lf791		;; f288: 21 91 f7    ...
	mov	a,c		;; f28b: 79          y
	xra	m		;; f28c: ae          .
	ana	b		;; f28d: a0          .
	mov	m,a		;; f28e: 77          w
	ret			;; f28f: c9          .

Lf290:	inr	m		;; f290: 34          4
	mov	a,c		;; f291: 79          y
	sui	020h		;; f292: d6 20       . 
	rm			;; f294: f8          .
	cpi	050h		;; f295: fe 50       .P
	rnc			;; f297: d0          .
	sta	Lf78e		;; f298: 32 8e f7    2..
	ret			;; f29b: c9          .

Lf29c:	mvi	m,000h		;; f29c: 36 00       6.
	mov	a,c		;; f29e: 79          y
	sui	020h		;; f29f: d6 20       . 
	rm			;; f2a1: f8          .
	cpi	018h		;; f2a2: fe 18       ..
	rnc			;; f2a4: d0          .
	sta	Lf78f		;; f2a5: 32 8f f7    2..
	jmp	Lf1d0		;; f2a8: c3 d0 f1    ...

Lf2ab:	mvi	m,000h		;; f2ab: 36 00       6.
	jmp	Lf0c6		;; f2ad: c3 c6 f0    ...

Lf2b0:	stax	d		;; f2b0: 12          .
	inx	d		;; f2b1: 13          .
	dcr	c		;; f2b2: 0d          .
	jnz	Lf2b0		;; f2b3: c2 b0 f2    ...
	ret			;; f2b6: c9          .

Lf2b7:	di			;; f2b7: f3          .
	xra	a		;; f2b8: af          .
	out	dma$mo		;; f2b9: d3 38       .8
	mvi	a,0001b		;; f2bb: 3e 01       >.
	out	PORT		;; f2bd: d3 00       ..
	lxi	sp,00100h	;; f2bf: 31 00 01    1..
	im2			;; f2c2: ed 5e       .^
	mvi	a,0e6h		;; f2c4: 3e e6       >.
	stai			;; f2c6: ed 47       .G
	mvi	c,ctcx$0	;; f2c8: 0e 20       . 
	mvi	b,002h		;; f2ca: 06 02       ..
	lxi	h,Lf3b6		;; f2cc: 21 b6 f3    ...
	outir			;; f2cf: ed b3       ..
	mvi	a,low Le670	;; f2d1: 3e 70       >p
	out	ctcx$0		;; f2d3: d3 20       . 
	mvi	c,ctcx$1	;; f2d5: 0e 21       ..
	mvi	b,002h		;; f2d7: 06 02       ..
	outir			;; f2d9: ed b3       ..
	mvi	c,ctcy$0	;; f2db: 0e 24       .$
	mvi	b,002h		;; f2dd: 06 02       ..
	lxi	h,Lf3b6		;; f2df: 21 b6 f3    ...
	outir			;; f2e2: ed b3       ..
	mvi	a,low Le67e	;; f2e4: 3e 7e       >~
	out	ctcy$0		;; f2e6: d3 24       .$
	mvi	c,ctcy$1	;; f2e8: 0e 25       .%
	mvi	b,002h		;; f2ea: 06 02       ..
	outir			;; f2ec: ed b3       ..
	mvi	a,05fh		;; f2ee: 3e 5f       >_
	out	ctcy$2		;; f2f0: d3 26       .&
	mvi	a,001h		;; f2f2: 3e 01       >.
	out	ctcy$2		;; f2f4: d3 26       .&
	mvi	a,0dfh		;; f2f6: 3e df       >.
	out	ctcy$3		;; f2f8: d3 27       .'
	mvi	a,001h		;; f2fa: 3e 01       >.
	out	ctcy$3		;; f2fc: d3 27       .'
	mvi	b,008h		;; f2fe: 06 08       ..
	mvi	c,sio$ac	;; f300: 0e 12       ..
	lxi	h,Lf3bd		;; f302: 21 bd f3    ...
	outir			;; f305: ed b3       ..
	mvi	b,00bh		;; f307: 06 0b       ..
	mvi	c,sio$bc	;; f309: 0e 13       ..
	lxi	h,Lf3ba		;; f30b: 21 ba f3    ...
	outir			;; f30e: ed b3       ..
	mvi	b,003h		;; f310: 06 03       ..
	mvi	c,pio$ac	;; f312: 0e 52       .R
	lxi	h,Lf3c5		;; f314: 21 c5 f3    ...
	outir			;; f317: ed b3       ..
	mvi	b,003h		;; f319: 06 03       ..
	mvi	c,pio$bc	;; f31b: 0e 53       .S
	outir			;; f31d: ed b3       ..
	lxi	h,Lf794		;; f31f: 21 94 f7    ...
	mov	a,l		;; f322: 7d          }
	out	dma2ad		;; f323: d3 34       .4
	mov	a,h		;; f325: 7c          |
	out	dma2ad		;; f326: d3 34       .4
	mov	a,l		;; f328: 7d          }
	out	dma3ad		;; f329: d3 36       .6
	mov	a,h		;; f32b: 7c          |
	out	dma3ad		;; f32c: d3 36       .6
	lxi	h,0877fh	;; f32e: 21 7f 87    ...
	mov	a,l		;; f331: 7d          }
	out	dma2tc		;; f332: d3 35       .5
	mov	a,h		;; f334: 7c          |
	out	dma2tc		;; f335: d3 35       .5
	mov	a,l		;; f337: 7d          }
	out	dma3tc		;; f338: d3 37       .7
	mov	a,h		;; f33a: 7c          |
	out	dma3tc		;; f33b: d3 37       .7
	lxi	d,Lf737		;; f33d: 11 37 f7    .7.
	mvi	c,06bh		;; f340: 0e 6b       .k
	xra	a		;; f342: af          .
	call	Lf2b0		;; f343: cd b0 f2    ...
	lxi	h,04c05h	;; f346: 21 05 4c    ..L
	shld	Lf773		;; f349: 22 73 f7    "s.
	shld	Lf777		;; f34c: 22 77 f7    "w.
	mvi	a,0ffh		;; f34f: 3e ff       >.
	sta	Lf776		;; f351: 32 76 f7    2v.
	sta	Lf77a		;; f354: 32 7a f7    2z.
	mvi	a,001h		;; f357: 3e 01       >.
	sta	Lf77d		;; f359: 32 7d f7    2}.
	lxi	sp,Lf78e	;; f35c: 31 8e f7    1..
	lxi	h,Le73b		;; f35f: 21 3b e7    .;.
	push	h		;; f362: e5          .
	push	h		;; f363: e5          .
	push	h		;; f364: e5          .
	push	h		;; f365: e5          .
	push	h		;; f366: e5          .
	push	h		;; f367: e5          .
	push	h		;; f368: e5          .
	push	h		;; f369: e5          .
	lxi	sp,00100h	;; f36a: 31 00 01    1..
	lxi	h,Lf794		;; f36d: 21 94 f7    ...
	shld	Lf792		;; f370: 22 92 f7    "..
	call	Lf21d		;; f373: cd 1d f2    ...
	mvi	a,0e6h		;; f376: 3e e6       >.
	out	dma$mo		;; f378: d3 38       .8
	mvi	a,026h		;; f37a: 3e 26       >&
	out	crt$cmd		;; f37c: d3 61       .a
	mvi	a,0bdh		;; f37e: 3e bd       >.
	sta	00003h		;; f380: 32 03 00    2..
	call	Lebc1		;; f383: cd c1 eb    ...
	db	'junior 2.62 ** 59k CP/M 2.2 compatible **',cr,lf,bel,'$'
	jmp	cboot		;; f3b3: c3 a4 e6    ...

Lf3b6:	db	5fh,4				; CTCX ch0, plus 070h
						; also CTCY ch0, plus 07eh
	db	5fh,2				; CTCX ch1
						; also CTCY ch1

Lf3ba:	db	18h,12h,low Le660		; SIO chB ctl (plus Lf3bd)
Lf3bd:	db	14h,4ch,15h,0eah,3,0c1h,1,15h	; SIO chA ctl
Lf3c5:	db	7fh,80h,83h			; PIO chA ctl
	db	0cfh,80h,7			; PIO chB ctl
; end of BIOS
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	ds	183
Lf4b7:	ds	128
Lf537:	ds	64
Lf577:	ds	64
Lf5b7:	ds	64
Lf5f7:	ds	64
Lf637:	ds	64
Lf677:	ds	64
Lf6b7:	ds	64
Lf6f7:	ds	64
Lf737:	ds	1
Lf738:	ds	1
Lf739:	ds	1
Lf73a:	ds	1
Lf73b:	ds	2
Lf73d:	ds	1
Lf73e:	ds	2
Lf740:	ds	2
Lf742:	ds	1
Lf743:	ds	1
Lf744:	ds	1
Lf745:	ds	2
Lf747:	ds	1
Lf748:	ds	1
Lf749:	ds	2
Lf74b:	ds	1
Lf74c:	ds	1
Lf74d:	ds	2
Lf74f:	ds	1
Lf750:	ds	1
Lf751:	ds	1
Lf752:	ds	1
Lf753:	ds	1
Lf754:	ds	1
Lf755:	ds	4
Lf759:	ds	1
Lf75a:	ds	4
Lf75e:	ds	1
Lf75f:	ds	2
Lf761:	ds	1
Lf762:	ds	4
Lf766:	ds	1
Lf767:	ds	1
Lf768:	ds	1
Lf769:	ds	2
Lf76b:	ds	2
Lf76d:	ds	1
Lf76e:	ds	2
Lf770:	ds	2
Lf772:	ds	1
Lf773:	ds	2
Lf775:	ds	1
Lf776:	ds	1
Lf777:	ds	2
Lf779:	ds	1
Lf77a:	ds	1
Lf77b:	ds	2
Lf77d:	ds	17
Lf78e:	ds	1
Lf78f:	ds	1
Lf790:	ds	1
Lf791:	ds	1
Lf792:	ds	2
Lf794:	ds	80
Lf7e4:	ds	1839
Lff13:	ds	1
Lff14:	ds	12
Lff20:	ds	51
Lff53:	ds	1
Lff54:	ds	44
Lff80:	ds	128
	end
