# The sound

The tunes are played by BASIC with `PLAY`, and the effects by the machine code. The MP3s are synthesised from what the tape writes to the chip when it runs (`tools/sonidos.py`): they are not recorded from an MSX.

| The tunes | |
|---|---|
| Screen finished, and while loading (lines 20 and 30) | <audio controls src="audio/pantalla_acabada.mp3"></audio> |
| One man less (line 1250) | <audio controls src="audio/hombre_menos.mp3"></audio> |
| One man more (line 1350) | <audio controls src="audio/hombre_extra.mp3"></audio> |
| The end (lines 40 and 50) | <audio controls src="audio/final.mp3"></audio> |
| At the start of each screen: 21 random notes (lines 860 to 880) | <audio controls src="audio/empieza_pantalla.mp3"></audio> |

That last one is different every time: here is one of them.

| The effects | |
|---|---|
| The steps (0xE950) | <audio controls src="audio/efecto_paso.mp3"></audio> |
| The jump (0xE930) | <audio controls src="audio/efecto_salto.mp3"></audio> |
| A ball rolling (0xE900) | <audio controls src="audio/efecto_rueda.mp3"></audio> |
| A ball broken (0xE910) | <audio controls src="audio/efecto_rompe.mp3"></audio> |
| A lantern (0xE920) | <audio controls src="audio/efecto_farol.mp3"></audio> |
| Death (0xE940) | <audio controls src="audio/efecto_muerte.mp3"></audio> |

Each effect is thirteen bytes that go straight to the chip's registers (`suena`), and it sounds until the next one comes. In the MP3s they are cut at one second.
