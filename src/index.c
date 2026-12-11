#include "graphics/ppu.h"

void main() {
	extern unsigned short nametable_lookup[];
	ppuLoadNametable(nametable_lookup[0]);

	while (1) {
	}
}
