#!/usr/bin/env bash
set -euo pipefail

NVIM="/home/linuxbrew/.linuxbrew/bin/nvim.sh" # seu nvim
TESTFILE="a.c"
TITLE="NVIMTEST-12345" # título único para a janela do terminal

# cria arquivo
cat >"$TESTFILE" <<'EOF'
#include <stdio.h>

int main(void) {
    return 0;
}
EOF

# abre um xterm rodando nvim, com título conhecido
# OBS: -T define o título da janela, -e executa o comando
xterm -T "$TITLE" \
    -fa "DroidSansM Nerd Font Mono" \
    -fs 23 \
    -e bash -lc "$NVIM -n '$TESTFILE' --cmd 'set nowrap'" &

TERM_PID=$!

# espere a janela aparecer
sleep 1.5

# ative a janela do terminal pelo TÍTULO
xdotool search --sync --onlyvisible --name "$TITLE" windowactivate

# agora mande as teclas para o terminal (que está rodando o nvim)
xdotool key --delay 120 Escape
xdotool type ":2"
xdotool key Return
xdotool key i
xdotool type "mylog"

xdotool key --delay 120 Escape
xdotool type "A"
xdotool key space
xdotool key BackSpace
xdotool key --delay 120 --clearmodifiers ctrl+y
# next
xdotool key --delay 120 --clearmodifiers ctrl+j

xdotool key --delay 120 Escape
xdotool type ":6"
xdotool key Return
xdotool key A
xdotool key Return
xdotool type "MYLOG(\"Too many balloons %u\", 42);"

# xdotool key --delay 120 --clearmodifiers ctrl+j
# xdotool type "minha_constante_pi"
# xdotool key --delay 120 --clearmodifiers ctrl+j
# xdotool type "3.14"
# xdotool key --delay 120 --clearmodifiers ctrl+j
# xdotool key Return

# fecha
xdotool key --delay 120 Escape
xdotool type ":wq"
xdotool key Return

# aguarde fechar
wait "$TERM_PID" || true

echo
echo "===== Conteúdo final de $TESTFILE ====="
cat "$TESTFILE"
echo "======================================="
