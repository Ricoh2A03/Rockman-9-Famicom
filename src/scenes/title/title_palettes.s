.export pal_bg_title
.export pal_bg_title_final
.export pal_bg_title_flash0
.export pal_bg_title_flash1
.export pal_bg_title_fade_in

;=================================
; Background palettes
pal_bg_title:
    .byte $0F, $16, $11, $21
    .byte $0F, $16, $21, $0F
    .byte $0F, $16, $26, $27
    .byte $0F, $2C, $01, $11

pal_bg_title_final:
    .byte $0F, $16, $11, $21
    .byte $0F, $16, $21, $20
    .byte $0F, $16, $26, $27
    .byte $0F, $2C, $01, $11

pal_bg_title_flash0:
    .byte $0F, $26, $21, $21
    .byte $0F, $26, $21, $20
    .byte $0F, $26, $26, $37
    .byte $0F, $2C, $01, $11

pal_bg_title_flash1:
    .byte $0F, $20, $20, $20
    .byte $0F, $20, $20, $20
    .byte $0F, $20, $20, $20
    .byte $0F, $2C, $01, $11

pal_bg_title_fade_in:
    .byte $2D, $00, $10, $3D, $20

;=================================
; Sprite palettes
pal_spr_title:
    .byte $0F, $27, $37, $20
    .byte $0F, $16, $11, $21
    .byte $0F, $16, $0F, $0F
    .byte $0F, $0F, $0F, $0F

pal_spr_logo_final:
    .byte $0F, $16, $11, $21

pal_spr_title_flash0:
    .byte $0F, $26, $21, $21

pal_spr_title_flash1:
    .byte $0F, $20, $20, $20
