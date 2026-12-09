#include "io/joypad.h"
#include "graphics/ppu.h"
#include "famistudio_cc65.h"

unsigned char plr_top[4];
#pragma bss-name (push, "BSS")

void main() {
	extern unsigned char music_data_tornus_extas_music[];
	extern unsigned short nametable_lookup[];

	extern unsigned char player_x;
	#pragma zpsym ("player_x");
	extern unsigned char player_y;
	#pragma zpsym ("player_y");

	unsigned char pad;

	plr_top[0] = player_y;
	plr_top[1] = 0x1A;
	plr_top[2] = 0x07;
	plr_top[3] = player_x;

	famistudio_init(FAMISTUDIO_PLATFORM_PAL, music_data_tornus_extas_music); 
	famistudio_music_play(0);

	ppuLoadNametable(nametable_lookup[0]);

	while (1) {
		pad = readJoypadOne();

		plr_top[0] = player_y;
		plr_top[3] = player_x; 
		ppuLoadSprite(&plr_top, 1);

		ppuWaitNmi();
		
		if (pad & JOYPAD_RIGHT) {
			player_x = player_x + 1;
		} else if (pad & JOYPAD_LEFT) {
			player_x = player_x - 1;
		} else if (pad & JOYPAD_UP) {
			player_y = player_y - 1;
		} else if (pad & JOYPAD_DOWN) {
			player_y = player_y + 1;
		}
	}
}
