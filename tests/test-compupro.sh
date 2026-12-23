#!/usr/bin/env bash
# compupro/ boots CompuPro CP/M off a Disk 1 or a Disk 1A, four machines.
#
# Each machine boots its own disk through the boot EPROM of the controller, and CP/M then reads
# the directory. The DIR entry is read through the controller: only that disk holds that file.
# DIR stops after one line because a CR is already waiting in the keystroke file (hdsk-dir.keys).
#
# ccpm22k   Disk 1, Interfacer I console, 8080, 32K CP/M 2.2K
# ccpm22n   Disk 1, Interfacer I console, 8080, M-Drive/H, 64K CP/M 2.2N
# ccpm22ld  Disk 1A, System Support 1 console, Z80, 64K CP/M 2.2LD
# act       as ccpm22ld, booting ACT.DSK, with the host bridge
set -u
. "$(dirname "$0")/lib.sh"

keys="$here/keys/hdsk-dir.keys"

want_ccpm22k=("CompuPro Systems" "32K CP/M 2.2K" "A>" "A: ASM      COM")
want_ccpm22n=("CompuPro Systems 64K CP/M 2.2N" "1 M-Drive/H" "FORMATTING MEMORY DRIVE" "A>" "A: CPMPLAIN COM")
want_ccpm22ld=("(C) CompuPro" "64K CP/M 2.2LD" "A>" "A: CPML--FB COM")
want_act=("(C) CompuPro" "64K CP/M 2.2LD" "A>" "A: ACT65    COM")

dir=$(stage compupro)

for m in ccpm22k ccpm22n ccpm22ld act; do
  eval 'want=("${want_'$m'[@]}")'

  # From inside its own directory, as the README says.
  out=$(run_machine "$dir" "$keys" 60 "$m.toml")
  expect_contains "cd compupro && altairsim $m.toml" "$out" "${want[@]}"

  # By path from somewhere else: the disk is not in the working directory, so this proves the
  # machine file's paths resolve against the file.
  out=$(run_machine "$work/stage" "$keys" 60 "compupro/$m.toml")
  expect_contains "altairsim compupro/$m.toml from the parent" "$out" "${want[@]}"
done

finish
