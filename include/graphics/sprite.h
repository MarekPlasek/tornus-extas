#ifndef _GRAPHICS_SPRITE_H
	#define _GRAPHICS_SPRITE_H

	struct spriteOAM_s {
		unsigned char y;
		unsigned char tile;
		unsigned char attrib;
		unsigned char x;
	};
	typedef struct spriteOAM_s SpriteOAM; 
#endif
