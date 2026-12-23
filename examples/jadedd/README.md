# Jade CP/M 2.2 on a Jade Double D

This machine boots CP/M 2.2 from an 8″ floppy disk on a **Jade Double D** disk controller. The
disk is the 20K master of Jade Computer Products, Release 2. The Double D is an S-100 board from
1980 with its own Z80, 2K of RAM and an FD1791 floppy controller chip.

## Start the machine

1. Go to this directory.
2. Type `altairsim jadedd.toml`. The machine boots at once.
3. Press `Ctrl-E` to go to the monitor.
4. Type `RUN` to go back to the guest.

You see:

```
JADE COMPUTER PRODUCTS
20K CP/M 2.2 DDBIOS2


A>
```

**Copy this directory before you write to the disk.** Drive 0 is read/write, and altairsim writes
each change to the disk image. You cannot undo a change.

## The boards

| Board | Settings |
|---|---|
| 8080 processor | Full speed. For the speed of a real Altair, set `clock_hz = 2000000`. |
| 88-2SIO | Port `10`. Channel A is the console. Channel B is not connected. |
| Front panel | No settings. |
| Jade Double D | Port `43`, memory window at `E000`, 8″ drives. The Jade software needs this port and this window. |
| Host bridge | Ports `B0` and `B1`. |
| Memory | 56K of RAM from `0000` to `DFFF`, and the DDBOOT PROM at `F000`. |

## How it boots

1. The 8080 runs the DDBOOT PROM at `F000`.
2. The PROM copies a small program into the RAM of the Double D and starts the Z80 of that board.
3. The Z80 reads DCM, the disk program of Jade, from track 0.
4. DCM loads CP/M, and the 8080 starts it.

The 8080 never uses the FD1791. It writes a command into the memory window, and the Z80 does the
disk work.

The PROM is Jade's DDBOOT with its console changed for an 88-2SIO at port `10`. CP/M uses the
console routines of the PROM, and the PROM stays in memory while CP/M runs. `DDBOOT2.md` shows
the changes.

## The disk

`JADEDD-CPM22-MASTER-SSSD.DSK` is Jade's master, serial number 2-187-01961. It has 259,328 bytes.

| Tracks | Density | Contents |
|---|---|---|
| 0 | Single | The boot programs, DCM and the BIOS |
| 1 | Double | The CCP and the BDOS of CP/M |
| 2 to 76 | Single | The directory and the files |

The disk has 25 files and 12K of free space:

| Files | What they are |
|---|---|
| `ASM`, `DDT`, `DUMP`, `ED`, `LOAD`, `MOVCPM`, `PIP`, `STAT`, `SUBMIT`, `XSUB` | The CP/M programs |
| `FORMAT` | Formats a disk |
| `SYSGEN`, `BIOSGEN`, `DCMGEN` | Write the system tracks: CP/M, the BIOS and DCM |
| `OLDSYS` | A program that this example does not use |
| `DDBOOT.ASM`, `BIOSLDER.ASM`, `DDBIOS.ASM`, `DCM2.ASM`, `FORMAT.ASM` | The sources of the Jade software |
| `DCM2.HEX` | DCM as a HEX file |
| `BIOS.ASM`, `DEBLOCK.ASM`, `DUMP.ASM`, `DISKDEF.LIB` | The sample sources of Digital Research |

**The host bridge programs are not on this disk.** `R`, `W` and `HDIR` copy files between CP/M and
your computer. To use the host bridge, add these programs to a copy of the disk.

## The other files

| File | What it is |
|---|---|
| `DDBOOT2.md` | The changes to the DDBOOT PROM |
| `DDBOOT2.ASM`, `DDBOOT2.PRN`, `DDBOOT2.HEX` | The source, the listing and the image of the PROM. The PROM is built in to altairsim, and the machine does not read these files. |
| `Jade Double D Disk Controller Rev C Manual.md` | Notes from the hardware manual: ports, switches and memory window |
| `Double-D_Firmware_1983.md` | Notes from the listings of the Release 1 software: system tracks and disk formats |
