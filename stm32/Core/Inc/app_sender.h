#ifndef APP_SENDER_H
#define APP_SENDER_H

#include "stm32f7xx_hal.h"

void app_sender_init(SPI_HandleTypeDef *hspi);
void app_sender_tick(void);   /* call from the timer interrupt: just sets a flag */
void app_sender_poll(void);   /* call from the main loop: builds and sends a frame */

#endif
