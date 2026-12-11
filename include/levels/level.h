#ifndef _LEVELS_LEVEL_H
	#define _LEVELS_LEVEL_H

	struct collider_s {
		unsigned char colliderID;
		unsigned char x;
		unsigned char y;
		unsigned char w;
		unsigned char h;
	};
	typedef struct collider_s Collider;

	struct level_s {
		unsigned char spawnX;
		unsigned char spawnY;
		unsigned char nametableCount;
		unsigned char colliderCount;
		void(*run)();
		unsigned char[] nametables;
		Collider[] colliders;
	};
	typedef struct level_s Level;	

#endif
