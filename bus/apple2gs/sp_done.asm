                case    on              required for C compatibility
                mcopy   13:ainclude:m16.cc
                mcopy   13:orcainclude:m16.orca
                mcopy   13:ainclude:M16.MiscTool
                mcopy   13:ainclude:M16.Memory

; void sp_done(void)
; forgets the device ids too, so that the next call runs sp_init again
sp_done         start

                lda sp_fwdata
                beq return              nothing was allocated

                ph2 MyID
                _DisposeAll
                ph2 MyID
                _MMShutDown
                _MTShutDown
                stz sp_fwdata
                stz sp_is_init
                stz sp_fuji_id
                stz sp_network
                stz sp_clock_id
                stz sp_cpm_id
                stz sp_modem_id
                stz sp_printer_id

return          rtl

                end
