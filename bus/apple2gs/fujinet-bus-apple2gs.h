#ifndef FUJINET_BUS_APPLE2GS_H
#define FUJINET_BUS_APPLE2GS_H

#include <fujinet-bus.h>

#define SP_PAYLOAD_SIZE 512 /* also in sp.equ */

/* Network unit, 1 to 8, that the sp_*_nw() calls address */
extern uint8_t sp_nw_unit;

/* Sent by control and write, filled in by status and read */
extern uint8_t sp_payload[];

/* Bytes the last status or read returned */
extern uint16_t sp_count;

/* These return 0 or a SmartPort error code */
extern int8_t sp_status(uint8_t dest, uint8_t statcode);
extern int8_t sp_status_nw(uint8_t dest, uint8_t statcode);
extern int8_t sp_control(uint8_t dest, uint8_t ctrlcode);
extern int8_t sp_control_nw(uint8_t dest, uint8_t ctrlcode);
extern int8_t sp_read_nw(uint8_t dest, uint16_t len);
extern int8_t sp_write_nw(uint8_t dest, uint16_t len);

/* The device's SmartPort unit number, 0 if there is none */
extern uint8_t sp_get_fuji_id(void);
extern uint8_t sp_get_network_id(void);
extern uint8_t sp_get_clock_id(void);
extern uint8_t sp_get_cpm_id(void);
extern uint8_t sp_get_modem_id(void);
extern uint8_t sp_get_printer_id(void);

#endif /* FUJINET_BUS_APPLE2GS_H */
