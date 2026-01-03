#include <avr/io.h>
#include <avr/interrupt.h>
#include "util/delay.h"
#include "logger/logger.h"

#define BAUD 9600UL
#define UBRR_VAL ((F_CPU / (16 * BAUD)) - 1) // For 9600 baud @ 1MHz

#define MAIN_LOGGER(msg) LOG_MSG(LOGGER_LEVEL_INFO, msg)

void USART_Init(void)
{
    // Set Baud Rate
    UBRRH = (uint8_t)(UBRR_VAL >> 8);
    UBRRL = (uint8_t)UBRR_VAL;
    // Enable receiver and transmitter, and receive complete interrupt
    UCSRB = (1 << RXEN) | (1 << TXEN);
    // Set frame format: 8 data bits, 1 stop bit, no parity (default)
    UCSRC = (1 << UCSZ1) | (1 << UCSZ0); // 8-bit data
}

void USART_Transmit(uint8_t data)
{
    // Wait for empty transmit buffer
    while (!(UCSRA & (1 << UDRE)))
        ;
    // Put data into buffer, sends the data
    UDR = data;
}

void write_byte(uint8_t data)
{
    USART_Transmit(data);
}

int main(void)
{
    USART_Init();
    DDRB |= (1 << DDB5); // Set PB5 as output (usually connected to an LED)
    // MAIN_LOGGER("System initialized.!!!!!!!!!!!!!!!!!!");
    // MAIN_LOGGER("Performing operation A.");
    // MAIN_LOGGER("Operation A completed successfully.");

    while (1)
    {
        // Main loop
        PORTB ^= (1 << PB5); // Toggle PB5
        _delay_ms(500);      // Wait for 500 milliseconds
    }
    return 0;
}