# The BASIC program

The BASIC directs: it loads, builds each screen, hands out the men and plays the tunes. Each step of the game is one call to the machine code (line 450). It is 178 lines, just as they come off the tape (`tools/basic.py`), with what each one does.

<style>pre{white-space:pre-wrap;overflow-wrap:anywhere;color:var(--oro);margin:1.6rem 0 .3rem}pre code{white-space:pre-wrap}</style>

    1 '*************************

Frame of the header.

    2 '*  DIZZY BALL      MSX  *

The title: DIZZY BALL, for MSX.

    3 '*Copyright(C)1984       *

The copyright, 1984.

    4 '*         by PONY INC.  *

To PONY INC.

    5 '* Written by M.FUKUMOTO *

The author, according to the tape: M.FUKUMOTO.

    6 '*            59年3月21日   *

The date: 21 March, year 59 of the Showa era, 1984.

    7 '* K28X5056              *

K28X5056, probably the product number.

    8 '*           P O N Y C A *

"P O N Y C A", the brand.

    9 '*************************

Frame of the header.

    10 CLEAR50,&HE000

50 bytes for strings, and the memory from 0xE000 up reserved for the machine code.

    20 M1$="V10L4O4CEGO5CCCC"

The jingle for a new screen and for game over, first voice.

    30 M2$="V10L4O4EGO5CEEEE"

Second voice.

    40 M3$="V10L4O5CO4BAGFEDCCCC"

The rest of the game over tune, first voice.

    50 M4$="V10L4O3RCRCRCRCCCC"

Second voice.

    60 AD=&HF100

0xF100: the machine code variables are POKEd from here.

    70 POKEAD+&H70,0

High score to 0, low byte.

    80 POKEAD+&H71,0

High byte.

    90 POKEAD+&H48,0

Score to 0, low byte.

    100 POKEAD+&H49,0

High byte.

    110 DEFUSR1=&HE713

USR1: draw the board.

    120 DEFUSR2=&HE530

USR2: build the cave.

    130 DEFUSR3=&HE583

USR3: build the rocks.

    140 DEFUSR4=&HE5DE

USR4: draw a 2 x 2 tile picture.

    150 DEFUSR5=&HE73C

USR5: draw the score.

    160 DEFUSR6=&HE754

USR6: check the high score and draw it.

    170 DEFUSR7=&HE7A4

USR7: add one to the screen number and draw it.

    180 DEFUSR8=&HE800

USR8: one step of the game.

    190 DEFUSR9=&H90

USR9: GICINI, the BIOS routine that silences the sound.

    200 CLS:LOCATE0,5:PRINT" DIZZY BALL":PRINT

On the text screen, the title.

    210 PRINT"しばらく おまちください。"

"One moment, please.".

    220 BLOAD"CAS:"

Loads the next file on the tape, DATA-1: the pictures.

    230 SCREEN2:COLOR2,,10:CLS

SCREEN 2, green ink and yellow border.

    240 PLAYM1$,M2$

Plays the jingle.

    250 DEFUSR=&HEF00:A=USR(0)

Sets the screen up with the routine at 0xEF00, just loaded with DATA-1.

    260 FORI=0TO31:VPOKE&H1880+I,&HE0+I:NEXT

On row 4, tiles E0 to FF, where the message will be drawn.

    270 FORI=0TO31:VPOKE&H1A40+I,&HE0+I:NEXT

And on row 18, those of the bottom third, for the copyright.

    280 OPEN"GRP:"AS#1

So that text can be drawn in SCREEN 2.

    290 LINE(0,56)-(255,63),1,BF

Clears tiles E0 to FF of the top third: those shown on row 4.

    300 PSET(64,56),1:COLOR6:PRINT#1,"しばらく おまちください。"

Draws "One moment, please." in them.

    310 LINE(0,184)-(255,191),1,BF

Clears E0 to FF of the bottom third: shown on row 18.

    320 PSET(16,184),1:COLOR3:PRINT#1,"Copyright(C)1984 by PONY INC."

And draws the copyright.

    330 VA=&H194E:VPOKEVA,4:VPOKEVA+1,5:VPOKEVA+&H20,6:VPOKEVA+&H21,7

A blue ball in the middle of the screen.

    340 FORI=0TO2000:NEXT:BLOAD"CAS:"

A pause, then loads DATA-2, the game, over the pictures.

    350 LINE(0,56)-(255,63),1,BF

Clears the waiting message.

    360 PSET(65,56),1:COLOR2:PRINT#1,"PUSH SPACE KEY"

Draws "PUSH SPACE KEY" in its place.

    370 POKEAD+&H45,&HFF

Random numbers, from the last byte of the ROM: low byte.

    380 POKEAD+&H46,&H3F

High byte.

    390 GOSUB530:A=USR6(0)

Waits in the demo until space is pressed; then checks the high score.

    400 POKEAD+&H48,0

Score to 0, low byte.

    410 POKEAD+&H49,0

High byte.

    420 DEFUSR=&HE030:A=USR(0):A=USR5(0)

Draws the score, zero.

    430 A=USR7(0):A=USR9(0)

Next screen: adds one to the number and silences the sound.

    440 ONC0GOSUB910,970,1040,700

Builds the screen whose turn it is, out of four.

    450 A=USR8(0):R=PEEK(&HF17F)

One step of the game. R tells whether anything happened.

    460 IF R=0THEN450

Nothing: another step.

    470 A=USR9(0)

Silences the sound.

    480 ON R GOSUB1240,1240,1290

1, dead; 2, out of time; 3, screen finished.

    490 A=USR9(0):GOSUB1120

Silences the sound and draws the men left.

    500 IF C2=1THEN GOSUB1370:GOTO 390

No men left: game over, and back to the demo.

    510 IF R=3THEN430

Screen finished: on to the next.

    520 GOTO 440

Otherwise the same screen again, rebuilt.

    530 '---START-------------

Separator.

    540 DEFUSR=&HE030:A=USR(0):GOSUB1440

Works out the score digits and sets up the demo.

    550 A=USR9(0)

Silences the sound.

    560 IF STRIG(0)THEN POKE AD+&H56,0:GOTO 590

The space bar starts the game: no longer the demo.

    570 GOSUB1660

One step of the demo.

    580 GOTO 550

And again.

    590 POKEAD+&H45,&HFF

Random numbers start over, low byte.

    600 POKEAD+&H46,&H3F

High byte.

    610 POKEAD+&H50,0

Screen number to 0.

    620 BOY=3:BF=0:C2=0

Three men, no extra man yet.

    630 C0=1:CI=0

The first of the four screens, in the first round.

    640 GOSUB1120:RETURN

Draws the men.

    650 '-- LOCATION1---------

Separator.

    660 H=8-CI:IF H=<3THEN H=3

Rows of the cave: 8, one less per round, down to 3.

    670 POKEAD+&H6A,H:A=USR2(0):POKE&HF047,&H51

Builds the cave and places the man on row 2, column 7.

    680 POKEMA,MC:POKEMB,MC

This screen's creature, in one or two places.

    690 GOTO 720

The rest is the same for every screen.

    700 '-- LOCATION2 --------

Separator.

    710 A=USR3(0):POKE&HF127,&H51:CI=CI+1

Builds the rocks, places the man at the bottom and adds one round.

    720 POKEAD+&H40,0

Step counter to 0.

    730 POKEAD+&H5B,0

No jump in progress.

    740 POKEAD+&H5C,&H51

The man faces left.

    750 POKEAD+&H5D,&H10

0xF110: the drill is nowhere.

    760 POKEAD+&H5E,&HF0

The other byte.

    770 POKEAD+&H5F,3

Three lanterns to go.

    780 POKEAD+&H61,0

No butterfly.

    790 POKEAD+&H63,0

No spouts.

    800 POKEAD+&H65,0

No spider.

    810 POKEAD+&H66,129

129 units of time.

    820 POKEAD+&H7F,0

Nothing has happened yet.

    830 DEFUSR=&HE4AE:A=USR(0)

Works out the time bar.

    840 DEFUSR=&HE729:A=USR(0)

Draws it.

    850 A=USR1(0)

Draws the board.

    860 FORI=0TO20:M=INT(RND(1)*7)

Twenty-one random notes: a number from 0 to 6...

    870 M$="S8M500L20O5"+CHR$(M+&H41)

...which becomes a letter from A to G.

    880 PLAY M$:NEXT

Plays it.

    890 IFPLAY(0)=-1THEN890

Waits for them to end.

    900 RETURN

And the game begins.

    910 '--- C0=1 -------------

Separator.

    920 MC=&H81:MA=&HF0ED:MB=MA

A butterfly on row 7, column 13.

    930 GOSUB650

The cave.

    940 POKEAD+&H60,&HED

Where the butterfly is, low byte.

    950 POKEAD+&H61,&HF0

High byte.

    960 RETURN

Returns.

    970 '--- C0=2 -------------

Separator.

    980 MC=&HA3:MA=&HF121:MB=&HF12E

Two spouts on the bottom row, columns 1 and 14.

    990 GOSUB650

The cave.

    1000 POKEAD+&H60,&HED

And the butterfly, not seen here until the first step.

    1010 POKEAD+&H61,&HF0

High byte.

    1020 POKEAD+&H63,1

There are spouts.

    1030 RETURN

Returns.

    1040 '--- C0=3 -------------

Separator.

    1050 MC=&HB1:MA=&HF128:MB=MA

A spider on the bottom row, column 8.

    1060 GOSUB650

The cave.

    1070 POKEAD+&H64,&H28

Where the spider is, low byte.

    1080 POKEAD+&H65,&HF1

High byte.

    1090 POKEAD+&H60,&HED

And the butterfly.

    1100 POKEAD+&H61,&HF0

High byte.

    1110 RETURN

Returns.

    1120 '---- MAN -----------

Separator.

    1130 FORI=0TO5

Clears the men's place: six columns...

    1140 VPOKE&H1AD8+I,&H6A

...of row 22, in the frame colour.

    1150 VPOKE&H1AD8+I+&H20,&H6A

And of row 23.

    1160 NEXT

The next column.

    1170 IF BOY=<0THENC2=1:GOTO1230

No men left, game over.

    1180 FORI=0TOBOY-2:IFBOY=1THEN1230

The spare ones: all but the one playing.

    1190 POKEAD+&H6B,&HAA

The man's picture, from tile AA.

    1200 POKEAD+&H6C,&HD8+I*2

Each one two columns further.

    1210 POKEAD+&H6D,&H1A

Row 22.

    1220 A=USR4(0):NEXT

Draws it, and on to the next.

    1230 RETURN

Returns.

    1240 '--R=1 or R=2 ---------

Separator.

    1250 FORI=5TO3STEP-1:PLAY"S14M500L64O"+STR$(I)+"BAGFEDC":NEXT

Three falling scales, each an octave lower.

    1260 IF PLAY(0)=-1THEN1260

Waits for them to end.

    1270 BOY=BOY-1:IF BOY=0THEN C2=1

One man less; if it was the last one, game over.

    1280 FORI=0TO500:NEXT:GOTO 1340

A pause, then checks for the extra man.

    1290 '-- R=3 --------------

Separator.

    1300 DEFUSR=&HE044:A=USR(0):A=USR5(0)

Two thousand points, and draws them.

    1310 C0=C0+1:IFC0=5THENC0=1

The next screen; after the fourth, the first.

    1320 PLAYM1$,M2$

The jingle.

    1330 IF PLAY(0)=-1THEN1330

Waits for it to end.

    1340 SC=PEEK(&HF148)+PEEK(&HF149)*256

The score, in tens.

    1350 IFBF=0ANDSC>1000THENBOY=BOY+1:BF=1:C2=0:PLAY"V10L28O6CEGCEGCEG":FORI=0TO1000:NEXT

Past 10,000 points, one more man, only once, and its jingle.

    1360 RETURN

Returns.

    1370 '--- GAME OVER---------

Separator.

    1380 PLAYM1$,M2$:PLAY M3$,M4$

The game over tune.

    1390 A=USR6(0)

Checks the high score and draws it.

    1400 POKEAD+&H48,0

Score to 0, low byte.

    1410 POKEAD+&H49,0

High byte.

    1420 IF PLAY(0)=-1THEN1420

Waits for the tune to end.

    1430 RETURN

Returns.

    1440 '--- DEMO 1 ---------

Separator.

    1450 POKEAD+&H6A,7

The demo: a cave of seven rows.

    1460 A=USR2(0)

Builds it.

    1470 POKE&HF047,&H51

The man, on row 2, column 7.

    1480 POKEAD+&H5B,0

No jump in progress.

    1490 A=USR1(0)

Draws the board.

    1500 POKEAD+&H56,&HFF

This is the demo.

    1510 POKEAD+&H66,&H7F

127 units of time.

    1520 POKEAD+&H61,&HF0

The butterfly, high byte.

    1530 POKEAD+&H60,&HED

Low byte: row 7, column 13.

    1540 POKEAD+&H63,0

No spouts.

    1550 POKEAD+&H65,0

No spider.

    1560 POKEAD+&H68,&HFF

The script, from its end: low byte.

    1570 POKEAD+&H69,&HE9

High byte: 0xE9FF.

    1580 POKEAD+&H48,0

Score to 0, low byte.

    1590 POKEAD+&H49,0

High byte.

    1600 POKEAD+&H5F,3

Three lanterns to go.

    1610 POKEAD+&H5D,&H10

The drill is nowhere.

    1620 POKEAD+&H5C,&H61

The man faces right.

    1630 POKEAD+&H7F,0

Nothing has happened yet.

    1640 POKEAD+&H5E,&HF0

The drill's other byte.

    1650 RETURN

Returns.

    1660 '--- DEMO 2 ----

Separator.

    1670 A=USR8(0):R=PEEK(&HF17F):IFR=0THEN RETURN

One step of the demo; if nothing happened, returns.

    1680 FORI=0TO1000:NEXT:GOSUB1440:DEFUSR=&HE030:A=USR(0):A=USR5(0)

Otherwise a pause, and the demo from the start.

    1690 DEFUSR=&HE8AF:A=USR(0):RETURN

And puts up the PUSH SPACE KEY sign.
