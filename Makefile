CC = cc65
AS = ca65
LD = ld65

CFLAGS := -I "./include" -I "./lib/include" -Oirs --add-source
ASFLAGS := --cpu 6502 -g
LDFLAGS := -v -C linker.cfg --dbgfile dist/game.nes.dbg --mapfile dist/game.nes.map

c_sources := $(subst src/,,$(shell find src -name '*.c'))
c_lib := $(subst lib/,,$(shell find lib -name '*.c'))

s_sources := $(subst src/,,$(shell find src -name '*.s'))
s_levels := $(subst Resources/levels/,,$(shell find Resources/levels -name '*.s'))
s_music := $(subst Resources/music/,,$(shell find Resources/music -name '*.s'))
s_nametables := $(subst Resources/nametables/,,$(shell find Resources/nametables -name '*.s'))
s_palettes := $(subst Resources/palettes/,,$(shell find Resources/palettes -name '*.s'))
s_sfx := $(subst Resources/sfx/,,$(shell find Resources/sfx -name '*.s'))
s_intermediate := $(patsubst %.c,build/%.s,$(c_sources))

o_files_c := $(patsubst build/%.s,build/%.o,$(s_intermediate))
o_files_s := $(patsubst %.s,build/%.o,$(s_sources))
o_files_levels := $(patsubst %.s,build/resources/levels/%.o,$(s_levels))
o_files_music := $(patsubst %.s,build/resources/music/%.o,$(s_music))
o_files_nametables := $(patsubst %.s,build/resources/nametables/%.o,$(s_nametables))
o_files_palettes := $(patsubst %.s,build/resources/palettes/%.o,$(s_palettes))
o_files_sfx := $(patsubst %.s,build/resources/sfx/%.o,$(s_sfx))
o_files := $(o_files_c) $(o_files_s) $(o_files_lib) $(o_files_levels) $(o_files_music) $(o_files_nametables) $(o_files_palettes) $(o_files_sfx)

.PHONY: default all

default: dist/game.nes

debug:
	@echo TOOLS:
	@echo -------
	@echo Compiler: $(CC)
	@echo Assembler: $(AS)
	@echo Linker: $(LD)
	@echo ""
	@echo Compiler flags: $(CFLAGS)
	@echo Linker flags: $(LDFLAGS)
	@echo ""
	@echo ""
	@echo PATHS:
	@echo -------
	@echo Detected C sources: $(c_sources)
	@echo Detected Assembly sources: $(s_sources)
	@echo ""
	@echo Detected C libs: $(c_lib)
	@echo Detected Assembly libs: $(s_lib)
	@echo ""
	@echo Intermediate assembly: $(s_intermediate)
	@echo Object files \(C\): $(o_files_c)
	@echo Object files \(ASM\): $(o_files_s)
	@echo Object files \(lib\): $(o_files_lib)
	@echo Object files \(all\): $(o_files) 

clean:
	rm -r build dist

# Compile C source to intermediate assembly
build/%.s: src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -o "$@" "$<"

# External C libraries to intermediate assembly
build/libraries/%.s: lib/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -o $@ $<

# Source assembly to object files
build/%.o: src/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# External assembly libraries to object files
build/libraries/%.o: lib/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# Level data to object files
build/resources/levels/%.o: Resources/levels/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# Music assets to object files
build/resources/music/%.o: Resources/music/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# Nametables to object files
build/resources/nametables/%.o: Resources/nametables/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# Palettes to object files
build/resources/palettes/%.o: Resources/palettes/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# SFX to object files
build/resources/sfx/%.o: Resources/sfx/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# Intermediate assembly to object files
build/%.o: build/%.s
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# Linking everything together
dist/game.nes: $(o_files)
	@mkdir -p dist
	$(LD) $(LDFLAGS) -o "$@" $^ nes.lib

