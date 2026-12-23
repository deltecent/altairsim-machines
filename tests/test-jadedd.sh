#!/usr/bin/env bash
# jadedd/jadedd.toml boots Jade CP/M 2.2 off a Jade Double D.
#
# This tests the whole controller path: the DDBOOT PROM starts the Z80 of the board, the Z80 reads
# DCM off track 0, and DCM loads CP/M through the memory window. `A: MOVCPM   COM` is a directory
# entry read through the controller. DIR stops after one line because a CR is already waiting in
# the keystroke file (hdsk-dir.keys).
set -u
. "$(dirname "$0")/lib.sh"

keys="$here/keys/hdsk-dir.keys"
want=("JADE COMPUTER PRODUCTS" "20K CP/M 2.2 DDBIOS2" "A>" "A: MOVCPM   COM")

# From inside its own directory, as the README says.
dir=$(stage jadedd)
out=$(run_machine "$dir" "$keys" 60 jadedd.toml)
expect_contains "cd jadedd && altairsim jadedd.toml" "$out" "${want[@]}"

# By path from somewhere else: the disk is not in the working directory, so this proves the
# machine file's paths resolve against the file.
out=$(run_machine "$work/stage" "$keys" 60 jadedd/jadedd.toml)
expect_contains "altairsim jadedd/jadedd.toml from the parent" "$out" "${want[@]}"

finish
