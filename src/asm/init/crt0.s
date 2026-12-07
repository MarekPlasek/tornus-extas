; Startup code for CC65 and the NES
; 
; based on code from nesdoug <dougfraker@gmail.com>, Greopaz/Hitmen <greopaz@gmx.net>, Ullrich von Bassewitz <uz@cc65.org>

	.export _exit,__STARTUP__:absolute=1,start
	.import push0,popa,popax,_main,zerobss,copydata,_ppuWaitVsync,irq
	.import fallbackPalettes
	.importzp oamshadowptr
	.exportzp player_x, _player_x:=player_x, player_y, _player_y:=player_y, joypad_one, _joypad_one:=joypad_one

; Linker generated symbols
	.import         __RAM_START__, __RAM_SIZE__
	.import         __ARG_STACK_START__, __ARG_STACK_SIZE__
	.import         __ROM0_START__, __ROM0_SIZE__
	.import         __CODE_LOAD__,__CODE_RUN__, __CODE_SIZE__
	.import         __RODATA_LOAD__,__RODATA_RUN__, __RODATA_SIZE__

	.include "zeropage.inc"

PPU_CTRL=$2000
PPU_MASK=$2001
PPU_STATUS=$2002
PPU_OAM_ADDR=$2003
PPU_SCROLL=$2005
PPU_ADDR=$2006
PPU_DATA=$2007
DMC_FREQ=$4010
APU_CTRL2=$4017

.segment "ZEROPAGE"
player_x: .res 1
player_y: .res 1
joypad_one: .res 1

.segment "STARTUP"

start:
_exit: ; In case some motherfucker decides to call exit() on a platform that has no OS
	sei
	cld
	ldx #$40
	stx APU_CTRL2			; APU Frame IRQ
	
	ldx #$ff
	txs						; Set stack pointer to $01ff

	inx						; X = 0
	stx PPU_CTRL			; disable NMI
	stx PPU_MASK			; disable rendering
	stx DMC_FREQ			; disable IRQs

initPPU:
	bit PPU_MASK ; Clear VBlank flag
	jsr _ppuWaitVsync
	jsr _ppuWaitVsync
	
	lda #$00
	sta PPU_OAM_ADDR ; Prepare OAMADDR for the easiest copying of sprite data you'll ever see 8)

clearVRAM:
	ldy #$00
	lda PPU_STATUS
	
	@loop:
		stx PPU_ADDR
		sty PPU_ADDR ; Load address to be zeroed into PPU_ADDR
		sta PPU_DATA ; Write a $00
	
		iny
		bne @loop

		inx
		bne @loop

initPalette:
	ldx #$3F
	@loop:	
		stx PPU_ADDR
		sty PPU_ADDR
		lda fallbackPalettes,y
		sta PPU_DATA
		iny

		cpy #$20 ; Does X and Y form $3F20?
		bne @loop

clearRAM:
	ldx #$00
	lda #$00
	@1:
		sta $00,x
		sta $100,x
		sta $200,x
		sta $300,x
		sta $400,x
		sta $500,x
		sta $600,x
		sta $700,x
		inx
		bne @1

setOamShadow:
	ldy #$06
	sty oamshadowptr+1	

setPPUsettings:
	lda #%10000000

resetPPUscroll:
	stx PPU_SCROLL
	stx PPU_SCROLL

setSprite0:
	lda #8
	sta $0603

	;|-------------------------------
	;| ✨ Funky C shit ✨
	;|
	;| I'm still of the opinion that while it would've been a bigger hurdle
	;| the first few months, development would be faster purely with assembly.

clearBSS:
	; Clearing BSS segment.
	jsr zerobss
	jsr copydata

setupCStack:
	; C argument stack pointer initialization
    lda #<(__ARG_STACK_START__+__ARG_STACK_SIZE__)
    ldx	#>(__ARG_STACK_START__+__ARG_STACK_SIZE__)
    sta	c_sp
    stx	c_sp+1
	;| -----------------------------

enableRendering:
	lda #$80
	sta PPU_CTRL
	lda #$1E
	sta PPU_MASK

letsRoll:
	jmp _main

; Including any assembly libraries
.segment "CODE"

.include "../../../lib/famistudio/famistudio_ca65.s"

.segment "RAM"

; The MIT License (MIT)
; Copyright (c) 2018 Doug Fraker
; www.nesdoug.com
; 
; Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
; 
; The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
; 
; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
