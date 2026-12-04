#include "io/joypad.h"
#include "graphics/ppu.h"

void main() {
	unsigned char plr_top[] = {0x1A, 0x04, 0x07, 0x1A};

	ppuLoadSprite(&plr_top, 1);
	while (1) {
	
	}
}
