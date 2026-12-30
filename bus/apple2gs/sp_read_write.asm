                case    on              required for C compatibility
                mcopy   13/ainclude/m16.cc      csubroutine & creturn macros

; SmartPort READ and WRITE take a block address after the length. The network
; device has no use for one, so its first byte carries the network unit.

; int8_t sp_read_nw(uint8_t dest, uint16_t len)
sp_read_nw      start
                csubroutine (2:dest,2:len),6    6 bytes direct page space

                copy    bus:apple2gs:sp.equ

fwdata_ptr      equ 1                   32-bit ptr
error           equ 5

                ldx     dest
                lda     len
                ldy     #SP_READ_PARAM_COUNT_NW
                jsr     sp_common_params
                lda     sp_nw_unit
                ldy     #SP_CMDLIST+6
                sta     [fwdata_ptr],y
                lda     #SP_CMD_READ
                jsr     sp_dispatch
                jsr     sp_copy_out

                creturn 2:error

                end

; int8_t sp_write_nw(uint8_t dest, uint16_t len)
sp_write_nw     start
                csubroutine (2:dest,2:len),6    6 bytes direct page space

                copy    bus:apple2gs:sp.equ

fwdata_ptr      equ 1                   32-bit ptr
error           equ 5

                ldx     dest
                lda     len
                ldy     #SP_WRITE_PARAM_COUNT_NW
                jsr     sp_common_params
                lda     sp_nw_unit
                ldy     #SP_CMDLIST+6
                sta     [fwdata_ptr],y
                jsr     sp_copy_in
                lda     #SP_CMD_WRITE
                jsr     sp_dispatch

                creturn 2:error

                end
