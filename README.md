# Dizzy Ball - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Dizzy Ball** (Pony / Ponyca, 1984) for the MSX, a 10,248-byte tape for a 16 KB MSX: a BASIC program that directs and 4 KB of machine code that play.

- **100 %** of the binary explained: 2,388 bytes of code and 1,708 of named data; not one byte unassigned.
- **51.8 %** of the instructions commented, 226 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- All 178 lines of BASIC, one by one: [THE BASIC PROGRAM](docs/THE-PROGRAM.md). Plus 2,560 bytes of drawings.
- The row that kills without touching, the demo that sets the record and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the tape or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/DizzyBall-disassembly/>
(in Spanish: <https://antxiko.github.io/DizzyBall-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `dizzyball.cas` (sha1 `dd8d611e...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
