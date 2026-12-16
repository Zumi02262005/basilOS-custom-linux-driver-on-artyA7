#!/usr/bin/env python3
"""receive.py - PC side of the logger (Phase 5b). Runs on the Mac (conda env is fine).

Listens for the UDP lines mailbox-logger sends and appends them to a CSV you can open
in a spreadsheet. Usage:
    python3 receive.py --port 5005 --out sensors_pc.csv
"""
import argparse
import os
import socket

HEADER = "timestamp_iso,seq,temp_c,humidity_pct,pressure_pa,flags\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=5005)
    ap.add_argument("--out", default="sensors_pc.csv")
    args = ap.parse_args()

    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind(("0.0.0.0", args.port))
    print(f"listening on UDP {args.port}, writing {args.out}")

    new_file = not os.path.exists(args.out)
    last_seq = None
    with open(args.out, "a", buffering=1) as f:      # line-buffered
        if new_file:
            f.write(HEADER)
        while True:
            data, addr = sock.recvfrom(512)
            line = data.decode(errors="replace")
            # %TODO(P5b): split the line, parse seq, and detect gaps:
            #   expected = (last_seq + 1) % 256; if seq != expected, print how many
            #   frames were lost. This is your end-to-end loss check for the stress test.
            f.write(line if line.endswith("\n") else line + "\n")
            print(line.strip())


if __name__ == "__main__":
    main()
