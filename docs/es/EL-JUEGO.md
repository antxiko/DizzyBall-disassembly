# El juego

Un hombre con un taladro en el fondo de una cueva de bolas, y más bolas que caen. Hay cuatro faroles, y con coger tres se acaba la pantalla.

![la primera pantalla](../imagenes/pantalla_1.gif)

*La primera pantalla, entera. La juega un programa que elige las teclas (`tools/jugador.py`): por eso va tan deprisa.*

Farol, roca, surtidor, mariposa y araña son nombres nuestros, por lo que parecen: la cinta no los nombra.

## Las teclas

- **Izquierda y derecha**: andar. Para ir al otro lado primero se da la vuelta, y eso cuesta un paso.
- **Arriba**: saltar dos casillas. Con un lado apretado, el salto va en diagonal.
- **Barra y una flecha**: el taladro, hacia ahí. De lado, solo hacia donde se mira.

![andar](../imagenes/anda.gif) ![saltar](../imagenes/salta.gif) ![el taladro](../imagenes/taladro.gif)

Los faroles se cogen **taladrándolos**, no pasando por encima. Solo se juega con el teclado: no mira los mandos.

## Las bolas

Caen si tienen sitio debajo, y si no, ruedan a un lado. El hombre no las para.

| | Puntos | Tiempo |
|---|---|---|
| ![azul](../imagenes/cosa_bola_azul.png) la azul | 10 | un poco |
| ![amarilla](../imagenes/cosa_bola_amarilla.png) la amarilla | 50 | cuatro veces más |
| ![roja](../imagenes/cosa_bola_roja.png) la roja | no se puede romper | |
| ![farol](../imagenes/cosa_farol.png) un farol | 200 | la barra entera |

Acabar la pantalla son 2.000 puntos más, y al pasar de 10.000 dan un hombre, una sola vez.

![bolas cayendo](../imagenes/bolas.gif)

*Quince segundos de bolas en la cuarta pantalla.*

## Las cuatro pantallas

![la segunda](../imagenes/pantalla_2.gif) ![la tercera](../imagenes/pantalla_3.gif) ![la cuarta](../imagenes/pantalla_4.gif)

*La segunda trae dos surtidores; la tercera, una araña; la cuarta, filas de rocas y ningún bicho.*

Después vuelve la primera, con una fila menos de hueco en la cueva. En la sexta vuelta quedan tres filas, y ya no baja más. No hay final.

## Los bichos

![la mariposa](../imagenes/mariposa.gif)

**La mariposa** va casi siempre hacia la izquierda y borra lo que pisa.

![los surtidores](../imagenes/surtidores.gif)

**Los surtidores** echan una bocanada por turnos, primero uno y luego el otro.

![la araña](../imagenes/arania.gif)

**La araña** camina hacia el hombre un rato, y otro rato escupe hacia arriba.

## Siete maneras de morir

![una bola](../imagenes/muerte_bola.gif) ![la mariposa](../imagenes/muerte_mariposa.gif) ![una bocanada](../imagenes/muerte_bocanada.gif)

![la araña](../imagenes/muerte_arania.gif) ![un escupitajo](../imagenes/muerte_escupitajo.gif) ![el tiempo](../imagenes/muerte_tiempo.gif)

*Una bola encima, la mariposa, una bocanada, la araña, un escupitajo y el tiempo.*

![la fila de arriba](../imagenes/muerte_arriba.gif)

*Y la séptima: en la fila de arriba, sin que lo toque nada. Está explicada en [SECRETOS Y FALLOS](SECRETOS-Y-FALLOS.html).*

![el final](../imagenes/final.gif)

*El último hombre, y otra vez la demostración.*

## La demostración

![la demostración](../imagenes/demo.gif)

*Sin tocar nada: la espera, unos 110 pasos grabados en la cinta, y muere.*
