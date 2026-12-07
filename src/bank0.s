.segment "BANK0"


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

.export LoadTitleScreen
.export InitTitle
.export UpdateTitle

.export LoadMenuScreen
.export InitMenu
.export UpdateMenu

.export LoadStageSelect
.export InitStageSelect
.export UpdateStageSelect

.export TitleSplits

; Constants

TITLE_SPRITE_COUNT = $78

TITLE_IRQ_1 = $7D


FRAMES_BETWEEN_FLASHES = $06
FRAMES_TEXT_VISIBLE = $5C
FRAMES_TEXT_HIDDEN = $2E


; Palettes
.include "scenes/title/title_palettes.s"
.include "scenes/stage_select/stage_select_palettes.s"

pal_bg_menu_final:
    .byte $0F, $11, $21, $20
    .byte $0F, $11, $21, $20
    .byte $0F, $0F, $0F, $0F
    .byte $0F, $0F, $0F, $0F

pal_spr_menu:
    .byte $0F, $0F, $0F, $20
    .byte $0F, $0F, $0F, $0F
    .byte $0F, $0F, $0F, $0F
    .byte $0F, $0F, $0F, $0F

; Sprites
title_logo_sprites:
    .include "scenes/title/title_logo_sprites.s"

title_rock_sprites:
    .include "scenes/title/title_rock_sprites.s"


title_logo_sprite_offsets:
    ; Logo
    .byte $C1, $C1, $C9, $D1, $C2

title_rock_sprite_offsets:
    ; Face
    .byte $95, $9D, $A5
    .byte $95, $9D, $A5
    .byte $95, $9D, $A5
    ; Highlights
    .byte $99, $AF, $95
    ; Buster dashes
    .byte $91
    ; Red details
    .byte $AD, $9E, $92
    ; Shadow
    .byte $86, $8E, $96, $9E
    .byte $A6, $AE, $B6, $BE
    .byte $C6, $CE, $D6

sprites_stage_select:
    .include "scenes/stage_select/stage_select_sprites.s"


map_title_screen:
    .include "maps/nmtbl_title.s"

map_menu_screen_main:
    .include "maps/nmtbl_menu_main.s"

map_shop_screen:
    .include "maps/nmtbl_shop.s"

map_stage_select:
    .include "maps/nmtbl_stage_select.s"

boss_intro_bar_top:
    .include "scenes/stage_select/nmtbl_boss_intro_bar_top.s"

button_text:
    .byte $FE, $22, $03, $D7, $D8, $D9, $DA, $00, $D9, $DB, $DC, $DD, $DB, $FE, $22, $43
    .byte $DE, $D8, $DB, $DB, $DF, $E0, $FF

button_text_clear:
    .byte $FE, $22, $03, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $FE, $22, $43
    .byte $00, $00, $00, $00, $00, $00, $FF


anim_bg_pal_flash:
    .word pal_bg_title_flash0
    .word pal_bg_title_flash1
    .word pal_bg_title_flash0
    .word pal_bg_title_final

anim_spr_pal_flash:
    .word pal_spr_title_flash0
    .word pal_spr_title_flash1
    .word pal_spr_title_flash0
    .word pal_spr_logo_final



TITLE_SCENE_STATES:
    .word StateDelayAfterFade-1
    .word StateInitialScroll-1
    .word StateDelay-1
    .word StateFlashLogo-1
    .word StateDelayAfterFlash-1
    .word StateWaitForInput-1
    .word StateGoToMenu-1

MENU_SCENE_STATES:
    .word StateMenuMain-1

STAGE_SELECT_STATES:
    .word StateSelectBoss-1
    .word StateWaitForFadeFinish-1
    .word StateWaitForNametableClear-1



.include "scenes/title/title_states.s"
.include "scenes/menu/menu_states.s"
.include "scenes/stage_select/stage_select_states.s"



.proc LoadTitleScreen
    LDA #$01
    STA A12_inv

    ; Set mirroring
    LDA #$00
    STA NAMETABLE_ARR

    ; Switch to title GFX bank
    LDA #%10000010
    STA BANK_SELECT
    LDA #$00
    STA BANK_DATA

    LDA #%10000011
    STA BANK_SELECT
    LDA #$01
    STA BANK_DATA

    LDA #%10000100
    STA BANK_SELECT
    LDA #$02
    STA BANK_DATA

    LDA #%10000101
    STA BANK_SELECT
    LDA #$03
    STA BANK_DATA

    ; Switch to title spr bank
    LDA #%10000000
    STA BANK_SELECT
    LDA #$04
    STA BANK_DATA

    ; Load BG palettes
    ;LDX #$10
    ;LDY #$00
    @bg_pal_loop:
    ;LDA pal_bg_title, Y
    ;STA palBG0, Y

    ;INY
    ;DEX
    ;BNE @bg_pal_loop

    ; Update palettes flag
    ;INC palBG_Flag

    ; Load sprite palettes
    ;LDX #$10
    ;LDY #$00
    @spr_pal_loop:
    ;LDA pal_spr_title, Y
    ;STA palSPR0, Y

    ;INY
    ;DEX
    ;BNE @spr_pal_loop

    ; Update palettes flag
    ;INC palSPR_Flag

    ; Set pointer1 to title map
    LDA #<map_title_screen
    STA map_ptr
    LDA #>map_title_screen
    STA map_ptr + 1

    ; Set target nametable for updates
    LDA #$20
    STA table_buffer_hi0
    LDA #$00
    STA table_buffer_lo0

    LDA #$08
    STA buffer_load_state

    LDA #$01
    STA nametable_draw_mode

    LDA PPU_MASK_FLAGS
    AND #%11100001
    EOR #%00000110
    STA PPU_MASK_FLAGS

    RTS
.endproc



.proc LoadMenuScreen
    ; Set mirroring
    LDA #$00
    STA NAMETABLE_ARR

    ; 4x1 BG, 2x4 sprites
    LDA #$01
    STA A12_inv

    ; Switch to menu GFX bank
    LDA #$82
    STA BANK_SELECT
    LDA #$08
    STA BANK_DATA

    LDA #$83
    STA BANK_SELECT
    LDA #$1F
    STA BANK_DATA

    LDA #$84
    STA BANK_SELECT
    LDA #$1F
    STA BANK_DATA

    LDA #$85
    STA BANK_SELECT
    LDA #$0E
    STA BANK_DATA

    ; Set sprite banks
    LDA #$80
    STA BANK_SELECT
    LDA #$04
    STA BANK_DATA

    ; Load BG palettes
    ;LDX #$10
    ;LDY #$00
    @bg_pal_loop:
    ;LDA pal_bg_menu_initial, Y
    ;STA palBG0, Y

    ;INY
    ;DEX
    ;BNE @bg_pal_loop

    ; Update palettes flag
    ;INC palBG_Flag

    ; Clear Sprites
    JSR ClearSprites

    ; Set pointer1 to menu map
    LDA #<map_menu_screen_main
    STA map_ptr
    LDA #>map_menu_screen_main
    STA map_ptr + 1

    ; Buffer first 4 rows
    ;JSR BufferNametable

    ; Set target nametable for updates
    LDA #$20
    STA table_buffer_hi0
    LDA #$00
    STA table_buffer_lo0

    STA scrollX
    STA scrollY
    STA screenX
    STA screenY

    LDA #$08
    STA buffer_load_state

    LDA #$01
    STA nametable_draw_mode

    LDA PPU_MASK_FLAGS
    AND #%11100001
    EOR #%00000110
    STA PPU_MASK_FLAGS

    RTS
.endproc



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



.proc InitMenu
    ; Play menu theme
    LDA #$01
    JSR famistudio_music_play

    ; Clear scene variables
    LDX #$00
    LDA #$00
    @var_init_loop:
    STA $0400, X
    INX
    CPX #$10
    BNE @var_init_loop

    ; Init scene variables
    LDA #$01
    STA var_cursor_state
    LDA #CURSOR_FLASH_SPEED
    STA var_cursor_timer

    ; Setup fade in BG
    LDX #$00
    @bg_pal_loop:
    LDA pal_bg_menu_final, X
    STA tar_palBG, X
    INX
    CPX #$10
    BNE @bg_pal_loop

    ; Setup fade in SPR
    LDX #$00
    @spr_pal_loop:
    LDA pal_spr_menu, X
    STA tar_palSPR, X
    INX
    CPX #$10
    BNE @spr_pal_loop

    ;LDA #$01
    ;JSR InitFade

    RTS
.endproc



.proc UpdateMenu
    LDA fadeState
    BNE @done

    JSR MenuStateMachine

    @done:
    RTS
.endproc



.proc InitTitle
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    ; Init scene variables
    LDA #$00
    STA var_scene_state
    STA IRQ_state
    STA var_art_scroll_count

    LDA #DELAY_BEFORE_SCROLL
    STA var_delay_timer

    ; Set $2400 nametable
    LDA #$01
    STA screenX

    ;; Reset scroll
    LDA #$00
    STA scrollX
    STA scrollY

    ; Setup fade in BG
    LDX #$00
    @bg_pal_loop:
    LDA pal_bg_title_final, X
    STA tar_palBG, X
    INX
    CPX #$10
    BNE @bg_pal_loop

    ; Setup fade in SPR
    LDX #$00
    @spr_pal_loop:
    LDA pal_spr_title, X
    STA tar_palSPR, X
    INX
    CPX #$10
    BNE @spr_pal_loop

    LDA #$01
    JSR InitFade

    RTS
.endproc



; sceneVar0 - scene state
; sceneVar1 - timer0
; sceneVar2 - timer1
; sceneVar3 - middle scroll
; sceneVar4 - current screen split
.proc UpdateTitle
    JSR TitleStateMachine
    RTS
.endproc



.proc ProcessMainMenuSelection
    LDA var_cursor_selection
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA MAIN_MENU_ACTIONS + 1, X
    PHA
    LDA MAIN_MENU_ACTIONS, X
    PHA

    RTS
.endproc



.proc MenuStateMachine
    LDA var_scene_state
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA MENU_SCENE_STATES + 1, X
    PHA
    LDA MENU_SCENE_STATES, X
    PHA

    RTS
.endproc



.proc TitleStateMachine
    LDA var_scene_state
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA TITLE_SCENE_STATES + 1, X
    PHA
    LDA TITLE_SCENE_STATES, X
    PHA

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



.proc TitleSplits
    LDA IRQ_state
    BNE @copyright_split

    @art_split:
    ; Set art tiles
    LDA #%10000101
    STA BANK_SELECT
    LDA #$03
    STA BANK_DATA

    LDA PPU_STATUS
    LDA var_title_art_scroll
    STA PPU_SCROLL
    LDA #$00
    STA PPU_SCROLL

    LDA var_scene_state
    CMP #$06
    BEQ @transition_scroll

    LDA PPU_CONTROL_FLAGS
    AND #%11111100
    EOR #$01
    STA PPU_CTRL

    INC IRQ_state

    LDA #TITLE_IRQ_1
    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    JMP @done

    @transition_scroll:
    LDA PPU_CONTROL_FLAGS
    AND #%11111100
    STA PPU_CTRL

    INC IRQ_state

    LDA #TITLE_IRQ_1
    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    JMP @done

    @copyright_split:
    LDA PPU_STATUS
    LDA #$00
    STA PPU_SCROLL
    LDA #$00
    STA PPU_SCROLL
    STA IRQ_state

    ; Set font tiles
    LDA #%10000101
    STA BANK_SELECT
    LDA #$0E
    STA BANK_DATA

    LDA PPU_CONTROL_FLAGS
    AND #$FE
    STA PPU_CTRL

    STA PPU_CTRL

    @done:
    RTS
.endproc



.proc SetLogoSprites
    LDX #$14
    LDY #$00
    @sprite_loop:
    LDA title_logo_sprites, Y
    STA $0200, Y

    INY
    DEX
    BNE @sprite_loop

    RTS
.endproc



.proc SetRockSprites
    LDX #$6C
    LDY #$00
    @sprite_loop:
    LDA title_rock_sprites, Y
    STA $0214, Y

    INY
    DEX
    BNE @sprite_loop

    RTS
.endproc



.proc MoveLogoSprites
    LDX #$00
    LDY #$00

    @loop:
    CLC
    LDA title_logo_sprite_offsets, Y
    ADC var_title_art_scroll
    BCC @hide_sprite

    ;SBC #$08
    STA $0203, X
    JMP @loop_finish

    @hide_sprite:
    LDA #$F0
    STA $0200, X

    @loop_finish:
    INY

    INX
    INX
    INX
    INX
    CPX #$14
    BNE @loop

    RTS
.endproc



.proc MoveRockSprites
    LDX #$00
    LDY #$00

    @loop:
    CLC
    LDA title_rock_sprite_offsets, Y
    ADC scrollX
    BCS @hide_sprite

    STA param0 ; backup X position
    LDA var_art_scroll_count
    CMP #$14   ; TODO: change to a constant
    BNE @add_to_x

    CLC
    LDA param0
    ADC #$09

    STA $0217, X
    JMP @loop_finish

    @add_to_x:
    LDA param0
    STA $0217, X
    JMP @loop_finish

    @hide_sprite:
    LDA #$F0
    STA $0214, X

    @loop_finish:
    INY

    INX
    INX
    INX
    INX
    CPX #$74
    BNE @loop

    INC var_art_scroll_count

    RTS
.endproc



.proc MoveRockSpritesLeft
    LDX #$00
    LDY #$00

    @loop:
    SEC
    LDA title_rock_sprite_offsets, Y
    SBC var_title_art_scroll
    BCC @hide_sprite

    STA $0217, X
    JMP @loop_finish

    @hide_sprite:
    LDA #$F0
    STA $0214, X

    @loop_finish:
    INY

    INX
    INX
    INX
    INX
    CPX #$74
    BNE @loop

    RTS
.endproc
