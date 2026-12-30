                case    on              required for C compatibility
                mcopy   13/ainclude/m16.cc      csubroutine & creturn macros
                mcopy   13/orcainclude/m16.orca assembler macros (short, long etc.)

; int8_t sp_status(uint8_t dest, uint8_t statcode)
sp_status       start
                csubroutine (2:dest,2:statcode),6       6 bytes direct page space

                copy    bus:apple2gs:sp.equ

fwdata_ptr      equ 1                   32-bit ptr
error           equ 5

                ldx     dest
                lda     statcode
                ldy     #SP_STATUS_PARAM_COUNT
                jsr     sp_common_params
                lda     #SP_CMD_STATUS
                jsr     sp_dispatch
                jsr     sp_copy_out

                creturn 2:error

                end

; int8_t sp_status_nw(uint8_t dest, uint8_t statcode)
sp_status_nw    start
                csubroutine (2:dest,2:statcode),6       6 bytes direct page space

                copy    bus:apple2gs:sp.equ

fwdata_ptr      equ 1                   32-bit ptr
error           equ 5

                short   m
                lda     sp_nw_unit
                sta     statcode+1
                long    m
                ldx     dest
                lda     statcode
                ldy     #SP_STATUS_PARAM_COUNT_NW
                jsr     sp_common_params
                lda     #SP_CMD_STATUS
                jsr     sp_dispatch
                jsr     sp_copy_out

                creturn 2:error

                end
