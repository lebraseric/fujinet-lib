                case    on              required for C compatibility
                mcopy   13/ainclude/m16.cc      csubroutine & creturn macros
                mcopy   13/orcainclude/m16.orca assembler macros (short, long etc.)
                mcopy   13:ainclude:M16.MiscTool

; void fuji_wait_jiffies(uint16_t jiffies)
fuji_wait_jiffies start
                csubroutine (2:jiffies),0

; bit 7 follows the vertical blank, whatever the CPU speed
RDVBLBAR        equ $E0C019

                ldx     jiffies
                beq     done
                short   m
in_blank        lda     >RDVBLBAR
                bmi     in_blank
in_display      lda     >RDVBLBAR
                bpl     in_display
                dex
                bne     in_blank
                long    m

done            creturn

                end

; bool fuji_is_ntsc_apple2gs(void)
fuji_is_ntsc_apple2gs start

; the control panel's Hertz setting: 0 is 60 Hz, 1 is 50 Hz
hrtz50or60      equ $1D

                pha                     space for result
                ph2     #hrtz50or60
                _ReadBParam
                ldx     #1
                pla
                beq     is_ntsc
                dex
is_ntsc         txa

                rtl

                end
