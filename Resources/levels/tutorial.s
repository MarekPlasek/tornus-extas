	.import start
	.export lvl_tutorial_info, _lvl_tutorial_info:=lvl_tutorial_info
	.export lvl_tutorial_nametable_data, _lvl_tutorial_nametable_data:=lvl_tutorial_nametable_data
	.export lvl_tutorial_palette_data, _lvl_tutorial_palette_data:=lvl_tutorial_palette_data

.segment "RODATA"

lvl_tutorial_info:
	@player_info:
		.word $00D0 ; Y player position
		.word $0010 ; X player position

	@map_info:
	.word $0C00 ; map width
	.word $00F0 ; map height

	@runtime_function:
		.word start
		
	@nametable_data_ptr:
		.word lvl_tutorial_nametable_data

	@palette_data_ptr:
		.word lvl_tutorial_palette_data

lvl_tutorial_nametable_data:
	.byte $01 ; Tutorial nametable

lvl_tutorial_palette_data:
	.incbin "../palettes/fallback/fallback_bg.pal"
	.incbin "../palettes/fallback/fallback_spr.pal"
