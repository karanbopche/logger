#include "logger.h"

typedef union
{
    uint32_t u32;
    uint16_t u16[2];
    uint8_t u8[4];
} Integer_Buffer_Type;

// The default implementation is marked as weak
void __attribute__((weak)) write_byte(uint8_t data)
{
    // Default implementation does nothing
    (void)data;
}

void Log_Msg_Impl(uint32_t msg_id)
{
    const Integer_Buffer_Type buffer = {.u32 = msg_id};
    const uint8_t frame_start = 0xF0;
    const uint8_t frame_length = sizeof(buffer.u8);
    write_byte(frame_start | frame_length);
    for (uint8_t i = 0; i < sizeof(buffer.u8); i++)
    {
        write_byte(buffer.u8[i]);
    }
}
