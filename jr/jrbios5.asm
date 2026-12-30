; Junior (not -80) BIOS
; This is the version for 5.25" Floppies
;
; This uses a "guard" page below CCP to prevent normal overwrite of BDOS and CCP
; by transient programs, giving a faster warm boot (and not requiring a diskette).

; ESC 1 <col> <lin>	direct cursor addr
; ESC 2			toggle mode bit 7
; ESC 8			toggle mode bit 5
; ESC 9			toggle mode bit 6
; ESC V <chr>		raw put of <chr> to screen
; ESC I			(re-)init CRT? (terminal reset)

VERS	equ	262

	maclib	z80

cpm	equ	0000h
iobyte	equ	0003h
defdsk	equ	0004h
bdos	equ	0005h
tpa	equ	0100h

nulc	equ	0
ctlC	equ	3
bel	equ	7
bs	equ	8
lf	equ	10
cr	equ	13
xon	equ	17
xoff	equ	19
ctlU	equ	21
ctlV	equ	22
ctlW	equ	23
ctlX	equ	24
ctlY	equ	25
ctlZ	equ	26
esc	equ	27

; I/O ports
PORT	equ	00h
SIO	equ	10h	; Z80-SIO/0
CTCX	equ	20h	; Z80-CTC (baud gen)
CTCY	equ	24h	; Z80-CTC (misc)
DMA	equ	30h	; I8257
FLP	equ	40h	; I8272
PIO	equ	50h	; Z80-PIO (KBD: A)
CRT	equ	60h	; I8275

; System port input
; 0100 = invert LPT out
; 1000 = wait for LPT ACK during STB?

; System port output
; 1xxx = STB LPT
; x0xx = beep?
; xx?x
; xxx1 = RAM at 0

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
ccppg	equ	bdospg-0800h
gardpg	equ	ccppg-0100h

bdose	equ	bdospg+6
garde	equ	gardpg+6

; areas in CCP that will be patched
ccp1	equ	ccppg+7		; zero 129 bytes
ccp2	equ	ccppg+0799h	; set to 0d382h
ccp3	equ	ccppg+07b8h	; zero 72 bytes
bdos1	equ	bdospg+030ah	; zero 61 bytes

	jmp	cboot
wboote:	jmp	wboot
	jmp	const
	jmp	conin
	jmp	conout
	jmp	lstout
	jmp	punout
	jmp	rdrin
	jmp	home
	jmp	seldsk
	jmp	settrk
	jmp	setsec
	jmp	setdma
	jmp	read
	jmp	write
	jmp	lstst
	jmp	sectrn
	; end of standard CP/M BIOS API

	; "public" BIOS extensions (offset to wboot)
	dw	Le684	; (+48) I/O redirection table
	db	'jr. '
	db	((VERS/100) MOD 10)+'0'
	db	'.'
	db	((VERS/10) MOD 10)+'0'	; wboote+56
	db	'/'
	db	(VERS MOD 10)+'0'
	db	'm'	; wboote+59 ; 5" drive indicator
	db	'A'	; wboote+60 ; 5" 40-track indicator
	db	0,0

	; 0x42, wboote+63
	jmp	drvsts	; (+63) FDC SENSE command, C=drive
	jmp	nulfnc
	jmp	Ledbc	; (+69) "alt" CON: status
	jmp	nulfnc
	jmp	nulfnc
	jmp	nulfnc
	jmp	tt2out	; (+81)
	jmp	tt2in	; (+84)
	jmp	nulfnc
	jmp	nulfnc

; interrupt vectors - 0x60, wboote+93 - aligned on 16-bytes
intvec:
; SIO interrupts
Le660:	dw	nulint	; chB TxE
	dw	tt2mdm	; chB modem/status
	dw	tt2rxa	; chB RxA
	dw	tt2spc	; chB Spcl Rcv
	dw	nulint	; chA TxE
	dw	tt1mdm	; chA modem/status
	dw	tt1rxa	; chA RxA
	dw	tt1spc	; chA Spcl Rcv

	; addr must be xxx000b
Le670:	dw	nulint	; CTCX ch0
	dw	nulint	; CTCX ch1
	dw	nulint	; CTCX ch2
	dw	nulint	; CTCX ch3

	; addr must be xxx000b
Le678:	dw	nulint	; CTCY ch0
	dw	nulint	; CTCY ch1
	dw	nulint	; CTCY ch2 - CRTC intr
Le67e:	dw	fpyint	; CTCY ch3 - FDC intr

Le680:	dw	kbdint	; PIO chA - keyboard
	dw	nulint	; PIO chB - not used

Le684:	dw	Led41	; CON: input
	dw	Led49	; CON: output
	dw	Led69	; CON: (input) status
	dw	Led51	; RDR: (input)
	dw	Led59	; PUN: (output)
	dw	Led61	; LST: (output)
	dw	-1
	dw	Lf773	; PIO (A/B) config area

gardp:	dw	garde	; ??? - used for JMP 5
	dw	Le660
	dw	nulfnc
	dw	Led71
	dw	wbhooks
	dw	screen
	db	0
	db	0,0,0

cboot:	lxi	h,0$10111101b
	shld	iobyte	; also defdsk=0
wboot:	lxi	sp,tpa
	; reset XDPH bytes
	lxi	h,dphtab+16
	lxi	d,17
	mvi	a,4
Le6b5:	mvi	m,0ffh
	dad	d
	dcr	a
	jnz	Le6b5
	; A == 0
	; since CCP not reloaded, reset it
	lxi	d,ccp1
	mvi	c,129
	call	memset
	lxi	h,0d382h
	shld	ccp2
	lxi	d,ccp3
	mvi	c,72
	call	memset
	lxi	d,bdos1
	mvi	c,61
	call	memset
	;
	cma	; 0ffh
	sta	curfmt
	di
	mvi	a,0c3h
	sta	cpm
	lxi	h,wboote
	shld	cpm+1
	sta	bdos
	; this stub prevents CCP from being overwritten...
	lhld	gardp
	shld	bdos+1
	mvi	m,0c3h
	inx	h
	mvi	m,low bdose
	inx	h
	mvi	m,high bdose
	;
	lxi	h,fifo1
	shld	ff1out
	shld	ff1in
	lxi	h,fifo2
	shld	ff2out
	shld	ff2in
	xra	a
	sta	ff1cnt
	sta	ff2cnt
	sta	ttflgs
	sta	wrting
	lxi	h,wbhooks
	mov	a,m
	inx	h
Le71f:	stc
	cmc
	rar
	push	psw
	push	h
	cc	callihl
	pop	h
	pop	psw
	inx	h
	inx	h
	ora	a
	jnz	Le71f
	lda	defdsk
	mov	c,a
	ei
	jmp	ccppg

; call *(HL)
callihl:
	mov	e,m
	inx	h
	mov	d,m
	push	d
nulfnc:	ret

; C=new dsk (0-4), E=login bit
seldsk:	mov	a,c
	cpi	4
	lxi	h,0
	jc	Le74a
	xra	a
	sta	defdsk
	ret
; C=new dsk (0-4), A=C
Le74a:	mov	b,e	; save login bit in B
	sta	curdrv
	lxi	d,dphtab
	add	a
	add	a
	add	a
	add	a
	add	c	; *17
	mov	l,a
	dad	d
	shld	curdph
	mov	a,b	; login bit
	rrc
	jnc	Le776	; not first time...
	; login drive
	push	h
	lxi	d,16
	dad	d	; extension byte (format)
	mov	a,m
	sta	drvfmt
	inr	a	; if 0ffh, ZR is set
	pop	h
	rnz		; was not 0ffh
Le76c:	call	buffls
	call	setdrv
	lhld	curdph
	ret

Le776:	mvi	a,0ffh
	sta	drvfmt
	jmp	Le76c

setdrv:	lda	curdrv
	mov	e,a
	mvi	d,0
	lda	fdcbuf+0	; old DS1/DS0
	cmp	e
	jz	Le7a2
	; different drive - do select
	push	d
	lxi	h,tracks
	mov	e,a
	dad	d
	lda	fdcbuf+1	; C
	mov	m,a	; save old drive track num
	lxi	h,tracks
	pop	d
	dad	d
	mov	a,m	; restore new drive track num
	sta	fdcbuf+1
	mov	a,e
	sta	fdcbuf+0	; new DS1/DS0 value
Le7a2:	lda	drvfmt
	cpi	0ffh
	jz	Le7d2	; format unknown
setfmt:	lxi	h,curfmt
	cmp	m
	rz
	mov	m,a
	lxi	d,curfdp
	lxi	h,fdp5sd	; replaced with current format
	mvi	b,6
	ora	a
	jz	Le7c6
	lxi	h,fdp5dd
	rar
	jc	Le7c6
	lxi	h,fdp5xd
Le7c6:	mov	a,m
	stax	d
	inx	h
	inx	d
	dcr	b
	jnz	Le7c6
	shld	curdpbp	; pointer to fmt.dpb
	ret

; init for new drive/diskette
Le7d2:	xra	a
	sta	curtrk
	call	homdrv
	lxi	b,2	; check format on track 2...
	call	settrk
	call	seek
	xra	a
	call	setfmt	; format 0
	call	readid	; read ID off nearest sector
	jz	Le809	; format same?
	mvi	a,2
	call	setfmt	; format 2
	call	readid
	jz	Le809
	mvi	a,1
	call	setfmt	; format 1
	call	readid
	jz	Le809
	lxi	h,0
	shld	curdph
	ret

; got format...
Le809:	xra	a
	sta	curtrk
	call	homdrv
	; modify current DPH.DPB
	lhld	curdph
	lxi	d,10
	dad	d
	xchg		; DE=&dph.dpb
	lhld	curdpbp
	mov	a,m	;
	stax	d	; set new dpb
	inx	h
	inx	d
	mov	a,m
	stax	d
	lxi	h,5	;  DPH.X
	dad	d
	lda	curfmt
	mov	m,a
	sta	drvfmt
	ret

; read any sec hdr on track, check format (sec size)
readid:	lda	curfdp+5
	ani	040h	; get MFM bit
	ori	00ah	; READ ID command + MFM
	mov	b,a
	mvi	c,2-1
	call	fdccmd
	rnz
	lxi	h,fpyrsp+7
	lda	curfmt
	cmp	m
	ret

home:	lxi	b,0
settrk:	mov	h,b
	mov	l,c
	shld	curtrk
	ret

setsec:	mov	a,c
	sta	cursec
	ret

sectrn:	mov	a,c
	sta	curpsc
	lda	drvfmt
	ora	a
	jnz	Le860
	; fmt 0
	xchg
	dad	b
	mov	l,m
	ret

Le860:	rar
	jc	Le879
	; fmt 2
	lxi	h,trn5m2
	mov	a,c
	ora	a
	push	psw
	rar
	ora	a
	rar
	mov	c,a
	dad	b
	mov	a,m
	rlc
	rlc
	mov	c,a
	pop	psw
	ani	003h
	ora	c
	mov	l,a
	ret

	; fmt 1
Le879:	mvi	e,16	; 26 for 8"
	mov	a,c
	ora	a
	rar
	push	psw
	mov	c,a
	xra	a
Le881:	dcr	c
	jm	Le890
	adi	8	; 9 for 8"
	cmp	e
	jc	Le881
	sub	e
	inr	a	; not for 8"
	jmp	Le881
	; nop	; keep alignment for 8" (w/o "inr a")

Le890:	mov	c,a
	pop	psw
	mov	a,c
	ral
	mov	l,a
	ret

setdma:	mov	h,b
	mov	l,c
	shld	curdma
	ret

write:	mvi	a,001h
	jmp	Le8a4

read:	xra	a
	mvi	c,000h
; perform read/write operation
Le8a4:	sta	wrtflg
	mov	a,c
	sta	wrctxt
	lda	drvfmt
	ora	a
	jnz	Le8d1	; not SD
	call	buffls	; always flush for SD (no deblocking)
	call	setdrv
	call	seek
	lxi	h,128-1
	shld	dmacnt
	lda	cursec
	sta	fdcbuf+3
	lda	wrtflg
	ora	a
	jz	bufrd
	jmp	bufwr

; DD formats...
Le8d1:	lxi	h,256-1
	rar
	jc	Le8db
	; DD 512
	lxi	h,512-1
Le8db:	shld	dmacnt
	lda	wrtflg
	ora	a
	jz	Le961
	; disk write...
	lda	wrctxt
	cpi	002h
	jnz	Le90a
	call	getdpb
	inx	h
	inx	h
	inx	h
	mov	a,m
	inr	a	; rec/blk
	sta	recblk
	lda	curdrv
	sta	bufdrv
	lhld	curtrk
	shld	buftrk
	lda	curpsc
	sta	bufpsc
Le90a:	lda	recblk
	ora	a
	jz	Le961
	dcr	a
	sta	recblk
	lda	curdrv
	lxi	h,bufdrv
	cmp	m
	jnz	Le961
	lhld	curtrk
	xchg
	lhld	buftrk
	mov	a,d
	cmp	h
	jnz	Le961
	mov	a,e
	cmp	l
	jnz	Le961
	lda	curpsc
	lxi	h,bufpsc
	cmp	m
	jnz	Le961
	inr	m
	mov	a,m
	call	getdpb
	cmp	m	; DPB.SPT
	jc	Le94e
	xra	a
	sta	bufpsc
	lhld	buftrk
	inx	h	; next track
	shld	buftrk
Le94e:	xra	a
	sta	bufflg
	jmp	Le969

getdpb:	lhld	curdph
	lxi	d,10
	dad	d
	mov	e,m
	inx	h
	mov	d,m
	xchg
	ret

Le961:	xra	a	; BLM is 0ffh (BSH == 8)?
	sta	recblk
	inr	a
	sta	bufflg
Le969:	lda	drvfmt
	rar
	lda	cursec	; 0..N
	jc	Le975	; fmt1
	ora	a
	rar
Le975:	ora	a
	rar
	mvi	b,0
	inr	a	; 1-based phy sec nums
	mov	c,a
	lda	curdrv
	mov	l,a
	lda	fdcbuf
	cmp	l
	jnz	Le997	; diff drive
	lxi	h,curtrk
	lda	fdcbuf+1	; C (track)
	cmp	m
	jnz	Le997	; diff track
	lda	fdcbuf+3	; R (sector)
	cmp	c
	jz	Le9cc	; buffer is fresh
	; diff sector
; flush buffer if dirty, seek new track
Le997:	push	b
	call	buffls	; flush secbuf
	call	setdrv
	call	seek
	pop	b
	lxi	h,fdcbuf+3
	mov	m,c	; new R (sector)
	dcx	h
	mov	m,b	; new H (side) - always 0
	dcx	h
	dcx	h	; track already set
	mov	a,b
	rlc
	rlc
	mov	b,a
	mvi	a,003h
	ana	m
	ora	b
	mov	m,a	; HDS, DS1, DS0
	lda	bufflg
	ora	a
	jz	Le9cc
	lhld	curdma
	push	h
	lxi	h,secbuf
	shld	curdma
	call	bufrd
	pop	h
	shld	curdma
	rnz
Le9cc:	lda	drvfmt
	rar
	lda	cursec
	jc	Lea1f	; fmt1
	; fmt2
	ani	003h
	rrc
	rrc
	mov	l,a
	mvi	h,000h
	dad	h
	lxi	d,secbuf
Le9e1:	dad	d
	xchg
	lhld	curdma
	mvi	c,128
	lda	wrtflg
	ora	a
	jz	Le9f5
	mvi	a,001h
	sta	wrting
	xchg
Le9f5:	ldax	d
	mov	m,a
	inx	h
	inx	d
	dcr	c
	jnz	Le9f5
	lda	wrctxt
	cpi	001h
	mvi	a,000h
	rnz
	; flush buffer if about to write
buffls:	lxi	h,wrting
	mov	a,m
	mvi	m,000h
	ora	a
	rz	; reads end here
	lhld	curdma
	push	h
	lxi	h,secbuf
	shld	curdma
	call	bufwr
	pop	h
	shld	curdma
	ret

Lea1f:	ani	001h
	rrc
	mov	e,a
	mvi	d,000h
	lxi	h,secbuf
	jmp	Le9e1

; write operation
bufwr:	lda	curfdp+4	; FDC write cmd
	mov	b,a
	mvi	c,080h	; DMA write cycle
	mvi	a,1
	jmp	Lea3d

bufrd:	lda	curfdp+5	; FDC read cmd
	mov	b,a
	mvi	c,040h	; DMA read cycle
	xra	a
Lea3d:	sta	bufop
Lea40:	xra	a
	sta	err1st
	mvi	a,16
Lea46:	sta	retry
Lea49:	di
	lhld	dmacnt
	mov	a,l
	out	dma1tc
	mov	a,c
	ora	h
	out	dma1tc
	lhld	curdma
	mov	a,l
	out	dma1ad
	mov	a,h
	out	dma1ad
	mvi	a,0e6h	; AL, TCS, EW, EN2, EN1
	out	dma$mo
	ei
	push	b
	mvi	c,9-1
	call	fdccmd
	pop	b
	rz	; success
	push	b
	lda	fpyrsp+1
	ani	018h
	jz	Lea7a
	call	chkrdy
	pop	b
	jmp	Lea49

Lea7a:	lda	fpyrsp+3
	ani	010h
	jz	Lea93
	lda	err1st
	ora	a
	jnz	Lea93
	cma
	sta	err1st
	call	homdrv
	call	seek
Lea93:	pop	b
	lda	retry
	dcr	a
	jp	Lea46
	call	fpyerr	; "READ" or "WRITE"...
	lxi	h,fpyrsp+2
	mov	a,m
	ani	080h
	jz	Leab7
	call	msgout
	db	'end of track$'
Leab7:	mov	a,m
	ani	020h
	jz	Leade
	inx	h
	mov	a,m
	dcx	h
	ani	020h
	jz	Lead4
	call	msgout
	db	'data CRC$'
	jmp	Leade

Lead4:	call	msgout
	db	'ID CRC$'
Leade:	mov	a,m
	ani	004h
	jz	Leaf8
	call	msgout
	db	'sector not found$'
Leaf8:	mov	a,m
	ani	002h
	cnz	fpywpe
	mov	a,m
	ani	001h
	jz	Leb2d
	inx	h
	mov	a,m
	ani	001h
	jz	Leb16
	call	msgout
	db	'data$'
	jmp	Leb1c

Leb16:	call	msgout
	db	'ID$'
Leb1c:	call	msgout
	db	' address mark$'
Leb2d:	call	msgout
	db	' ERROR',cr,lf,'Continue,Ignore,Retry ? $'
	push	b
	call	conin
	push	psw
	mov	c,a
	call	conout
	call	msgout
	db	cr,lf,'$'
	pop	psw
	pop	b
	ani	11011111b	; toupper
	cpi	'I'
	jz	Leb71
	cpi	'R'
	jz	Lea40
lstst:	xra	a
	dcr	a
	ret

Leb71:	xra	a
	ret

chkrdy:	lda	fdcbuf+0
	push	b
	mov	c,a
	call	drvsts
	ani	020h
	pop	b
	rnz
	lda	fdcbuf+0
	adi	'A'
	sta	Leb8a+2
	call	msgout
Leb8a:	db	cr,lf,'A$'
	call	rdyerr
	jnz	chkrdy
	xra	a
	sta	defdsk
	jmp	cpm

rdyerr:	call	msgout
	db	': not ready',16h,cr,'$'
	call	conin
	cpi	003h
	ret

; floppy drive SENSE, C=drive num
drvsts:	di
	mvi	b,004h	; SENSE command
	call	fpyiot
	mov	b,c	; drive select
	call	fpyout
	call	fpyin
	ei
	ret

msgout:	xthl
	mov	a,m
	inx	h
	cpi	'$'
	xthl
	rz
	push	h
	push	d
	push	b
	mov	c,a
	call	conout
	pop	b
	pop	d
	pop	h
	jmp	msgout

fpyerr:	lda	bufop
	ora	a
	jz	Lebe9
	call	msgout
	db	cr,lf,'WRITE $'
	ret

Lebe9:	call	msgout
	db	cr,lf,'READ $'
	ret

fpywpe:	call	msgout
	db	'protect$'
	ret

homdrv:	xra	a
	sta	fdcbuf+1
	call	chkrdy
	mvi	b,007h	; RECALIBRATE command
	mvi	c,2-1
	jmp	fdccmd

seek:	lda	curtrk
	lxi	h,fdcbuf+1
	cmp	m
	rz		; no SEEK needed
	mov	m,a
	mvi	b,00fh	; SEEK command
	mvi	c,3-1
; FDC command
; B=cmd C=len-1
fdccmd:	lxi	h,fdcbuf
	di
	call	fpyiot
Lec23:	mov	b,m
	call	fpyout
	inx	h
	dcr	c
	jnz	Lec23
	ei
	lxi	h,fpyrsp
Lec30:	mov	a,m
	ora	a
	jz	Lec30
	mvi	m,000h
	inx	h
	mov	a,m
	ani	0c0h	; ST0 intr code (00=normal)
	ret

; Begin FDC command sequence.
; B=byte
fpyiot:	in	fpy$sts
	ani	01fh
	jnz	fpyiot
; Send a byte to FDC.
; B=byte
fpyout:	in	fpy$sts
	ral
	jnc	fpyout
	mov	a,b
	out	fpy$dat
	ret

fpyin:	in	fpy$sts
	ral
	jnc	fpyin
	in	fpy$dat
	ret

; FDC parameters for 5.25" disks
fdp5dd:	db	1	; 256B/sec
	db	16	; EOT (SPT)
	db	10	; GPL
	db	255	; DTL ignored
	db	45h	; MFM, WRITE
	db	46h	; MFM, READ
	dw	dpb5dd

fdp5xd:	db	2	; 512B/sec
	db	9	; EOT (SPT)
	db	10	; GPL
	db	255	; DTL ignored
	db	45h	; MFM, WRITE
	db	46h	; MFM, READ
	dw	dpb5xd

fdp5sd:	db	0	; see DTL
	db	16	; EOT (SPT)
	db	7	; GPL
	db	128	; DTL
	db	5	; (FM) WRITE
	db	6	; (FM) READ
	dw	dpb5sd

; DPHs for 4 drives
dphtab:	dw	trn5m0,0,0,0,dirbuf,0,csv0,alv0
	db	0ffh
	dw	trn5m0,0,0,0,dirbuf,0,csv1,alv1
	db	0ffh
	dw	trn5m0,0,0,0,dirbuf,0,csv2,alv2
	db	0ffh
	dw	trn5m0,0,0,0,dirbuf,0,csv3,alv3
	db	0ffh

; 5.25" 16x256B sectors
dpb5dd:	dw	32
	db	3,07h,1
	dw	152-1,64-1
	db	11000000b,0
	dw	16,2

; 5.25" 16x512B sectors
dpb5xd:	dw	36
	db	3,07h,0
	dw	171-1,64-1
	db	11000000b,0
	dw	16,2

; 5.25" SD
dpb5sd:	dw	16
	db	3,07h,0
	dw	72-1,64-1
	db	11000000b,0
	dw	16,4

	; 16 spt, numbered 1-16
trn5m0:	db	1,5,9,13,2,6,10,14,3,7,11,15,4,8,12,16
	db	0,0,0,0,0,0,0,0,0,0

	; 9 spt, numbered 0-8
trn5m2:	db	0,4,8,3,7,2,6,1,5
	db	0,0,0,0,0,0,0

; FDC completion interrupt
fpyint:	push	psw
	push	h
	push	b
	lxi	h,fpyrsp
	in	fpy$sts
	ani	010h
	jnz	Led30
	mvi	b,008h	; SENSE INTR
	call	fpyout
	pop	b
	call	fpyin	; ST0
	inx	h
	mov	m,a
	call	fpyin	; ignore PCN
	mov	a,m
	ani	020h	; SEEK END
	jz	ixit2
	dcx	h
	mvi	m,1	; mark complete
	jmp	ixit2

; FDC still busy
Led30:	mvi	m,1
	mvi	b,7
Led34:	inx	h
	call	fpyin
	mov	m,a
	dcr	b
	jnz	Led34
	pop	b
	jmp	ixit2

; console input redirection
Led41:	dw	tt1in	; CON:=TTY:
	dw	kbdin	; CON:=CRT:
	dw	rdrin	; CON:=BAT:
	dw	tt2in	; CON:=UC1:

; console output redirection
Led49:	dw	tt1out	; CON:=TTY:
	dw	crtout	; CON:=CRT:
	dw	lstout	; CON:=BAT:
	dw	tt2out	; CON:=UC1:

; reader input redirection
Led51:	dw	tt1in	; RDR:=TTY:
	dw	kbdin	; RDR:=PTR:
	dw	tt1in	; RDR:=UR1:
	dw	tt2in	; RDR:=UR2:

; punch output redirection
Led59:	dw	tt1out	; PUN:=TTY:
	dw	crtout	; PUN:=PTP:
	dw	tt1out	; PUN:=UP1:
	dw	tt2out	; PUN:=UP2:

; printer output redirection
Led61:	dw	tt1out	; TTY:
	dw	crtout	; CRT:
	dw	lptout	; LPT:
	dw	tt2out	; UL1:

; "normal" CON: status
Led69:	dw	tt1sts	; TTY:
	dw	kbdsts	; CRT:
Led6d:	dw	tt1sts	; BAT: (*)
	dw	tt2sts	; UC1:
; CON:=BAT: status
Led71:	dw	tt1sts	; TTY:
	dw	kbdsts	; CRT:
	dw	tt1sts	; TTY:
	dw	tt2sts	; UC1:

; CON: input routine
conin:	lxi	h,Led41
Led7c:	lda	iobyte
Led7f:	rlc
Led80:	ani	0110b
	call	getptr
	push	d
	ret

; get ptr at HL+A (A is even, i.e. mult 2)
getptr:	call	add$hl
	mov	e,m
	inx	h
	mov	d,m
	ret

conout:	lxi	h,Led49
	jmp	Led7c

const:	lda	iobyte
	mov	c,a
	ani	0011b
	cpi	0010b
	jnz	Ledad
	mov	a,c
	rrc
	ani	0110b
	lxi	h,Led71
	call	getptr
	xchg
	shld	Led6d
Ledad:	lxi	h,Led69
	jmp	Led7c

rdrin:	lxi	h,Led51
Ledb6:	lda	iobyte
	jmp	Ledca

Ledbc:	lxi	h,Led71
	jmp	Ledb6

punout:	lxi	h,Led59
	lda	iobyte
	rrc
	rrc
Ledca:	rrc
	jmp	Led80

lstout:	lxi	h,Led61
	lda	iobyte
	rlc
	rlc
	jmp	Led7f

; ASCII keyboard input
kbdin:	call	kbdsts
	jz	kbdin
	dcr	m
	inx	h
	mov	a,m
	ret

; ASCII keyboard physical input (intr)
kbdint:	push	psw
	push	h
	in	pio$ad
	ani	07fh
	lxi	h,kbdbuf
	mvi	m,1
	inx	h
	mov	m,a
ixit2:	pop	h
ixit1:	pop	psw
nulint:	ei
	reti

; Generic keyboard input status (from interrupt).
; Returns 00 or FF only.
kbdsts:	lxi	h,kbdbuf
getsts:	mov	a,m
	ora	a
	rz
	mvi	a,0ffh
	ret

; LPT: parallel port, if bit-7 force to space
lptout:	mov	a,c
	ral
	jnc	Lee05
	mvi	c,' '
Lee05:	mvi	b,10
Lee07:	lxi	d,65535
Lee0a:	in	pio$bd
	ani	080h	; busy?
	jz	Lee2d
	dcx	d
	mov	a,d
	ora	e
	jnz	Lee0a
	dcr	b
	jnz	Lee07
	call	msgout
	db	cr,lf,'LPT$'
	call	rdyerr
	jnz	Lee05
	jmp	cpm

Lee2d:	in	PORT
	ani	004h
	mov	a,c
	jz	Lee36
	cma
Lee36:	ani	07fh
	out	pio$bd
	mvi	a,1101b
	out	PORT
	in	PORT
	ani	008h
	jz	Lee4c
Lee45:	in	pio$bd
	ani	080h
	jz	Lee45
Lee4c:	mvi	a,0101b
	out	PORT
	ret

; SIO RS232 ports
tt2sts:	lxi	h,ff2cnt
	jmp	getsts

tt1sts:	lxi	h,ff1cnt
	jmp	getsts

tt1fls:	mov	a,c
	out	sio$ad
Lee60:	mvi	a,001h
	out	sio$ac
	in	sio$ac
	ani	001h	; "all sent"
	jz	Lee60
	ret

tt2fls:	mov	a,c
	out	sio$bd
Lee6f:	mvi	a,001h
	out	sio$bc
	in	sio$bc
	ani	001h	; "all sent"
	jz	Lee6f
	ret

sioerr:	sta	Lee81+6
	call	msgout
Lee81:	db	cr,lf,'SIO/? ERROR',ctlV,'$'
	call	conin
	cpi	ctlC
	rnz
	jmp	cpm

ffochk:	mov	a,h
	cpi	high fifo1e
	rnz
	mov	a,l
	cpi	low fifo1e
	rnz
	lxi	h,fifo1-1
	ret

ff2chk:	mov	a,h
	cpi	high fifo2e
	rnz
	mov	a,l
	cpi	low fifo2e
	rnz
	lxi	h,fifo2-1
	ret

tt1rxa:	push	psw
	push	h
	push	b
	in	sio$ad
	lxi	h,Lf776
	ana	m
	mov	b,a
	lda	Lf775
	ora	a
	mov	a,b
	jnz	Leed2
	cpi	xon
	jz	Lef10
	cpi	xoff
	jz	Lef08
	cpi	nulc
	jz	Leef9
Leed2:	lxi	h,ff1cnt
	mov	a,m
	cpi	ff1hw
	jc	Leeed
	lxi	h,ttflgs
	mov	a,m
	ani	tt1ful
	jz	Lef18
Leee4:	lxi	h,ff1cnt
	mov	a,m
	cpi	ff1siz-1
	jnc	Leefd
Leeed:	inr	m
	lhld	ff1in
	mov	m,b
	call	ffochk
	inx	h
	shld	ff1in
Leef9:	pop	b
	jmp	ixit2

Leefd:	lda	ttflgs
	ori	tt1exc
Lef02:	sta	ttflgs
	jmp	Leef9

Lef08:	lda	ttflgs
	ori	tt1xof
	jmp	Lef02

Lef10:	lda	ttflgs
	ani	not tt1xof
	jmp	Lef02

Lef18:	mov	a,m
	ori	tt1ful
	mov	m,a
	mvi	c,xoff
	call	tt1fls
	jmp	Leee4

tt1spc:	push	psw
	lda	ttflgs
	ori	tt1exc
	sta	ttflgs
	mvi	a,030h
	out	sio$ac
	in	sio$ad
	jmp	ixit1

tt1mdm:	push	psw
	mvi	a,010h
	out	sio$ac
	jmp	ixit1

Lef3e:	mov	a,m
	ani	not tt1exc
	mov	m,a
	mvi	a,'A'
	call	sioerr
Lef47:	ei
	call	tt1chk
tt1in:	lxi	h,ttflgs
	mov	a,m
	ani	tt1exc	; no CTS?
	jnz	Lef3e
	di
	lxi	h,ff1cnt
	mov	a,m
	ora	a
	jz	Lef47
	dcr	m
	mov	a,m
	ora	a
	cz	tt1chk
	ei
	lhld	ff1out
	mov	c,m
	call	ffochk
	inx	h
	shld	ff1out
	mov	a,c
	ret

tt1chk:	lxi	h,ttflgs
	mov	a,m
	ani	tt1ful
	rz
	mov	a,m
	ani	not tt1ful
	mov	m,a
	mvi	c,xon
	jmp	tt1fls

tt1out:	lxi	h,ttflgs
Lef84:	mov	a,m
	ani	tt1xof
	jnz	Lef84
	in	sio$ac
	ani	020h
	jnz	tt1fls
	mvi	a,'A'
	call	sioerr
	jmp	tt1out

tt2rxa:	push	psw
	push	h
	push	b
	in	sio$bd
	lxi	h,Lf77a
	ana	m
	mov	b,a
	lda	Lf779
	ora	a
	mov	a,b
	jnz	Lefba
	cpi	xon
	jz	Leff4
	cpi	xoff
	jz	Lefec
	cpi	nulc
	jz	Leef9
Lefba:	lxi	h,ff2cnt
	mov	a,m
	cpi	ff2hw
	jc	Lefd5
	lxi	h,ttflgs
	mov	a,m
	ani	tt2ful
	jz	Leffc
Lefcc:	lxi	h,ff2cnt
	mov	a,m
	cpi	ff2siz-1
	jnc	Lefe4
Lefd5:	inr	m
	lhld	ff2in
	mov	m,b
	call	ff2chk
	inx	h
	shld	ff2in
	jmp	Leef9

Lefe4:	lda	ttflgs
	ori	tt2exc
	jmp	Lef02

Lefec:	lda	ttflgs
	ori	tt2xof
	jmp	Lef02

Leff4:	lda	ttflgs
	ani	not tt2xof
	jmp	Lef02

Leffc:	mov	a,m
	ori	tt2ful
	mov	m,a
	mvi	c,xoff
	call	tt2fls
	jmp	Lefcc

tt2spc:	push	psw
	lda	ttflgs
	ori	tt2exc
	sta	ttflgs
	mvi	a,030h
	out	sio$bc
	in	sio$bd
	jmp	ixit1

tt2mdm:	push	psw
	mvi	a,010h
	out	sio$bc
	jmp	ixit1

Lf022:	mov	a,m
	ani	not tt2exc
	mov	m,a
	mvi	a,'B'
	call	sioerr
Lf02b:	ei
	call	tt2chk
tt2in:	lxi	h,ttflgs
	mov	a,m
	ani	tt2exc
	jnz	Lf022
	di
	lxi	h,ff2cnt
	mov	a,m
	ora	a
	jz	Lf02b
	dcr	m
	mov	a,m
	ora	a
	cz	tt2chk
	ei
	lhld	ff2out
	mov	c,m
	call	ff2chk
	inx	h
	shld	ff2out
	mov	a,c
	ret

tt2chk:	lxi	h,ttflgs
	mov	a,m
	ani	tt2ful
	rz
	mov	a,m
	ani	not tt2ful
	mov	m,a
	mvi	c,xon
	jmp	tt2fls

tt2out:	lxi	h,ttflgs
Lf068:	mov	a,m
	ani	tt2xof
	jnz	Lf068
	in	sio$bc
	ani	020h	; CTS
	jnz	tt2fls
	mvi	a,'B'
	call	sioerr
	jmp	tt2out

crtout:	lxi	h,escflg
	mov	a,m
	ora	a
	jnz	Lf22e
	mov	a,c
	ani	07fh
	mov	c,a
	cpi	01fh
	jnc	crtput
	cpi	bel
	jz	beep
	cpi	bs
	jz	Lf187
	cpi	cr
	jz	Lf1a5
	cpi	lf
	jz	Lf0d6
	cpi	ctlU	; cursor right, wrap
	jz	Lf0ca
	cpi	ctlV	; cursor pivot horiz?
	jz	clreol
	cpi	ctlW
	jz	clreop	; cursor pivot vert?
	cpi	ctlX
	jz	Lf1ba
	cpi	ctlY
	jz	Lf1bd
	cpi	ctlZ
	jz	Lf1ac
	cpi	esc
	rnz
	mvi	m,1
	ret

crtput:	call	coladr	; cursor scr addr in HL
	mov	m,c
Lf0ca:	lxi	h,crtcol
	inr	m
	mov	a,m
	cpi	80
	jc	Lf0eb
	mvi	m,0
Lf0d6:	lxi	h,crtlin
	mov	a,m
	cpi	23
	jz	Lf132
	inr	m
	call	linadr
	lda	crtlin
	cpi	12
	cz	clrlow
Lf0eb:	mvi	a,080h
	out	crt$cmd
	lhld	crtcol
	mov	a,l
	out	crt$prm
	mov	a,h
	out	crt$prm
	ret

coladr:	lhld	crtadr
	lda	crtcol
add$hl:	add	l
	mov	l,a
	mov	a,h
	aci	0
	mov	h,a
	ret

linadr:	lda	crtlin
	lxi	h,screen
	lxi	d,80
Lf10f:	ora	a
	jz	Lf118
	dcr	a
	dad	d
	jmp	Lf10f

Lf118:	shld	crtadr
	ret

clrlow:	lda	crtmod
	rlc
	rnc
	rlc
	rlc
	rnc
	lxi	h,screen
	lxi	d,12*80
	dad	d
	xchg
clrhaf:	lxi	b,12*80
	jmp	fillsp

Lf132:	lda	crtmod
	rlc
	jc	Lf172
	rlc
	cc	chkhld	; do "hold screen" if enabled
	lxi	d,screen
	lxi	h,screen+80
	lxi	b,23*80
	ldir
	lxi	b,80
	call	fillsp
	jmp	Lf1d0

; "hold screen" (scroll stop)
chkhld:	lxi	h,crtmod
	inr	m
	mov	a,m
	ani	01fh	; check line count
	cpi	24
	rc
	mov	a,m
	ani	0e0h	; reset line count
	mov	m,a
waitsp:	push	psw
Lf160:	call	conin
	cpi	' '
	jz	Lf170
	cpi	ctlX
	jnz	Lf160
	call	scrclr
Lf170:	pop	psw
	ret

Lf172:	rlc
	cc	waitsp
	rlc
	jnc	Lf180
	; clear top half of screen
	lxi	d,screen
	call	clrhaf
Lf180:	xra	a
	sta	crtlin
	jmp	Lf1d0

Lf187:	lxi	h,crtcol
	mov	a,m
	ora	a
	jz	Lf193
	dcr	m
	jmp	Lf0eb

Lf193:	inx	h
	mov	a,m
	ora	a
	jnz	Lf19e
	mvi	m,23
	jmp	Lf19f

Lf19e:	dcr	m
Lf19f:	dcx	h
	mvi	m,79
	jmp	Lf1d0

Lf1a5:	xra	a
	sta	crtcol
	jmp	Lf0eb

Lf1ac:	lxi	h,crtlin
	mov	a,m
	ora	a
	jnz	Lf1b6
	mvi	m,24
Lf1b6:	dcr	m
	jmp	Lf1d0

Lf1ba:	call	scrclr
Lf1bd:	lxi	h,crtmod
	mov	a,m
	ani	0e0h
	mov	m,a
	rlc
	lxi	h,0
	jc	Lf1cd
	mvi	h,23
Lf1cd:	shld	crtcol
Lf1d0:	call	linadr
	jmp	Lf0eb

clreol:	lda	crtcol
	mov	c,a
	mvi	a,80
	sub	c
	mov	c,a
	call	coladr
	xchg
	mvi	b,0
	jmp	fillsp

clreop:	call	clreol
	lda	crtlin
	mov	c,a
	mvi	a,23
	sub	c
	ora	a
	rz
	lxi	h,0
	lxi	b,80
Lf1f9:	dad	b
	dcr	a
	jnz	Lf1f9
	mov	c,l
	mov	b,h
	lhld	crtadr
	lxi	d,80
	dad	d
	xchg
	jmp	fillsp

; make a noise
beep:	mvi	a,0001b
	out	PORT
	lxi	b,32768
Lf212:	dcx	b
	mov	a,b
	ora	c
	jnz	Lf212
	mvi	a,0101b
	out	PORT
	ret

scrclr:	lxi	d,screen
	lxi	b,24*80
fillsp:	mvi	a,' '
	stax	d
	inx	d
	dcx	b
	mov	a,b
	ora	c
	jnz	fillsp
	ret

Lf22e:	cpi	1
	jz	esc1st	; ESC <a>
	cpi	2
	jz	esc2nd	; ESC 1 <b>
	cpi	3
	jz	esc3rd	; ESC 1 b <c>
	cpi	4
	jz	esc4th	; ESC V <d>
	mvi	m,0
	ret

esc1st:	mov	a,c
	cpi	'1'
	jz	escnxt	; ESC 1 <b>
	cpi	'2'
	jz	crt$b7	; ESC 2
	cpi	'8'
	jz	crt$b5	; ESC 8
	cpi	'9'
	jz	crt$b6	; ESC 9
	cpi	'I'
	jz	Lf267	; ESC I
	cpi	'V'
	jz	escj4	; ESC V <d>
	mvi	m,0
	ret

Lf267:	xra	a
	mov	m,a
	sta	crtmod	; clear mode
	jmp	Lf1ba

escj4:	mvi	m,4
	ret

escnxt:	inr	m
	ret

crt$b7:	lxi	b,0ff80h	; mask, xor
	call	Lf286
	jmp	Lf1bd

crt$b5:	lxi	b,0ff20h	; mask, xor
	jmp	Lf286

crt$b6:	lxi	b,0e040h	; mask, xor
Lf286:	mvi	m,0
	lxi	h,crtmod
	mov	a,c
	xra	m
	ana	b
	mov	m,a
	ret

esc2nd:	inr	m
	mov	a,c
	sui	32
	rm
	cpi	80
	rnc
	sta	crtcol
	ret

esc3rd:	mvi	m,0
	mov	a,c
	sui	32
	rm
	cpi	24
	rnc
	sta	crtlin
	jmp	Lf1d0

esc4th:	mvi	m,0
	jmp	crtput

memset:	stax	d
	inx	d
	dcr	c
	jnz	memset
	ret

; true cold boot entry, from JMP embedded in CCP on diskete.
; this space is re-used for sector buffer
secbuf:	ds	0
Lf2b7:	di
	xra	a
	out	dma$mo
	mvi	a,0001b
	out	PORT
	lxi	sp,tpa
	im2
	mvi	a,high Le660
	stai
	mvi	c,ctcx$0
	mvi	b,002h
	lxi	h,ctcini
	outir
	mvi	a,low Le670
	out	ctcx$0
	mvi	c,ctcx$1
	mvi	b,002h
	outir
	mvi	c,ctcy$0
	mvi	b,002h
	lxi	h,ctcini
	outir
	mvi	a,low Le67e	; only top 5 bits used
	out	ctcy$0
	mvi	c,ctcy$1
	mvi	b,002h
	outir
	mvi	a,05fh	; counter, rising, TC
	out	ctcy$2
	mvi	a,001h	; immediate interrupt (CRTC)
	out	ctcy$2
	mvi	a,0dfh	; EI, counter, rising, TC
	out	ctcy$3
	mvi	a,001h	; immediate interrupt (FDC)
	out	ctcy$3
	mvi	b,8
	mvi	c,sio$ac
	lxi	h,sioini
	outir
	mvi	b,11
	mvi	c,sio$bc
	lxi	h,sioBi
	outir
	mvi	b,3
	mvi	c,pio$ac
	lxi	h,pioini
	outir
	mvi	b,3
	mvi	c,pio$bc
	outir
	lxi	h,screen
	mov	a,l
	out	dma2ad
	mov	a,h
	out	dma2ad
	mov	a,l
	out	dma3ad
	mov	a,h
	out	dma3ad
	lxi	h,0877fh
	mov	a,l
	out	dma2tc
	mov	a,h
	out	dma2tc
	mov	a,l
	out	dma3tc
	mov	a,h
	out	dma3tc
	lxi	d,zvars
	mvi	c,zvarl
	xra	a
	call	memset
	lxi	h,04c05h
	shld	Lf773
	shld	Lf777
	mvi	a,0ffh
	sta	Lf776
	sta	Lf77a
	mvi	a,001h
	sta	wbhooks
	lxi	sp,wbhooks+17
	lxi	h,nulfnc
	push	h
	push	h
	push	h
	push	h
	push	h
	push	h
	push	h
	push	h
	lxi	sp,tpa
	lxi	h,screen
	shld	crtadr
	call	scrclr
	mvi	a,0e6h
	out	dma$mo
	mvi	a,026h
	out	crt$cmd
	mvi	a,10111101b	; CON:=CRT: RDR:=UR2: PUN:=UP2: LST:=LPT:
	sta	iobyte
	call	msgout
	db	'junior 2.62 ** 59k CP/M 2.2 compat 5"  **',cr,lf,bel,'$'
	jmp	cboot

; Same init for CTCX and CTCY:
; both have ch0 input 1.25MHz, ch1 from ch0 output.
; ch1 output to SIO serial clocks.
ctcini:	db	5fh	; counter, rising, TC
	db	4	; 1.25MHz / 4 = 312.5KHz
	; intr vec output manually here.
	; continue on ch 1...
	db	5fh	; counter, rising, TC
	db	2	; 312.5KHz / 2 = 156.25KHz, @16X = 9765 baud (+1.7%)

; Z80-SIO chan B init (fallthrough to chan A)
sioBi:	db	18h		; ch reset
	db	12h,low Le660		; reg 2 = int vector
; Z80-SIO chan A init
sioini:	db	14h,4ch	; reg 4 - 16x, 2st, NP
	db	15h,0eah ;reg 5 - DTR/RTS, Tx ena
	db	3,0c1h	; reg 3 - 8b, Rx ena
	db	1,15h	; reg 1 - INT on all, ext, status/parity effects vector

; PIO chA ctl - keyboard input
pioini:	db	7fh		; input, (01xx1111)
	db	low Le680	; vector
	db	83h		; EI
	; continue on PIO chB ctl - parallel printer port
	db	0cfh	; control mode
	db	80h	; IOOOOOOO
	db	07h	; no intrs
; end of BIOS

	; padding to make a sector deblocking buffer at 'secbuf'
	;ds	49,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h
	db	0e5h,0e5h,0e5h,0e5h,0e5h
	ds	183
	; total 512 bytes from secbuf:
	;ds	512-($-secbuf)

dirbuf:	ds	128	; scratch buffer for BDOS

alv0:	ds	512/8	; ALV0 - space for 512 blocks
csv0:	ds	256/4	; CSV0 - space for 256 dir ents
alv1:	ds	512/8	; ALV1
csv1:	ds	256/4	; CSV1
alv2:	ds	512/8	; ALV2
csv2:	ds	256/4	; CSV2
alv3:	ds	512/8	; ALV3
csv3:	ds	256/4	; CSV3

zvars:	; begin block to zero on warm boot
retry:	ds	1
bufop:	ds	1	; buffer op 0=read/1=write (for errors)
wrting:	ds	1	; flag for current context in flush
curdrv:	ds	1
curdph:	ds	2
drvfmt:	ds	1
curdpbp: ds	2	; ptr to FDP.DPB
curtrk:	ds	2
curfmt:	ds	1	; used to detect change
cursec:	ds	1
curpsc:	ds	1
curdma:	ds	2
wrtflg:	ds	1
wrctxt:	ds	1	; current write context (dir, 1st in block, ...)
dmacnt:	ds	2
recblk:	ds	1	; current records/block from DPB (BLM+1 or BLM)

; secbuf current contents:
bufdrv:	ds	1
buftrk:	ds	2
bufpsc:	ds	1
bufflg:	ds	1	; dirty flag

err1st:	ds	1	; flag for 1st error (0=first, FF=retries)

; buffer and valid-flag for FDC response
fpyrsp:	ds	1	; flag if response valid
	ds	1	; ST0
	ds	1	; ST1
	ds	1	; ST2
	ds	1	; C
	ds	1	; H
	ds	1	; R
	ds	1	; N

tracks:	ds	4	; "current" track for each drive

; FDC command buffer
;;;	ds	1	; FDC cmd (sent separately)
fdcbuf:	ds	1	; HDS, DS1, DS0
	ds	1	; C (track)
	ds	1	; H (side)
	ds	1	; R (sector)
	; ...continues...
curfdp:	ds	1	; N	; current FDP, copied from fdp5sd,et al.
	ds	1	; EOT
	ds	1	; GPL
	ds	1	; DTL (if N==0)
	; FDC cmd buf ends.
	ds	1	; write cmd (MFM flag)
	ds	1	; read cmd (MFM flag)

ttflgs:	ds	1	; flags for both ttys

; FIFO for input on first serial port (SIO chA)
ff1siz	equ	64
ff1hw	equ	47	; high-water mark
tt1xof	equ	00000001b
tt1ful	equ	00000010b
tt1exc	equ	00000100b
ff1in:	ds	2	; pointer into fifo1 buffer... (input?)
ff1out:	ds	2	; pointer into fifo1 buffer... (output?)
ff1cnt:	ds	1

; FIFO for input on second serial port (SIO chB)
ff2siz	equ	170
ff2hw	equ	105	; high-water mark
tt2xof	equ	00010000b
tt2ful	equ	00100000b
tt2exc	equ	01000000b
ff2in:	ds	2	; pointer into fifo2 buffer (input?)
ff2out:	ds	2	; pointer into fifo2 buffer (output?)
ff2cnt:	ds	1

Lf773:	ds	2
Lf775:	ds	1
Lf776:	ds	1	; mask for chA input data
Lf777:	ds	2
Lf779:	ds	1
Lf77a:	ds	1	; mask for chB input data

kbdbuf:	ds	1	; flag for keyboard input
	ds	1	; keyboard char, if flag set

wbhooks: ds	1	; wboot hooks bitmap
	ds	16	; initially filled with nulfnc

crtcol:	ds	1
crtlin:	ds	1
escflg:	ds	1
crtmod:	ds	1
crtadr:	ds	2	; current CRT line address

zvarl	equ	($-zvars)+14	; unkown why extra

screen:	ds	80*24

fifo1:	ds	ff1siz	; circular buffer for SIO chA (ff1in, ff1out)
fifo1e	equ	$-1

fifo2:	ds	ff2siz	; circular buffer for ? (ff2in, ff2out)
fifo2e	equ	$-1

	ds	2
	end
