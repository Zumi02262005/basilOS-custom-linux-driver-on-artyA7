#!/usr/bin/env python3
"""fake_mailbox.py - test mailbox-logger on the PC with no board.

Creates a named pipe that behaves like /dev/mailbox: it writes one 24-byte
struct mbx_record (u64 timestamp_ns little-endian, 12 raw bytes, 4 pad) per second.
    python3 fake_mailbox.py /tmp/fake_mailbox &
    ../mailbox-logger/mailbox-logger -d /tmp/fake_mailbox -o /tmp/logs -H 127.0.0.1
"""
import os, struct, sys, time


def crc8(data, poly=0x07):
    crc = 0
    # %TODO(P5b): paste your CRC-8 from gateware/sim/test_mailbox.py here.
    #   Check: crc8(b"123456789") == 0xF4. Until then every fake frame has a bad CRC,
    #   which is also a good test of the logger's bad-frame counter.
    return crc


def frame(seq):
    body = bytes([0xA5, seq & 0xFF]) + struct.pack("<hHIB", 2500 + seq % 100, 6000, 100900, 0)
    return body + bytes([crc8(body)])


path = sys.argv[1] if len(sys.argv) > 1 else "/tmp/fake_mailbox"
if not os.path.exists(path):
    os.mkfifo(path)
print(f"writing records to {path}")
with open(path, "wb", buffering=0) as f:
    seq = 0
    while True:
        rec = struct.pack("<Q", time.time_ns()) + frame(seq) + bytes(4)
        assert len(rec) == 24
        f.write(rec)
        seq += 1
        time.sleep(1)
