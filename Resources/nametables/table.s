	.import nt_testpattern, nt_tutorial
	.export nametable_lookup, _nametable_lookup:=nametable_lookup

.segment "RODATA"

nametable_lookup:
	.word nt_testpattern
	.word nt_tutorial

