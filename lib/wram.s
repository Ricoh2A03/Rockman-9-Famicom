.segment "WRAM"

.export table_buffer_hi, table_buffer_lo, table_fill_value, buffer_load_state
.export metatile_id_buffer, background_buffer

table_buffer_hi:
    .res 1
table_buffer_lo:
    .res 1
table_fill_value:
    .res 1
buffer_load_state:
    .res 1

metatile_id_buffer = $7F60
background_buffer  = $7F80
