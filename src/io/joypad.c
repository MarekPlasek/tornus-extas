#include "io/joypad.h"

extern unsigned char joypad_one;
#pragma zpsym ("joypad_one");

unsigned char readJoypadOne() {	
	return joypad_one;	
}
