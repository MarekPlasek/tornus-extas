#include "levels/colliders.h"

#ifndef _LEVELS_LEVEL_H
	#define _LEVELS_LEVEL_H

	struct level_s {
		unsigned char spawnX;
		unsigned char spawnY;
		unsigned char nametableCount;
		unsigned char[] nametables;
		unsigned char colliderCount;
		Colllider*[] colliders;
	};
	typedef struct level_s Level;	

#endif
