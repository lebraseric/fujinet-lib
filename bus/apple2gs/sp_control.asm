                case    on              required for C compatibility
                mcopy   13/ainclude/m16.cc      csubroutine & creturn macros
                mcopy   13/orcainclude/m16.orca assembler macros (short, long etc.)

; int8_t sp_control(uint8_t dest, uint8_t ctrlcode)
sp_control      start
                csubroutine (2:dest,2:ctrlcode),6       6 bytes direct page space

                copy    bus:apple2gs:sp.equ

fwdata_ptr      equ 1                   32-bit ptr
error           equ 5

                ldx     dest
                lda     ctrlcode
                ldy     #SP_CONTROL_PARAM_COUNT
                jsr     sp_common_params
                jsr     sp_copy_in
                lda     #SP_CMD_CONTROL
                jsr     sp_dispatch

                creturn 2:error

                end

; int8_t sp_control_nw(uint8_t dest, uint8_t ctrlcode)
sp_control_nw   start
                csubroutine (2:dest,2:ctrlcode),6       6 bytes direct page space

                copy    bus:apple2gs:sp.equ

fwdata_ptr      equ 1                   32-bit ptr
error           equ 5

                short   m
                lda     sp_nw_unit
                sta     ctrlcode+1
                long    m
                ldx     dest
                lda     ctrlcode
                ldy     #SP_CONTROL_PARAM_COUNT_NW
                jsr     sp_common_params
                jsr     sp_copy_in
                lda     #SP_CMD_CONTROL
                jsr     sp_dispatch

                creturn 2:error

                end
