; Junior (not -80) SYSGEN program for 8"
	maclib	z80

cpm	equ	0
bdos	equ	5
fcb1	equ	5ch
fcb2	equ	6ch
buf	equ	80h

CTLC	equ	3
BEL	equ	7
CR	equ	13
LF	equ	10
CEOL	equ	22	; clear to end of line
CSCR	equ	24	; clear screen and (?)

buffer	equ	1000h
vbuf	equ	5000h

; locations of items in BIOS page
OSVERS	equ	0035h
FLPINT	equ	007eh	; FDC intr vect, for Junior BIOS we have: 2.6.2

; fields in FDC command struct
cmdOP	equ	0
cmdDS	equ	1	; drive/head select
cmdC	equ	2	; cylinder (track)
cmdH	equ	3	; head (side)
cmdR	equ	4	; record (sector)

	org	00100h
	lxi	sp,stack	;; 0100: 31 c7 05    1..
	lhld	cpm+1		;; 0103: 2a 01 00    *..
	lxi	d,OSVERS-3	;; 0106: 11 32 00    .2.
	dad	d		;; 0109: 19          .
	mov	a,m		;; 010a: 7e          ~
	cpi	'j'		;; 010b: fe 6a       .j
	jnz	os$err		;; 010d: c2 74 04    .t.
	lxi	d,6	; middle version number
	dad	d		;; 0113: 19          .
	mov	a,m		;; 0114: 7e          ~
	cpi	'5'		;; 0115: fe 35       .5
	jz	L0143		;; 0117: ca 43 01    .C.
	cpi	'6'		;; 011a: fe 36       .6
	jz	L0149	; case for Junior BIOS (currently)
	cpi	'7'		;; 011f: fe 37       .7
	jz	L0149		;; 0121: ca 49 01    .I.
	inx	h		;; 0124: 23          #
	inx	h		;; 0125: 23          #
	inx	h		;; 0126: 23          #
	mov	a,m	; alt sys? Jr-80?
	cpi	'3'		;; 0128: fe 33       .3
	jc	os$err	; < '3' (incl. blank)
	cpi	'7'		;; 012d: fe 37       .7
	jnc	os$err	; >= '7'
	cpi	'5'		;; 0132: fe 35       .5
	jz	L013d	; == '5'
	lxi	d,0005eh-3	;; 0137: 11 5b 00    .[.
	jmp	L014c		;; 013a: c3 4c 01    .L.

L013d:	lxi	d,00050h-3	;; 013d: 11 4d 00    .M.
	jmp	L014c		;; 0140: c3 4c 01    .L.

L0143:	lxi	d,00070h-3	;; 0143: 11 6d 00    .m.
	jmp	L014c		;; 0146: c3 4c 01    .L.

L0149:	lxi	d,FLPINT-3	;; 0149: 11 7b 00    .{.
L014c:	lhld	cpm+1		;; 014c: 2a 01 00    *..
	dad	d		;; 014f: 19          .
	shld	L0554		;; 0150: 22 54 05    "T.
	mov	e,m		;; 0153: 5e          ^
	inx	h		;; 0154: 23          #
	mov	d,m		;; 0155: 56          V
	dcx	h		;; 0156: 2b          +
	xchg			;; 0157: eb          .
	shld	L0552		;; 0158: 22 52 05    "R.
	di			;; 015b: f3          .
	lxi	h,L0925		;; 015c: 21 25 09    .%.
	xchg			;; 015f: eb          .
	mov	m,e		;; 0160: 73          s
	inx	h		;; 0161: 23          #
	mov	m,d		;; 0162: 72          r
	ei			;; 0163: fb          .
L0164:	call	msgout		;; 0164: cd 17 05    ...
	db	CSCR,'\** junior **  8" DISK SYSGEN V2.61$'
L018c:	lxi	sp,stack	;; 018c: 31 c7 05    1..
	call	specif		;; 018f: cd 0f 09    ...
L0192:	call	msgout		;; 0192: cd 17 05    ...
	db	'\\Select source disk (A-D) or type (CR) to reboot: $'
	call	conech		;; 01c9: cd 9a 04    ...
	cpi	CR		;; 01cc: fe 0d       ..
	jz	L0164		;; 01ce: ca 64 01    .d.
	cpi	CTLC		;; 01d1: fe 03       ..
	jz	L0432		;; 01d3: ca 32 04    .2.
	sta	L01fb		;; 01d6: 32 fb 01    2..
	sui	'A'		;; 01d9: d6 41       .A
	jc	L0192		;; 01db: da 92 01    ...
	cpi	004h		;; 01de: fe 04       ..
	jnc	L0192		;; 01e0: d2 92 01    ...
	sta	fdccmd+cmdDS	;; 01e3: 32 63 05    2c.
	call	msgout		;; 01e6: cd 17 05    ...
	db	'\Load source disk '
L01fb:	db	'A: and type (CR)$'
	call	conech		;; 020c: cd 9a 04    ...
	cpi	CTLC		;; 020f: fe 03       ..
	jz	L0432		;; 0211: ca 32 04    .2.
	cpi	CR		;; 0214: fe 0d       ..
	jnz	L0164		;; 0216: c2 64 01    .d.
	call	getfmt		;; 0219: cd 68 06    .h.
	jnz	L0164		;; 021c: c2 64 01    .d.
	lda	L0556		;; 021f: 3a 56 05    :V.
	ora	a		;; 0222: b7          .
	jz	L0234		;; 0223: ca 34 02    .4.
	call	msgout		;; 0226: cd 17 05    ...
	db	'\Double$'
	jmp	L023f		;; 0231: c3 3f 02    .?.

L0234:	call	msgout		;; 0234: cd 17 05    ...
	db	'\Single$'
L023f:	call	msgout		;; 023f: cd 17 05    ...
	db	' density system$'
	call	rd$sys		;; 0252: cd 44 03    .D.
	jnz	L0164		;; 0255: c2 64 01    .d.
	call	msgout		;; 0258: cd 17 05    ...
	db	' loaded\$'
L0264:	call	msgout		;; 0264: cd 17 05    ...
	db	'\Select target disk (A-D) or type (CR) to reboot: $'
	call	conech		;; 029a: cd 9a 04    ...
	cpi	CTLC		;; 029d: fe 03       ..
	jz	L0432		;; 029f: ca 32 04    .2.
	cpi	CR		;; 02a2: fe 0d       ..
	jz	L0164		;; 02a4: ca 64 01    .d.
	sta	L02cc		;; 02a7: 32 cc 02    2..
	sui	'A'		;; 02aa: d6 41       .A
	jc	L0264		;; 02ac: da 64 02    .d.
	cpi	004h		;; 02af: fe 04       ..
	jnc	L0264		;; 02b1: d2 64 02    .d.
	sta	fdccmd+cmdDS	;; 02b4: 32 63 05    2c.
L02b7:	call	msgout		;; 02b7: cd 17 05    ...
	db	'\Load target disk '
L02cc:	db	'A: and type (CR)$'
	call	conech		;; 02dd: cd 9a 04    ...
	cpi	CTLC		;; 02e0: fe 03       ..
	jz	L0432		;; 02e2: ca 32 04    .2.
	cpi	CR		;; 02e5: fe 0d       ..
	jnz	L02b7		;; 02e7: c2 b7 02    ...
	lda	L0556		;; 02ea: 3a 56 05    :V.
	mov	c,a		;; 02ed: 4f          O
	push	b		;; 02ee: c5          .
	call	getfmt		;; 02ef: cd 68 06    .h.
	pop	b		;; 02f2: c1          .
	jnz	L018c		;; 02f3: c2 8c 01    ...
	lda	L0556		;; 02f6: 3a 56 05    :V.
	cmp	c		;; 02f9: b9          .
	jnz	L031d		;; 02fa: c2 1d 03    ...
	call	wr$sys		;; 02fd: cd 8a 03    ...
	jnz	L018c		;; 0300: c2 8c 01    ...
	call	msgout		;; 0303: cd 17 05    ...
	db	'\System generated\',BEL,'$'
	jmp	L0264		;; 031a: c3 64 02    .d.

L031d:	call	msgout		;; 031d: cd 17 05    ...
	db	'\\DIFFERENT TARGET DISK DENSITY',BEL,'$'
	jmp	L018c		;; 0341: c3 8c 01    ...

rd$sys:	lxi	h,buffer	;; 0344: 21 00 10    ...
	shld	L055c		;; 0347: 22 5c 05    "\.
	lda	L01fb		;; 034a: 3a fb 01    :..
	sui	'A'		;; 034d: d6 41       .A
	sta	fdccmd+cmdDS	;; 034f: 32 63 05    2c.
rdsys1:	mvi	a,1		;; 0352: 3e 01       >.
	sta	fdccmd+cmdR	;; 0354: 32 66 05    2f.
	call	setfmt		;; 0357: cd 37 06    .7.
L035a:	mvi	a,1		;; 035a: 3e 01       >.
	sta	fdccmd+cmdR	;; 035c: 32 66 05    2f.
	call	seek		;; 035f: cd ec 08    ...
	call	read		;; 0362: cd dc 06    ...
	rnz			;; 0365: c0          .
	; patch area for 5"
	;	lda	fdcprm	; N
	;	ora	a
	;	mvi	c,3
	;	jz	L0371
	nop			;; 0366: 00          .
	nop			;; 0367: 00          .
	nop			;; 0368: 00          .
	nop			;; 0369: 00          .
	nop			;; 036a: 00          .
	nop			;; 036b: 00          .
	nop			;; 036c: 00          .
	nop			;; 036d: 00          .
	nop			;; 036e: 00          .
	mvi	c,1		;; 036f: 0e 01       ..
L0371:	lda	fdccmd+cmdC	;; 0371: 3a 64 05    :d.
	cmp	c		;; 0374: b9          .
	rz			;; 0375: c8          .
	inr	a		;; 0376: 3c          <
	sta	fdccmd+cmdC	;; 0377: 32 64 05    2d.
	lhld	L055a		;; 037a: 2a 5a 05    *Z.
	mov	c,l		;; 037d: 4d          M
	mov	b,h		;; 037e: 44          D
	inx	b		;; 037f: 03          .
	lhld	L055c		;; 0380: 2a 5c 05    *\.
	dad	b		;; 0383: 09          .
	shld	L055c		;; 0384: 22 5c 05    "\.
	jmp	L035a		;; 0387: c3 5a 03    .Z.

wr$sys:	lda	L02cc		;; 038a: 3a cc 02    :..
	sui	'A'		;; 038d: d6 41       .A
	sta	fdccmd+cmdDS	;; 038f: 32 63 05    2c.
	xra	a		;; 0392: af          .
	sta	fdccmd+cmdC	;; 0393: 32 64 05    2d.
	lxi	h,buffer	;; 0396: 21 00 10    ...
	shld	L055c		;; 0399: 22 5c 05    "\.
	lda	L0556		;; 039c: 3a 56 05    :V.
	ora	a		;; 039f: b7          .
	lxi	h,128-1		;; 03a0: 21 7f 00    ...
	jz	L03b0		;; 03a3: ca b0 03    ...
	rar			;; 03a6: 1f          .
	lxi	h,256-1		;; 03a7: 21 ff 00    ...
	jc	L03b0		;; 03aa: da b0 03    ...
	lxi	h,512-1		;; 03ad: 21 ff 01    ...
L03b0:	shld	L055a		;; 03b0: 22 5a 05    "Z.
L03b3:	mvi	a,1		;; 03b3: 3e 01       >.
	sta	fdccmd+cmdR	;; 03b5: 32 66 05    2f.
	call	seek		;; 03b8: cd ec 08    ...
L03bb:	call	write		;; 03bb: cd d1 06    ...
	rnz			;; 03be: c0          .
	lhld	L055a		;; 03bf: 2a 5a 05    *Z.
	mov	c,l		;; 03c2: 4d          M
	mov	b,h		;; 03c3: 44          D
	inx	b		;; 03c4: 03          .
	lhld	L055c		;; 03c5: 2a 5c 05    *\.
	dad	b		;; 03c8: 09          .
	shld	L055c		;; 03c9: 22 5c 05    "\.
	lda	fdccmd+cmdR	;; 03cc: 3a 66 05    :f.
	inr	a		;; 03cf: 3c          <
	sta	fdccmd+cmdR	;; 03d0: 32 66 05    2f.
	lxi	h,fdcprm+1	; EOT (SPT)
	mov	c,m		;; 03d6: 4e          N
	inr	c		;; 03d7: 0c          .
	cmp	c		;; 03d8: b9          .
	jnz	L03bb		;; 03d9: c2 bb 03    ...
	; patch area for 5"
	nop			;; 03dc: 00          .
	nop			;; 03dd: 00          .
	nop			;; 03de: 00          .
	nop			;; 03df: 00          .
	nop			;; 03e0: 00          .
	nop			;; 03e1: 00          .
	nop			;; 03e2: 00          .
	nop			;; 03e3: 00          .
	nop			;; 03e4: 00          .
	mvi	c,1		;; 03e5: 0e 01       ..
L03e7:	lda	fdccmd+cmdC	;; 03e7: 3a 64 05    :d.
	cmp	c		;; 03ea: b9          .
	jz	vf$sys		;; 03eb: ca f5 03    ...
	inr	a		;; 03ee: 3c          <
	sta	fdccmd+cmdC	;; 03ef: 32 64 05    2d.
	jmp	L03b3		;; 03f2: c3 b3 03    ...

vf$sys:	lxi	h,vbuf		;; 03f5: 21 00 50    ..P
	shld	L055c		;; 03f8: 22 5c 05    "\.
	call	fpyhom		;; 03fb: cd db 08    ...
	call	rdsys1		;; 03fe: cd 52 03    .R.
	lhld	L055a		;; 0401: 2a 5a 05    *Z.
	inx	h		;; 0404: 23          #
	dad	h		;; 0405: 29          )
	mov	c,l		;; 0406: 4d          M
	mov	b,h		;; 0407: 44          D
	lxi	h,buffer	;; 0408: 21 00 10    ...
	lxi	d,vbuf		;; 040b: 11 00 50    ..P
L040e:	ldax	d		;; 040e: 1a          .
	cmp	m		;; 040f: be          .
	jnz	L041c		;; 0410: c2 1c 04    ...
	inx	h		;; 0413: 23          #
	inx	d		;; 0414: 13          .
	dcx	b		;; 0415: 0b          .
	mov	a,b		;; 0416: 78          x
	ora	c		;; 0417: b1          .
	jnz	L040e		;; 0418: c2 0e 04    ...
	ret			;; 041b: c9          .

L041c:	call	msgout		;; 041c: cd 17 05    ...
	db	'\\VERIFY ERROR',BEL,'$'
	xra	a		;; 042f: af          .
	inr	a		;; 0430: 3c          <
	ret			;; 0431: c9          .

L0432:	call	msgout		;; 0432: cd 17 05    ...
	db	'\\Load system disk A: and type (CR)$'
	call	conin		;; 0459: cd ac 04    ...
	mvi	a,CSCR		;; 045c: 3e 18       >.
	call	conout		;; 045e: cd 9d 04    ...
	di			;; 0461: f3          .
	call	specif		;; 0462: cd 0f 09    ...
	lhld	L0554		;; 0465: 2a 54 05    *T.
	xchg			;; 0468: eb          .
	lhld	L0552		;; 0469: 2a 52 05    *R.
	xchg			;; 046c: eb          .
	mov	m,e		;; 046d: 73          s
	inx	h		;; 046e: 23          #
	mov	m,d		;; 046f: 72          r
	ei			;; 0470: fb          .
	jmp	cpm		;; 0471: c3 00 00    ...

os$err:	call	msgout		;; 0474: cd 17 05    ...
	db	CSCR,BEL,'\WRONG SYSTEM, TRY ANOTHER ',21h,'\$'
	jmp	cpm		;; 0497: c3 00 00    ...

conech:	call	conin		;; 049a: cd ac 04    ...
conout:	push	psw		;; 049d: f5          .
	push	b		;; 049e: c5          .
	push	d		;; 049f: d5          .
	push	h		;; 04a0: e5          .
	mov	e,a		;; 04a1: 5f          _
	mvi	c,006h		;; 04a2: 0e 06       ..
	call	bdos		;; 04a4: cd 05 00    ...
	pop	h		;; 04a7: e1          .
	pop	d		;; 04a8: d1          .
	pop	b		;; 04a9: c1          .
	pop	psw		;; 04aa: f1          .
	ret			;; 04ab: c9          .

conin:	push	b		;; 04ac: c5          .
	push	d		;; 04ad: d5          .
	push	h		;; 04ae: e5          .
L04af:	mvi	c,006h		;; 04af: 0e 06       ..
	mvi	e,0ffh		;; 04b1: 1e ff       ..
	call	bdos		;; 04b3: cd 05 00    ...
	ora	a		;; 04b6: b7          .
	jz	L04af		;; 04b7: ca af 04    ...
	pop	h		;; 04ba: e1          .
	pop	d		;; 04bb: d1          .
	pop	b		;; 04bc: c1          .
	cpi	061h		;; 04bd: fe 61       .a
	rc			;; 04bf: d8          .
	cpi	07bh		;; 04c0: fe 7b       .{
	rnc			;; 04c2: d0          .
	sui	020h		;; 04c3: d6 20       . 
	ret			;; 04c5: c9          .

	push	b		;; 04c6: c5          .
	push	d		;; 04c7: d5          .
	push	h		;; 04c8: e5          .
	mvi	c,006h		;; 04c9: 0e 06       ..
	mvi	e,0ffh		;; 04cb: 1e ff       ..
	call	bdos		;; 04cd: cd 05 00    ...
	pop	h		;; 04d0: e1          .
	pop	d		;; 04d1: d1          .
	pop	b		;; 04d2: c1          .
	ora	a		;; 04d3: b7          .
	rz			;; 04d4: c8          .
	cpi	003h		;; 04d5: fe 03       ..
	rnz			;; 04d7: c0          .
	call	msgout		;; 04d8: cd 17 05    ...
	db	'\Break program execution (Y/N)? $'
	call	conin		;; 04fc: cd ac 04    ...
	cpi	'Y'		;; 04ff: fe 59       .Y
	jz	L050d		;; 0501: ca 0d 05    ...
	call	msgout		;; 0504: cd 17 05    ...
	db	'No$'
	jmp	L0529		;; 050a: c3 29 05    .).

L050d:	call	msgout		;; 050d: cd 17 05    ...
	db	'Yes$'
	jmp	L018c		;; 0514: c3 8c 01    ...

msgout:	xthl			;; 0517: e3          .
	mov	a,m		;; 0518: 7e          ~
	inx	h		;; 0519: 23          #
	cpi	'$'		;; 051a: fe 24       .$
	xthl			;; 051c: e3          .
	rz			;; 051d: c8          .
	cpi	'\'		;; 051e: fe 5c       .\
	cnz	conout		;; 0520: c4 9d 04    ...
	cz	L0529		;; 0523: cc 29 05    .).
	jmp	msgout		;; 0526: c3 17 05    ...

L0529:	call	msgout		;; 0529: cd 17 05    ...
	db	CR,LF,'$'
	ret			;; 052f: c9          .

L0530:	push	b		;; 0530: c5          .
	push	d		;; 0531: d5          .
	push	h		;; 0532: e5          .
	lxi	b,-10		;; 0533: 01 f6 ff    ...
	lxi	d,-1		;; 0536: 11 ff ff    ...
L0539:	dad	b		;; 0539: 09          .
	inx	d		;; 053a: 13          .
	jc	L0539		;; 053b: da 39 05    .9.
	lxi	b,10		;; 053e: 01 0a 00    ...
	dad	b		;; 0541: 09          .
	xchg			;; 0542: eb          .
	mov	a,h		;; 0543: 7c          |
	ora	l		;; 0544: b5          .
	cnz	L0530		;; 0545: c4 30 05    .0.
	mov	a,e		;; 0548: 7b          {
	adi	'0'		;; 0549: c6 30       .0
	call	conout		;; 054b: cd 9d 04    ...
	pop	h		;; 054e: e1          .
	pop	d		;; 054f: d1          .
	pop	b		;; 0550: c1          .
	ret			;; 0551: c9          .

L0552:	db	0,0
L0554:	db	0,0
L0556:	db	0
L0557:	db	5
L0558:	db	0
	db	3
L055a:	db	0,0
L055c:	db	0,0
L055e:	db	0,0
L0560:	db	0
L0561:	db	0

fdccmd:	db	0	; FDC cmd
	db	0	; HDS, DS1, DS0
	db	0	; (o) C
	db	0	; (o) H
	db	1	; (o) R
; FDC param buffer
fdcprm:	db	0	; N (format)
	db	0	; EOT
	db	0	; GPL
	db	0	; DTL if N==0
	db	0	; READ cmd
	db	0	; WRITE cmd

; 8" disk formats
fdp8fm1: db	1	; 26x256
	db	26
	db	14
	db	255
	db	46h,45h

fdp8fm2: db	2	; 16x512
	db	16
	db	14
	db	255
	db	46h,45h

fdp8fm0: db	0	; 26x128
	db	26
	db	7
	db	128
	db	6,5	; read/write commands

L057f:	db	0,0
L0581:	db	0,0,0,0,0
L0586:	db	0
	; 64 bytes for stack...
	db	0a1h,6,0cdh,'.',0,0eh,' ',0cdh,15h,0,0cdh,15h,0,0cdh,';',3
	db	0cdh,0a3h,2,'W',21h,'E',5,1,11h,0,0beh,0cah,0fdh,4,'#',0dh
	db	0c2h,0a1h,3,0eh,0ah,0beh,0cah,0e9h,4,'#',0dh,0c2h,0ach,3,0eh
	db	6,0beh,0cah,0ceh,4,'#',0dh,0c2h,0b7h,3,0e6h,0c0h,0feh,'@'
	db	0cah,0b4h,4
stack:	ds	0

fpybeg:	push	psw		;; 05c7: f5          .
L05c8:	in	040h		;; 05c8: db 40       .@
	ani	01fh		;; 05ca: e6 1f       ..
	jnz	L05c8		;; 05cc: c2 c8 05    ...
	pop	psw		;; 05cf: f1          .
fpyout:	push	psw		;; 05d0: f5          .
L05d1:	in	040h		;; 05d1: db 40       .@
	ral			;; 05d3: 17          .
	jnc	L05d1		;; 05d4: d2 d1 05    ...
	ral			;; 05d7: 17          .
	jc	L05ec		;; 05d8: da ec 05    ...
	pop	psw		;; 05db: f1          .
	out	041h		;; 05dc: d3 41       .A
	ret			;; 05de: c9          .

L05df:	in	040h		;; 05df: db 40       .@
	ral			;; 05e1: 17          .
	jnc	L05df		;; 05e2: d2 df 05    ...
	ral			;; 05e5: 17          .
	jnc	L05ed		;; 05e6: d2 ed 05    ...
	in	041h		;; 05e9: db 41       .A
	ret			;; 05eb: c9          .

L05ec:	pop	psw		;; 05ec: f1          .
L05ed:	call	msgout		;; 05ed: cd 17 05    ...
	db	'\FDC ERROR, HARDWARE RESET REQUIRED',BEL,'$'
	di			;; 0615: f3          .
L0616:	jmp	L0616		;; 0616: c3 16 06    ...

fpycmd:	di			;; 0619: f3          .
	mov	a,m		;; 061a: 7e          ~
	call	fpybeg		;; 061b: cd c7 05    ...
L061e:	inx	h		;; 061e: 23          #
	mov	a,m		;; 061f: 7e          ~
	call	fpyout		;; 0620: cd d0 05    ...
	dcr	c		;; 0623: 0d          .
	jnz	L061e		;; 0624: c2 1e 06    ...
	ei			;; 0627: fb          .
	lxi	h,L057f		;; 0628: 21 7f 05    ...
L062b:	mov	a,m		;; 062b: 7e          ~
	ora	a		;; 062c: b7          .
	jz	L062b		;; 062d: ca 2b 06    .+.
	mvi	m,000h		;; 0630: 36 00       6.
	inx	h		;; 0632: 23          #
	mov	a,m		;; 0633: 7e          ~
	ani	0c0h		;; 0634: e6 c0       ..
	ret			;; 0636: c9          .

setfmt:	lda	L0556		;; 0637: 3a 56 05    :V.
	ora	a		;; 063a: b7          .
	jz	L0651		;; 063b: ca 51 06    .Q.
	rar			;; 063e: 1f          .
	lxi	h,26*256-1	;; 063f: 21 ff 19    ...
	lxi	d,fdp8fm1	;; 0642: 11 6d 05    .m.
	jc	setprm		;; 0645: da 57 06    .W.
	lxi	h,16*512-1	;; 0648: 21 ff 1f    ...
	lxi	d,fdp8fm2	;; 064b: 11 73 05    .s.
	jmp	setprm		;; 064e: c3 57 06    .W.

L0651:	lxi	h,26*128-1	;; 0651: 21 ff 0c    ...
	lxi	d,fdp8fm0	;; 0654: 11 79 05    .y.
setprm:	shld	L055a		;; 0657: 22 5a 05    "Z.
	lxi	h,fdcprm	;; 065a: 21 67 05    .g.
	mvi	b,6		;; 065d: 06 06       ..
L065f:	ldax	d		;; 065f: 1a          .
	mov	m,a		;; 0660: 77          w
	inx	h		;; 0661: 23          #
	inx	d		;; 0662: 13          .
	dcr	b		;; 0663: 05          .
	jnz	L065f		;; 0664: c2 5f 06    ._.
	ret			;; 0667: c9          .

getfmt:	call	fpyhom		;; 0668: cd db 08    ...
	xra	a		;; 066b: af          .
	sta	L0556		;; 066c: 32 56 05    2V.
	lxi	h,128-1		;; 066f: 21 7f 00    ...
	lxi	d,fdp8fm0	;; 0672: 11 79 05    .y.
	call	setprm		;; 0675: cd 57 06    .W.
	call	rdadr		;; 0678: cd f6 08    ...
	rz			;; 067b: c8          .
	mvi	a,001h		;; 067c: 3e 01       >.
	sta	L0556		;; 067e: 32 56 05    2V.
	lxi	h,256-1		;; 0681: 21 ff 00    ...
	lxi	d,fdp8fm1	;; 0684: 11 6d 05    .m.
	call	setprm		;; 0687: cd 57 06    .W.
	call	rdadr		;; 068a: cd f6 08    ...
	rz			;; 068d: c8          .
	mvi	a,002h		;; 068e: 3e 02       >.
	sta	L0556		;; 0690: 32 56 05    2V.
	lxi	h,512-1		;; 0693: 21 ff 01    ...
	lxi	d,fdp8fm2	;; 0696: 11 73 05    .s.
	call	setprm		;; 0699: cd 57 06    .W.
	call	rdadr		;; 069c: cd f6 08    ...
	rz			;; 069f: c8          .
	call	msgout		;; 06a0: cd 17 05    ...
	db	'\CANNOT DETERMINE DENSITY on disk $'
	call	L08ce		;; 06c6: cd ce 08    ...
	mvi	a,BEL		;; 06c9: 3e 07       >.
	call	conout		;; 06cb: cd 9d 04    ...
	xra	a		;; 06ce: af          .
	inr	a		;; 06cf: 3c          <
	ret			;; 06d0: c9          .

write:	lda	fdcprm+5	; WRITE cmd
	mov	h,a		;; 06d4: 67          g
	mvi	l,080h	; DMAC write cycle
	mvi	a,0ffh		;; 06d7: 3e ff       >.
	jmp	L06e3		;; 06d9: c3 e3 06    ...

read:	lda	fdcprm+4	; READ cmd
	mov	h,a		;; 06df: 67          g
	mvi	l,040h	; DMAC read cycle
	xra	a		;; 06e2: af          .
L06e3:	sta	L0560		;; 06e3: 32 60 05    2`.
	shld	L0561		;; 06e6: 22 61 05    "a.
	xra	a		;; 06e9: af          .
	sta	L0558		;; 06ea: 32 58 05    2X.
	mvi	a,00ah		;; 06ed: 3e 0a       >.
	sta	L0557		;; 06ef: 32 57 05    2W.
L06f2:	lxi	h,L0561		;; 06f2: 21 61 05    .a.
	mov	a,m		;; 06f5: 7e          ~
	inx	h		;; 06f6: 23          #
	push	h		;; 06f7: e5          .
	push	psw		;; 06f8: f5          .
	di			;; 06f9: f3          .
	lhld	L055a		;; 06fa: 2a 5a 05    *Z.
	mov	a,l		;; 06fd: 7d          }
	out	033h		;; 06fe: d3 33       .3
	pop	psw		;; 0700: f1          .
	ora	h		;; 0701: b4          .
	out	033h		;; 0702: d3 33       .3
	lhld	L055c		;; 0704: 2a 5c 05    *\.
	mov	a,l		;; 0707: 7d          }
	out	032h		;; 0708: d3 32       .2
	mov	a,h		;; 070a: 7c          |
	out	032h		;; 070b: d3 32       .2
	mvi	a,0e6h		;; 070d: 3e e6       >.
	out	038h		;; 070f: d3 38       .8
	ei			;; 0711: fb          .
	pop	h		;; 0712: e1          .
	mvi	c,008h		;; 0713: 0e 08       ..
	call	fpycmd		;; 0715: cd 19 06    ...
	rz			;; 0718: c8          .
	lxi	d,L06f2		;; 0719: 11 f2 06    ...
	push	d		;; 071c: d5          .
	mov	a,m		;; 071d: 7e          ~
	ani	018h		;; 071e: e6 18       ..
	jnz	L0883		;; 0720: c2 83 08    ...
	inx	h		;; 0723: 23          #
	inx	h		;; 0724: 23          #
	mov	a,m		;; 0725: 7e          ~
	ani	010h		;; 0726: e6 10       ..
	jz	L074d		;; 0728: ca 4d 07    .M.
	lda	L0558		;; 072b: 3a 58 05    :X.
	ora	a		;; 072e: b7          .
	jnz	L074d		;; 072f: c2 4d 07    .M.
	cma			;; 0732: 2f          /
	sta	L0558		;; 0733: 32 58 05    2X.
	lda	fdccmd		;; 0736: 3a 62 05    :b.
	push	psw		;; 0739: f5          .
	lda	fdccmd+cmdC	;; 073a: 3a 64 05    :d.
	push	psw		;; 073d: f5          .
	call	home		;; 073e: cd de 08    ...
	pop	psw		;; 0741: f1          .
	sta	fdccmd+cmdC	;; 0742: 32 64 05    2d.
	call	seek		;; 0745: cd ec 08    ...
	pop	psw		;; 0748: f1          .
	sta	fdccmd		;; 0749: 32 62 05    2b.
	ret			;; 074c: c9          .

L074d:	lda	L0557		;; 074d: 3a 57 05    :W.
	dcr	a		;; 0750: 3d          =
	sta	L0557		;; 0751: 32 57 05    2W.
	rnz			;; 0754: c0          .
	pop	d		;; 0755: d1          .
	lxi	h,L0581		;; 0756: 21 81 05    ...
	lda	L0560		;; 0759: 3a 60 05    :`.
	ora	a		;; 075c: b7          .
	jz	L076f		;; 075d: ca 6f 07    .o.
	call	msgout		;; 0760: cd 17 05    ...
	db	CR,CEOL,'WRITE $'
	jmp	L077a		;; 076c: c3 7a 07    .z.

L076f:	call	msgout		;; 076f: cd 17 05    ...
	db	CR,CEOL,'READ $'
L077a:	mov	a,m		;; 077a: 7e          ~
	ani	080h		;; 077b: e6 80       ..
	jz	L0790		;; 077d: ca 90 07    ...
	call	msgout		;; 0780: cd 17 05    ...
	db	'end of track$'
L0790:	mov	a,m		;; 0790: 7e          ~
	ani	020h		;; 0791: e6 20       . 
	jz	L07b7		;; 0793: ca b7 07    ...
	inx	h		;; 0796: 23          #
	mov	a,m		;; 0797: 7e          ~
	dcx	h		;; 0798: 2b          +
	ani	020h		;; 0799: e6 20       . 
	jz	L07ad		;; 079b: ca ad 07    ...
	call	msgout		;; 079e: cd 17 05    ...
	db	'data CRC$'
	jmp	L07b7		;; 07aa: c3 b7 07    ...

L07ad:	call	msgout		;; 07ad: cd 17 05    ...
	db	'ID CRC$'
L07b7:	mov	a,m		;; 07b7: 7e          ~
	ani	004h		;; 07b8: e6 04       ..
	jz	L07d1		;; 07ba: ca d1 07    ...
	call	msgout		;; 07bd: cd 17 05    ...
	db	'sector not found$'
L07d1:	mov	a,m		;; 07d1: 7e          ~
	ani	002h		;; 07d2: e6 02       ..
	jz	L07e2		;; 07d4: ca e2 07    ...
	call	msgout		;; 07d7: cd 17 05    ...
	db	'protect$'
L07e2:	mov	a,m		;; 07e2: 7e          ~
	ani	001h		;; 07e3: e6 01       ..
	jz	L0811		;; 07e5: ca 11 08    ...
	inx	h		;; 07e8: 23          #
	mov	a,m		;; 07e9: 7e          ~
	ani	001h		;; 07ea: e6 01       ..
	jz	L07fa		;; 07ec: ca fa 07    ...
	call	msgout		;; 07ef: cd 17 05    ...
	db	'data$'
	jmp	L0800		;; 07f7: c3 00 08    ...

L07fa:	call	msgout		;; 07fa: cd 17 05    ...
	db	'ID$'
L0800:	call	msgout		;; 0800: cd 17 05    ...
	db	' address mark$'
L0811:	call	msgout		;; 0811: cd 17 05    ...
	db	' ERROR on disk $'
	call	L08ce		;; 0824: cd ce 08    ...
	call	L0832		;; 0827: cd 32 08    .2.
	mvi	a,BEL		;; 082a: 3e 07       >.
	call	conout		;; 082c: cd 9d 04    ...
	xra	a		;; 082f: af          .
	inr	a		;; 0830: 3c          <
	ret			;; 0831: c9          .

L0832:	mvi	h,000h		;; 0832: 26 00       &.
	call	msgout		;; 0834: cd 17 05    ...
	db	' - bad sector $'
	lda	fdccmd+cmdR	;; 0846: 3a 66 05    :f.
	mov	l,a		;; 0849: 6f          o
	call	L0530		;; 084a: cd 30 05    .0.
	call	msgout		;; 084d: cd 17 05    ...
	db	' on track $'
	lda	fdccmd+cmdC	;; 085b: 3a 64 05    :d.
	mov	l,a		;; 085e: 6f          o
	call	L0530		;; 085f: cd 30 05    .0.
	lhld	L055e		;; 0862: 2a 5e 05    *^.
	inx	h		;; 0865: 23          #
	shld	L055e		;; 0866: 22 5e 05    "^.
	ret			;; 0869: c9          .

fpyrdy:	di			;; 086a: f3          .
	mvi	a,004h	; SENSE drive status
	call	fpybeg		;; 086d: cd c7 05    ...
	lda	fdccmd+cmdDS	;; 0870: 3a 63 05    :c.
	call	fpyout		;; 0873: cd d0 05    ...
	call	L05df		;; 0876: cd df 05    ...
	ei			;; 0879: fb          .
	ani	020h		;; 087a: e6 20       . 
	rnz			;; 087c: c0          .
	call	L0883		;; 087d: cd 83 08    ...
	jmp	fpyrdy		;; 0880: c3 6a 08    .j.

L0883:	call	msgout		;; 0883: cd 17 05    ...
	db	'\Disk $'
	call	L08ce		;; 088d: cd ce 08    ...
	call	msgout		;; 0890: cd 17 05    ...
	db	' not ready, type (CR) to continue',BEL,'$'
	call	conin		;; 08b6: cd ac 04    ...
	cpi	CTLC		;; 08b9: fe 03       ..
	jz	L018c		;; 08bb: ca 8c 01    ...
	ret			;; 08be: c9          .

	call	msgout		;; 08bf: cd 17 05    ...
	db	CR,CEOL,'$'
	call	msgout		;; 08c5: cd 17 05    ...
	db	'Disk $'
L08ce:	lda	fdccmd+cmdDS	;; 08ce: 3a 63 05    :c.
	adi	'A'		;; 08d1: c6 41       .A
	call	conout		;; 08d3: cd 9d 04    ...
	mvi	a,':'		;; 08d6: 3e 3a       >:
	jmp	conout		;; 08d8: c3 9d 04    ...

fpyhom:	call	fpyrdy		;; 08db: cd 6a 08    .j.
home:	xra	a		;; 08de: af          .
	sta	fdccmd+cmdC	;; 08df: 32 64 05    2d.
	lxi	h,fdccmd	;; 08e2: 21 62 05    .b.
	mvi	m,007h	; RECALIBRATE (home)
	mvi	c,2-1		;; 08e7: 0e 01       ..
	jmp	fpycmd		;; 08e9: c3 19 06    ...

seek:	lxi	h,fdccmd	;; 08ec: 21 62 05    .b.
	mvi	m,00fh	; SEEK
	mvi	c,3-1		;; 08f1: 0e 02       ..
	jmp	fpycmd		;; 08f3: c3 19 06    ...

rdadr:	lda	fdcprm+4	; read cmd
	ani	040h		;; 08f9: e6 40       .@
	ori	00ah	; READ ID
	lxi	h,fdccmd	;; 08fd: 21 62 05    .b.
	mov	m,a		;; 0900: 77          w
	mvi	c,2-1		;; 0901: 0e 01       ..
	call	fpycmd		;; 0903: cd 19 06    ...
	rnz			;; 0906: c0          .
	lda	L0586		;; 0907: 3a 86 05    :..
	lxi	h,L0556		;; 090a: 21 56 05    .V.
	cmp	m		;; 090d: be          .
	ret			;; 090e: c9          .

; There are no clear "right" values:
; TPD 8" BIOS:   SRT=6,  HUT=15, HLT=23
; Jr. 8" SYSGEN: SRT=4,  HUT=15, HLT=31
; Jr. 8" BIOS:   does not specify
; TPD 5" BIOS:   SRT=12, HUT=15, HLT=1
; Jr. 5" ROM:    SRT=0,  HUT=15, HLT=19
specif:	di			;; 090f: f3          .
	mvi	a,003h	; SPECIFY
	call	fpybeg		;; 0912: cd c7 05    ...
	mvi	a,04fh	; SRT=4, HUT=15
	call	fpyout		;; 0917: cd d0 05    ...
	mvi	a,03eh	; HLT=31, ND=0
	call	fpyout		;; 091c: cd d0 05    ...
	ei			;; 091f: fb          .
	xra	a		;; 0920: af          .
	sta	L057f		;; 0921: 32 7f 05    2..
	ret			;; 0924: c9          .

L0925:	push	psw		;; 0925: f5          .
	push	h		;; 0926: e5          .
	lxi	h,L057f		;; 0927: 21 7f 05    ...
	in	040h		;; 092a: db 40       .@
	ani	010h		;; 092c: e6 10       ..
	jnz	L0951		;; 092e: c2 51 09    .Q.
	mvi	a,008h		;; 0931: 3e 08       >.
	call	fpyout		;; 0933: cd d0 05    ...
	call	L05df		;; 0936: cd df 05    ...
	inx	h		;; 0939: 23          #
	mov	m,a		;; 093a: 77          w
	ani	0c0h		;; 093b: e6 c0       ..
	cpi	080h		;; 093d: fe 80       ..
	jz	L0960		;; 093f: ca 60 09    .`.
	call	L05df		;; 0942: cd df 05    ...
	mov	a,m		;; 0945: 7e          ~
	ani	020h		;; 0946: e6 20       . 
	jz	L0960		;; 0948: ca 60 09    .`.
	dcx	h		;; 094b: 2b          +
	mvi	m,001h		;; 094c: 36 01       6.
	jmp	L0960		;; 094e: c3 60 09    .`.

L0951:	mvi	m,001h		;; 0951: 36 01       6.
	push	b		;; 0953: c5          .
	mvi	b,007h		;; 0954: 06 07       ..
L0956:	inx	h		;; 0956: 23          #
	call	L05df		;; 0957: cd df 05    ...
	mov	m,a		;; 095a: 77          w
	dcr	b		;; 095b: 05          .
	jnz	L0956		;; 095c: c2 56 09    .V.
	pop	b		;; 095f: c1          .
L0960:	pop	h		;; 0960: e1          .
	pop	psw		;; 0961: f1          .
	ei			;; 0962: fb          .
	reti			;; 0963: ed 4d       .M

	db	0e7h,0ah,0abh,0bh,0abh,0bh,0e5h,0d5h,0c5h,0afh,'2[',0,0eh
	db	0fh,11h,'\',0,0cdh,0a2h,6,0c1h,0d1h,0e1h,0c9h,0cdh,93h,9
	db	0d2h,0abh,0bh,0cdh,90h,0ch,'=',0c2h,0abh,0bh,0cdh,'f',0ch,'"'
	db	0ch,0,0cdh,9,0,0c3h,0feh,6,0cdh,93h,9,0d2h,0abh,0bh,0cdh,90h
	db	0ch,0cah,0bbh,7,0cdh,'f',0ch,'"',0ch,0,'=',0cah,0bbh,7,0cdh
	db	'f',0ch,'"',0eh,0,'=',0c2h,0abh,0bh,0afh,0c3h,0bdh,7,'>',0ch
	db	'2',10h,0,0cdh,6,0,0c3h,0feh,6,0cdh,90h,0ch,0cah,0e5h,7,0cdh
	db	'f',0ch,0dah,0d5h,7,'"]',0fh,0e6h,7fh,'=',0cah,0e5h,7,0cdh
	db	'f',0ch,'=',0c2h,0abh,0bh,0c3h,0f0h,7,'*]',0fh,'}',0e6h,0f0h
	db	'o',11h,0bfh,0,19h,'"_',0fh,0cdh,15h,0ch,0cdh,1fh,0ch,0c2h
	db	0feh,6,'*]',0fh,'"'
	end
