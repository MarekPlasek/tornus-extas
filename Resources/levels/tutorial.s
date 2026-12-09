	.export lvl_tutorial, _lvl_tutorial:=lvl_tutorial

.segment "RODATA"

lvl_tutorial:
	@level_data_size:
		.byte $0A

	@player_info:
		.byte $D0, $10 ; Y, X player position

	@nametable_info:
	.byte $01 ; Nametable count
	
	@nametables:
	.byte $02 ; Tutorial nametable
	
	@collider_info:
		.byte $01 ; Collider count
		
	@collider_data:
		.byte $00 ; collider ID
		.byte $D8, $00 ; Y, X position
		.byte $08, $FF ; Y, X width
