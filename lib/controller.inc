BTN_RIGHT  = %00000001
BTN_LEFT   = %00000010
BTN_DOWN   = %00000100
BTN_UP     = %00001000
BTN_START  = %00010000
BTN_SELECT = %00100000
BTN_B      = %01000000
BTN_A      = %10000000

.import InputJustPressed
.import InputIsPressed

.macro BTN_JUST_PRESSED btn
    LDA #btn
    STA param0
    JSR InputJustPressed
.endmacro


.macro BTN_IS_PRESSED btn
    LDA #btn
    STA param0
    JSR InputIsPressed
.endmacro
