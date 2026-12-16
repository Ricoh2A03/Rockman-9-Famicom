.SEGMENT "BANK2"
;; Stage related stuff
.include "../lib/zero_page_imports.inc"
.include "../lib/ram_imports.inc"
.include "../lib/wram_imports.inc"
.include "../lib/ppu_imports.inc"
.include "../lib/mmc3_imports.inc"

.include "../lib/controller.inc"


.import SCENE_TO_ID_TABLE

.import famistudio_music_play
.import famistudio_music_stop
.import famistudio_sfx_play


.export LoadStage
.export InitStage
.export UpdateStage



.proc LoadStage
    ; Set mirroring
    LDA #$00
    STA NAMETABLE_ARR

    STA A12_inv

    LDA #$00
    STA BANK_SELECT
    LDA #$0E
    STA BANK_DATA

    LDA #$01
    STA BANK_SELECT
    LDA #$10
    STA BANK_DATA

    RTS
.endproc


;
.proc InitStage

    RTS
.endproc



.proc UpdateStage
    RTS
.endproc
