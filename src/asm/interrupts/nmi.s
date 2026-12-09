	.import _readJoypadOne, famistudio_update, nt_testpattern
	.export nmi
	.importzp oamshadowptr, ppupacket_ptr, joypad_one, nametable_ptr_1 
	.exportzp nmiRunning

.segment "ZEROPAGE"
nmiRunning: .res 2
nametableOffset: .res 2
nametablePtr: .res 2

.segment "CODE"

nmi:
	pha
	txa
	pha
	tya
	pha

	ldx #$01
	stx nmiRunning ; Mark NMI as running ; 5 cycles
	
	; Controller input
	; TODO: Rewrite in assembly, controller input needs to be read
	; in vblank and we only have so many cycles to spare
	
	lda #1
	sta $4016
	sta joypad_one
	lsr a
	sta $4016

	@controller_loop:
		lda $4016
		lsr a
		rol joypad_one
		bcc @controller_loop

	jsr famistudio_update
	
	lda #06
	sta $4014

	; Background drawing
	lda nametable_ptr_1
	clc
	adc nametableOffset
	tay
	
	lda nametable_ptr_1+1
	clc
	adc nametableOffset+1
	tax
	
	stx nametablePtr+1
	sty nametablePtr
	
	ldy #0
	
	lda $2002 ; Clear w flag in PPU
	lda #$20
	clc
	adc nametableOffset+1
	
	sta $2006
	sty $2006 ; Set VRAM address
	; 16 cycles

	@background_draw:
		lda (nametablePtr),y
		sta $2007
		iny
		bne @background_draw
		; (13 * 255) + 14 = 3329 cycles
	
	ldy nametableOffset+1
	cpy #3
	beq @resetNametableOffset
	iny
	sty nametableOffset+1
	jmp @done
	
	@resetNametableOffset:
		ldy #0
		sty nametableOffset+1

	@done:
		lda #$00
		sta $2005
		sta $2005 ; Replace with scroll values later
	
		pla
		tay
		pla
		tax
		pla

		rti
