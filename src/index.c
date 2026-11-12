#include "io/joypad.h"
#include "graphics/ppu.h"

void main() {
	unsigned char pad;
	unsigned char xPos = 0;
	unsigned char yPos = 0;

	unsigned char plr_top[] = {0x00, 0x04, 0x07, 0x00};


	while (1) {
		ppuWaitNmi();
		plr_top[0] = xPos;
		plr_top[1] = yPos;
		ppuLoadSprite(&plr_top, 1);	
		
		pad = readJoypadOne();
		
		if (pad == 0x08) {
			xPos--;
		} else if (pad == 0x04) {
			xPos++;
		}
	}
}
