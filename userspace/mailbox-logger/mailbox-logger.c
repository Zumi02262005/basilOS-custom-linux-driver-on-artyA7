/*
 * mailbox-logger.c - read /dev/mailbox, write daily CSV files, stream to the PC (Phase 5b).
 *
 * Usage: mailbox-logger [-d /dev/mailbox] [-o /var/log/sensors] [-H <pc-ip>] [-p 5005]
 *
 * One CSV line per frame (docs/ICD.md section 6):
 *     timestamp_iso,seq,temp_c,humidity_pct,pressure_pa,flags
 * The same line goes to the PC as one UDP datagram if -H is given.
 */
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <getopt.h>
#include <sys/stat.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>

#include "mailbox_frame.h"

#define CSV_HEADER "timestamp_iso,seq,temp_c,humidity_pct,pressure_pa,flags\n"

static volatile sig_atomic_t stop;

static void on_signal(int sig)
{
	(void)sig;
	stop = 1;                    /* only set a flag: almost nothing is safe in a handler */
}

struct logger {
	const char        *dev_path;
	const char        *out_dir;
	int                dev_fd;
	FILE              *csv;
	char               csv_day[11];   /* "YYYY-MM-DD" of the open file */
	int                udp_fd;        /* -1 if no PC configured */
	struct sockaddr_in pc;
	unsigned long      lines, bad_crc;
};

/* Decode raw bytes into a reading. Returns 0, or -1 if sync/CRC is wrong. */
static int decode(const uint8_t raw[MBX_FRAME_LEN], struct mbx_reading *r)
{
	/* %TODO(P5b): check raw[MBX_OFF_SYNC] == MBX_SYNC_BYTE and
	 *   mbx_crc8(raw, MBX_OFF_CRC) == raw[MBX_OFF_CRC] (the hardware already checked;
	 *   checking again catches driver bugs). Then rebuild each field from its
	 *   little-endian bytes, e.g. (uint16_t)(raw[i] | raw[i+1] << 8).
	 *   Watch the sign of temp: cast the uint16_t to int16_t. */
	(void)raw; (void)r;
	return -1;
}

/* Make sure l->csv is the file for the day of `t`, opening a new one at midnight UTC. */
static int rotate_if_needed(struct logger *l, time_t t)
{
	char day[11], path[256];
	struct tm tm;

	gmtime_r(&t, &tm);
	strftime(day, sizeof(day), "%Y-%m-%d", &tm);
	if (l->csv && strcmp(day, l->csv_day) == 0)
		return 0;

	/* %TODO(P5b): close the old file (if any), build path "<out_dir>/<day>.csv",
	 *   open it with fopen(path, "a"), and write CSV_HEADER only if the file is new
	 *   (ftell() == 0 after opening in append mode). Copy `day` into l->csv_day.
	 *   Return -1 and print strerror(errno) if fopen fails. */
	(void)path;
	return -1;
}

static void format_line(char *buf, size_t n, const struct mbx_record *rec, const struct mbx_reading *r)
{
	time_t secs = rec->timestamp_ns / 1000000000ull;
	unsigned ms = (rec->timestamp_ns / 1000000ull) % 1000;
	char ts[32];
	struct tm tm;

	gmtime_r(&secs, &tm);
	strftime(ts, sizeof(ts), "%Y-%m-%dT%H:%M:%S", &tm);
	/* %TODO(P5b): snprintf the CSV line: "<ts>.<ms>Z,seq,temp_c,humidity_pct,pressure_pa,flags\n"
	 *   temp_c = temp_centi_c / 100.0 printed with %.2f, same for humidity. */
	(void)ms; (void)r;
	snprintf(buf, n, "%s\n", ts);
}

static int udp_setup(struct logger *l, const char *host, int port)
{
	/* %TODO(P5b): socket(AF_INET, SOCK_DGRAM, 0); fill l->pc (sin_family, htons(port),
	 *   inet_pton). No bind or connect needed for sending with sendto(). */
	(void)l; (void)host; (void)port;
	return -1;
}

int main(int argc, char **argv)
{
	struct logger l = { .dev_path = "/dev/mailbox", .out_dir = "/var/log/sensors",
			    .dev_fd = -1, .udp_fd = -1 };
	const char *pc_host = NULL;
	int pc_port = 5005, opt;

	while ((opt = getopt(argc, argv, "d:o:H:p:")) != -1) {
		switch (opt) {
		case 'd': l.dev_path = optarg; break;
		case 'o': l.out_dir = optarg; break;
		case 'H': pc_host = optarg; break;
		case 'p': pc_port = atoi(optarg); break;
		default:
			fprintf(stderr, "usage: %s [-d dev] [-o dir] [-H pc-ip] [-p port]\n", argv[0]);
			return EXIT_FAILURE;
		}
	}

	signal(SIGINT, on_signal);
	signal(SIGTERM, on_signal);
	mkdir(l.out_dir, 0755);       /* EEXIST is fine */

	l.dev_fd = open(l.dev_path, O_RDONLY);
	if (l.dev_fd < 0) {
		perror(l.dev_path);
		return EXIT_FAILURE;
	}
	if (pc_host && udp_setup(&l, pc_host, pc_port) < 0)
		fprintf(stderr, "warning: UDP to %s disabled\n", pc_host);

	while (!stop) {
		struct mbx_record rec;
		struct mbx_reading r;
		char line[160];
		ssize_t n = read(l.dev_fd, &rec, sizeof(rec));   /* blocks until a frame */

		if (n < 0 && errno == EINTR)
			continue;                                  /* signal: re-check `stop` */
		/* %TODO(P5b): handle n < 0 (other errors) and n != sizeof(rec). */

		if (decode(rec.raw, &r) < 0) {
			l.bad_crc++;
			continue;
		}
		if (rotate_if_needed(&l, rec.timestamp_ns / 1000000000ull) < 0)
			break;

		format_line(line, sizeof(line), &rec, &r);
		/* %TODO(P5b): fputs to l.csv, fflush it (so a power cut loses at most one line),
		 *   and sendto() the same line if l.udp_fd >= 0. Count l.lines. */
	}

	fprintf(stderr, "mailbox-logger: %lu lines, %lu bad frames\n", l.lines, l.bad_crc);
	if (l.csv)
		fclose(l.csv);
	close(l.dev_fd);
	if (l.udp_fd >= 0)
		close(l.udp_fd);
	return EXIT_SUCCESS;
}
