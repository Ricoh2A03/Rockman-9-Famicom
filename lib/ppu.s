.segment "CODE_FIXED"

; NES Picture Processing Unit (PPU) Constants and Macros
; See: https://www.nesdev.org/wiki/PPU_registers

; PPU Registers

; Controller ($2000) > write
; 7654 3210
; |||| ||||
; |||| ||++- Base nametable address
; |||| ||    (0 = $2000; 1 = $2400; 2 = $2800; 3 = $2C00)
; |||| |+--- VRAM address increment per CPU read/write of PPUDATA
; |||| |     (0: add 1, going across; 1: add 32, going down)
; |||| +---- Sprite pattern table address for 8x8 sprites
; ||||       (0: $0000; 1: $1000; ignored in 8x16 mode)
; |||+------ Background pattern table address (0: $0000; 1: $1000)
; ||+------- Sprite size (0: 8x8; 1: 8x16)
; |+-------- PPU master/slave select
; |          (0: read backdrop from EXT pins; 1: output color on EXT pins)
; +--------- Generate an NMI at the start of the
;            vertical blanking interval (0: off; 1: on)
;
; Equivalently, bits 0 and 1 are the most significant bit of the scrolling
; coordinates (see Nametables and PPU scroll):
;
; 7654 3210
;        ||
;        |+- 1: Add 256 to the X scroll position
;        +-- 1: Add 240 to the Y scroll position
PPU_CTRL = $2000

CTRL_NMTBL0     = %00000000
CTRL_NMTBL1     = %00000001
CTRL_NMTBL2     = %00000010
CTRL_NMTBL3     = %00000011

CTRL_SPR_TABLE0 = %00001000

; Mask ($2001) > write
; 00011110
; 76543210
; ||||||||
; |||||||+- Grayscale (0: normal color; 1: produce a monochrome display)
; ||||||+-- 1: Show background in leftmost 8 pixels of screen; 0: Hide
; |||||+--- 1: Show sprites in leftmost 8 pixels of screen; 0: Hide
; ||||+---- 1: Show background
; |||+----- 1: Show sprites
; ||+------ Intensify reds (and darken other colors)
; |+------- Intensify greens (and darken other colors)
; +-------- Intensify blues (and darken other colors)
PPU_MASK = $2001


; Status ($2002) < read
;
; 7654 3210
; |||| ||||
; |||+-++++- Least significant bits previously written into a PPU register
; |||        (due to register not being updated for this address)
; ||+------- Sprite overflow. The intent was for this flag to be set
; ||         whenever more than eight sprites appear on a scanline, but a
; ||         hardware bug causes the actual behavior to be more complicated
; ||         and generate false positives as well as false negatives; see
; ||         PPU sprite evaluation. This flag is set during sprite
; ||         evaluation and cleared at dot 1 (the second dot) of the
; ||         pre-render line.
; |+-------- Sprite 0 Hit.  Set when a nonzero pixel of sprite 0 overlaps
; |          a nonzero background pixel; cleared at dot 1 of the pre-render
; |          line.  Used for raster timing.
; +--------- Vertical blank has started (0: not in VBLANK; 1: in VBLANK).
;            Set at dot 1 of line 241 (the line *after* the post-render
;            line); cleared after reading $2002 and at dot 1 of the
;            pre-render line.
PPU_STATUS = $2002

; OAM address ($2003) > write / OAM data ($2004) > write
; Set the "sprite" address using OAMADDR ($2003)
; Then write the following bytes via OAMDATA ($2004)
OAM_ADDR  = $2003
OAM_DATA  = $2004
OAM_DMA   = $4014

; - Byte 0 (Y Position)
OAM_Y    = 0

; - Byte 1 (Tile Index)
;
; 76543210
; ||||||||
; |||||||+- Bank ($0000 or $1000) of tiles
; +++++++-- Tile number of top of sprite (0 to 254; bottom half gets the next tile)
OAM_TILE = 1

; - Byte 2 (Attributes)
;
; 76543210
; ||||||||
; ||||||++- Palette (4 to 7) of sprite
; |||+++--- Unimplemented
; ||+------ Priority (0: in front of background; 1: behind background)
; |+------- Flip sprite horizontally
; +-------- Flip sprite vertically
OAM_ATTR = 2
; - Byte 3 (X Position)
OAM_X    = 3

; Scroll ($2005) >> write x2
; http://wiki.nesdev.com/w/indexindex.php/The_skinny_on_NES_scrolling#2006-2005-2005-2006_example
PPU_SCROLL	= $2005

; Address ($2006) >> write x2
PPU_ADDR	= $2006

; Data ($2007) <> read/write
PPU_DATA	= $2007

; VRAM Addresses
NAMETABLE_A = $20
NAMETABLE_B = $24
NAMETABLE_C = $28
NAMETABLE_D = $2C
ATTR_A      = $23C0
ATTR_B      = $27C0
ATTR_C      = $2BC0
ATTR_D      = $2FC0
PALETTE     = $3F00


;; PPU related subroutines

.include "zero_page_imports.inc"
.include "ram_imports.inc"
.include "wram_imports.inc"

.import InitScene
.import LoadScene

.export BufferNametable
.export DrawNametableFromBuffer
.export DrawNametableWCommands
.export RequestNametableClear
.export UpdateClearNametable

.export InitFade
.export UpdateFade
.export FadeOutBGUpdate
.export FadeOutSPRUpdate

.export ClearSprites



; pointer1 - points to palette
; temp1 - starting palette
; temp2 - palette count
; X register - loop counter
; Y register - palette data
; A register
.proc BufferSpritePalettes
    LDX #$00

    @loop:
    LDA (pointer1), Y

    RTS
.endproc



; A register:
; 0 - fade out, 1 - fade in
.proc InitFade
    STA fadeMode
    ;STX sceneToLoad
    LDA #$04
    STA fadeState
    STA fadeCount
    STA fadeWait
    RTS
.endproc



.proc UpdateFade
    DEC fadeCount
    BNE @done

    LDA fadeWait
    STA fadeCount ; reset timer
    DEC fadeState ; new fade

    ; Actual fading
    @check_fade_mode:
    LDA fadeMode
    BNE @fade_in

    JSR FadeOutBGUpdate
    JSR FadeOutSPRUpdate

    LDA fadeState
    BNE @done
    ;; Load new scene if it's a valid ID
    ;LDA sceneToLoad
    ;CMP #$FF
    ;BNE @load_new_scene

    RTS

    @load_new_scene:
    ;STA currentScene
    ;JSR LoadScene

    ;RTS

    @fade_in:
    LDA fadeState
    BEQ @set_final_palettes
    JSR FadeInBGUpdate
    JSR FadeInSPRUpdate

    RTS

    @set_final_palettes:
    LDX #$00
    LDY #$10
    @final_bg_pal_loop:
    LDA tar_palBG, X
    STA palBG0, X
    INX
    DEY
    BNE @final_bg_pal_loop

    LDX #$00
    LDY #$10
    @final_spr_pal_loop:
    LDA tar_palSPR, X
    STA palSPR0, X
    INX
    DEY
    BNE @final_spr_pal_loop

    INC palBG_Flag
    INC palSPR_Flag

    @done:
    RTS
.endproc



.proc FadeOutBGUpdate
    LDX #$00
    LDY #$10
    @fade_out_loop:
    SEC
    LDA palBG0, X
    SBC #$10

    BCS @no_black

    LDA #$0F
    STA palBG0, X

    JMP @loop_end

    @no_black:
    STA palBG0, X

    @loop_end:
    INX
    DEY
    BNE @fade_out_loop

    INC palBG_Flag

    @done:
    RTS
.endproc



.proc FadeOutSPRUpdate
    LDX #$00
    LDY #$10
    @fade_out_loop:
    SEC
    LDA palSPR0, X
    SBC #$10

    BCS @no_black

    LDA #$0F
    STA palSPR0, X

    JMP @loop_end

    @no_black:
    STA palSPR0, X

    @loop_end:
    INX
    DEY
    BNE @fade_out_loop

    INC palSPR_Flag

    RTS
.endproc



.proc FadeInBGUpdate
    LDA fadeState
    TAX

    LDA #$00
    CLC
    @calc:
    ADC #$10
    DEX
    BNE @calc

    STA param0 ; backup

    LDX #$00
    LDY #$10
    @loop:
    SEC
    LDA tar_palBG, X
    SBC param0
    BCC @set_black

    STA palBG0, X
    JMP @loop_end

    @set_black:
    LDA #$0F
    STA palBG0, X

    @loop_end:
    INX
    DEY
    BNE @loop

    INC palBG_Flag

    @done:
    RTS
.endproc



.proc FadeInSPRUpdate
    LDA fadeState
    TAX

    LDA #$00
    CLC
    @calc:
    ADC #$10
    DEX
    BNE @calc

    STA param0 ; backup

    LDX #$00
    LDY #$10
    @loop:
    SEC
    LDA tar_palSPR, X
    SBC param0
    BCC @set_black

    STA palSPR0, X
    JMP @loop_end

    @set_black:
    LDA #$0F
    STA palSPR0, X

    @loop_end:
    INX
    DEY
    BNE @loop

    INC palSPR_Flag

    @done:
    RTS
.endproc



; map_ptr - points to tile data
.proc BufferNametable
    LDX #$00
    LDY #$00

    @loop:
    LDA (map_ptr), Y
    STA background_buffer, X

    @no_rollover:
    INX
    INY

    CPX #$80
    BNE @loop

    ; Increment pointer
    CLC
    LDA map_ptr
    ADC #$80
    STA map_ptr
    BCC @done

    ; Handle rollover
    LDA map_ptr + 1
    ADC #$00
    STA map_ptr + 1

    @done:
    LDA #$01
    STA nametable_draw_mode
    RTS
.endproc



.proc DrawNametableFromBuffer
    LDX #$80
    LDY #$00

    ; Prepare PPU address
    LDA PPU_STATUS
    LDA table_buffer_hi0
    STA PPU_ADDR
    LDA table_buffer_lo0
    STA PPU_ADDR

    @loop:
    LDA background_buffer, Y
    STA PPU_DATA

    INY
    DEX
    BNE @loop

    ; Inc buffer address
    CLC
    LDA table_buffer_lo0
    ADC #$80
    STA table_buffer_lo0
    BCC @check_if_loaded

    ; Handle rollover
    LDA #$00
    ADC table_buffer_hi0
    STA table_buffer_hi0

    ; Turn on rendering
    ; when finished loading
    @check_if_loaded:
    DEC buffer_load_state
    BNE @done

    ;JSR InitScene

    LDA #$00
    STA nametable_draw_mode

    LDA PPU_MASK_FLAGS
    EOR #%00011000
    STA PPU_MASK_FLAGS

    @done:
    RTS
.endproc



.proc DrawNametableWCommands
    LDX #$00
    LDA metatile_id_buffer
    CMP #$FE
    BNE @done

    @draw_loop:
    LDA metatile_id_buffer, X
    CMP #$FE
    BEQ @position_command

    ; Terminator byte
    CMP #$FF
    BNE @store_byte
    JMP @done

    @store_byte:
    STA PPU_DATA
    INX
    JMP @draw_loop

    @position_command:
    INX
    LDA PPU_STATUS
    LDA metatile_id_buffer, X
    STA table_buffer_hi0
    STA PPU_ADDR
    INX
    LDA metatile_id_buffer, X
    STA table_buffer_lo0
    STA PPU_ADDR
    INX

    JMP @draw_loop

    @done:
    LDA #$00
    STA metatile_id_buffer

    RTS
.endproc



; Nametable update modes
; $00 - no operation
; $01 - draw from buffer
; $02 - clear whole table
;============================
; A register - fill value
; X register - 1st nametable address
; Y register - 2nd nametable address
.proc RequestNametableClear
    ; Only if no other request is active
    STA param0
    LDA nametable_draw_mode
    BEQ @cont
    RTS
    @cont:
    LDA param0
    STA table_fill_value
    STX table_buffer_hi0
    STY table_buffer_hi1
    LDA #$00
    STA buffer_load_state
    STA table_buffer_lo0
    STA table_buffer_lo1
    TYA
    BMI @one_nametable
    CLC
    LDA #$00
    ADC #$08
    STA buffer_load_state
    @one_nametable:
    CLC
    LDA buffer_load_state
    ADC #$08
    STA buffer_load_state
    ; Set clear mode
    LDA #$02
    STA nametable_draw_mode
    RTS
.endproc



.proc UpdateClearNametable
    LDX #$80
    LDA PPU_STATUS
    LDA table_buffer_hi0
    STA PPU_ADDR
    LDA table_buffer_lo0
    STA PPU_ADDR
    LDA table_fill_value
    @loop:
    STA PPU_DATA
    DEX
    BNE @loop
    DEC buffer_load_state
    ; Increment address
    CLC
    LDA table_buffer_lo0
    ADC #$80
    STA table_buffer_lo0
    LDA table_buffer_hi0
    ADC #$00
    STA table_buffer_hi0
    ; Check if second nametable needs updating
    LDA table_buffer_hi1
    BMI @done
    ; Check if first nametable finished updating
    LDA buffer_load_state
    CMP #$08
    BNE @done
    ; Set second nametable as target
    LDA table_buffer_hi1
    STA table_buffer_hi0
    LDA table_buffer_lo1
    STA table_buffer_lo0
    @done:
    LDA buffer_load_state
    BNE @ret
    ; Turn off drawing
    LDA #$00
    STA nametable_draw_mode
    @ret:
    RTS
.endproc



;============================
; Puts all sprites offscreen
;============================
.proc ClearSprites
    LDX #$00
    LDA #$F0
    @loop:
    STA $0200, X
    INX
    INX
    INX
    INX
    BNE @loop
    RTS
.endproc


; ====== SPRITES ====== 

SPR0  = $0200
SPR1  = $0204
SPR2  = $0208
SPR3  = $020C
;
SPR4  = $0210
SPR5  = $0214
SPR6  = $0218
SPR7  = $021C

;
SPR8  = $0220
SPR9  = $0224
SPR10 = $0228
SPR11 = $022C

;
SPR12 = $0230
SPR13 = $0234
SPR14 = $0238
SPR15 = $023C
