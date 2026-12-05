.SEGMENT "CODE_FIXED"

.include "../lib/zero_page_imports.inc"
.include "../lib/ram_imports.inc"
.include "../lib/wram_imports.inc"

.import SCENE_TO_ID_TABLE

.import InitFade
.import InitScene
.import LoadScene

.export RequestSceneTransition
.export UpdateSceneTransition


NO_TRANSITION_STATE = $00
FADE_OUT_STATE = $01
LOAD_STATE = $02
FADE_IN_STATE = $03

SCENE_TRANSITION_STATES:
    .byte $FF, $FF
    .word FadeOutTransitionState-1
    .word LoadTransitionState-1
    .word FadeInTransitionState-1

; A register:
; 0 - no fade, 1 - fade in, 2 - out, 3 - both
; X register - new scene ID
.proc RequestSceneTransition
    ; Set request only when request is inactive
    STA param0 ; backup A
    LDA transitionRequested
    BEQ @set_transition_request
    RTS

    @set_transition_request:
    STX sceneToLoad
    LDA param0 ; fade configuration
    JSR InitFade

    LDA #FADE_OUT_STATE
    STA transitionState

    LDA #$01
    STA transitionRequested
    RTS
.endproc


.proc UpdateSceneTransition
    JSR _TransitionStateMachine
    RTS
.endproc


.proc _TransitionStateMachine
    LDA transitionState
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA SCENE_TRANSITION_STATES + 1, X
    PHA
    LDA SCENE_TRANSITION_STATES, X
    PHA

    RTS
.endproc


;=================================
; Transition States

.proc FadeOutTransitionState
    LDA fadeState
    BNE @done

    ; Load new scene when fade out finishes
    LDA sceneToLoad
    STA currentScene
    JSR LoadScene

    LDA #LOAD_STATE
    STA transitionState

    @done:
    RTS
.endproc


.proc LoadTransitionState
    LDA buffer_load_state
    BNE @done

    ; Init scene and start fade in
    JSR InitScene
    LDA #FADE_IN_STATE
    STA transitionState

    ; Fade in
    LDA #$01
    JSR InitFade

    @done:
    RTS
.endproc


.proc FadeInTransitionState
    LDA fadeState
    BNE @done

    ; Finish transition when faded in
    LDA #$00
    STA transitionRequested

    @done:
    RTS
.endproc

