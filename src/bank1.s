.segment "BANK1"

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

.import LoadScene


.export LoadStageSelect
.export InitStageSelect
.export UpdateStageSelect
.export BossIntroSplit


; Palettes
.include "scenes/stage_select/stage_select_palettes.s"

; Sprites
sprites_stage_select:
    .include "scenes/stage_select/stage_select_sprites.s"

; Maps
map_stage_select:
    .include "maps/nmtbl_stage_select.s"

map_boss_intro:
    .include "maps/nmtbl_boss_intro.s"

STAGE_SELECT_STATES:
    .word StateSelectBoss-1
    .word StateWaitForFadeFinish-1
    .word StateWaitForNametableClear-1
    .word DrawBossIntro-1
    .word WaitMapLoaded-1
    .word WaitForFadeIn-1
    .word StarAnimationStart-1
    .word UpdateBossIntro-1

.include "scenes/stage_select/stage_select_states.s"



.proc LoadStageSelect
    ; Set mirroring
    LDA #$00
    STA NAMETABLE_ARR

    STA A12_inv

    ; Switch to stage select GFX bank
    STA BANK_SELECT
    LDA #$0A
    STA BANK_DATA

    LDA #$01
    STA BANK_SELECT
    LDA #$0C
    STA BANK_DATA

    ; Sprites
    LDA #$02
    STA BANK_SELECT
    LDA #$04
    STA BANK_DATA

    LDA #$03
    STA BANK_SELECT
    LDA #$05
    STA BANK_DATA

    ; Clear Sprites
    JSR ClearSprites

    ; Set sprites
    LDY #$E3
    LDX #$00
    @loop:
    LDA sprites_stage_select, X
    STA $0210, X
    INX
    DEY
    BNE @loop

    ; Set cursor sprites
    LDY #$10
    LDX #$00
    @cur_loop:
    LDA spr_stage_select_cursor_initial, X
    STA $0200, X
    INX
    DEY
    BNE @cur_loop

    ; Set pointer1 to menu map
    LDA #<map_stage_select
    STA map_ptr
    LDA #>map_stage_select
    STA map_ptr + 1

    ; Buffer first 4 rows
    ;JSR BufferNametable

    ; Set target nametable for updates
    LDA #$20
    STA table_buffer_hi0
    LDA #$00
    STA table_buffer_lo0

    STA scrollX
    STA screenX
    STA screenY

    LDA #$08
    STA buffer_load_state
    STA scrollY

    LDA #$01
    STA nametable_draw_mode

    LDA PPU_MASK_FLAGS
    AND #%11100001
    EOR #%00000110
    STA PPU_MASK_FLAGS

    RTS
.endproc



.proc InitStageSelect
    ; Play stage select theme
    LDA #$02
    JSR famistudio_music_play

    ; Init vars
    LDA #$01
    STA var_curX
    STA var_curY
    STA var_cur_state
    LDA #FLASH_DELAY
    STA var_cur_timer
    STA var_arrow_timer
    LDA #$04
    STA var_selection_id
    LDA #$00
    STA var_arrow_frame
    STA var_stage_selected_flash
    STA var_stage_select_flash_timer
    STA var_stage_select_flash_state

    ; Setup fade in BG
    LDX #$00
    @bg_pal_loop:
    LDA pal_bg_stage_select, X
    STA tar_palBG, X
    INX
    CPX #$10
    BNE @bg_pal_loop

    ; Setup fade in SPR
    LDX #$00
    @spr_pal_loop:
    LDA pal_spr_stage_select, X
    STA tar_palSPR, X
    INX
    CPX #$10
    BNE @spr_pal_loop

    LDA #$01
    JSR InitFade

    RTS
.endproc



.proc UpdateStageSelect
    JSR StageSelectStateMachine
    RTS
.endproc



.proc StageSelectStateMachine
    LDA var_scene_state
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA STAGE_SELECT_STATES + 1, X
    PHA
    LDA STAGE_SELECT_STATES, X
    PHA

    RTS
.endproc



.proc BossIntroSplit
    LDA PPU_STATUS
    LDA #$00;22
    STA PPU_ADDR

    LDA var_boss_intro_split_Y ; Y
    STA PPU_SCROLL

    ; Burn cycles
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

    LDA #$00 ; X
    STA PPU_SCROLL
    ; Calculate PPU addr from Y
    LDA var_boss_intro_split_Y ;40
    AND #$F8
    ASL
    ASL

    STA PPU_ADDR

    RTS
.endproc



