# Under the hood

## Rebuilding the tape

The tape is not distributed. With yours in the root as `dizzyball.cas` (10,248 bytes, sha1 `dd8d611ec695234d9b680bb5fbb58bbf66be7a87`):

    make comprueba    # the sha256 of the dump
    make              # trace, listings, the tape rebuilt byte for byte and checks
    make test         # the tests (the game ones need gcc and a Japanese MSX BIOS)
    make imagenes     # the pictures (needs PIL and the BIOS)
    make gif          # the GIFs
    make sonidos      # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| the game's machine code, in memory | 4,096 bytes |
| of them, code | 2,388 |
| and data, named | 1,708 |
| instructions | 1,231 |
| commented instructions | 638 (51.8%) |
| routines and labels | 226 |
| lines of BASIC, all explained | 178 |
| drawings, in another listing | 2,560 bytes |
| unidentified bytes on the tape | 0 |

The demo and eight screens played in a row, 1,694 pictures, are the same dot by dot whether drawn from the tape's data or taken from the tape running. The timing and the sound come from our emulator, not from a real MSX.

## Two things in the same place

A 16 KB MSX leaves very little room next to BASIC. The tape solves it by loading **twice into the same memory**:

1. DATA-1 brings the drawings and loads at 0xE000.
2. The program sends them to video memory, and they are no longer needed.
3. DATA-2 brings the game and loads **on top**, at the same 0xE000.

The listings are separate: `src/titulo.asm`, the drawings; `src/dizzyball.asm`, the memory as it is while playing.

## The board

Ten rows of 16 squares at 0xF000, one byte per square: the first digit says what is there, and the second how it is drawn. The whole game happens there. The balls, the creatures and the man read and write squares, and at the end `pinta_tablero` repaints all 160.

## One step

`paso` (0xE800) moves the butterfly, the spouts and the spider, uses up time, moves the balls, checks whether the man is still alive, reads the keys, moves the man and draws. That is about five steps a second.

`suelta_bola` looks at a random column on each one: out of every 32 times, one red ball falls, one yellow and two blue.
