# CompuPro CP/M on a Disk 1 or a Disk 1A

These machines boot CompuPro CP/M from 8" floppy disks. Each machine has one machine file and
one disk image. The disks come from CompuPro systems with a **Disk 1** or a **Disk 1A** floppy
controller and a **System Support 1** board.

## Start a machine

1. Go to this directory.
2. Type `altairsim <file>.toml`. The machine boots at once.
3. Press `Ctrl-E` to go to the monitor.
4. Type `RUN` to go back to the guest.

| Machine file | Disk | Boards | Processor | You see |
|---|---|---|---|---|
| `ccpm22k.toml` | `CCPM22K.DSK` | Disk 1, Interfacer I, System Support 1, 32K RAM | 8080, 2 MHz | `32K CP/M 2.2K`, then `A>` |
| `ccpm22n.toml` | `CCPM22N.DSK` | Disk 1, Interfacer I, System Support 1, M-Drive/H, 64K RAM | 8080, 2 MHz | `64K CP/M 2.2N`, then `A>` |
| `ccpm22ld.toml` | `CCPM22LD.DSK` | Disk 1A, System Support 1, 64K RAM | Z80, 4 MHz | `64K CP/M 2.2LD`, then `A>` |
| `act.toml` | `ACT.DSK` | Disk 1A, System Support 1, host bridge, 64K RAM | Z80, 4 MHz | `64K CP/M 2.2LD`, then `A>` |

The Disk 1 machines use UART 0 of an **Interfacer I** at ports `00` and `01` as the console.
The Disk 1A machines use the serial channel of the System Support 1 (ports `5C` to `5F`).

**Copy this directory before you write to a disk.** Drive 0 is read/write, and altairsim writes each
change to the disk image. You cannot undo a change.

## The disks

| Disk | Size | Contents |
|---|---|---|
| `CCPM22K.DSK` | 509,184 bytes | CP/M 2.2K for 32K, CompuPro utilities (COPY, CLOCK, CONVERT) and CBIOS sources. |
| `CCPM22N.DSK` | 625,920 bytes | CP/M 2.2N for 64K, FORMAT, PIP, ED, ASM, DDT, WordStar, the Interfacer libraries and a `READ.ME`. |
| `CCPM22LD.DSK` | 625,920 bytes | CP/M 2.2LD for 64K, PIP, ED, ASM, DDT, MOVCPM, FORMAT and the CompuPro CBIOS sources (`GBCBIOS*.ASM`). |
| `ACT.DSK` | 625,920 bytes | The system tracks of 2.2LD, the Sorcim ACT assemblers and the host bridge programs `R`, `W` and `HDIR`. See `ACT.md`. |

All disks are one sided. Track 0 is single density, 26 sectors of 128 bytes. On `CCPM22K.DSK`,
tracks 1 to 76 are double density, 26 sectors of 256 bytes. On the other disks, tracks 1 to 76
are double density, 8 sectors of 1,024 bytes. The `.IMD` files are the ImageDisk originals of
`CCPM22K.DSK` and `CCPM22LD.DSK`.

`CCPM22LD.DSK` and `ACT.DSK` boot only on a Disk 1A. `CCPM22K.DSK` and `CCPM22N.DSK` boot on a
Disk 1 with an Interfacer I console.

## Notes

- **`ccpm22n.toml` has an M-Drive/H** at ports `C6` and `C7`. It is a 512K RAM disk, drive `M:`.
  When 2.2N starts, it prints `1 M-Drive/H`, and it formats `M:` if `M:` has no format
  (`FORMATTING MEMORY DRIVE`). `STAT` shows a 508K drive. The files on `M:` stay through a bus
  `RESET`. They are lost at `POWER`, or when altairsim stops.
- **`ccpm22n.toml` logs one "break" line** on each boot. The 2.2N BIOS leaves the serial
  line of the Disk 1 at SPACING. Nothing is connected to that line.
- **The console clears bit 7** of each character that it shows, and Backspace works. CompuPro
  programs set bit 7 of the last character of a message.
- **`act.toml` has a host bridge** at ports `B0` and `B1`. On `ACT.DSK`, `R` copies a file from
  the directory that altairsim started in, `W` copies a file to it, and `HDIR` lists it. `R` ends a
  text file with `^Z`, as CP/M needs. For a `.ACD` file or `READ.ME`, type `W name T`, so that
  `W` stops at the `^Z`.
- **`act.toml`** has a commented second drive. Remove the comment signs to mount
  `CCPM22LD.DSK` as drive B:.
- **`compupro_cpm80_install_1982.pdf` and `compupro_cpm80_install_1983.pdf`** are the CompuPro
  CP/M installation guides.
