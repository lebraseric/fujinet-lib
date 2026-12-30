                case    on              required for C compatibility
                mcopy   13/orcainclude/m16.orca assembler macros (short, long etc.)

; These run on the direct page of the sp_* function that calls them, which
; keeps fwdata_ptr at 1

; set A to the status/control code (network unit in the high byte) or the length
; set X to the unit number
; set Y to the parameter count

; CMDLIST       Parameter count
;               Unit number
;               Payload pointer (low byte)
;               Payload pointer (high byte)
;               A (low byte)
;               A (high byte)

sp_common_params start

fwdata_ptr      equ 1                   32-bit ptr

                copy    bus:apple2gs:sp.equ

                pha
                phy
                lda     sp_fwdata
                sta     fwdata_ptr
                stz     fwdata_ptr+2
                ldy     #SP_CMDLIST+2
                sta     [fwdata_ptr],y          the payload starts the block
                pla                             parameter count
                short   m
                ldy     #SP_CMDLIST
                sta     [fwdata_ptr],y
                txa                             unit number
                iny
                sta     [fwdata_ptr],y
                long    m
                pla
                ldy     #SP_CMDLIST+4
                sta     [fwdata_ptr],y

                rts

                end

; copy sp_payload to bank 0
; MVN leaves the data bank register on the destination bank, so save it
sp_copy_in      start

fwdata_ptr      equ 1                   32-bit ptr

                copy    bus:apple2gs:sp.equ

                phb
                ldx     #sp_payload
                ldy     fwdata_ptr
                lda     #SP_PAYLOAD_SIZE-1
                mvn     sp_payload,0
                plb

                rts

                end

; copy the bytes returned in bank 0 to sp_payload
sp_copy_out     start

fwdata_ptr      equ 1                   32-bit ptr

                copy    bus:apple2gs:sp.equ

                phb
                ldx     fwdata_ptr
                ldy     #sp_payload
                lda     #SP_PAYLOAD_SIZE-1
                mvn     0,sp_payload
                plb

                rts

                end
