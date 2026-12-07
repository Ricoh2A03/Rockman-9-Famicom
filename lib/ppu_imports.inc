; PPU Registers
PPU_CTRL     = $2000
PPU_MASK     = $2001
PPU_STATUS   = $2002
PPU_OAMADDR  = $2003
PPU_OAMDATA  = $2004
PPU_OAM_DMA  = $4014
PPU_SCROLL   = $2005
PPU_ADDR     = $2006
PPU_DATA     = $2007

NAMETABLE_A  = $20
NAMETABLE_B  = $24
NAMETABLE_C  = $28
NAMETABLE_D  = $2C
ATTR_A       = $23C0
ATTR_B       = $27C0
ATTR_C       = $2BC0
ATTR_D       = $2FC0
PALETTE      = $3F00

.import BufferNametable
.import DrawNametableFromBuffer
.import DrawNametableWCommands
.import RequestNametableClear
.import UpdateClearNametable

.import InitFade
.import UpdateFade
.import FadeOutBGUpdate
.import FadeOutSPRUpdate

.import ClearSprites
