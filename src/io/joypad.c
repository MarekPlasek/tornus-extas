#include "io/joypad.h"

unsigned char readJoypadOne() {
	extern unsigned char joypad_one;
	#pragma zpsym ("joypad_one");
	
	return joypad_one;	
}
