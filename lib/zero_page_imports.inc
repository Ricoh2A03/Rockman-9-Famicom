; Variables
.importzp frameCount
.importzp current_bank

.importzp joypad1_prev
.importzp joypad1

.importzp palBG_Flag
.importzp palBG0, palBG1, palBG2, palBG3, tar_palBG

.importzp palSPR_Flag
.importzp palSPR0, palSPR1, palSPR2, palSPR3, tar_palSPR

.importzp PPU_CONTROL_FLAGS, PPU_MASK_FLAGS

; Pointers
.importzp metatiles_ptr, map_ptr

.importzp transitionRequested
.importzp transitionState

.importzp pointer0
.importzp pointer1
.importzp pointer2
.importzp pointer3
.importzp dialogPtr

; Parameters

.importzp param0
.importzp param1
.importzp param2
.importzp param3
.importzp param4
.importzp param5

; Return Values

.importzp return0
.importzp return1
.importzp return2
.importzp return3

; Timers

; IRQ

.importzp A12_inv
.importzp IRQ_id, IRQ_value, IRQ_state, IRQ_flag
