/*
 * app_sender.c - build a mailbox frame and send it over SPI (Phase 3).
 *
 * Design: the timer ISR only sets a flag; the main loop does the work.
 * Never do SPI transfers inside an interrupt handler.
 */
#include <string.h>
#include "main.h"                 /* MBX_CS_GPIO_Port / MBX_CS_Pin from CubeMX labels */
#include "app_sender.h"
#include "mailbox_frame.h"

static SPI_HandleTypeDef *spi;
static volatile uint8_t send_due;   /* volatile: written in an ISR, read in main */
static uint8_t seq;

/* Counters for debugging; watch them in the CubeIDE Live Expressions view. */
static uint32_t sent_ok, sent_err;

void app_sender_init(SPI_HandleTypeDef *hspi)
{
	spi = hspi;
	HAL_GPIO_WritePin(MBX_CS_GPIO_Port, MBX_CS_Pin, GPIO_PIN_SET);   /* CS idle high */
}

void app_sender_tick(void)
{
	send_due = 1;
}

/* Little-endian store helpers: byte by byte, so the result does not depend on
 * the CPU's endianness or struct padding. */
static void put_le16(uint8_t *p, uint16_t v)
{
	/* %TODO(P3): p[0] = low byte, p[1] = high byte. */
	(void)p; (void)v;
}

static void put_le32(uint8_t *p, uint32_t v)
{
	/* %TODO(P3): four bytes, least significant first. */
	(void)p; (void)v;
}

static void read_sensors(struct mbx_reading *r)
{
	/* %TODO(P3): start with fake data (a counter or a ramp) so you can recognise it
	 * on the logic analyser and in the Linux logs. Replace with real sensor reads
	 * (I2C/ADC) once the whole chain works. */
	r->temp_centi_c  = 2534;
	r->hum_centi_pct = 6120;
	r->pressure_pa   = 100912;
	r->flags         = 0;
}

static void build_frame(uint8_t f[MBX_FRAME_LEN], const struct mbx_reading *r)
{
	memset(f, 0, MBX_FRAME_LEN);
	f[MBX_OFF_SYNC] = MBX_SYNC_BYTE;
	f[MBX_OFF_SEQ]  = r->seq;
	/* %TODO(P3): fill temp, humidity, pressure and flags with put_le16/put_le32
	 * at the MBX_OFF_* offsets, then the CRC over bytes 0..MBX_OFF_CRC-1:
	 *     f[MBX_OFF_CRC] = mbx_crc8(f, MBX_OFF_CRC);   */
}

void app_sender_poll(void)
{
	uint8_t frame[MBX_FRAME_LEN];
	struct mbx_reading r;

	if (!send_due)
		return;
	send_due = 0;

	read_sensors(&r);
	r.seq = seq++;
	build_frame(frame, &r);

	/* %TODO(P3): one frame per chip-select:
	 *   CS low, HAL_SPI_Transmit(spi, frame, MBX_FRAME_LEN, 10), CS high.
	 *   Count HAL_OK in sent_ok, anything else in sent_err.
	 *   Question for the SDD: does the mailbox need a gap between CS edges and SCK?
	 *   (It samples CS through two flip-flops at 100 MHz: how long is that?) */
	(void)frame;
	(void)sent_ok; (void)sent_err; (void)spi;
}
