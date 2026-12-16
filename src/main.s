.segment "HEADER"
  .byte $4E, $45, $53, $1A
  .byte $20               ; 16KB PRG banks
  .byte $20               ; CHR ROM
  .byte $42
  .byte $00
  .byte $01, $00, $00, $00, $00, $00, $00, $00

; Save Data requirements:
; Defeated bosses - 1 byte (8 bits = 8 bosses)
; Lives - 1 byte
; E-Tanks - 1 byte
;; Lives and E-Tanks (4 bits for lives and 4 for E-Tanks)
; Bolts - 2 bytes (999 cap)
; Beats - 1 byte
; Eddies - 1 byte



.segment "VECTORS"
    .addr nmi_handler
    .addr reset_handler
    .addr irq_handler


;.segment "BANK1"
;    nmtbl_stage_select:
;       .incbin "maps/nmtbl_stage_select.s"

;.segment "BANK2"
;    .include "mus/music.s"

;
;
.segment "CODE"
.include "mus/music_menus.s"
.include "mus/sfx.s"


.segment "CODE_FIXED"

.include "../lib/ppu_imports.inc"
.include "../lib/controller.inc"
.include "../lib/zero_page_imports.inc"
.include "../lib/ram_imports.inc"
.include "../lib/wram_imports.inc"
.include "../lib/mmc3_imports.inc"
.include "scenes/scenes.inc"
.include "scene_handler.inc"


.import famistudio_init
.import famistudio_music_play
.import famistudio_music_stop
.import famistudio_update

.import famistudio_sfx_init
.import famistudio_sfx_play


.import ReadController


.import LoadTitleScreen
.import InitTitle
.import UpdateTitle

.import LoadMenuScreen
.import InitMenu
.import UpdateMenu

.import LoadStageSelect
.import InitStageSelect
.import UpdateStageSelect

.import LoadStage
.import InitStage
.import UpdateStage

.import TitleSplits
.import BossIntroSplit

.export InitScene
.export LoadScene

.export SCENE_TO_ID_TABLE


SCENE_LOAD_TABLE:
    .byte $FF, $FF
    .byte $FF, $FF
    .word LoadTitleScreen-1
    .word LoadMenuScreen-1
    .word LoadStageSelect-1
    .word LoadStage-1

SCENE_INIT_TABLE:
    .byte $FF, $FF
    .byte $FF, $FF
    .word InitTitle-1
    .word InitMenu-1
    .word InitStageSelect-1
    .word InitStage-1

SCENE_UPDATE_TABLE:
    .byte $FF, $FF
    .byte $FF, $FF
    .word UpdateTitle-1
    .word UpdateMenu-1
    .word UpdateStageSelect-1
    .word UpdateStage-1

NAMETABLE_UPDATE_ROUTINES:
    .byte $FF, $FF
    .word DrawNametableFromBuffer-1
    .word UpdateClearNametable-1


SCENE_TO_ID_TABLE:
    .byte $00, $02, $04, $06, $08, $0A, $0C, $0E
    .byte $10, $12, $14, $16, $18, $1A, $1C, $1E

SCENE_BANK_TABLE:
    .byte $00, $00, $00, $00, $01, $02



.proc reset_handler
        SEI             ; ignore IRQs
        CLD             ; disable decimal mode
        LDX #$40
        STX $4017       ; disable APU frame IRQ
        LDX #$FF
        TXS             ; Set up stack
        INX             ; now X = 0
        STX PPU_CTRL    ; disable NMI
        STX PPU_MASK    ; disable rendering
        STX $4010       ; disable DMC IRQs
        BIT PPU_STATUS
    @vblankwait1:
        BIT PPU_STATUS
        BPL @vblankwait1
        TXA
        LDX #$00
    @clrmem:
        STA $0000, X
        STA $0100, X
        STA $0200, X
        STA $0300, X
        STA $0400, X
        STA $0500, X
        STA $0600, X
        STA $0700, X

        STA $6100, X
        STA $6200, X
        STA $6300, X
        STA $6400, X
        STA $6500, X
        STA $6600, X
        STA $6700, X
        STA $6800, X
        STA $6900, X

        STA $7000, X
        STA $7100, X
        STA $7200, X
        STA $7300, X
        STA $7400, X
        STA $7500, X
        STA $7600, X
        STA $7700, X
        STA $7800, X
        STA $7900, X

        INX
        BNE @clrmem
        ;; Clear ShadowOAM
        LDX #$00
        LDA #$FF
    @clear_shadow_oam:
        STA $0200, X
        INX
        CPX #$00
        BNE @clear_shadow_oam
    @vblankwait2:
        BIT PPU_STATUS
        BPL @vblankwait2

        ; Set mirroring
        LDA #$00
        STA NAMETABLE_ARR

        ; WRAM read/write
        LDA #$80
        STA PRG_RAM_PROTECT

        ; Disable MMC3 interrupts
        STA IRQ_DISABLE

        ; Prepare PPU rendering and jump to the main loop
        LDA #%00000000
        STA PPU_MASK_FLAGS
        STA PPU_MASK

        ; Clear nametable
        LDA PPU_STATUS
        LDA #$24
        STA PPU_ADDR
        LDA #$00
        STA PPU_ADDR

        LDX #$00
        LDY #$04
        @nametable_init_clear_loop:
        STA PPU_DATA
        INX

        BNE @nametable_init_clear_loop

        DEY
        BNE @nametable_init_clear_loop

        ; Set palette
        LDA PPU_STATUS
        LDA #$3F
        STA PPU_ADDR
        LDA #$00
        STA PPU_ADDR

        LDX #$20
        LDA #$0F
        @pal_loop:
        STA PPU_DATA
        DEX
        BNE @pal_loop

        ; enable NMI
        LDA #%10001000
        STA PPU_CONTROL_FLAGS
        STA PPU_CTRL

        ;; Reset scroll
        LDA PPU_STATUS
        LDA #$00
        STA scrollX
        STA scrollY

        ;; Initialize scene
        LDA #TITLE_SCENE ; title scene for tests
        STA currentScene
        JSR LoadScene
        JSR InitScene

        ; Set Music
        LDX #<music_data_menus
        LDY #>music_data_menus
        LDA #$01 ; non-zero for NTSC
        JSR famistudio_init

        ; Set SFX
        LDX #<sounds
        LDY #>sounds
        JSR famistudio_sfx_init

        ;; Enable external interrupts
        CLI

        JMP main
.endproc



.proc main
    @main_loop:
        LDA #$00
        STA NMIFlag
        STA frameFinished

        ; Check if need to update fade
        LDA fadeState
        BEQ @check_transition

        JSR UpdateFade

        ; Check if need to update transition
        @check_transition:
        LDA transitionRequested
        BEQ @check_buffer_load

        JSR UpdateSceneTransition

        ; Check if need to buffer tiles
        @check_buffer_load:
        LDA nametable_draw_mode
        CMP #$01
        BNE @update_scene

        JSR BufferNametable
        JSR famistudio_update
        JMP @waste_time

    @update_scene:
        ; Check if scene is still loading
        ; If yes, skip updating
        LDA transitionState
        CMP #$02
        BEQ @update_sound

        JSR ReadController
        JSR UpdateScene

        @update_sound:
        JSR famistudio_update

    @waste_time:
        LDA #$01
        STA frameFinished
        LDA NMIFlag
        BEQ @waste_time
        JMP @main_loop
.endproc



.proc LoadScene
    STA IRQ_DISABLE

    LDA currentScene
    TAX

    ; Switch to appropriate PRG bank
    LDA #$06
    STA BANK_SELECT
    LDA SCENE_BANK_TABLE, X
    STA BANK_DATA

    LDA currentScene
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA SCENE_LOAD_TABLE + 1, X
    PHA
    LDA SCENE_LOAD_TABLE, X
    PHA

    RTS
.endproc



.proc InitScene
    LDA currentScene
    TAX

    ; Check current A12 mode
    LDA A12_inv
    BEQ @no_inv

    LDA #$06
    ORA #%10000000
    JMP @set_bank

    @no_inv:
    ; Switch to appropriate PRG bank
    LDA #$06

    @set_bank:
    STA BANK_SELECT
    LDA SCENE_BANK_TABLE, X
    STA BANK_DATA

    LDA currentScene
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA SCENE_INIT_TABLE + 1, X
    PHA
    LDA SCENE_INIT_TABLE, X
    PHA

    RTS
.endproc



.proc UpdateScene
    LDA currentScene
    TAX

    ; Check current A12 mode
    LDA A12_inv
    BEQ @no_inv

    LDA #$06
    ORA #%10000000
    JMP @set_bank

    @no_inv:
    ; Switch to appropriate PRG bank
    LDA #$06

    @set_bank:
    STA BANK_SELECT
    LDA SCENE_BANK_TABLE, X
    STA BANK_DATA

    LDA currentScene
    TAX
    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA SCENE_UPDATE_TABLE + 1, X
    PHA
    LDA SCENE_UPDATE_TABLE, X
    PHA

    RTS
.endproc



.proc nmi_handler
        PHP ; push CPU Status register to stack 
        PHA ; push A
        TYA
        PHA ; push Y
        TXA
        PHA ; push X

        INC frameCount

        LDA frameFinished
        BNE @dont_skip_nmi
        JMP @end_nmi

        @dont_skip_nmi:
        ; turn rendering off
        LDA #%00000000
        STA PPU_MASK

        LDA #$01 ; set NMI flag to true
        STA NMIFlag

        ;; Update palettes ;;
        LDA palBG_Flag
        BEQ @check_spr_palette_flag

        ; Prepare BG address
        LDA PPU_STATUS
        LDA #$3F
        STA PPU_ADDR
        LDA #$00
        STA PPU_ADDR

        LDX #$10
        LDY #$00
    @bg_palettes_loop:
        LDA palBG0, Y
        STA PPU_DATA
        INY
        DEX
        BNE @bg_palettes_loop

        LDA #$00
        STA palBG_Flag

        ; Sprite palettes
    @check_spr_palette_flag:
        LDA palSPR_Flag
        BEQ @need_to_draw_nametable

        ; Prepare sprite address
        LDA PPU_STATUS
        LDA #$3F
        STA PPU_ADDR
        LDA #$10
        STA PPU_ADDR

        LDX #$10
        LDY #$00
    @spr_palettes_loop:
        LDA palSPR0, Y
        STA PPU_DATA
        INY
        DEX
        BNE @spr_palettes_loop

        LDA #$00
        STA palSPR_Flag

    @need_to_draw_nametable:
        JSR DrawNametableWCommands

    @mask_and_scroll:
        LDA nametable_draw_mode
        BEQ @sprite_dma
        JSR UpdateNametableVBlank

    @sprite_dma:
        ; Sprite DMA
        LDA #$00
        STA PPU_OAMADDR
        LDA #$02
        STA PPU_OAM_DMA

        ; Set base nametable
        LDA PPU_STATUS
        LDA #$20
        STA PPU_ADDR
        LDA #$00
        STA PPU_ADDR

        ; Nametable X
        LDA PPU_CONTROL_FLAGS
        AND #%11111110       ; очистить бит 0
        ORA screenX          ; записать туда 0 или 1
        STA PPU_CONTROL_FLAGS

        ; Nametable Y
        ;LDA PPU_CONTROL_FLAGS
        AND #%11111101
        ORA screenY
        STA PPU_CONTROL_FLAGS

        @set_ppu_ctrl:
        LDA PPU_CONTROL_FLAGS
        STA PPU_CTRL

        LDA scrollX
        STA PPU_SCROLL
        LDA scrollY
        STA PPU_SCROLL

    ;; Restore rendering settings
        LDA PPU_MASK_FLAGS
        STA PPU_MASK

    @end_nmi:
        PLA ; pull X
        TAX
        PLA ; pull Y
        TAY
        PLA ; pull A
        PLP ; pull CPU Status register from stack
        RTI
.endproc



.proc irq_handler
    PHP ; push CPU Status register to stack 
    PHA ; push A
    TYA
    PHA ; push Y
    TXA
    PHA ; push X

    ; IRQ Logic
    ; Aknowledge IRQ
    STA IRQ_DISABLE

    JSR IRQ_Update

    @leave_irq:
    PLA ; pull X
    TAX
    PLA ; pull Y
    TAY
    PLA ; pull A
    PLP ; pull CPU Status register from stack
    RTI
.endproc



.proc IRQ_Update
    LDA IRQ_id
    TAX

    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA IRQ_UPDATE_TABLE + 1, X
    PHA
    LDA IRQ_UPDATE_TABLE, X
    PHA

    RTS
.endproc



.proc UpdateNametableVBlank
    LDA nametable_draw_mode
    TAX

    LDA SCENE_TO_ID_TABLE, X
    TAX

    LDA NAMETABLE_UPDATE_ROUTINES + 1, X
    PHA
    LDA NAMETABLE_UPDATE_ROUTINES, X
    PHA

    RTS
.endproc



IRQ_UPDATE_TABLE:
    .word TitleSplits-1
    .word BossIntroSplit-1



.segment "CHR_BG"
    .incbin "../bin/title_bg.chr"
    .incbin "../bin/menu_bg.chr"
    .incbin "../bin/stage_select_bg.chr"
    .incbin "../bin/shop.chr"
    .incbin "../bin/tileset_concrete.chr"

.segment "CHR_FONT"
    .incbin "../bin/font.chr"

.segment "CHR_SPR"
    .incbin "../bin/title_sprites.chr"
