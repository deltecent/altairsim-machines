#!/usr/bin/env bash
# poly8813/ runs the System 88 Exec on a PolyMorphic Systems 8813, four machines.
#
# The screen is the video RAM at 1800, so nothing that Exec prints reaches the terminal.
# poly8813.exp types at Exec and reads the screen with DUMP. It needs expect. Each text checked here
# comes from the guest, and not from the echo of the keys.
#
# exec      single density: LIST of both drives, HDIR through the host bridge, BASIC
# exec-dsdd double density, two sides: LIST, HDIR
# exec-ssdd double density, one side: LIST, HDIR
# proms81   MACRO-88 assembles R13.TX and writes R13.GO
#
# The machines run at the same time, each on its own copy of the directory.
set -u
. "$(dirname "$0")/lib.sh"

command -v expect > /dev/null || { echo "tests: expect is not installed" >&2; exit 2; }

dir=$(stage poly8813)
names=()

# start <name> <subdirectory> <toml> [<keys> <text>]... -- run one machine in the background.
start() {
  local name=$1 cwd="$work/$1/$2" toml=$3
  shift 3
  names+=("$name")
  mkdir -p "$work/$name"
  cp -R "$dir" "$work/$name/"
  ( cd "$cwd" && expect -f "$here/poly8813.exp" "$SIM" "$toml" "$@" > "$work/$name.log" 2>&1
    echo $? > "$work/$name.status" ) &
}

# LIST prints an empty line before the prompt.
prompt='\n$<END>'
list_end='\n\n$<END>'

# From inside its own directory, as the README says.
start exec poly8813 exec.toml \
  'LIST\r'     '31 files on it' \
  ''           '0 deleted, 8 sectors free' \
  ''           '\n.<END>' \
  ' '          "$prompt" \
  'LIST <2>\r' 'Disk HOSTBRDG has 4 files on it.' \
  ''           "SIMCLK.GO$list_end" \
  '<2>HDIR\r'  "files.$prompt" \
  'BASIC\r'    'System 88 BASIC C04'
start exec-dsdd poly8813 exec-dsdd.toml \
  'LIST\r'     '35 files on it' \
  ''           '0 deleted, 1038 sectors free' \
  ''           '\n.<END>' \
  ' '          "SIMCLK.GO$list_end" \
  'HDIR\r'     "files.$prompt"
start exec-ssdd poly8813 exec-ssdd.toml \
  'LIST\r'     '35 files on it' \
  ''           '0 deleted, 338 sectors free' \
  ''           '\n.<END>' \
  ' '          "SIMCLK.GO$list_end" \
  'HDIR\r'     "files.$prompt"
start proms81 poly8813 proms81.toml \
  'Asmb <2>R13.TX,<2>R13.GO\r' 'Hardcopy? (else video display) (Y or N):' \
  'N\r'        'Full listing? (else errors only) (Y or N):' \
  'N\r'        'Symbol table printout? (Y or N):' \
  'N\r'        "Error total =     0$prompt" \
  'LIST <2>\r' "R13.GO$list_end"

# By path from somewhere else: the disks are not in the working directory, so this proves that the
# paths in the machine file resolve against the file.
start parent . poly8813/exec.toml 'LIST <2>\r' "SIMCLK.GO$list_end"

wait
for name in "${names[@]}"; do
  if [ "$(cat "$work/$name.status")" = 0 ]; then
    echo "ok:   $name: $(sed -n 's/^OK: //p' "$work/$name.log")"
  else
    echo "FAIL: $name" >&2
    cat "$work/$name.log" >&2
    failures=$((failures + 1))
  fi
done

finish
