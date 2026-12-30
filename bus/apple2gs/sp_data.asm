                case    on              Required for C compatibility

sp_data         data
                copy    bus:apple2gs:sp.equ

; C sees these two as bytes. They are words so that a 16-bit load is safe.
; has the init routine been run?
sp_is_init      entry
                dc i2'0'

; the network sub-device id matching Nx: ranging from 1 to 8. 0 means it hasn't been specified in an open.
sp_nw_unit      entry
                dc i2'0'

sp_error        entry
                ds 1
sp_count        entry
                ds 2

sp_payload      entry
                ds SP_PAYLOAD_SIZE

MyID            entry
                ds 2

; bank 0 address of the block sp_init allocates, 0 until it has
sp_fwdata       entry
                dc i2'0'

                end
