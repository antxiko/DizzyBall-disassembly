# Dizzy Ball (PONY INC., 1984) - desensamblado
#
# Una cinta con tres ficheros: BALL, un programa en BASIC (0xC001); DATA-1 (0xE000-0xEFFF), los dibujos y la rutina que monta la
# pantalla; y DATA-2 (0xE000-0xE9FF), el codigo maquina del juego, que se carga encima de los dibujos.
#
# El orden: sacar los ficheros de la cinta -> trazar y generar los listados -> reensamblarlos, volver a montar la cinta y
# comprobar que sale byte a byte -> las comprobaciones que el reensamblado NO cubre.
# La cinta no se distribuye: hace falta dizzyball.cas en la raiz, y `make comprueba` verifica su sha256.

JUEGO  = dizzyball
CAS    = dizzyball.cas
SHA    = 455391278ebf68732865867ffeef04123956f28c6386afe3ac542e99042b583b
SRC    = src
WORK   = work
W      = $(WORK)
ORG    = 0xE000
TAM    = 0x1000
CINTA  = $(W)/cinta
MONTA  = $(W)/monta
TITULO = Dizzy Ball (PONY INC., 1984) para MSX, en cinta: el codigo maquina del juego
DIBUJOS = Dizzy Ball (PONY INC., 1984) para MSX, en cinta: los dibujos
export JUEGO TAM W ORG

all: listado verify sanity

$(CAS):
	@echo "=================================================================="
	@echo " Falta $@, y este repositorio NO lo distribuye."
	@echo " Es la cinta Dizzy Ball (PONY INC., 1984) para MSX, 10248 bytes"
	@echo " en formato .cas."
	@echo "     sha256: $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(CAS)
	@echo "$(SHA)  $(CAS)" | shasum -a 256 -c -

$(CINTA)/dizzyball.bin: $(CAS) tools/monta_cinta.py tools/formatos.py tools/basic.py tools/cinta.py
	@python3 tools/monta_cinta.py extrae $(CINTA)

# El trazado sigue el flujo desde los puntos de entrada: las rutinas que el BASIC llama con USR.
$(W)/$(JUEGO).trace.json: $(CINTA)/dizzyball.bin $(SRC)/$(JUEGO).entries $(SRC)/$(JUEGO).nocode $(SRC)/titulo.nocode
	python3 tools/z80trace.py $(CINTA)/dizzyball.bin $(ORG) $(SRC)/$(JUEGO).entries \
	        $(W)/$(JUEGO) $(SRC)/$(JUEGO).nocode
	python3 tools/z80trace.py $(CINTA)/titulo.bin $(ORG) $(SRC)/titulo.entries $(W)/titulo $(SRC)/titulo.nocode

trace: $(W)/$(JUEGO).trace.json

listado: comprueba $(W)/$(JUEGO).trace.json $(SRC)/$(JUEGO).notes $(SRC)/titulo.notes
	python3 tools/mkasm.py $(CINTA)/dizzyball.bin $(ORG) $(W)/$(JUEGO).trace.json \
	        $(SRC)/$(JUEGO).notes $(WORK)/msx.sym $(SRC)/$(JUEGO).asm "$(TITULO)"
	python3 tools/mkasm.py $(CINTA)/titulo.bin $(ORG) $(W)/titulo.trace.json \
	        $(SRC)/titulo.notes $(WORK)/msx.sym $(SRC)/titulo.asm "$(DIBUJOS)"
	python3 tools/programa.py genera

# La prueba que decide si el desensamblado es fiable: los tres listados dan sus bytes, y con ellos sale la cinta entera.
verify: comprueba $(CINTA)/dizzyball.bin
	@mkdir -p $(MONTA)
	@sh tools/verify_build.sh $(SRC)/dizzyball.asm $(CINTA)/dizzyball.bin $(ORG) $(MONTA)
	@sh tools/verify_build.sh $(SRC)/titulo.asm $(CINTA)/titulo.bin $(ORG) $(MONTA)
	@sh tools/verify_build.sh $(SRC)/ball.asm $(CINTA)/ball.bin 0xC001 $(MONTA)
	@echo "== la cinta, montada con lo reensamblado =="
	@python3 tools/monta_cinta.py monta $(MONTA)

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como codigo, o lineas sin explicar.
sanity: $(W)/$(JUEGO).trace.json
	@echo "=================================================================="
	@echo " ningun byte declarado como datos puede salir como codigo"
	@echo "=================================================================="
	@python3 tools/check_trace.py $(W)/$(JUEGO).trace.json $(SRC)/$(JUEGO).nocode
	@python3 tools/check_datos_como_codigo.py $(W) $(SRC)
	@echo "=================================================================="
	@echo " ningun punto de entrada puede caer dentro de una zona de datos"
	@echo "=================================================================="
	@python3 tools/check_entradas.py $(SRC)/$(JUEGO).entries $(SRC)/$(JUEGO).notes \
	        $(SRC)/$(JUEGO).nocode
	@python3 tools/check_notas.py $(SRC)/$(JUEGO).notes $(SRC)/$(JUEGO).asm
	@python3 tools/check_notas.py $(SRC)/titulo.notes $(SRC)/titulo.asm
	@echo "=================================================================="
	@echo " ni un byte del codigo maquina y los dibujos sin asignar"
	@echo "=================================================================="
	@python3 tools/presupuesto.py $(W) $(SRC)
	@JUEGO=titulo TAM=0xA00 python3 tools/presupuesto.py $(W) $(SRC)
	@echo "=================================================================="
	@echo " ni una linea del programa en BASIC sin explicar, ni un byte de la cinta"
	@echo "=================================================================="
	@python3 tools/programa.py comprueba
	@python3 tools/textos.py comprueba

densidad:
	@python3 tools/densidad.py $(SRC)/$(JUEGO).asm

test:
	@python3 -m unittest tests.test_listado -v
	@$(PYIMG) -m unittest tests.test_juego -v

.PHONY: all comprueba trace listado verify sanity densidad test

# ---------------------------------------------------------------------------
# Lo que sale de leer y ejecutar la cinta. Necesitan PIL, numpy y lameenc (el python de Programs), gcc y una BIOS japonesa de MSX1.
# ---------------------------------------------------------------------------
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
SALIDA ?= $(W)/web
imagenes:
	$(PYIMG) tools/imagenes.py $(SALIDA)

gif:
	$(PYIMG) tools/escenas.py $(SALIDA)

sonidos:
	$(PYIMG) tools/sonidos.py $(SALIDA)

.PHONY: imagenes gif sonidos

JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
