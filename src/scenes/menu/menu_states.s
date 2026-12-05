;=================================
; Includes
.include "../scenes.inc"

;=================================
; Constants
MAX_OPTION_COUNT = $06
CURSOR_FLASH_SPEED = $12

;=================================
; Variables
var_cursor_selection = $0401
var_cursor_timer = $0402
var_cursor_state = $0403 ; 1 = visible


cursor_sprite:
    .byte $00, $1D, $00, $00

cursor_y_pos_main_menu:
    .byte $4F, $5F, $6F, $7F, $8F, $9F, $AF

MAIN_MENU_ACTIONS:
    .word StateGoToStageSelect-1
    .word NoMenuButtonAction-1
    .word NoMenuButtonAction-1
    .word NoMenuButtonAction-1
    .word NoMenuButtonAction-1
    .word NoMenuButtonAction-1
    .word StateGoToTitle-1



; sceneVar1 - selection
.proc StateMenuMain
    ; Check B input
    ; Go to "back" option
    BTN_JUST_PRESSED BTN_B
    BEQ @check_select

    ; Play sfx
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    LDA #MAX_OPTION_COUNT
    STA var_cursor_selection

    ; Reset cursor flash timer
    LDA #CURSOR_FLASH_SPEED
    STA var_cursor_timer
    LDA #$01
    STA var_cursor_state

    JMP @draw_cursor

    ; Check Select input
    ; Scroll through options
    @check_select:
    BTN_JUST_PRESSED BTN_SELECT
    BEQ @check_down

    ; Play sfx
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    INC var_cursor_selection

    ; Reset cursor flash timer
    LDA #CURSOR_FLASH_SPEED
    STA var_cursor_timer
    LDA #$01
    STA var_cursor_state

    JMP @cap_cursor_down

    ; Check Down input
    @check_down:
    BTN_JUST_PRESSED BTN_DOWN
    BEQ @check_up

    ; Play sfx
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    INC var_cursor_selection

    ; Reset cursor flash timer
    LDA #CURSOR_FLASH_SPEED
    STA var_cursor_timer
    LDA #$01
    STA var_cursor_state

    JMP @cap_cursor_down

    ; Check Up input
    @check_up:
    BTN_JUST_PRESSED BTN_UP
    BEQ @draw_cursor

    ; Play sfx
    LDA #$02
    LDX #$00
    JSR famistudio_sfx_play

    DEC var_cursor_selection

    ; Reset cursor flash timer
    LDA #CURSOR_FLASH_SPEED
    STA var_cursor_timer
    LDA #$01
    STA var_cursor_state

    ; Selection bounds
    @cap_selection:
    LDA var_cursor_selection
    BPL @cap_cursor_down

    LDA #MAX_OPTION_COUNT
    STA var_cursor_selection
    JMP @draw_cursor

    @cap_cursor_down:
    LDA var_cursor_selection
    CMP #MAX_OPTION_COUNT + 1
    BNE @draw_cursor

    LDA #$00
    STA var_cursor_selection

    @draw_cursor:
    ; Handle cursor flash timer
    DEC var_cursor_timer
    BNE @continue

    ; Reset timer if finished
    LDA #CURSOR_FLASH_SPEED
    STA var_cursor_timer

    ; Change cursor state
    LDA var_cursor_state
    EOR #$01
    STA var_cursor_state

    @continue:
    JSR DrawCursor

    ; Check Start input
    ; Choose an option
    BTN_JUST_PRESSED BTN_START
    BEQ @check_select_a

    JMP @make_selection

    ; Same as Start button
    @check_select_a:
    BTN_JUST_PRESSED BTN_A
    BEQ @done

    @make_selection:
    ; Play "teleport" SFX
    LDA #$00
    LDX #$00
    JSR famistudio_sfx_play

    ; Execute Selection
    JSR ProcessMainMenuSelection

    ; Hide cursor
    LDA #$F0
    STA $0200

    @done:
    RTS
.endproc



.proc StateGoToStageSelect
    LDA #$00 ; Fade out
    LDX #$04 ; Stage select
    JSR RequestSceneTransition

    RTS
.endproc



.proc StateGoToTitle
    LDA #$00 ; Fade out
    LDX #TITLE_SCENE ; Title
    JSR RequestSceneTransition

    JSR famistudio_music_stop

    RTS
.endproc



.proc NoMenuButtonAction
    LDA #$04
    LDX #$00
    JSR famistudio_sfx_play

    RTS
.endproc



;=================================
; Subroutines

.proc DrawCursor
    ; Draw Cursor
    LDX #$00
    @cursor_draw_loop:
    LDA cursor_sprite, X
    STA $0200, X
    INX
    CPX #$04
    BNE @cursor_draw_loop

    ; Set cursor Y
    LDA var_cursor_selection
    TAX
    LDA cursor_y_pos_main_menu, X
    STA $0200

    ; Set cursor X
    LDA #$40
    STA $0203

    ; Check if need to hide cursor
    LDA var_cursor_state
    BNE @done

    LDA #$F0
    STA $0200

    @done:
    RTS
.endproc
