# System 88 Exec on a PolyMorphic 8813

These machines run **Exec 96**, the disk system of the PolyMorphic Systems **System 88**, on an
**8813**. The 8813 has an 8080 processor, a video board, a keyboard and 5.25" floppy drives.

You need altairsim 1.5.0 or later. The `poly8813` and `poly8813dd` machines are built in to it, with
their ROMs. The machine files here add the disks. `exec-ssdd.toml` needs a later version than 1.5.0,
because 1.5.0 does not have the `sides` setting.

| Machine file | Drive 1 | Drive 2 | Disk controller | ROMs |
|---|---|---|---|---|
| `exec.toml` | `EXEC961.PM` | `HOSTBRIDGE.PM` | Single density | Monitor 4.0, disk ROMs 7.5 |
| `exec-dsdd.toml` | `EXEC961DSDD.PM` | Empty | Double density, two sides | Monitor 8.1, disk ROMs 8.1 |
| `exec-ssdd.toml` | `EXEC961SSDD.PM` | Empty | Double density, one side | Monitor 8.1, disk ROMs 8.1 |
| `proms81.toml` | `EXEC961.PM` | `PROMS81.PM` | Single density | Monitor 4.0, disk ROMs 7.5 |

Each machine has 56K of RAM and runs flat out.

**Copy this directory before you write to a disk.** Exec writes each change to the disk image, and
you cannot undo a change.

## Start Exec

1. Go to this directory.
2. Type `altairsim exec.toml`. Exec starts from drive 1, and shows its `$` prompt in the video
   window.
3. Click the video window, and type there. The terminal shows nothing that Exec prints.
4. Type `LIST` and press Return. Exec shows the files in drive 1.
5. If the last line is `.`, the screen is full. Press the space bar to see more.

Exec names keep their case. Type `LIST` in upper case and `Asmb` as it is here.

To go to the monitor, press `Ctrl-E`. To go back to Exec, type `RUN`. To stop, type `QUIT` at the
monitor.

## Use drive 2

Exec calls the drives 1, 2 and 3. Put the drive number in `<` and `>` before a file name. With no
number, Exec looks in drive 1. With `exec.toml`, `LIST <2>` shows the disk in drive 2:

```
$LIST <2>
Disk HOSTBRDG has 4 files on it.
24 sectors in use, 0 deleted, 326 sectors free.
 Size Name
    9 R.GO
    6 W.GO
    3 HDIR.GO
    2 SIMCLK.GO

$
```

## Run BASIC

Type `BASIC` at the `$` prompt:

```
$BASIC
System 88 BASIC C04, 10/28/81.  38356 bytes free.
>
```

## Copy files to and from your computer

Four programs use the host bridge, a board that altairsim adds to the machine. A real 8813 does not
have this board. The programs read and write the directory where you started altairsim.

| Command | What it does |
|---|---|
| `HDIR` | Lists the files on your computer |
| `R notes.txt` | Copies `notes.txt` to the Exec file `notes.TX` |
| `W notes.TX back.txt` | Copies the Exec file `notes.TX` to `back.txt` |
| `SIMCLK` | Shows the clock rate |

With `exec.toml`, the programs are in drive 2. Type the drive number first: `<2>HDIR`. With
`exec-dsdd.toml` or `exec-ssdd.toml`, the programs are in drive 1. Type `HDIR`.

`EXEC961.PM` has only 8 free sectors. With `exec.toml`, put a new file in drive 2:
`<2>R notes.txt <2>`. `EXEC961DSDD.PM` has 1038 free sectors, and `EXEC961SSDD.PM` has 338.

`R` cuts the extension to two letters and changes it to upper case. `W` shows what it copied:

```
$W notes.TX back.txt
W: notes.TX -> back.txt (text)
   1 sectors, 10 bytes
$
```

## Assemble the 8.1 PROMs

`PROMS81.PM` holds the sources of the three version 8.1 PROMs. These are the ROMs of the
double density machines.

| Source | PROM | Address | Contents |
|---|---|---|---|
| `R13.TX` | 035113 | `0000` | Monitor 8.1 |
| `R14.TX` | 035114 | `0400` | Disk ROM 8.1, first part |
| `R15.TX` | 035115 | `0800` | Disk ROM 8.1, second part |

1. Type `altairsim proms81.toml`.
2. At the `$` prompt, type `Asmb <2>R13.TX,<2>R13.GO` and press Return.
3. Type `N` and press Return for each of the three questions.

```
$Asmb <2>R13.TX,<2>R13.GO
Macro-88 version 5.1: 06/10/81
Hardcopy? (else video display) (Y or N):N
Full listing? (else errors only) (Y or N):N
Symbol table printout? (Y or N):N
Pass one.
Pass two.
Error total =     0
$
```

`R13.GO` is now in drive 2. It holds the same 1,024 bytes as the PROM. `R14.TX` and `R15.TX`
assemble in the same way.

## The disks

| Disk | Size | Contents |
|---|---|---|
| `EXEC961.PM` | 89,600 bytes | Exec 96, BASIC, the MACRO-88 assembler and the PolyMorphic tools. 31 files. |
| `EXEC961DSDD.PM` | 358,400 bytes | The files of `EXEC961.PM` and the four host bridge programs. 35 files. |
| `EXEC961SSDD.PM` | 179,200 bytes | The same 35 files as `EXEC961DSDD.PM`, on a one-sided disk. |
| `HOSTBRIDGE.PM` | 89,600 bytes | The four host bridge programs: `R`, `W`, `HDIR` and `SIMCLK`. |
| `PROMS81.PM` | 89,600 bytes | The sources `R13.TX`, `R14.TX` and `R15.TX`. |

A single density disk has one side, 35 tracks and 10 sectors of 256 bytes on each track. A double
density disk has 35 tracks and 20 sectors of 256 bytes on each track of a side. `EXEC961DSDD.PM` has
two sides and 1,400 sectors. `EXEC961SSDD.PM` has one side and 700 sectors.

The double density controller has a strap for the number of sides. `sides = "1"` in `exec-ssdd.toml`
sets it for one-sided drives.

## Notes

- **Backspace deletes a character.** Exec uses the DEL code for this, and ignores the Backspace code.
  Each machine file sets `bsdel = "del"`, so that the Backspace key sends DEL.
- **Use two clock rates only with the single density machines:** flat out (`SIMCLK 0`) and the real
  1.8432 MHz (`SIMCLK 1843200`). The disk ROMs 7.5 measure time with the processor. At another rate, a
  disk read can fail. To correct the rate, press `Ctrl-E` and type `SET cpu0 clock_hz=1843200` at
  the monitor.
- **To start at the real speed**, remove the `clock_hz = 0` line from the machine file.
