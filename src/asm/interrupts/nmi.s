	.import ppuScroll, nt_testpattern
	.export nmi
	.importzp oamshadowptr, ppupacket_ptr  
	.exportzp nmiRunning

.segment "ZEROPAGE"
vramUpdateReady:	.res 1
nmiRunning:			.res 2

.segment "CODE"

nmi:
	ldx #$01
	stx nmiRunning ; Mark NMI as running

	; OAM copy
	dex
	stx $2003 ; OAMADDR
	lda oamshadowptr+1
	sta $4014 ; OAMDMA

	; PPU packet processing
	; not here for now

	; Test pattern drawing
	ldy #0
	lda $2002
	lda #$20
	sta $2006
	sty $2006
	@background_draw_1:
		lda nt_testpattern,y
		sta $2007
		iny
		cpy #$FF
		bne @background_draw_1
	
	ldy #0

	@done:
		rti
