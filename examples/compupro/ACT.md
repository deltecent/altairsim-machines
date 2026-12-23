# Sorcim ACT 3.2 assembler for CompuPro CP/M

ACT (Assembly Code Translator) is Sorcim's assembler for the 8080/8085/Z80,
6502, 6800 and 8086/8088. The CompuPro CP/M 2.2LD CBIOS sources (`GBCBIOS*.ASM` on `CCPM22LD.DSK`)
are written for it, and its own header says "the Sorcim ACT assembler is
required". This folder holds ACT, a CompuPro disk image to run it on, and
what I could work out about using it.

No manual for ACT was found online. The best source is a
[2009 VCF forum thread](https://www.vcfed.org/forum/forum/technical-support/vintage-computer-software/18583-help-with-sorcim-act-assembler-command-line-format)
that gives the `L=` option from a paper manual. Everything else below comes
from the files on the disk, the strings inside `ACT80.COM`, the CBIOS sources,
and experiments run in altairsim. Each statement says whether it was
**tested** (run on ACT 3.2 in altairsim) or **inferred** (read from sources).

## Files

| File | What it is |
|---|---|
| `ACT.DSK` | CompuPro Disk 1/1A disk image with the ACT files (see "The disk image"). |
| `act.toml` | altairsim machine that boots `ACT.DSK`. |
| `ACT80.COM` | ACT for 8080, 8085 and Z80. Banner: `SORCIM 808x Assembler ver 3.2`. |
| `ACT65.COM`, `ACT68.COM` | ACT for 6502 and 6800 (version 3.2). |
| `ACT86.COM` | ACT II for 8086/8088. Banner: `ACT II 8086`, version 3.4. |
| `ACDEG.ASM` | Sample program that uses `Link` and `UTIL.ACD`. |
| `DOCOP80.ASM`, `DOCOP65.ASM`, `DOCOP68.ASM`, `DOCOP86.ASM` | Every mnemonic for each processor in alphabetic order. Assemble and list them with ACT to see the opcodes. |
| `IPARAMS.ACD`, `UTIL.ACD` | Include files ("comdecks"): CP/M definitions and macros, and memory utility routines. |
| `DATTIM.COM` | Sets the date and time in Sorcim's convention. |
| `READ.ME` | Sorcim's file list. |
| `R.COM`, `W.COM`, `HDIR.COM` | The altairsim host bridge programs: copy a file from the host, copy a file to the host, list the host folder. |

`READ.ME` says the software is proprietary to Sorcim and may not be copied
other than for use by the purchaser. Treat the contents the same way.

## The disk image

`ACT.DSK` has the same format as `CCPM22LD.DSK`: 8 inch, single sided,
double density, 625,920 bytes.

- Track 0 is single density, 26 sectors of 128 bytes (3,328 bytes).
- Tracks 1 to 76 are double density, 8 sectors of 1,024 bytes (8,192 bytes).
- CP/M sees 128-byte sectors, 64 per track, in the CompuPro 1024-byte sector
  skew (`XLTD3` in `GBCBIOS2.ASM`), 2K blocks, 128 directory entries, and
  2 reserved tracks.

The system tracks are copied from `CCPM22LD.DSK`, so the disk boots CP/M
2.2LD by itself. **Tested:** it boots as drive A: and ACT runs on it. It
holds the 13 ACT files and the host bridge programs `R`, `W` and `HDIR`.
For other tools (PIP, ASM, DDT, SYSGEN), mount `CCPM22LD.DSK` as drive B:
(see `act.toml`).

## Running it

```
altairsim act.toml
```

The console is the System Support 1 serial port. `SET cpu0 clock_hz=0` in
the monitor (Ctrl-E) runs the CPU flat out, which speeds up a large
assembly.

```
A>ACT80 ACDEG L=ACDEG
```

## Command line (tested)

```
ACT80 source [L=list] [H=hex] [O=n] [R=x]
```

| Item | Effect |
|---|---|
| `source` | Source name. `.ASM` is the default extension. A drive letter is accepted: `ACT80 B:ACDEG`. A name with no source gives `NO source file specified, ABORT`. |
| `L=name` | Write a listing. The default extension is `.PRN`. `L=B:name` puts it on drive B. `L=CON:` lists to the console (tested). `L=LP:` (the printer) is in the binary, not tested. `L=0`, or no `L=`, writes none. |
| `H=name` | The HEX output. The default is `source.HEX`, on the drive of the source (tested with `B:`). `H=0` writes no HEX file (tested). A file name here is inferred, not tested. |
| `O=n` | Sets the value of `*o` in the source (see below). `O=64` makes `*o` 64. |
| `R=S` | Adds a symbol table, in alphabetic order, to the end of the listing. |
| `R=F` | Adds a cross reference. Each line is the symbol, its value, then page/line pairs; `#` marks the definition and `/` a use. `R=0` adds nothing. |

A bad option gives `Command input error`. Output is plain Intel HEX (the
last record is `:00010010`, not the usual `:00000001FF`). Errors print
on the console as `X aaaa bbbb  source line`, then a summary:

```
no ERRORs,    3 Labels, A18Ch bytes not used. Program LWA = 010Dh.
```

Error letters seen in listings (first column). Their meanings are my
reading of where they appear, not from a manual: `E` a statement that
could not be resolved (for example a reference to a label that was never
defined), `S` syntax error, `U` and `u` undefined symbol (`u` on a
conditional or `SET` line), `V` a bad value, `I` on an `END` that closes
an open block or macro. Messages seen: `Unterminated IF nest.`, `Unterminated MACRO
definition.`, `Too many PROCs in program.`, `Statement Missing`, `Mal-formed number`,
`Ill-formed filename`, `Memory OVERFLOW - Pass 1, ABORT`, `?? OPEN error -
file` (an include file is missing), `List file write error.`, `Hex file write
error.`

Output in a listing: the address, the bytes, then the source line. `$` after
the bytes marks a Z80-only instruction. `Pass 1 - Reading` lines on the console
show each file read, `Link` files included.

## The source language

Mnemonics can be upper or lower case (`ldir` and `LDIR` both work). I did
not test whether symbols are case sensitive.

### Layout and labels (tested)

- A label may start in column 1, with or without `:`. A statement is
  `label  opcode  operands  ;comment`, separated by tabs or spaces.
- `!` separates two statements on a line: `PUSH HL ! PUSH DE`.
- `;` starts a comment. `*` is the location counter.
- A label before `IF`/`ELSE`/`ENDIF` that starts with a dot names the
  block, which is how the sources match each `ENDIF`:
  `.type  IF  %1 <= MAXFTP` ... `.type  ENDIF`.
- Local labels live inside a `PROC`: `name: PROC` starts a scope, and
  `:1:` or `#1:` define labels that `JNZ :1:` or `JNZ #1` reach. A new
  `PROC` closes the old scope. (`GBCBIOT3.ASM` uses `:N:`, `UTIL.ACD` uses `#n`.)

### Numbers and operators (tested)

Decimal, hex with an `h` suffix (`100h`, `0F0h`; start with a digit),
binary with a `b` suffix and underscores (`0000_0010b`, in `GBCBIOU3.ASM`),
octal with a `q` suffix (inferred from the comments in `DOCOP80.ASM`), character constants in quotes
(`'A'`). Operators: `+ - * /`, `( )`, `AND OR XOR NOT SHL SHR MOD`,
`HIGH LOW REV` (bit reverse), `DEF symbol` (true if defined), and the
comparisons `= <> < > <= >=` (inferred from the sources).
`NOT FALSE` is FFFFh (tested), so `TRUE EQU NOT FALSE` gives FFFFh. `1 SHL 3`, `0F0h SHR 4`, `7 AND 3`, `5 XOR 1` and `10 MOD 3` gave 08, 0F, 03, 04 and 01 (tested).

### Directives

Tested: `ORG`, `EQU`, `=`, `SET`, `DB`, `DW`, `DS`, `VFD`, `IF`/`ELSE`/`ENDIF`,
`MACRO`/`ENDM`, `Link`, `TITLE`, `PAGE`, `EJECT`, `SPACE`, `MSG`, `PROC`, `CPU` and
`END`. The rest, and every behavior marked inferred, comes from how the
sources use them.

| Directive | Use |
|---|---|
| `ORG n` | Set the location counter and the load address. |
| `LOC n` | Accepted; its meaning (inferred from the name and the binary) is to set the location counter without moving the output. |
| `name EQU n` | Define a constant. `name = n` is the same. |
| `name SET n` | Define a symbol that can be redefined. Its value is the latest SET before the use. |
| `DB`, `DW`, `DS` | Bytes (numbers or `'text'`), words, reserve space. |
| `VFD w\v,w\v` | Bit fields: `VFD 4\3,4\5` gives `35h` (width\value, left to right). `VFD 7\5,1\1` gives `0Bh`. |
| `IF expr`, `ELSE`, `ENDIF` | Conditional assembly, nested. |
| `MACRO` / `ENDM` | `NAME MACRO p1,p2` ... `ENDM`, called as `NAME a,b`. In the body `%1`, `%2` are the arguments (tested). `%K` (a per-call number for unique labels, `L%K:` in `IPARAMS.ACD`) and the `' %1' <> ' '` test for a missing argument are inferred from `IPARAMS.ACD`. |
| `Link file` | Include `file` (default extension `.ASM`; `.ACD` for comdecks) after the current file ends. Files can link more files. |
| `TITLE 'text'` | Listing title. |
| `PAGE`, `EJECT`, `SPACE n[,m]` | Listing control. All three are accepted. I did not check what `PAGE` and `EJECT` do differently, or what `m` in `SPACE 4,10` means. |
| `LIST opts` | Used as `LIST -L,-R` and `LIST *` in `IPARAMS.ACD` and `UTIL.ACD` (apparently to stop and restore listing) and `LIST G` in `DOCOP80.ASM`. Inferred. |
| `MSG 'text',value` | Print text and a hex value on the console in pass 1 or 2. |
| `ECHO value` | Accepted. The `maskgen` and `HDCYL` macros in the CBIOS use it to generate data (`ECHO NOHRD` before `DB -1`), so it seems to repeat the following lines that many times. Inferred. |
| `PROC` | Start a local label scope (see above). |
| `CPU 'name'` | Select the processor, with the name quoted: `CPU 'Z80'` assembles. `CPU Z80` and `CPU 8080` without quotes are errors. Names in the binary: `8080`, `8085`, `Z80`. `Unknown CPU:` is the error. |
| `REL` | The name is in the binary. Not used in these sources, not tested. |
| `END` | Optional; `ACDEG.ASM` has none. |

Predefined and conventional symbols:

| Symbol | Meaning |
|---|---|
| `*o` | The value of the `O=` option, or 0. `GBCBIOS0.ASM` reads it as `OPARM EQU *o`. |
| `@ILIST` | Set to 1 before a `Link` to list the included file; `IPARAMS.ACD` and `UTIL.ACD` turn listing off when it is 0. |
| `@CASE`, `@CPU`, `@SYS` | Not predefined. `UTIL.ACD` needs `@CASE` and `@CPU` (0 = 8080, 1 = Z80), and `IPARAMS.ACD` needs `@SYS` (0 = CP/M) and `@CASE`. Setting a symbol with `SET` before the `Link` supplies it. |

### Instructions

- Intel 8080/8085 mnemonics (`MOV`, `MVI`, `LXI`, `JMP`, `CALL`, ...) assemble
  as is. All Z80 mnemonics are accepted too (`LD`, `LDIR`, `JR`, `DJNZ`,
  `[IX+d]`, ...). The listing marks them with `$`.
- Registers and memory: memory through HL is `M` or `[hl]`; `[de]`, `[bc]`,
  `[sp]`, `[IX+dd]`, `[IY+dd]` use brackets.
- Sorcim's own mnemonics (all tested):

| Mnemonic | Meaning |
|---|---|
| `LDK r,n` / `LDK rr,n` | Load a constant: `LDK B,7`, `LDK HL,1234h`. The assembler picks `MVI` or `LXI`. `LK` is the short form. |
| `LD r,[hl]`, `LD A,addr`, `LD rr,addr` | Load from memory (not a store). |
| `STO r,[hl]`, `STO A,addr`, `STO rr,addr` | Store to memory. `LD [hl],A` is a syntax error; use `STO A,[hl]`. |
| `CLC` | Clear carry and set flags. |
| `CBIT p,r`, `SBIT p,r`, `BIT p,r` | Clear, set and test bit `p`. These are listed in `DOCOP80.ASM`; I take them to be the Z80 `RES`, `SET` and `BIT`. Not run. |
| `OR`/`AND`/`XOR` with `A` | Z80 forms are accepted: `OR A`, `AND 7Fh`. |
| `JMP [hl]` | Jump to HL, as `PCHL`. Accepted without error in `ACDEG.ASM`. |
| `EX [sp],HL` | As `XTHL`. Accepted in `ACDEG.ASM`. |
| `INC`, `DEC`, `DCR`, `INR`, `RLC`, ... | Both Intel and Z80 spellings are accepted. |

`DOCOP80.ASM` lists every accepted spelling. Assembling it with
`ACT80 DOCOP80 L=DOCOP80 R=0` gives each opcode.

### Where ACT differs from Intel and Digital Research assemblers

- The `Link` directive does what `INCLUDE` does elsewhere. ACT writes a HEX
  file directly; a program is one assembly of a source file and the files
  it links.
- Macro arguments are `%1`, not `&name`.
- `STO` and `LDK` do not exist in other assemblers. `GBBIOS.ASM` is the
  `ASM.COM` form of the CBIOS, with the `;+` changes shown.
- `OPARM EQU *o` takes a command-line value. The DR assembler has no such
  thing, so `GBBIOS.ASM` sets `OPARM` by hand.

## Building the CompuPro 2.2LD CBIOS with ACT (tested)

Copy the CBIOS sources to the ACT disk, from `CCPM22LD.DSK` with PIP on the
guest, or from the host with `R` (see "Known problems"): `BIOS.ASM`, `GBCBIOS.ASM`,
`GBCBIOS0.ASM` to `GBCBIOS9.ASM`, `GBCBIOT3.ASM`, `GBCBIOU3.ASM`, `GBCBIOV3.ASM`,
`GBCBIOW3.ASM`, `GBCBIOX3.ASM` (all together about 150 KB; they fit). Then:

```
A>ACT80 GBCBIOS O=64 L=GBCBIOS
```

`O=64` builds for a 64K system, which puts the CBIOS at `EC00H` and prints
`Assembling for BIOS LWA of FFFFh.` The assembly ends with
`no ERRORs,  335 Labels, 8F66h bytes not used.  Program LWA = FFFEh.`
The `.HEX` file has 2,790 bytes, from `EC00H` to `F6E5H`. **Tested** with
the sources on `CCPM22LD.DSK`: PIP copies and `R` copies of the sources give
the same `.HEX` file. The disk has no `GBCBIOS.HEX` from CompuPro to compare
against. The `.HEX` file is the input of the DDT step in the CompuPro build
steps (`IGBCLD1FS.HEX`, `R1F00`, `G0`, `SAVE 43 name.COM`).

`BIOS.ASM` chooses the disks and consoles, so edit it first. The `.HEX` size
above is for the `BIOS.ASM` on `CCPM22LD.DSK`: 8080 (`Z80` FALSE), the 26 MB
hard disk (`GBC26` TRUE), Interfacer 1 (`INTER1` TRUE), no Bit Banger, no
System Support code and no Interfacer 3 (`BANG`, `SYSSUP` and `INTER3`
FALSE), and the hard disk first (`ORDER` 1). With these options, ACT does not
read `GBCBIOT3.ASM`, `GBCBIOU3.ASM` or `GBCBIOV3.ASM`. Other options give a
different label count and size.

`GBCBOOT.ASM` assembles the same way (`ACT80 GBCBOOT O=64 L=GBCBOOT`; it
needs `GBCBIOS0.ASM`, `BIOS.ASM`, `GBCBOOT1.ASM` and `GBCBOOT2.ASM`). It ends
with `no ERRORs,   87 Labels` and writes 245 bytes, from `0100H` to `01FEH`.

## Known problems

- **Source files must end the CP/M way.** CP/M keeps no byte count, so a
  text file ends at its `^Z` (1Ah) or at the end of its last record. In an earlier
  test, host files were put on the ACT disk with junk after the text in the
  last record. The `.HEX` file came out with 4 bad regions (runs of the byte
  pair `DEh C0h`, each at the start of a 128-byte sector), although the
  assembly reported no errors.

  Copy host files with `R`. `R` fills the rest of the last record with `^Z`.
  **Tested:** the 17 CBIOS sources were written to the host with
  `W B:*.ASM T` (no `^Z`, exact lengths; `GBCBIOS7.ASM` is a multiple of 128
  bytes and so gets no `^Z` from `R`), copied back with `R`, and assembled
  with `ACT80 GBCBIOS O=64`. The `.HEX` file is byte for byte identical to the
  one assembled from PIP copies of the same files. ACT reads a file that ends
  on a record boundary with no `^Z` correctly.

  To copy a text file to the host, `W` stops at the `^Z` of `.ASM`, `.HEX`,
  `.PRN` and other text extensions. `.ACD` and `READ.ME` are not on its list:
  add the `T` switch (`W UTIL.ACD T`), or `W` copies the whole last record.
  Check a new HEX file anyway: look for runs of `DEh C0h` or a bad Intel HEX
  checksum (the last record, `:00010010`, has no valid checksum; that is
  normal).
- **`ACDEG.ASM` has errors.** `ACT80 ACDEG` ends with 9 errors. Defining
  `@CASE` and `@CPU` (`@CASE SET 0`, `@CPU SET 0`) removes the `U` errors,
  but 6 `E` errors remain at the `#n` local-label references inside
  `UTIL.ACD`. My own `PROC` tests with `#1` and `:1:` labels assemble cleanly,
  so the cause is not known.
- **Unknown.** The `R=` letters other than `S`, `F` and `0`, the `H=N`
  form (it still wrote a HEX file), `CPU` with the other names, the 6502,
  6800 and 8086 assemblers (I did not run them),
  and the `REL` directive.

## Provenance

- ACT 3.2 (`ACT80`, `ACT65`, `ACT68`) and ACT II 3.4 (`ACT86`), copyright
  Sorcim 1980 and 1981. They came from `act.zip` on schorn.ch's CP/M pages
  (listed there as "ACT 3.0 Assembler by SORCIM").
- Sorcim's mnemonics and the `L=name` style come from Control Data
  conventions, which the Sorcim engineers knew (forum thread above); `LDK` is
  from the CDC 6000 PPU macros.
- Tests were run with altairsim, Disk 1A, System Support 1 and a 4 MHz Z80
  on `act.toml` (CompuPro CP/M 2.2LD).
