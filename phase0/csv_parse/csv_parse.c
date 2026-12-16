/*
 * csv_parse.c - Phase 0 warm-up.
 *
 * Reads lines like
 *     2026-03-01T08:00:00Z,17,25.34,61.20,100912,0
 * from stdin, parses each into a struct, and prints the struct back.
 * Same columns as the logger's CSV (docs/ICD.md section 6), so you can
 * reuse this later to read your own log files.
 *
 * Build on the PC:          make
 * Cross-build for RISC-V:   make CROSS_COMPILE=riscv32-buildroot-linux-gnu-   (after Phase 2)
 * Run:                      ./csv_parse < sample.csv
 * Self-test the CRC:        ./csv_parse --crc-test
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <inttypes.h>

#include "../../common/mailbox_frame.h"

#define MAX_LINE 256

struct sample {
	char     timestamp[32];
	unsigned seq;
	double   temp_c;
	double   humidity_pct;
	uint32_t pressure_pa;
	unsigned flags;
};

/*
 * Parse one CSV line into *out.
 * Returns 0 on success, -1 on a malformed line (kernel style: negative = error).
 */
static int parse_line(const char *line, struct sample *out)
{
	char *end;
	char line_copy[MAX_LINE];
	line_copy[sizeof(line_copy) - 1] = '\0';
	char *token = strtok(strncpy(line_copy, line, sizeof(line_copy) - 1), ",");
	if (!token) return -1;
	out->timestamp[sizeof(out->timestamp) - 1] = '\0';
	strncpy(out->timestamp, token, sizeof(out->timestamp) - 1);
	token = strtok(NULL, ",");
	if (!token) return -1;
	out->seq = strtoul(token, &end, 10);
	if (*end != '\0') return -1;
	token = strtok(NULL, ",");
	if (!token) return -1;
	out->temp_c = strtod(token, &end);
	if (*end != '\0') return -1;
	token = strtok(NULL, ",");
	if (!token) return -1;
	out->humidity_pct = strtod(token, &end);
	if (*end != '\0') return -1;
	token = strtok(NULL, ",");
	if (!token) return -1;
	out->pressure_pa = strtoul(token, &end, 10);
	if (*end != '\0') return -1;
	token = strtok(NULL, ",");
	if (!token) return -1;
	out->flags = strtoul(token, &end, 10);
	if (*end != '\0') return -1;
	if (strtok(NULL, ",") != NULL) return -1;
	return 0;
}

static void print_sample(const struct sample *s)
{
	printf("seq=%u t=%.2fC rh=%.2f%% p=%" PRIu32 "Pa flags=0x%X at %s\n",
	       s->seq, s->temp_c, s->humidity_pct, s->pressure_pa, s->flags, s->timestamp);
}

static int crc_self_test(void)
{
	const char *check = "123456789";
	uint8_t crc = mbx_crc8((const uint8_t *)check, strlen(check));

	printf("crc8(\"123456789\") = 0x%02X (expect 0xF4)\n", crc);
	return crc == 0xF4 ? 0 : 1;
}

int main(int argc, char **argv)
{
	char line[MAX_LINE];
	unsigned lineno = 0, bad = 0;
	struct sample s;

	if (argc > 1 && strcmp(argv[1], "--crc-test") == 0)
		return crc_self_test();

	while (fgets(line, sizeof(line), stdin)) {
		lineno++;
		line[strcspn(line, "\n")] = '\0';
		if (line[0] == '\0' || strncmp(line, "timestamp", 9) == 0)
			continue;

		if (parse_line(line, &s) < 0) {
			fprintf(stderr, "line %u: malformed\n", lineno);
			bad++;
			continue;
		}
		print_sample(&s);
	}

	return bad ? EXIT_FAILURE : EXIT_SUCCESS;
}
