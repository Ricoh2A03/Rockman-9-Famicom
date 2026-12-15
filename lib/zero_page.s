.segment "ZEROPAGE"

.exportzp frameCount
.exportzp current_bank

.exportzp joypad1
.exportzp joypad1_prev

.exportzp palBG_Flag
.exportzp palBG0, palBG1, palBG2, palBG3, tar_palBG

.exportzp palSPR_Flag
.exportzp palSPR0, palSPR1, palSPR2, palSPR3, tar_palSPR

.exportzp PPU_CONTROL_FLAGS, PPU_MASK_FLAGS

.exportzp metatiles_ptr, map_ptr

.exportzp transitionRequested
.exportzp transitionState

.exportzp pointer0
.exportzp pointer1
.exportzp pointer2
.exportzp pointer3

.exportzp param0
.exportzp param1
.exportzp param2
.exportzp param3
.exportzp param4
.exportzp param5

.exportzp return0
.exportzp return1
.exportzp return2
.exportzp return3

.exportzp A12_inv
.exportzp IRQ_id, IRQ_value, IRQ_state, IRQ_flag


frameCount:
    .res 1

current_bank:
    .res 1

joypad1_prev:
    .res 1
joypad1:
    .res 1

palBG_Flag:
    .res 1
palBG0:
    .res 4
palBG1:
    .res 4
palBG2:
    .res 4
palBG3:
    .res 4
tar_palBG:
    .res 16


palSPR_Flag:
    .res 1
palSPR0:
    .res 4
palSPR1:
    .res 4
palSPR2:
    .res 4
palSPR3:
    .res 4
tar_palSPR:
    .res 16

PPU_CONTROL_FLAGS:
    .res 1
PPU_MASK_FLAGS:
    .res 1

metatiles_ptr:
    .res 2
map_ptr:
    .res 2

transitionRequested: .res 1
transitionState: .res 1

pointer0:     .res 2
pointer1:     .res 2
pointer2:     .res 2
pointer3:     .res 2

param0:       .res 1
param1:       .res 1
param2:       .res 1
param3:       .res 1
param4:       .res 1
param5:       .res 1

return0:      .res 1
return1:      .res 1
return2:      .res 1
return3:      .res 1

A12_inv:
    .res 1

IRQ_id:
    .res 1
IRQ_value:
    .res 1
IRQ_state:
    .res 1
IRQ_flag:
    .res 1
