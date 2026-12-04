	.import popa
	.importzp c_sp, nmiRunning
	.export _ppuWaitVsync, _ppuLoadSprite, _ppuWaitNmi, _ppuSendNametablePacket, ppuScroll
	.exportzp oamshadowptr

.segment "ZEROPAGE"
spriteptr: .res 2
spriteindex: .res 1
oamshadowptr: .res 2
nametable_x: .res 1
nametable_y: .res 1
ppupacketstack: .res 2
ppupacket_ptr: .res 1

.segment "CODE"
; void resetOAMShadowOffset();
_resetOAMShadowOffset:
	lda #0
	sta oamshadowptr
	rts

; void ppuWaitVsync();
_ppuWaitVsync:
	; NEVER USE THIS FUNCTION OUTSIDE OF STARTUP.
	; READING PPU_STATUS FOR VBLANK IS UNRELIABLE!
	; https://www.nesdev.org/wiki/PPU_registers#Vblank_flag
	;
	; Use ppuWaitNmi() instead.
	@1:
		bit $2002
		bpl @1
	rts

; void ppuWaitNmi();
_ppuWaitNmi:
	lda nmiRunning
	cmp #0
	beq _ppuWaitNmi

	lda #0
	sta nmiRunning
	rts

; void ppuLoadSprite(unsigned char* data, unsigned char index);
_ppuLoadSprite:
	asl a
	asl a ; multiply A by 4


	@calculateFinalDestination:
		cmp oamshadowptr
		beq @+
		inc oamshadowptr
		jmp @calculateFinalDestination

	@:
	ldy #0

	@copyArrayPointer:
	lda (c_sp),y
	sta spriteptr,y
	iny
	cpy #2
	bne @copyArrayPointer

	@copy:
		ldy #0
		@1:
			lda (spriteptr),y
			sta (oamshadowptr),y
			iny
			cpy #$04
			bcc @1

	jsr _resetOAMShadowOffset

	@returnStackPointer:
		clc
		lda c_sp
		adc #2
		sta c_sp
		bcc @done
		inc c_sp+1
	@done:
		rts

; void ppuSendNametablePacket(unsigned char* data);
;
;  PACKET BREAKDOWN
; |---------------------------------------------------------------------------|
; | Offset | Description                                                      |
; |--------|------------------------------------------------------------------|
; | $00    | Packet type (0 = tile, 1 = attribute entry, 2 = background fill) |
; | $01    | Nametable number                                                 |
; | $02    | Tile value / Attribute table entry                               |
; | $03    | Value/entry offset                                               |
; |--------|------------------------------------------------------------------|
_ppuSendNametablePacket:
	ldy #0	
	lda (c_sp),y
	sta ppupacketstack

	iny
	lda (c_sp),y
	sta ppupacketstack+1
	
	ldy ppupacket_ptr

	@loop:
		lda (ppupacketstack),y
		sta $0500,y
		iny
		cpy ppupacket_ptr+4
		bne @loop

	@movePacketOffset:
		tya
		clc
		adc ppupacket_ptr

	@returnStackPointer:
		clc
		lda c_sp
		adc #4
		sta c_sp
		bcc @done
		inc c_sp+1

	@done:
		rts

; A - direction
; X - change
ppuScroll:
	cmp #$6C
	beq @scrollLeft
	cmp #$72
	beq @scrollRight
	cmp #$75
	beq @scrollUp
	cmp #$64
	beq @scrollDown

	jmp @done

	@scrollLeft:
		dec nametable_x
		jmp @writeScroll

	@scrollRight:
		inc nametable_x
		jmp @writeScroll

	@scrollUp:
		dec nametable_y
		jmp @writeScroll
	
	@scrollDown:
		inc nametable_y
		jmp @writeScroll

	@writeScroll:
		lda nametable_x
		sta $2005
		lda nametable_y
		sta $2005
	
	@done:
		rts
