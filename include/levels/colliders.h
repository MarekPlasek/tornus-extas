#ifndef _LEVELS_COLLIDERS_H
	#define _LEVELS_COLLIDERS_H

	struct collider_s {
		unsigned char colliderID;
		unsigned char x;
		unsigned char y;
		unsigned char w;
		unsigned char h;
	}
	typedef struct collider_s Collider;
#endif
