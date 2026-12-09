	.import popa
	.importzp c_sp, nmiRunning
	.export _ppuWaitVsync, _ppuLoadSprite, _ppuWaitNmi, _ppuSendNametablePacket, _ppuLoadNametable, ppuScroll
	.exportzp oamshadowptr, nametable_ptr_1, nametable_ptr_2

.segment "ZEROPAGE"
spriteptr:			.res 2
spriteindex:		.res 1
oamshadowptr:		.res 2
nametable_ptr_1:	.res 2
nametable_ptr_2:	.res 2
nametable_ptrs_ptr:	.res 1
nametable_x:		.res 1
nametable_y:		.res 1
ppupacketstack:		.res 2
ppupacket_ptr:		.res 1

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

	clc
	adc oamshadowptr
	sta oamshadowptr
	ldy #0

	@copySpritePtr:
		lda (c_sp),y
		sta spriteptr,y
		iny
		lda (c_sp),y
		sta spriteptr,y ; This is so fucking wasteful CPU cycle-wise but whatever

	dey
	@copySpriteData:
		lda (spriteptr),y
		sta (oamshadowptr),y
		iny
		cpy #4
		bcc @copySpriteData

	jsr _resetOAMShadowOffset

	@returnStackPointer:
		lda c_sp
		clc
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

; void ppuLoadNametable(unsigned short nametable_ptr);
_ppuLoadNametable:
	ldy #0
	lda nametable_ptrs_ptr	
	cmp #1
	beq @set_ptr_2
	jmp @set_ptr_1

	@set_ptr_1:
		lda (c_sp),y
		sta nametable_ptr_1
		iny
		lda (c_sp),y
		sta nametable_ptr_1+1
		jmp @done

	@set_ptr_2:
		lda (c_sp),y
		sta nametable_ptr_2
		iny
		lda (c_sp),y
		sta nametable_ptr_2+1
		jmp @done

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
