# Secrets and bugs

## The row that kills without touching

![the top row](imagenes/muerte_arriba.gif)

On every step the game picks a square on the top row and writes a ball in it... or a gap, which is what comes up 28 times out of 32. **It does not look at what was there** (`suelta_fin`, 0xE0F1). If it is the man, it rubs him out.

And the game does not check whether something has hit the man: it looks whether the man is still in his place. Since he is not, he has died. There are 16 squares on that row and one goes per step, so you do not last long.

The same happens with the spouts: standing on top kills **even when they are not blowing**, because between puffs they empty the square (`sin_bocanada`, 0xE452).

## The demo plays for the record

On pressing space, the program checks for a new record **before** setting the points to zero (lines 390 to 410). The points at that moment are the demo's. If you let it run for a while, the first game already starts with a high score of 90.

## Dying makes the game harder

Every time the fourth screen is built, the program counts another round (line 710), and each round takes a row of room from the caves. But if a man is lost there, the screen is built again, and it counts another round. **Every man lost on the fourth screen narrows the ones that follow.**

In another tape going round it is fixed: it counts the round when it is finished, not when it starts.

## Always the same game

With the same keys on the same steps, the same balls fall in the same places. Chance goes back to the beginning when a game starts (lines 590 and 600), and depends on nothing from outside.

Its numbers are not worked out: **they are the bytes of the computer's BIOS**, read backwards (`azar`, 0xE018). With another BIOS it should be another game; that is deduced, not tried.

## The man who arrives in time

The man for 10,000 points is handed out after taking away the one just lost (lines 1270 and 1350). If it is the last one, and it is the first time past that mark, the game goes on. Checked by setting the points by hand.

## Smaller things

- **Screen 100 reads 0**, because the number only has two digits and the first is left blank. And past 655,350 the points start again. Also with the values set by hand.
- **Four leftovers** nobody calls (0xE7A0, 0xE7C4, 0xE8A0 and 0xE8C6): one sets the screen number without adding, another is a pause, another a copy of the drill routine, and the last is the end of a deleted routine.
- **One lantern too many.** There are four and three are enough.
