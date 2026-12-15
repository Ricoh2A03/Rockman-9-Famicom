;=================================
; Includes
.import RequestSceneTransition

;=================================
; Constants
cursor_pos_x:
    .byte $18, $68, $B8
    .byte $18, $68, $B8
    .byte $18, $68, $B8
    .byte $60

cursor_pos_y:
    .byte $10, $10, $10
    .byte $50, $50, $50
    .byte $90, $90, $90
    .byte $CE

cur_x_offsets:
    .byte $29, $29, $29
    .byte $29, $29, $29
    .byte $29, $29, $29
    .byte $39

cur_y_offsets:
    .byte $27, $27, $27
    .byte $27, $27, $27
    .byte $27, $27, $27
    .byte $0B

rock_eye_tile_addr:
    .word rock_eye_tiles0
    .word rock_eye_tiles1
    .word rock_eye_tiles2
    .word rock_eye_tiles3
    .word rock_eye_tiles4
    .word rock_eye_tiles5
    .word rock_eye_tiles6
    .word rock_eye_tiles7
    .word rock_eye_tiles8
    .word rock_eye_tiles7

; Top left
rock_eye_tiles0:
    .byte $FE, $21, $AF, $62, $63
    .byte $FE, $21, $CE, $58, $64, $65, $5B, $FF
; Up
rock_eye_tiles1:
    .byte $FE, $21, $AF, $5E, $5F
    .byte $FE, $21, $CE, $58, $60, $61, $5B, $FF
; Top right
rock_eye_tiles2:
    .byte $FE, $21, $AF, $66, $67
    .byte $FE, $21, $CE, $58, $68, $69, $5B, $FF
; Left
rock_eye_tiles3:
    .byte $FE, $21, $AF, $55, $56
    .byte $FE, $21, $CE, $6A, $6B, $6C, $5B, $FF
; Middle
rock_eye_tiles4:
    .byte $FE, $21, $AF, $55, $56
    .byte $FE, $21, $CE, $58, $59, $5A, $5B, $FF
; Right
rock_eye_tiles5:
    .byte $FE, $21, $AF, $55, $56
    .byte $FE, $21, $CE, $58, $6D, $6E, $6F, $FF
; Bottom left
rock_eye_tiles6:
    .byte $FE, $21, $AF, $55, $56
    .byte $FE, $21, $CE, $58, $70, $71, $5B, $FF
; Down
rock_eye_tiles7:
    .byte $FE, $21, $AF, $55, $56
    .byte $FE, $21, $CE, $58, $72, $73, $5B, $FF
; Bottom right
rock_eye_tiles8:
    .byte $FE, $21, $AF, $55, $56
    .byte $FE, $21, $CE, $58, $74, $75, $5B, $FF

anim_home_arrow:
    .word spr_home_arrow0
    .word spr_home_arrow1
    .word spr_home_arrow2
    .word spr_home_arrow3

spr_home_arrow0:
    .byte $D3, $55, $00, $73
    .byte $D3, $56, $00, $78

spr_home_arrow1:
    .byte $D3, $55, $00, $78
    .byte $F0, $00, $00, $00

spr_home_arrow2:
    .byte $D3, $58, $00, $71
    .byte $D3, $57, $00, $7B

spr_home_arrow3:
    .byte $D3, $56, $00, $73
    .byte $F0, $00, $00, $00

pal_selected_flash:
    .byte $0F, $20

pal_bg_stage_start:
    .byte $0F, $11, $21, $20
    .byte $0F, $02, $21, $20
    .byte $0F, $02, $21, $20
    .byte $0F, $02, $21, $20

CUR0_Y = $0200
CUR0_X = $0203

CUR1_Y = $0204
CUR1_X = $0207

CUR2_Y = $0208
CUR2_X = $020B

CUR3_Y = $020C
CUR3_X = $020F

CUR_X_MAX = $02
CUR_Y_MAX = $03

FLASH_DELAY = $08
DELAY_BEFORE_TRANSITION = $40

IRQ_BOSS_INTRO = $77
DELAY_BEFORE_STAGE_INT = $01
DELAY_BEFORE_STAGE_FRAC = $8A


;=================================
; Variables
var_scene_state = $0400

var_curX = $0401
var_curY = $0402
var_cur_state = $0403
var_cur_timer = $0404
var_selection_id = $0405
var_arrow_frame = $0406
var_arrow_timer = $0407

var_stage_selected_flash = $0408
var_stage_select_flash_timer = $0409
var_stage_select_flash_state = $040A
var_delay_before_transition = $040B

; Boss intro state
var_boss_intro_split_Y = $0401
var_stage_transition_delay_int = $0402
var_stage_transition_delay_frac = $0403


;=================================
; Boss selection state
.proc StateSelectBoss
    ; Update cursor flash timer
    DEC var_cur_timer
    BNE @update_home_arrows

    ; Timer finished
    LDA #FLASH_DELAY
    STA var_cur_timer
    LDA var_cur_state
    EOR #$01
    STA var_cur_state

    @update_home_arrows:
    DEC var_arrow_timer
    BNE @check_for_fade

    ; Timer finished
    LDA #FLASH_DELAY
    STA var_arrow_timer
    INC var_arrow_frame

    LDA var_arrow_frame
    CMP #$04
    BNE @check_for_fade

    ; Reset animation
    LDA #$00
    STA var_arrow_frame

    @check_for_fade:
    ; Don't allow selecting if fading
    LDA fadeState
    BNE @draw_cursor
    JSR CheckStageSelectInput

    @draw_cursor:
    JSR DrawStageSelectCursor
    JSR DrawHomeArrows

    RTS
.endproc


.proc StateWaitForFadeFinish
    LDA fadeState
    BNE @done

    ; Start loading nametable
    ; Switch graphics to menu
    LDA #$01
    STA NAMETABLE_ARR

    LDA buffer_load_state
    BNE @done
    ; Clear nametable
    LDA #$3A
    LDX #$28
    LDY #$FF
    JSR RequestNametableClear
    INC var_scene_state

    @done:
    RTS
.endproc


.proc StateWaitForNametableClear
    LDA nametable_draw_mode
    BNE @done

    ; Switch to menu GFX bank
    LDA #$00
    STA A12_inv

    LDA #$00
    STA BANK_SELECT
    LDA #$08
    STA BANK_DATA

    LDA #$01
    STA BANK_SELECT
    LDA #$0E
    STA BANK_DATA

    INC var_scene_state

    @done:
    RTS
.endproc


.proc DrawBossIntro
    JSR ClearSprites

    ; Set pointer to map data
    LDA #<map_boss_intro
    STA map_ptr
    LDA #>map_boss_intro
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

    JSR BufferNametable

    LDA PPU_MASK_FLAGS
    AND #%11100001
    EOR #%00000110
    STA PPU_MASK_FLAGS

    ; new state
    INC var_scene_state

    RTS
.endproc


.proc WaitMapLoaded
    LDA #IRQ_BOSS_INTRO

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    LDA #$01
    STA IRQ_id

    ; Load palette for fade in
    LDX #$00
    LDY #$10
    @loop:
    LDA pal_bg_stage_start, X
    STA tar_palBG, X
    INX
    DEY
    BNE @loop

    LDA #$01
    JSR InitFade

    LDA #$03
    JSR famistudio_music_play

    LDA #$00
    STA screenX
    STA scrollX
    LDA #$D8
    STA scrollY
    LDA #$02
    STA screenY

    LDA #$90
    STA var_boss_intro_split_Y

    INC var_scene_state

    RTS
.endproc


.proc WaitForFadeIn
    LDA #IRQ_BOSS_INTRO

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    ; Wait for fade to finish
    LDA fadeState
    BNE @done

    ; Start bar animation
    INC scrollY
    DEC var_boss_intro_split_Y
    LDA scrollY
    CMP #$EF
    BNE @done

    ; Star animation state
    INC var_scene_state

    ;BTN_IS_PRESSED BTN_DOWN
    ;BEQ @check_up
    ;
    ;DEC scrollY;var_boss_intro_split_Y
    ;INC var_boss_intro_split_Y
    ;RTS
    ;
    ; @check_up:
    ;BTN_IS_PRESSED BTN_UP
    ;BEQ @done
    ;
    ;INC scrollY;var_boss_intro_split_Y
    ;DEC var_boss_intro_split_Y

    @done:
    RTS
.endproc


.proc StarAnimationStart
    LDA #IRQ_BOSS_INTRO

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    ;LDA #$00
    ;STA scrollX
    ;STA screenY
    ;STA scrollY

    ; Set stars
    LDX #$00
    LDY #$94
    @loop:
    LDA boss_intro_stars, X
    STA $0200, X
    INX
    DEY
    BNE @loop

    ; Start transition timer
    LDA #DELAY_BEFORE_STAGE_INT
    STA var_stage_transition_delay_int
    LDA #DELAY_BEFORE_STAGE_FRAC
    STA var_stage_transition_delay_frac

    ; New state
    INC var_scene_state

    RTS
.endproc


.proc UpdateBossIntro
    SEC
    LDA var_stage_transition_delay_frac
    SBC #$01
    STA var_stage_transition_delay_frac
    LDA var_stage_transition_delay_int
    SBC #$00
    STA var_stage_transition_delay_int
    BCS @done

    ;LDA #$00
    ;JSR InitFade
    LDA #$00 ; Fade out
    LDX #$05 ; Goto stage
    JSR RequestSceneTransition

    @done:
    RTS
.endproc


;=================================
; Subroutines

.proc CheckStageSelectInput
    ; Check if screen flash
    LDA var_stage_selected_flash
    BEQ @no_flash

    JSR StageSelectFlash

    RTS

    @no_flash:
    ; Check Start / A button
    BTN_JUST_PRESSED BTN_START
    BEQ @check_button_a

    JSR SelectionConfirmed
    RTS

    @check_button_a:
    BTN_JUST_PRESSED BTN_A
    BEQ @check_no_input

    JSR SelectionConfirmed
    RTS

    ; Check for directional input
    ; No input = skip all of this
    @check_no_input:
    LDA joypad1
    AND #$0F
    BNE @horizontal_input
    RTS

    ; Allow horizontal movement
    ; only when not selecting "home"
    @horizontal_input:
    LDA var_curY
    CMP #$03
    BEQ @check_up

    ; Check right input
    BTN_JUST_PRESSED BTN_RIGHT
    BEQ @check_left

    ; Play "menu select" effect
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    INC var_curX

    @check_left:
    BTN_JUST_PRESSED BTN_LEFT
    BEQ @check_up

    ; Play "menu select" effect
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    DEC var_curX

    @check_up:
    BTN_JUST_PRESSED BTN_UP
    BEQ @check_down

    ; Play "menu select" effect
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    DEC var_curY

    @check_down:
    BTN_JUST_PRESSED BTN_DOWN
    BEQ @cap_selections

    ; Play "menu select" effect
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    INC var_curY

    ; Check if HOME is selected
    ; If it is, set X to 1
    LDA var_curY
    CMP #CUR_Y_MAX
    BNE @cap_selections

    LDA #$01
    STA var_curX

    ; Wraps cursor around
    @cap_selections:
    ; Check if Y < 0
    LDA var_curY
    BPL @check_bottom_y_bound
    LDA #CUR_Y_MAX
    STA var_curY
    ; Set X to 1 if HOME is selected
    LDA #$01
    STA var_curX

    @check_bottom_y_bound:
    ; Check if Y > CUR_Y_MAX
    LDA var_curY
    CMP #CUR_Y_MAX + 1
    BNE @check_left_x_bound
    LDA #$00
    STA var_curY

    @check_left_x_bound:
    ; Check if X < 0
    LDA var_curX
    BPL @check_right_x_bound
    LDA #CUR_X_MAX
    STA var_curX

    @check_right_x_bound:
    ; Check if X > CUR_X_MAX
    LDA var_curX
    CMP #CUR_X_MAX + 1
    BNE @done
    LDA #$00
    STA var_curX

    @done:
    JSR CalculateSelectionID
    JSR BufferEyeTiles

    RTS
.endproc


.proc DrawStageSelectCursor
    LDA var_cur_state
    BEQ @hide_cursor

    ; Y positions
    LDA var_selection_id
    TAX
    LDA cursor_pos_y, X
    STA param0 ; backup current Y position

    STA CUR0_Y
    STA CUR1_Y

    CLC
    LDA cur_y_offsets, X
    ADC param0
    STA CUR2_Y
    STA CUR3_Y

    ; X positions
    LDA var_selection_id
    TAX
    LDA cursor_pos_x, X
    STA param0 ; backup current X position

    STA CUR0_X
    STA CUR2_X

    CLC
    LDA cur_x_offsets, X
    ADC param0
    STA CUR1_X
    STA CUR3_X

    RTS

    @hide_cursor:
    LDA #$F0
    STA CUR0_Y
    STA CUR1_Y
    STA CUR2_Y
    STA CUR3_Y

    RTS
.endproc


.proc DrawHomeArrows
    LDA var_arrow_frame
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA anim_home_arrow, X
    STA pointer0
    INX
    LDA anim_home_arrow, X
    STA pointer0 + 1

    LDX #$08
    LDY #$00
    @loop:
    LDA (pointer0), Y
    STA $02F8, Y
    INY
    DEX
    BNE @loop

    RTS
.endproc


.proc CalculateSelectionID
    ; Check if HOME is selected
    LDA var_curY
    CMP #CUR_Y_MAX
    BNE @calculate_normal

    LDA #$09
    STA var_selection_id
    RTS

    @calculate_normal:
    ; Multiply curY * 3
    LDA var_curY
    ASL
    ADC var_curY

    ; Add X and store the result
    ADC var_curX
    STA var_selection_id

    RTS
.endproc


.proc BufferEyeTiles
    LDA var_selection_id
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    ; Points to the appropriate
    ; tile IDs
    LDA rock_eye_tile_addr, X
    STA pointer0
    INX
    LDA rock_eye_tile_addr, X
    STA pointer0 + 1

    LDX #$0D
    LDY #$00
    @loop:
    LDA (pointer0), Y
    STA metatile_id_buffer, Y
    INY
    DEX
    BNE @loop

    RTS
.endproc


.proc SelectionConfirmed
    ; Skip if center is selected
    LDA var_selection_id
    CMP #$04
    BNE @stop_music
    RTS

    @stop_music:
    INC var_stage_selected_flash
    JSR famistudio_music_stop
    ; Play "teleport" SFX
    LDA #$00
    LDX #$00
    JSR famistudio_sfx_play

    ; Check if HOME is selected
    LDA var_selection_id
    CMP #$09
    BNE @stage_start_normal

    ; Init fade out
    LDA #$00
    LDX #$FF
    JSR InitFade

    RTS

    @stage_start_normal:
    LDA #FLASH_DELAY
    STA var_stage_select_flash_timer

    LDA #$01
    STA var_stage_select_flash_state

    LDA #DELAY_BEFORE_TRANSITION
    STA var_delay_before_transition

    RTS
.endproc


.proc StageSelectFlash
    ; Handle delay before fade out
    DEC var_delay_before_transition
    BNE @update_flash_timer

    ; Init fade out
    LDA #$00
    LDX #$FF
    JSR InitFade

    ; New state
    INC var_scene_state

    RTS

    ; Handle flash timer
    @update_flash_timer:
    DEC var_stage_select_flash_timer
    BNE @done

    ; Flash timer finished, update palette
    LDA var_stage_select_flash_state
    TAX
    LDA pal_selected_flash, X
    STA palBG0
    INC palBG_Flag

    ; Invert flash state
    LDA var_stage_select_flash_state
    EOR #$01
    STA var_stage_select_flash_state

    ; Reset flash timer
    LDA #FLASH_DELAY
    STA var_stage_select_flash_timer

    @done:
    RTS
.endproc
