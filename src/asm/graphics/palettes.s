	.export fallbackPalettes

.segment "RODATA"
	fallbackPalettes:
		.incbin "../../../Resources/palettes/fallback/fallback_bg.pal"
		.incbin "../../../Resources/palettes/fallback/fallback_spr.pal"
