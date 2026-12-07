.segment "WRAM"

.export nametable_draw_mode
.export table_buffer_hi0, table_buffer_lo0, table_buffer_hi1, table_buffer_lo1
.export table_fill_value, buffer_load_state
.export metatile_id_buffer, background_buffer

nametable_draw_mode:
    .res 1
table_buffer_hi0:
    .res 1
table_buffer_lo0:
    .res 1
table_buffer_hi1:
    .res 1
table_buffer_lo1:
    .res 1

table_fill_value:
    .res 1
buffer_load_state:
    .res 1

metatile_id_buffer = $7F60
background_buffer  = $7F80
