# WEC Le Mans (Imagine Software, 1988, MSX, cinta) - desensamblado
#
# Una cinta con un cargador en BASIC y tres BIN. Cada listado va en las direcciones donde se ejecuta: los cargadores de los tres BIN, el
# arranque que deja el tercero en 0xF000, lo que sobra al final de los dos primeros, y el juego entero, de 0x0000 a 0xC7FF.
#
# El orden: sacar los bloques -> trazar, juntar las notas y generar los listados -> reensamblar, volver a montar la cinta y comprobar que
# sale byte a byte -> lo que el reensamblado NO cubre.
# La cinta no se distribuye: hace falta en la raiz, weclemans.tsx.

SHA = 7c64a1b103a55ef49be28a2757e82a49afff11475d5493e8c4a68084247e06b0
CARAS = weclemans.tsx
SRC  = src
W    = work
WORK = work
PY  ?= python3
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
MSX_BIOS ?= C:/Users/Antxiko/Documents/openMSX/share/systemroms/vg8020_basic-bios1.rom
SALIDA ?= work/web
export MSX_BIOS W

MODS = cargador1 cargador2 cargador3 arranque restos juego
ORG_cargador1 = 0x9200
TAM_cargador1 = 0x5D
TIT_cargador1 = WEC LE MANS - MSX (Imagine Software) - el cargador del primer fichero
ORG_cargador2 = 0x9200
TAM_cargador2 = 0x5D
TIT_cargador2 = WEC LE MANS - MSX (Imagine Software) - el cargador del segundo fichero
ORG_cargador3 = 0x9200
TAM_cargador3 = 0x5D
TIT_cargador3 = WEC LE MANS - MSX (Imagine Software) - el cargador del tercer fichero
ORG_arranque = 0xF000
TAM_arranque = 0xA4
TIT_arranque = WEC LE MANS - MSX (Imagine Software) - el arranque
ORG_restos = 0xD25D
TAM_restos = 0xA4
TIT_restos = WEC LE MANS - MSX (Imagine Software) - lo que sobra al final de los dos primeros ficheros
ORG_juego = 0x0000
TAM_juego = 0xC800
TIT_juego = WEC LE MANS - MSX (Imagine Software) - el juego

.PHONY: all cinta trace listado verify sanity densidad test test_juego imagenes gif sonidos

all: listado verify sanity

$(CARAS):
	@echo " Falta $@, y este repositorio NO la distribuye. Es WEC Le Mans (Imagine Software, 1988) para MSX, en cinta (.tsx)."
	@echo "     sha256: $(SHA)"
	@false

cinta: $(W)/.cinta
$(W)/.cinta: $(CARAS) tools/monta_cinta.py tools/tsx_parse.py
	@echo "$(SHA)  $(CARAS)" | shasum -a 256 -c -
	@mkdir -p $(W)/cinta
	@$(PY) tools/tsx_parse.py $(CARAS) $(W)/cinta > $(W)/cinta/bloques.txt
	@$(PY) tools/monta_cinta.py prepara
	@touch $@

$(W)/%.trace.json: $(W)/.cinta $(SRC)/%.entries $(SRC)/%.nocode tools/z80trace.py
	$(PY) tools/z80trace.py $(W)/$*.raw $(ORG_$*) $(SRC)/$*.entries $(W)/$* $(SRC)/$*.nocode

trace: $(MODS:%=$(W)/%.trace.json)

# Las notas de cada listado, de lo escrito a mano (src/*.mano y src/variables.txt).
$(W)/.notas: $(wildcard $(SRC)/*.mano) $(SRC)/variables.txt $(MODS:%=$(W)/%.trace.json) tools/anota.py
	$(PY) tools/anota.py
	@touch $@

$(SRC)/%.notes: $(W)/.notas ;

$(SRC)/%.asm: $(W)/%.trace.json $(SRC)/%.notes tools/mkasm.py
	$(PY) tools/mkasm.py $(W)/$*.raw $(ORG_$*) $(W)/$*.trace.json $(SRC)/$*.notes tools/msx.sym $@ "$(TIT_$*)"

.PRECIOUS: $(W)/%.trace.json $(SRC)/%.notes

listado: $(MODS:%=$(SRC)/%.asm)

# La prueba que decide si el desensamblado es fiable: los listados dan los ficheros, y la cinta.
verify: listado
	@mkdir -p $(W)/monta
	@for m in $(MODS); do sh tools/verify_build.sh $(SRC)/$$m.asm $(W)/$$m.raw - sin $(W)/monta || exit 1; done
	@echo "== la cinta, montada con lo reensamblado =="
	@$(PY) tools/monta_cinta.py monta $(W)/monta

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como codigo, o que un byte no este explicado.
sanity: listado
	@$(foreach m,$(MODS),echo "================ $(m)"; \
	  $(PY) tools/check_trace.py $(W)/$(m).trace.json $(SRC)/$(m).nocode && \
	  JUEGO=$(m) $(PY) tools/check_datos_como_codigo.py $(W) $(SRC) && \
	  $(PY) tools/check_entradas.py $(SRC)/$(m).entries $(SRC)/$(m).notes $(SRC)/$(m).nocode && \
	  $(PY) tools/check_notas.py $(SRC)/$(m).notes $(SRC)/$(m).asm && \
	  $(PY) tools/valida_c.py $(SRC)/$(m).asm $(SRC)/$(m).notes && \
	  JUEGO=$(m) ORG=$(ORG_$(m)) TAM=$(TAM_$(m)) $(PY) tools/presupuesto.py $(W) $(SRC) || exit 1;)

densidad:
	@for m in $(MODS); do echo "== $$m"; $(PY) tools/densidad.py $(SRC)/$$m.asm; done

test:
	@$(PY) -m unittest tests.test_listado -v

# ---------------------------------------------------------------------------
# Lo que sale de leer y ejecutar la cinta. Necesitan PIL, numpy y lameenc (PYIMG) y, menos las imagenes, la BIOS de un MSX1.
# ---------------------------------------------------------------------------
test_juego:
	$(PYIMG) -m unittest tests.test_juego -v

imagenes:
	$(PYIMG) tools/imagenes.py $(SALIDA)/imagenes

gif:
	$(PYIMG) tools/escenas.py $(SALIDA)/gif

sonidos:
	$(PYIMG) tools/sonidos.py $(SALIDA)/audio


JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
