	.import _readJoypadOne, famistudio_update, nt_testpattern
	.export nmi
	.importzp oamshadowptr, ppupacket_ptr, joypad_one 
	.exportzp nmiRunning

.segment "ZEROPAGE"
nmiRunning: .res 2
nametableOffset: .res 2
nametablePtr: .res 2

.segment "CODE"

nmi:
	ldx #$01
	stx nmiRunning ; Mark NMI as running ; 5 cycles
	
	; Controller input
	; TODO: Rewrite in assembly, controller input needs to be read
	; in vblank and we only have so many cycles to spare
	
	; jsr _readJoypadOne
	; sta joypad_one 
	; ??? + 3 cycles

	jsr famistudio_update
	
	lda #06
	sta $4014

	; Test pattern drawing
	lda #<nt_testpattern
	clc
	adc nametableOffset
	tay
	
	lda #>nt_testpattern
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
		rti
