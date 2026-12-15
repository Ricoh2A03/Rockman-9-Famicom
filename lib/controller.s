.segment "CODE_FIXED"
; Controller Reading
;============================================================================================
; 7654 3210
; |||| ||||
; |||| |||+- A
; |||| ||+-- B
; |||| |+--- Select
; |||| +---- Start
; |||+------ Up
; ||+------- Down
; |+-------- Left
; +--------- Right
;============================================================================================

.include "zero_page_imports.inc"

.export InputJustPressed
.export InputIsPressed
.export ReadController


.proc ReadController ;; Reads controller
    LDA joypad1
    STA joypad1_prev

    LDA #$01
    STA $4016
    LDA #$00
    STA $4016
    LDX #$08
    @ReadControllerLoop:
    LDA $4016
    LSR
    ROL joypad1
    DEX
    BNE @ReadControllerLoop
    RTS
.endproc


.proc InputJustPressed ;; Checks if button was pressed once
    LDA joypad1
    AND param0
    BEQ @no_match

    LDA joypad1_prev
    AND param0
    BNE @no_match

    LDA #$01
;    JMP @done
    RTS

    @no_match:
    LDA #$00
    @done:
    RTS
.endproc


.proc InputIsPressed
    LDA joypad1
    AND param0
    BEQ @not_pressed

    LDA #$01
    RTS

    @not_pressed:
    LDA #$00
    RTS
.endproc
