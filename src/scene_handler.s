.include "../lib/zero_page_imports.inc"
.include "../lib/ram_imports.inc"
.include "../lib/wram_imports.inc"

.import InitFade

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

    LDA #$01
    STA transitionRequested
    RTS
.endproc


.proc UpdateSceneTransition
    RTS
.endproc
