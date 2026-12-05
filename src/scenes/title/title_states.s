;=================================
; Includes
;.include "../../scene_handler.inc"
.import RequestSceneTransition

;=================================
; Constants
; Fire an IRQ after drawing logo
TITLE_IRQ_0 = $4F
; Speed at which logo and art scroll
INIT_SCROLL_SPEED = $0C ; 13 0A
COPYRIGHT_STATE_FRAME_COUNT = $05
COPYRIGHT_FADE_DELAY = $03
DELAY_BEFORE_SCROLL = $0F
DELAY_AFTER_FLASH = $12

;=================================
; Variables
var_scene_state = $0400

var_copyright_fade_state = $0401
var_copyright_fade_timer = $0402

var_delay_timer = $0401

var_logo_flash_delay = $0401
var_current_flash = $0402

var_text_flash_delay = $0401
var_text_flash_state = $0402

var_need_to_fade = $0401
var_fade_delay = $0402

var_art_scroll_count = $0409
var_title_art_scroll = $040A


;=================================
; Fades in title scene
;.proc StateFadeIn
;    LDA #TITLE_IRQ_0
;
;    STA IRQ_LATCH
;    STA IRQ_RELOAD
;    STA IRQ_ENABLE
;
;    ; Check if finished
;    ;LDA var_copyright_fade_state
;    ;CMP #COPYRIGHT_STATE_FRAME_COUNT
;    ;BEQ @switch_to_delay_state
;
;    ; Decrement timer
;    ;DEC var_copyright_fade_timer
;    ;BNE @done
;
;    ; Update letter color
;    ;LDA var_copyright_fade_state
;    ;TAX
;    ;LDA pal_bg_title_fade_in, X 
;    ;STA palBG1 + 2
;
;    ;INC var_copyright_fade_state
;    ;LDA #COPYRIGHT_FADE_DELAY
;    ;STA var_copyright_fade_timer
;    ;INC palBG_Flag
;
;    ;JMP @done
;
;    @switch_to_delay_state:
;    INC var_scene_state
;
;    LDA #DELAY_BEFORE_SCROLL
;    STA var_delay_timer
;
;    @done:
;    RTS
;.endproc

;=================================
; Small delay after fading in
.proc StateDelayAfterFade
    ; Split screen at copyright
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    LDA fadeState
    BNE @done

    DEC var_delay_timer
    BNE @done

    @switch_to_scroll_state:
    ; New state
    INC var_scene_state

    ; Set current nametable to $2000
    LDA PPU_CONTROL_FLAGS
    AND #%11111100
    STA PPU_CONTROL_FLAGS

    ; Set initial logo scroll
    LDA #$00
    STA screenX
    STA var_art_scroll_count
    LDA #$FF
    STA scrollX

    ; Set initial art scroll
    LDA #$00
    STA var_title_art_scroll

    @done:
    RTS
.endproc

;=================================
; Starts scrolling logo and art
.proc StateInitialScroll
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    CLC
    LDA var_title_art_scroll
    ADC #INIT_SCROLL_SPEED
    ; Switch to a new state
    BCS @switch_to_delay_state

    ; Art scroll
    CLC
    LDA var_title_art_scroll
    ADC #INIT_SCROLL_SPEED
    STA var_title_art_scroll

    ; Logo scroll
    SEC
    LDA scrollX
    SBC #INIT_SCROLL_SPEED
    STA scrollX

    ; Move sprites
    JSR SetLogoSprites
    JSR MoveLogoSprites
    JSR SetRockSprites
    JSR MoveRockSprites

    JMP @done

    @switch_to_delay_state:
    INC var_scene_state

    JSR ClearSprites
    JSR SetLogoSprites
    JSR SetRockSprites

    ; Set wait timer
    LDA #DELAY_BEFORE_SCROLL
    STA var_delay_timer

    LDA #$00
    STA screenX
    STA scrollX

    LDA #$FF
    STA var_title_art_scroll

    LDA PPU_CONTROL_FLAGS
    AND #%11111100
    STA PPU_CONTROL_FLAGS

    @done:
    RTS
.endproc



.proc StateDelay
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    DEC var_delay_timer

    LDA var_delay_timer
    BNE @done

    ; Switch to logo flash state
    INC var_scene_state

    ; Set first stage of palette flash
    LDX #$00
    LDA anim_bg_pal_flash, X
    STA pointer0
    INX
    LDA anim_bg_pal_flash, X
    STA pointer0 + 1

    LDY #$00
    LDX #$10
    @bg_flash_loop:
    LDA (pointer0), Y
    STA palBG0, Y
    INY
    DEX
    BNE @bg_flash_loop

    LDX #$00
    LDA anim_spr_pal_flash, X
    STA pointer0
    INX
    LDA anim_spr_pal_flash, X
    STA pointer0 + 1

    LDY #$00
    LDX #$04
    @spr_flash_loop:
    LDA (pointer0), Y
    STA palSPR1, Y
    INY
    DEX
    BNE @spr_flash_loop

    LDA #FRAMES_BETWEEN_FLASHES
    STA var_logo_flash_delay
    LDA #$00
    STA var_current_flash
    LDA #$01
    STA palBG_Flag
    STA palSPR_Flag

    @done:
    RTS
.endproc



; sceneVar1 - timer between flashes 
; sceneVar2 - current flash
.proc StateFlashLogo
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    DEC var_logo_flash_delay
    LDA var_logo_flash_delay
    BNE @done

    ;; Increase current flash when timer finishes
    INC var_current_flash
    LDA var_current_flash
    CMP #$04
    BEQ @switch_to_delay_state

    ;; Grab appropriate ID
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    ;; Load current bg flash palette address
    LDA anim_bg_pal_flash, X
    STA pointer0
    INX
    LDA anim_bg_pal_flash, X
    STA pointer0 + 1

    ;; BG Palette load loop
    LDX #$10
    LDY #$00
    @pal_loop:
    LDA (pointer0), Y
    STA palBG0, Y
    INY
    DEX
    BNE @pal_loop

    INC palBG_Flag

    ;; Grab appropriate ID
    LDA var_current_flash
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    ;; Load current sprite flash palette address
    LDA anim_spr_pal_flash, X
    STA pointer0
    INX
    LDA anim_spr_pal_flash, X
    STA pointer0 + 1

    ;; Sprite Palette load loop
    LDX #$04
    LDY #$00
    @spr_pal_loop:
    LDA (pointer0), Y
    STA palSPR1, Y
    INY
    DEX
    BNE @spr_pal_loop

    INC palSPR_Flag

    ; Time between flashes
    LDA #FRAMES_BETWEEN_FLASHES
    STA var_logo_flash_delay

    JMP @done

    @switch_to_delay_state:
    INC var_scene_state

    LDA #DELAY_AFTER_FLASH
    STA var_delay_timer

    @done:
    RTS
.endproc



; sceneVar1 - timer
.proc StateDelayAfterFlash
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    DEC var_delay_timer
    BEQ @switch_to_input_wait_state

    JMP @done

    @switch_to_input_wait_state:
    INC var_scene_state

    ; Play title theme
    LDA #$00
    JSR famistudio_music_play

    ; Setup text flash timer
    LDA #$02
    STA var_text_flash_delay

    ; Flash state (invisible)
    LDA #$00
    STA var_text_flash_state

    @done:
    RTS
.endproc



; sceneVar1 - text flash timer
; sceneVar2 - flash state
.proc StateWaitForInput
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    ; Check Start button
    ; Start transition if pressed
    BTN_JUST_PRESSED BTN_START
    BNE @switch_to_screen_transition

    ; Decrement timer
    DEC var_text_flash_delay
    BNE @done

    ; Timer finished
    ; Check current flash state
    LDA var_text_flash_state
    BNE @hide_text

    ; Show text
    INC var_text_flash_state

    LDX #$00
    LDY #$17
    @buffer_text_loop:
    LDA button_text, X
    STA metatile_id_buffer, X
    INX
    DEY
    BNE @buffer_text_loop

    LDA #FRAMES_TEXT_VISIBLE
    STA var_text_flash_delay

    JMP @done

    @hide_text:
    DEC var_text_flash_state

    LDX #$00
    LDY #$17
    @buffer_text_hide_loop:
    LDA button_text_clear, X
    STA metatile_id_buffer, X
    INX
    DEY
    BNE @buffer_text_hide_loop

    LDA #FRAMES_TEXT_HIDDEN
    STA var_text_flash_delay

    JMP @done

    @switch_to_screen_transition:
    INC var_scene_state

    ; Play "teleport" SFX
    LDA #$00
    STA var_need_to_fade
    STA var_title_art_scroll
    LDX #$00
    JSR famistudio_sfx_play

    ; Delay before fade out
    LDA #$0A
    STA var_fade_delay

    ; Hide button prompt
    LDX #$00
    LDY #$17
    @hide_text_loop:
    LDA button_text_clear, X
    STA metatile_id_buffer, X
    INX
    DEY
    BNE @hide_text_loop

    @done:
    RTS
.endproc



.proc StateGoToMenu
    LDA #TITLE_IRQ_0

    STA IRQ_LATCH
    STA IRQ_RELOAD
    STA IRQ_ENABLE

    ; Art scroll
    CLC
    LDA var_title_art_scroll
    ADC #$09
    STA var_title_art_scroll

    JSR SetRockSprites
    JSR MoveRockSpritesLeft

    LDA fadeState
    BNE @done

    ; Check if need to fade out
    ;LDA var_need_to_fade
    ;BEQ @fade_delay_timer

    ; Scene transition if finished
    ;LDA fadeState
    ;BEQ @goto_menu_scene

    ; Check fade timer
    ;LDA fadeCount
    ;BEQ @fade_timer_finished

    ;DEC fadeCount
    ;JMP @done

    @fade_timer_finished:
    ;LDA fadeWait
    ;STA fadeCount
    ;DEC fadeState

    ;JSR FadeOutBGUpdate
    ;JSR FadeOutSPRUpdate

    ;JMP @done

    @fade_delay_timer:
    ; Fade out check
    LDA var_fade_delay
    BMI @setup_fade_out

    ; Decrement timer
    DEC var_fade_delay
    JMP @done

    @setup_fade_out:

    ;JSR InitFade
    ;LDA #$01
    ;STA var_need_to_fade

    ;JMP @done

    @goto_menu_scene:
    LDA #$00 ; Fade out
    LDX #MAIN_MENU_SCENE ; Menu scene
    JSR RequestSceneTransition

    ;LDA #$02
    ;STA IRQ_DISABLE
    ;STA currentScene
    ;JSR LoadScene

    @done:
    RTS
.endproc
