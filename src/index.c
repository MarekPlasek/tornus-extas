#include "io/joypad.h"
#include "graphics/ppu.h"
#include "famistudio_cc65.h"


void main() {
	extern unsigned char music_data_tornus_extas_soundtrack[];

	unsigned char plr_top[] = {0x1A, 0x04, 0x07, 0x1A};

	ppuLoadSprite(&plr_top, 1);
	
	famistudio_init(FAMISTUDIO_PLATFORM_PAL, music_data_tornus_extas_soundtrack); 
	famistudio_music_play(0);

	while (1) {
		
	}
}
