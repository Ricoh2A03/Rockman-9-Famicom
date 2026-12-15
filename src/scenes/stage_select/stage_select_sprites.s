;concrete
    .byte $17, $1F, $03, $30
    .byte $17, $20, $03, $38
    .byte $1F, $21, $03, $20
    .byte $1F, $22, $03, $28
    .byte $1F, $23, $03, $30
    .byte $1F, $24, $03, $38
    .byte $27, $25, $03, $20
    .byte $27, $26, $03, $28
    .byte $27, $27, $03, $38
    .byte $2F, $28, $03, $20
    .byte $2F, $29, $03, $28
    .byte $2F, $2A, $03, $38
;jewel
    .byte $17, $2B, $01, $70
    .byte $27, $2F, $01, $78
    .byte $27, $30, $01, $80
    .byte $2F, $31, $01, $78
    .byte $2F, $32, $01, $80
;hornet
    .byte $17, $33, $03, $CA
    .byte $17, $34, $03, $D2
    .byte $24, $35, $03, $C3
    .byte $27, $36, $03, $C8
    .byte $27, $37, $03, $D0
    .byte $1F, $38, $03, $D8
    .byte $2C, $39, $03, $D8
;tornado
    .byte $57, $3A, $01, $20
    .byte $57, $3B, $01, $28
    .byte $5F, $3C, $01, $20
    .byte $5F, $3D, $01, $28
    .byte $67, $3E, $01, $28
    .byte $6E, $3F, $01, $20
    .byte $6F, $40, $01, $28
;rock
    .byte $5D, $41, $01, $74
    .byte $5D, $41, $41, $84
    .byte $65, $42, $01, $74
    .byte $65, $42, $41, $84
    .byte $67, $43, $01, $7C
    .byte $6D, $44, $01, $74
    .byte $6F, $45, $01, $7C
    .byte $6D, $46, $01, $84
;plug
    .byte $67, $47, $01, $C8
    .byte $67, $47, $41, $D0
    .byte $6F, $48, $01, $C8
    .byte $6F, $48, $41, $D0
;galaxy
    .byte $95, $49, $03, $22
    .byte $A2, $4A, $02, $25
    .byte $A5, $4B, $02, $31
;magma
    ;.byte $9F, $4C, $02, $7C
    .byte $A7, $4D, $02, $7C
    .byte $AF, $50, $02, $7C
    .byte $A7, $4E, $02, $70
    .byte $A7, $4E, $42, $88
    .byte $AF, $4F, $02, $70
    .byte $AF, $4F, $42, $88
;splash
    .byte $9D, $51, $01, $C6
    .byte $AB, $52, $01, $C5
    .byte $AD, $53, $01, $C8
    .byte $AB, $54, $01, $D0


spr_stage_select_cursor_initial:
    .byte $50, $1E, $00, $68
    .byte $50, $1E, $00, $91
    .byte $77, $1E, $00, $68
    .byte $77, $1E, $00, $91

; 37 stars
boss_intro_stars:
    .byte $F0, $7E, $00, $00
    .byte $F0, $7E, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7D, $00, $00

    .byte $F0, $7D, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7C, $00, $00
    .byte $F0, $7D, $00, $00
    .byte $F0, $7D, $00, $00
    .byte $F0, $7D, $00, $00
    .byte $F0, $7D, $00, $00
    .byte $3D, $7C, $00, $00 ;
    .byte $F0, $7C, $00, $00

    .byte $F0, $7C, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00

    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
    .byte $F0, $00, $00, $00
