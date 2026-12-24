# The game

A man with a drill at the bottom of a cave of balls, and more balls falling. There are four lanterns, and getting three finishes the screen.

![the first screen](imagenes/pantalla_1.gif)

*The first screen, whole. It is played by a program that chooses the keys (`tools/jugador.py`): that is why it goes so fast.*

Lantern, rock, spout, butterfly and spider are our names, from what they look like: the tape does not name them.

## The keys

- **Left and right**: walk. To go the other way he turns round first, and that costs a step.
- **Up**: jump two squares. With a side key held, the jump goes diagonally.
- **Space and an arrow**: the drill, that way. Sideways, only the way he is facing.

![walking](imagenes/anda.gif) ![jumping](imagenes/salta.gif) ![the drill](imagenes/taladro.gif)

The lanterns are taken by **drilling them**, not by walking over them. It is played only on the keyboard: it does not look at the joysticks.

## The balls

They fall if there is room below, and if not, they roll to one side. The man does not stop them.

| | Points | Time |
|---|---|---|
| ![blue](imagenes/cosa_bola_azul.png) the blue one | 10 | a little |
| ![yellow](imagenes/cosa_bola_amarilla.png) the yellow one | 50 | four times as much |
| ![red](imagenes/cosa_bola_roja.png) the red one | cannot be broken | |
| ![lantern](imagenes/cosa_farol.png) a lantern | 200 | the whole bar |

Finishing the screen is 2,000 points more, and going over 10,000 earns a man, once only.

![balls falling](imagenes/bolas.gif)

*Fifteen seconds of balls on the fourth screen.*

## The four screens

![the second](imagenes/pantalla_2.gif) ![the third](imagenes/pantalla_3.gif) ![the fourth](imagenes/pantalla_4.gif)

*The second brings two spouts; the third, a spider; the fourth, rows of rocks and no creatures.*

Then the first comes back, with one row less of room in the cave. By the sixth time round there are three rows left, and it goes no lower. There is no ending.

## The creatures

![the butterfly](imagenes/mariposa.gif)

**The butterfly** nearly always goes left and rubs out whatever it steps on.

![the spouts](imagenes/surtidores.gif)

**The spouts** blow in turns, first one and then the other.

![the spider](imagenes/arania.gif)

**The spider** walks towards the man for a while, and for another while spits upwards.

## Seven ways to die

![a ball](imagenes/muerte_bola.gif) ![the butterfly](imagenes/muerte_mariposa.gif) ![a puff](imagenes/muerte_bocanada.gif)

![the spider](imagenes/muerte_arania.gif) ![a spit](imagenes/muerte_escupitajo.gif) ![time](imagenes/muerte_tiempo.gif)

*A ball on top, the butterfly, a puff from a spout, the spider, its spit and the time.*

![the top row](imagenes/muerte_arriba.gif)

*And the seventh: on the top row, without anything touching him. It is explained in [SECRETS AND BUGS](SECRETS-AND-BUGS.html).*

![the end](imagenes/final.gif)

*The last man, and the demo again.*

## The demo

![the demo](imagenes/demo.gif)

*Without touching anything: the wait, some 110 steps recorded on the tape, and he dies.*
