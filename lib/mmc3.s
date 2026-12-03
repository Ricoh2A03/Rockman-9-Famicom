.ifndef MMC3_CONSTANTS_INC
    MMC3_CONSTANTS_INC = 1

    .export BANK_SELECT, BANK_DATA
    .export NAMETABLE_ARR
    .export PRG_RAM_PROTECT
    .export IRQ_LATCH, IRQ_RELOAD, IRQ_DISABLE, IRQ_ENABLE

    BANK_SELECT     = $8000
    BANK_DATA       = $8001

    NAMETABLE_ARR   = $A000
    PRG_RAM_PROTECT = $A001

    IRQ_LATCH       = $C000
    IRQ_RELOAD      = $C001
    IRQ_DISABLE     = $E000
    IRQ_ENABLE      = $E001

    .macro SWITCH_BANK bank_sel, bank_num
        LDA bank_sel
        STA BANK_SELECT
        LDA bank_num
        STA BANK_DATA
    .endmacro

.endif
