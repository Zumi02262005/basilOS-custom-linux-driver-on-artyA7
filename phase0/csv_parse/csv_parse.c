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
	/* %TODO(P0): parse the six comma-separated fields.
	 * Two approaches, try both and keep the one you understand:
	 *   1. sscanf(line, "%31[^,],%u,%lf,%lf,%u,%u", ...) and check it returned 6.
	 *   2. copy the line, then strtok(copy, ",") field by field with strtoul/strtod,
	 *      checking the end pointer each time.
	 * Return -1 if any field is missing or not a number. */
	(void)line;
	(void)out;
	return -1;
}

static void print_sample(const struct sample *s)
{
	/* %TODO(P0): print every field with a label, one sample per line,
	 * e.g. "seq=17 t=25.34C rh=61.20% p=100912Pa flags=0x0 at 2026-..." */
	(void)s;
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
		/* %TODO(P0): strip the trailing '\n' (look up strcspn), skip a header
		 * line that starts with "timestamp", and skip empty lines. */

		if (parse_line(line, &s) < 0) {
			fprintf(stderr, "line %u: malformed\n", lineno);
			bad++;
			continue;
		}
		print_sample(&s);
	}

	return bad ? EXIT_FAILURE : EXIT_SUCCESS;
}
