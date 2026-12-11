#ifndef _LEVELS_LEVEL_H
	#define _LEVELS_LEVEL_H

	struct level_s {
		unsigned char spawnX;
		unsigned char spawnY;
		unsigned char mapW;
		unsigned char mapH;
		void(*run)();
		unsigned char* nametables;
	};
	typedef struct level_s Level;	

#endif
