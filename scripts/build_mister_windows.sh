#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Full MiSTer compile of the Speed Race core (Wheels and Speed Race on one RBF) on Windows (Git Bash) with a local
# Quartus 17.0.x, the version the MiSTer template is made for. It runs in the repository root, as MiSTer projects do:
# SpeedRace.qpf / SpeedRace.qsf, sys/ (the framework) and files.qip.
#
# Output: output_files/SpeedRace.rbf, plus the fit and timing reports there.
# All of it is git-ignored; never commit it. After the compile the script
# prints the device usage and the worst setup and hold slack of every
# clock, and fails if any slack is negative.
#
# Usage: bash scripts/build_mister_windows.sh
# Environment: QUARTUS_BIN (default /c/intelFPGA_lite/17.0/quartus/bin64)
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
QUARTUS_BIN=${QUARTUS_BIN:-/c/intelFPGA_lite/17.0/quartus/bin64}
[ -x "$QUARTUS_BIN/quartus_sh.exe" ] || { echo "quartus_sh not found in $QUARTUS_BIN" >&2; exit 1; }
export PATH=$QUARTUS_BIN:$PATH
cd "$ROOT"
rm -rf db incremental_db output_files
start=$(date +%s)
if ! quartus_sh --flow compile SpeedRace > build_quartus.log 2>&1; then
    tail -40 build_quartus.log
    echo "Quartus compile FAILED (log: build_quartus.log)" >&2
    exit 1
fi
echo "Quartus compile done in $(( $(date +%s) - start )) s (log: build_quartus.log)"
quartus_sh --version | head -2
echo "--- fit summary (output_files/SpeedRace.fit.summary)"
cat output_files/SpeedRace.fit.summary
echo "--- timing (output_files/SpeedRace.sta.summary)"
cat output_files/SpeedRace.sta.summary
ls -l output_files/SpeedRace.rbf
if grep -A1 -E "^Type *: .*(Setup|Hold)" output_files/SpeedRace.sta.summary | grep -E "^Slack *: *-" > /dev/null; then
    echo "TIMING FAILED: negative slack above" >&2
    exit 1
fi
echo "TIMING MET: no negative setup or hold slack"
