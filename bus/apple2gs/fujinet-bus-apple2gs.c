#include "fujinet-bus-apple2gs.h"
#include <fujinet-appkey.h>
#include <fujinet-commands.h>
#include <fujinet-const.h>
#include <string.h>

/* A control list starts with its 16-bit length */
#define CONTROL_HEADER_SIZE 2
#define control_data (&sp_payload[CONTROL_HEADER_SIZE])

static bool is_network(uint8_t device)
{
  return device >= FUJI_DEVICEID_NETWORK && device <= FUJI_DEVICEID_NETWORK_LAST;
}

/* The SmartPort unit for a FUJI_DEVICEID_*, 0 if there is none */
static uint8_t find_unit(uint8_t device)
{
  if (device == FUJI_DEVICEID_FUJINET)
    return sp_get_fuji_id();
  if (device == FUJI_DEVICEID_CLOCK)
    return sp_get_clock_id();
  if (device == FUJI_DEVICEID_CPM)
    return sp_get_cpm_id();
  if (is_network(device)) {
    sp_nw_unit = device - FUJI_DEVICEID_NETWORK + 1;
    return sp_get_network_id();
  }
  if (device >= FUJI_DEVICEID_PRINTER && device <= FUJI_DEVICEID_PRINTER_LAST)
    return sp_get_printer_id();
  if (device >= FUJI_DEVICEID_SERIAL && device <= FUJI_DEVICEID_SERIAL_LAST)
    return sp_get_modem_id();
  return 0;
}

/* Copies what the last status or read returned, no more than length bytes */
static uint16_t copy_reply(void *buffer, size_t length)
{
  if (length > sp_count)
    length = sp_count;
  if (length > SP_PAYLOAD_SIZE)
    length = SP_PAYLOAD_SIZE;
  memcpy(buffer, sp_payload, length);
  return (uint16_t) length;
}

bool fuji_bus_call(uint8_t device, uint8_t fuji_cmd, uint8_t fields,
                   uint8_t aux1, uint8_t aux2, uint8_t aux3, uint8_t aux4,
                   const void *buf, size_t buf_length)
{
  uint8_t unit;
  uint16_t idx, numbytes;
  int8_t err;


  unit = find_unit(device);
  if (!unit)
    return false;

  idx = 0;
  numbytes = fuji_field_numbytes(fields);
  if (numbytes > 0)
    control_data[idx++] = aux1;
  if (numbytes > 1)
    control_data[idx++] = aux2;
  if (numbytes > 2)
    control_data[idx++] = aux3;
  if (numbytes > 3)
    control_data[idx++] = aux4;

  if (fields & FUJI_FIELD_DATA) {
    if (buf_length > SP_PAYLOAD_SIZE - CONTROL_HEADER_SIZE - idx)
      return false;
    memcpy(&control_data[idx], buf, buf_length);
    idx += (uint16_t) buf_length;
  }

  sp_payload[0] = U16_LSB(idx);
  sp_payload[1] = U16_MSB(idx);

  err = is_network(device) ? sp_control_nw(unit, fuji_cmd) : sp_control(unit, fuji_cmd);

  /* A command with a reply succeeds or fails by its status call alone */
  if (fields & FUJI_FIELD_REPLY) {
    err = is_network(device) ? sp_status_nw(unit, fuji_cmd) : sp_status(unit, fuji_cmd);
    if (!err)
      copy_reply((void *) buf, buf_length);
  }

  return !err;
}

size_t network_bus_read(uint8_t device, void *buffer, size_t length)
{
  uint8_t unit;


  if (!length || !is_network(device))
    return 0;

  unit = find_unit(device);
  if (!unit)
    return 0;

  if (length > SP_PAYLOAD_SIZE)
    length = SP_PAYLOAD_SIZE;
  if (sp_read_nw(unit, (uint16_t) length))
    return 0;
  return copy_reply(buffer, length);
}

size_t network_bus_write(uint8_t device, const void *buffer, size_t length)
{
  uint8_t unit;


  if (!length || !is_network(device))
    return 0;

  unit = find_unit(device);
  if (!unit)
    return 0;

  if (length > SP_PAYLOAD_SIZE)
    length = SP_PAYLOAD_SIZE;
  memcpy(sp_payload, buffer, length);
  if (sp_write_nw(unit, (uint16_t) length))
    return 0;
  return length;
}

/* SmartPort packets have a length of their own, so an appkey is sent bare */

bool fuji_bus_appkey_read(void *string, uint16_t *length)
{
  uint8_t unit = sp_get_fuji_id();


  if (!unit || sp_status(unit, FUJICMD_READ_APPKEY))
    return false;
  *length = copy_reply(string, MAX_APPKEY_LEN);
  return true;
}

bool fuji_bus_appkey_write(const void *string, uint16_t length)
{
  return FUJICALL_D(FUJICMD_WRITE_APPKEY, string, length);
}
